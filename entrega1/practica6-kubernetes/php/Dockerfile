FROM php:8.3-fpm-alpine

# Habilita la conexión de PHP con PostgreSQL mediante PDO.
RUN apk add --no-cache libpq \
    && apk add --no-cache --virtual .pg-build-deps $PHPIZE_DEPS postgresql-dev \
    && docker-php-ext-install pdo_pgsql \
    && apk del .pg-build-deps

COPY --chown=www-data:www-data index.php /var/www/html/index.php
RUN chmod 644 /var/www/html/index.php

# Puerto solo interno; Compose NO publica este puerto.
EXPOSE 9000
