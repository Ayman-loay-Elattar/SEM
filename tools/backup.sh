#!/bin/sh
set -eu
umask 077
export MYSQL_PWD="${MYSQL_ROOT_PASSWORD:?Provide MYSQL_ROOT_PASSWORD}"
folder="${BACKUP_DIR:-/backups}"
mkdir -p "$folder"
while :; do
  path="$folder/shems-$(date -u +%Y%m%d-%H%M%S).sql"
  mysqldump -h "${DB_HOST:-mysql}" -P "${DB_PORT:-3306}" -uroot --no-tablespaces --set-gtid-purged=OFF --single-transaction --events --triggers --routines --databases smart_home_energy_management > "$path.tmp"
  mv "$path.tmp" "$path"
  echo "Saved $path"
  [ "${ONCE:-0}" = 1 ] && break
  sleep 86400
done
