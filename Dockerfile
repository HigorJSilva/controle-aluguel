# PHP 8.4 (tag flutuante: recebe 8.4.x novas a cada build --pull; >= 8.4.27 corrige PHP2Shell)
FROM serversideup/php:8.4-fpm-nginx

ENV PHP_OPCACHE_ENABLE=1

USER root

# Mantém o UID 1000 (mesmo dono da pasta storage na VPS)
RUN docker-php-serversideup-set-id www-data 1000:1000 && \
    docker-php-serversideup-set-file-permissions --owner 1000:1000 --service nginx

RUN install-php-extensions intl bcmath exif gd

# Node + Yarn para o build do Vite
RUN curl -fsSL https://deb.nodesource.com/setup_lts.x | bash - \
 && apt-get install -y --no-install-recommends nodejs \
 && npm -g install yarn \
 && apt-get clean && rm -rf /var/lib/apt/lists/*

# Na inicialização: deploy.sh + scheduler + fila
COPY --chmod=755 .docker/start.sh /etc/entrypoint.d/50-laravel.sh

COPY --chown=www-data:www-data . .

RUN mkdir -p storage/framework/cache/data \
    storage/framework/sessions \
    storage/framework/views \
    storage/logs \
    bootstrap/cache \
 && chmod -R 775 storage bootstrap/cache \
 && chown -R www-data:www-data storage bootstrap/cache

USER www-data

RUN composer install --no-dev --optimize-autoloader --no-interaction

RUN yarn install --prod && yarn build
