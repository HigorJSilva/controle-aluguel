#!/bin/sh
cd /var/www/html

if [ "$RUN_DEPLOY" = "true" ]; then
    sh .docker/deploy.sh

    php artisan schedule:work >> storage/logs/scheduler.log 2>&1 &
    php artisan horizon >> storage/logs/horizon.log 2>&1 &
fi
