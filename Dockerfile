FROM cloudron/base:5.0.0@sha256:04fd70dbd8ad6149c19de39e35718e024417c3e01dc9c6637eaf4a41ec4e596c

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    apache2 libapache2-mod-php8.3 php8.3-cli php8.3-mysql php8.3-curl \
    php8.3-gd php8.3-intl php8.3-ldap php8.3-mbstring php8.3-xml php8.3-zip php8.3-opcache \
    imagemagick libimage-exiftool-perl ffmpeg ghostscript poppler-utils \
    subversion git ca-certificates curl && rm -rf /var/lib/apt/lists/*

ARG RS_REVISION=30253
RUN mkdir -p /app/code /app/pkg && \
    svn export --force --non-interactive -q -r "${RS_REVISION}" https://svn.resourcespace.com/svn/rs/releases/11.0 /app/code && \
    ln -s /app/data/filestore /app/code/filestore && \
    ln -s /app/data/config.php /app/code/include/config.php && \
    rm -f /etc/apache2/sites-enabled/* && \
    echo 'Listen 8000' > /etc/apache2/ports.conf && \
    a2enmod rewrite env && a2disconf other-vhosts-access-log

RUN sed -i 's|^ErrorLog .*|ErrorLog /dev/stderr|' /etc/apache2/apache2.conf
COPY cloudron-ldap.patch /app/pkg/cloudron-ldap.patch
RUN cd /app/code && patch -p1 --batch --forward < /app/pkg/cloudron-ldap.patch
# Built-in plugin PHP files resolve __DIR__ to /app/pkg/builtin-plugins.
# Mirror root paths here so their relative includes still reach ResourceSpace.
RUN mv /app/code/plugins /app/pkg/builtin-plugins && \
    ln -s /run/resourcespace/plugins /app/code/plugins && \
    for entry in /app/code/* /app/code/.[!.]* /app/code/..?*; do \
        [ -e "$entry" ] || [ -L "$entry" ] || continue; \
        name=${entry##*/}; \
        [ "$name" = plugins ] && continue; \
        [ -e "/app/pkg/$name" ] || [ -L "/app/pkg/$name" ] || ln -s "$entry" "/app/pkg/$name"; \
    done
COPY apache.conf /etc/apache2/sites-enabled/resourcespace.conf
COPY start.sh prepare-plugins.sh /app/pkg/
COPY runtime-config.php verify-setup.php verify-empty-db.php enable-cloudron-ldap.php /app/pkg/
RUN chmod 755 /app/pkg/start.sh /app/pkg/prepare-plugins.sh
CMD ["/app/pkg/start.sh"]
