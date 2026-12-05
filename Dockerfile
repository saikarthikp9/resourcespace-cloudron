FROM cloudron/base:5.0.0@sha256:04fd70dbd8ad6149c19de39e35718e024417c3e01dc9c6637eaf4a41ec4e596c

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    apache2 libapache2-mod-php8.3 php8.3-cli php8.3-mysql php8.3-curl \
    php8.3-gd php8.3-intl php8.3-ldap php8.3-mbstring php8.3-xml php8.3-zip php8.3-opcache \
    imagemagick libimage-exiftool-perl ffmpeg ghostscript poppler-utils \
    subversion git ca-certificates curl && rm -rf /var/lib/apt/lists/*

ARG S3_OFFLOAD_VERSION=1.0.0
ARG S3_OFFLOAD_SHA256=2c44fbcd9f99d88b7fa04e008b1a337ca50093e086d8f6383c5f8ceca953f82e
RUN curl -fsSL "https://github.com/saikarthikp9/resourcespace-s3-offload/releases/download/v${S3_OFFLOAD_VERSION}/s3-offload-${S3_OFFLOAD_VERSION}.tar.gz" -o /tmp/s3-offload.tar.gz && \
    echo "${S3_OFFLOAD_SHA256}  /tmp/s3-offload.tar.gz" | sha256sum -c - && \
    mkdir /tmp/s3-offload && \
    tar -xzf /tmp/s3-offload.tar.gz -C /tmp/s3-offload && \
    test -f /tmp/s3-offload/s3_offload/s3_offload.yaml && \
    test -f /tmp/s3-offload/s3_offload_runtime/vendor/autoload.php && \
    mkdir -p /app/code/plugins /app/pkg/s3-offload && \
    mv /tmp/s3-offload/s3_offload_runtime/vendor /app/pkg/s3-offload/vendor && \
    mv /tmp/s3-offload/s3_offload /app/code/plugins/s3_offload && \
    rm -rf /tmp/s3-offload /tmp/s3-offload.tar.gz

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
COPY apache.conf /etc/apache2/sites-enabled/resourcespace.conf
COPY start.sh /app/pkg/start.sh
COPY runtime-config.php verify-setup.php verify-empty-db.php enable-cloudron-ldap.php ensure-s3-schema.php configure-s3-stage.php prepare-s3-offload.sh /app/pkg/
RUN chmod 755 /app/pkg/start.sh /app/pkg/prepare-s3-offload.sh
CMD ["/app/pkg/start.sh"]
