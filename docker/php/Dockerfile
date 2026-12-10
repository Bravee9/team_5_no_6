ARG PHP_VERSION=8.6.0
FROM php:${PHP_VERSION}-cli

RUN apt-get update \
    && apt-get install -y --no-install-recommends libonig-dev \
    && docker-php-ext-install pdo pdo_mysql mbstring \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /var/www/final-api

EXPOSE 8000

CMD ["php", "-S", "0.0.0.0:8000", "-t", "/var/www/final-api"]
