#!/bin/sh
cd /var/www/html

if [ "$RUN_DEPLOY" = "true" ]; then
    sh .docker/deploy.sh

    php artisan schedule:work > /dev/null 2>&1 &
    php artisan queue:work --sleep=3 --tries=3 > /dev/null 2>&1 &
fi
