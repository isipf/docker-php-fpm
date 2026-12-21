FROM php:8.3-fpm
LABEL maintainer="dev@isi.pf"

# Version: 8.3

# Download script to install PHP extensions and dependencies
ADD --chmod=0755 https://github.com/mlocati/docker-php-extension-installer/releases/latest/download/install-php-extensions /usr/local/bin/

# user1:1000 and user2:1001
RUN set -eux; \
    groupadd --system --gid 1000 u1000; \
    useradd --system --gid u1000 --uid 1000 --shell /bin/bash --create-home u1000; \
    groupadd --system --gid 1001 u1001; \
    useradd --system --gid u1001 --uid 1001 --shell /bin/bash --create-home u1001; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
       curl \
       git \
       zip unzip \
       libbrotli1 \
       msmtp \
       msmtp-mta \
       locales locales-all; \
    dpkg-query -W -f='${Package} ${Version}\n' libbrotli1; \
    rm -rf /var/lib/apt/lists/*

# Extensions from chialab/docker-php (iconv, mbstring and pdo_sqlite are already built-in) + grpc
RUN install-php-extensions \
      amqp \
      bcmath \
      bz2 \
      calendar \
      event \
      exif \
      gd \
      gettext \
      imagick \
      intl \
      ldap \
      memcached \
      mysqli \
      opcache \
      pdo_mysql \
      pdo_pgsql \
      pgsql \
      redis \
      soap \
      sockets \
      xsl \
      zip \
      grpc

# Install Composer.
ENV PATH=$PATH:/root/composer/vendor/bin \
  COMPOSER_ALLOW_SUPERUSER=1 \
  COMPOSER_HOME=/root/composer
RUN cd /opt \
    && curl -sSL https://getcomposer.org/installer > composer-setup.php \
    && curl -sSL https://composer.github.io/installer.sha384sum > composer-setup.sha384sum \
    && sha384sum --check composer-setup.sha384sum \
    && php composer-setup.php --install-dir=/usr/local/bin --filename=composer --2 \
    && rm /opt/composer-setup.php /opt/composer-setup.sha384sum

# Install WP-CLI
RUN set -o errexit -o nounset \
    && echo "Install WP-CLI..." \
    && cd /opt \
    && curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -o wp-cli.phar \
    && curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar.sha512 -o wp-cli.phar.sha512 \
    && echo "$(cat wp-cli.phar.sha512)  wp-cli.phar" | sha512sum --check - \
    && mv wp-cli.phar /usr/bin/wp \
    && chmod 0755 /usr/bin/wp \
    && rm wp-cli.phar.sha512 \
    && /usr/bin/wp --info

