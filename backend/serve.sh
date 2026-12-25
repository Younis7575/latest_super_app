#!/bin/zsh
# Starts the API and the admin panel on this computer: http://localhost:8000/admin
cd "$(dirname "$0")"
export PATH=/opt/homebrew/opt/php@8.4/bin:$PATH
export PHP_CLI_SERVER_WORKERS=4
export PHP_INI_SCAN_DIR=":$PWD/php.d"
exec php artisan serve --host=127.0.0.1 --port=8000 --no-reload
