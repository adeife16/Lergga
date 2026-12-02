#!/usr/bin/env bash
set -euo pipefail

: "${DATABASE_URL:?DATABASE_URL is required}"
: "${BACKUP_FILE:?BACKUP_FILE is required}"
: "${BACKUP_ENCRYPTION_PASSWORD:?BACKUP_ENCRYPTION_PASSWORD is required}"

test -f "$BACKUP_FILE" || { echo "Backup file not found: $BACKUP_FILE" >&2; exit 1; }
test -f "$BACKUP_FILE.sha256" || { echo "Checksum file not found: $BACKUP_FILE.sha256" >&2; exit 1; }

cd "$(dirname "$BACKUP_FILE")"
sha256sum --check "$(basename "$BACKUP_FILE").sha256"
plain="$(mktemp)"
trap 'rm -f "$plain"' EXIT
openssl enc -d -aes-256-cbc -pbkdf2 -pass env:BACKUP_ENCRYPTION_PASSWORD \
  -in "$(realpath "$BACKUP_FILE")" -out "$plain"
pg_restore --clean --if-exists --no-owner --no-acl --dbname="$DATABASE_URL" "$plain"
