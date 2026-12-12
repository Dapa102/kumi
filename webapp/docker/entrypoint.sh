#!/bin/sh
set -e

: "${APP_KEY:?APP_KEY wajib diisi (php artisan key:generate --show)}"

mkdir -p \
    bootstrap/cache \
    storage/framework/cache/data \
    storage/framework/sessions \
    storage/framework/views \
    storage/logs

chown -R www-data:www-data storage bootstrap/cache

# Run as root so Laravel can refresh caches, then hand off to Apache
# which drops to www-data for request handling.
php artisan package:discover --ansi
php artisan config:cache
php artisan route:cache
php artisan view:cache

exec "$@"
