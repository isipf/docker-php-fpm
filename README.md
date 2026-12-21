# isipf/php-fpm docker image

## What is it for ?
A Docker image with PHP-FPM to host Wordpress websites, with their own files
(including the Wordpress core files, plugins and themes). Those files are not
owned by `www-data`, so that the PHP-FPM runtime cannot modify the core files.
`u1000` (uid 1000) and `u1001` (uid 1001) are the possible owners of the files,
so they are created by default.

The image is published on Docker Hub as `isipf/php-fpm:8.3`.

## What does it come with ?
- PHP 8.3 with PHP-FPM, built from the official `php:8.3-fpm` image
- Composer
- WP-CLI
- msmtp and msmtp-mta for contacting a mail relay (Postfix on another docker for example)
- all locales (`locales-all`)

### PHP extensions
Installed with [install-php-extensions](https://github.com/mlocati/docker-php-extension-installer):

amqp, bcmath, bz2, calendar, event, exif, gd, gettext, imagick, intl, ldap,
memcached, mysqli, opcache, pdo_mysql, pdo_pgsql, pgsql, redis, soap, sockets,
xsl, zip, grpc

(iconv, mbstring and pdo_sqlite are already built into the base image.)

## Builds
The image is rebuilt daily, but only published when the upstream `php:8.3-fpm`
image has changed. A push to the `8.3` branch always triggers a build.

Each build is pushed under two tags: `8.3`, which always points to the latest
build, and `8.3-<UTC build time>` (for example `8.3-20261220-190000`), which
never changes. Servers pull `8.3`; a fixed tag is used to pin a build or to
roll back to an earlier one.
