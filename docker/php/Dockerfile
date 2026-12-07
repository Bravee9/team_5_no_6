ARG PHP_VERSION=8.6.0
FROM php:${PHP_VERSION}-cli

RUN docker-php-ext-install pdo pdo_mysql

WORKDIR /var/www/final-api

EXPOSE 8000

CMD ["php", "-S", "0.0.0.0:8000", "-t", "/var/www/final-api"]
