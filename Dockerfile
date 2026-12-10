FROM robsontenorio/laravel:1.1

COPY --chown=www-data:www-data . .

USER root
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

# A imagem base executa .docker/deploy.sh na inicialização quando RUN_DEPLOY=true
