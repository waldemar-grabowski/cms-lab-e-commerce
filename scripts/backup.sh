#!/bin/sh
# Tworzy backups/wordpress-<data>.zip z bazą (db.sql) i katalogiem wp-content.
set -e
cd "$(dirname "$0")/.."
[ -f .env ] && . ./.env
STAMP=$(date +%Y%m%d-%H%M%S)
TMP=$(mktemp -d)
mkdir -p backups
docker compose exec -T db sh -c 'mariadb-dump -u"$MARIADB_USER" -p"$MARIADB_PASSWORD" "$MARIADB_DATABASE"' > "$TMP/db.sql"
cp -R wp-content "$TMP/wp-content"
(cd "$TMP" && zip -qr "$OLDPWD/backups/wordpress-$STAMP.zip" db.sql wp-content)
rm -rf "$TMP"
echo "Gotowe: backups/wordpress-$STAMP.zip"
