#!/bin/bash

set -euo pipefail

BACKUP_DIR="/opt/backup"
BUCKET="wayshub-backups"

CONTAINER="db-wayshub"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")

BACKUP_FILE="${BACKUP_DIR}/mysql-${TIMESTAMP}.sql.gz"

mkdir -p "$BACKUP_DIR"

echo "Starting database backup..."

docker exec "$CONTAINER" sh -c \
  'exec mysqldump \
    --single-transaction \
    --routines \
    --triggers \
    --events \
    -uroot \
    -p"$MYSQL_ROOT_PASSWORD" \
    "$MYSQL_DATABASE"' | gzip > "$BACKUP_FILE"

echo "Uploading to GCS..."

gcloud storage cp \
  "$BACKUP_FILE" \
  "gs://${BUCKET}/database/"

echo "Removing local backup..."

rm -f "$BACKUP_FILE"

echo "Database backup completed!"