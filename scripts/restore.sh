#!/bin/sh
# Przywraca backup: ./scripts/restore.sh backups/wordpress-XXXX.zip
# Uwaga: nadpisuje bazę i zawartość wp-content.
set -e
cd "$(dirname "$0")/.."
[ -n "$1" ] || { echo "Użycie: $0 plik.zip"; exit 1; }
ZIP=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
TMP=$(mktemp -d)
unzip -q "$ZIP" -d "$TMP"
docker compose up -d
until docker compose exec -T db healthcheck.sh --connect --innodb_initialized >/dev/null 2>&1; do sleep 2; done
docker compose exec -T db sh -c 'mariadb -u"$MARIADB_USER" -p"$MARIADB_PASSWORD" "$MARIADB_DATABASE"' < "$TMP/db.sql"
# Podmieniamy zawartość NA MIEJSCU (nie kasujemy samego katalogu), bo kontener trzyma bind mount do tego katalogu.
find wp-content -mindepth 1 -delete
cp -R "$TMP/wp-content/." wp-content/
docker compose restart wordpress
rm -rf "$TMP"
echo "Przywrócono z $1"
