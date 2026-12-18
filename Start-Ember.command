#!/bin/bash
set -euo pipefail
umask 077
cd "$(dirname "$0")"
mkdir -p EmberLocal
cd EmberLocal
open -a Docker
for i in {1..90}; do docker info >/dev/null 2>&1 && break; sleep 2; done
docker info >/dev/null
if [ ! -d source/.git ]; then
  (umask 022; git clone --single-branch --branch ember https://github.com/timedilationv2/ember-cms.git source)
  git -C source remote add upstream https://github.com/BookStackApp/BookStack.git
fi
if [ ! -f .env ]; then
  printf 'DB_PASS=%s\nKEY=base64:%s\n' "$(openssl rand -hex 24)" "$(openssl rand -base64 32)" > .env
fi
cat > compose.yaml <<'YAML'
name: ember-cms-local
services:
  db:
    image: mariadb:11.4
    environment:
      MARIADB_RANDOM_ROOT_PASSWORD: "yes"
      MARIADB_DATABASE: ember
      MARIADB_USER: ember
      MARIADB_PASSWORD: ${DB_PASS:?}
    volumes:
      - database:/var/lib/mysql
    healthcheck:
      test: ["CMD", "healthcheck.sh", "--connect", "--innodb_initialized"]
      interval: 3s
      retries: 40
      timeout: 5s
  web:
    build:
      context: ./source
      dockerfile_inline: |
        FROM php:8.4-cli-bookworm
        RUN apt-get update && apt-get install -y --no-install-recommends libpng-dev libjpeg-dev libfreetype6-dev libldap2-dev libzip-dev unzip git && docker-php-ext-configure gd --with-jpeg --with-freetype && docker-php-ext-install -j2 gd ldap zip pdo_mysql bcmath exif
        COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer
        WORKDIR /app
        COPY --chown=www-data:www-data . .
        RUN rm -rf .git && touch .env && chmod 644 .env && COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --no-interaction --prefer-dist --no-scripts && mkdir -p public/uploads storage/uploads storage/framework/sessions storage/framework/views storage/framework/cache && chown -R www-data:www-data storage bootstrap/cache public/uploads
        USER www-data
    environment:
      APP_KEY: ${KEY:?}
      APP_URL: http://127.0.0.1:6875
      DB_HOST: db
      DB_DATABASE: ember
      DB_USERNAME: ember
      DB_PASSWORD: ${DB_PASS:?}
      MAIL_DRIVER: log
    ports:
      - "127.0.0.1:6875:8000"
    volumes:
      - storage:/app/storage
      - uploads:/app/public/uploads
    depends_on:
      db:
        condition: service_healthy
    command: ["sh","-ec","php artisan package:discover && php artisan migrate --force && exec php artisan serve --host=0.0.0.0 --port=8000 --no-reload"]
volumes:
  database:
  storage:
  uploads:
YAML
docker compose up -d --build
for i in {1..90}; do
  if html=$(curl -fsS http://127.0.0.1:6875/login 2>/dev/null) && grep -qi "Ember CMS" <<< "$html"; then
    open http://127.0.0.1:6875/login
    exit 0
  fi
  sleep 2
done
docker compose logs --tail 25 web
exit 1
