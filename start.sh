#!/bin/bash
set -eu -o pipefail

mkdir -p /app/data/filestore /run/resourcespace/sessions /run/apache2 /run/lock/apache2
chown -R www-data:www-data /app/data/filestore /run/resourcespace

APACHE_CONFDIR="" source /etc/apache2/envvars

if [[ ! -e /app/data/.initialized ]]; then
    # Retry only when there is no config and the managed database is empty.
    # A partial schema must be recovered manually, never reset automatically.
    if [[ -s /app/data/config.php ]] || ! php /app/pkg/verify-empty-db.php; then
        echo 'An incomplete setup was detected; manual recovery is required.' >&2
        exit 1
    fi
    umask 077
    touch /app/data/.setup-started
    printf 'RS!A1%s\n' "$(openssl rand -hex 24)" > /app/data/initial-admin-password
    touch /app/data/config.php
    chown www-data:www-data /app/data/config.php
    chmod 600 /app/data/config.php

    /usr/sbin/apache2 -DFOREGROUND &
    apache_pid=$!
    trap 'kill "$apache_pid" 2>/dev/null || true' EXIT
    for i in {1..60}; do
        curl -fsS http://127.0.0.1:8000/license.txt -o /dev/null && break
        if ! kill -0 "$apache_pid" 2>/dev/null; then
            echo 'Apache failed to start during initialization.' >&2
            exit 1
        fi
        sleep 1
    done
    password=$(cat /app/data/initial-admin-password)
    curl -fsS --max-time 600 -o /run/resourcespace/setup-response.html \
      --data-urlencode 'submit=1' \
      --data-urlencode "mysql_server=${CLOUDRON_MYSQL_HOST}:${CLOUDRON_MYSQL_PORT}" \
      --data-urlencode "mysql_db=${CLOUDRON_MYSQL_DATABASE}" \
      --data-urlencode "mysql_username=${CLOUDRON_MYSQL_USERNAME}" \
      --data-urlencode "mysql_password=${CLOUDRON_MYSQL_PASSWORD}" \
      --data-urlencode 'baseurl=http://127.0.0.1:8000' \
      --data-urlencode 'admin_fullname=ResourceSpace Administrator' \
      --data-urlencode "admin_email=${CLOUDRON_MAIL_FROM}" \
      --data-urlencode 'admin_username=admin' \
      --data-urlencode "admin_password=${password}" \
      --data-urlencode "email_from=${CLOUDRON_MAIL_FROM}" \
      --data-urlencode 'imagemagick_path=/usr/bin' \
      --data-urlencode 'ghostscript_path=/usr/bin' \
      --data-urlencode 'ffmpeg_path=/usr/bin' \
      --data-urlencode 'exiftool_path=/usr/bin' \
      --data-urlencode 'pdftotext_path=/usr/bin' \
      http://127.0.0.1:8000/pages/setup.php
    unset password
    if [[ ! -s /app/data/config.php ]] || ! php /app/pkg/verify-setup.php; then
        echo 'ResourceSpace setup failed; inspect /run/resourcespace/setup-response.html through the app terminal.' >&2
        exit 1
    fi
    # Keep secrets supplied by Cloudron dynamic after restore or reprovisioning.
    sed -i -E '/^\$(mysql_server|mysql_username|mysql_password|mysql_db|baseurl|email_from) = /d' /app/data/config.php
    cat /app/pkg/runtime-config.php >> /app/data/config.php
    chown root:www-data /app/data/config.php
    chmod 640 /app/data/config.php
    touch /app/data/.initialized
    kill "$apache_pid"
    wait "$apache_pid" || true
    trap - EXIT
fi

chown root:www-data /app/data/config.php
chmod 640 /app/data/config.php
if [[ -f /app/data/initial-admin-password ]]; then
    chown root:root /app/data/initial-admin-password
    chmod 600 /app/data/initial-admin-password
fi
if [[ -n "${CLOUDRON_LDAP_URL:-}" ]]; then
    php /app/pkg/enable-cloudron-ldap.php
fi
flock /app/data/.s3-offload-schema.lock /app/pkg/prepare-s3-offload.sh
exec /usr/sbin/apache2 -DFOREGROUND
