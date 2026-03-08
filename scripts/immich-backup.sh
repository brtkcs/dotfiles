#!/bin/bash
#==============================================================================
#  Immich backup
#  Cél: PostgreSQL dump + /opt/immich/upload/ -> /mnt/bak/
#  Futtatás: cron-ból naponta, pl. 03:30-kor
#==============================================================================
set -e

# === KONFIGURÁCIÓ ===
UPLOAD_DIR="/opt/immich/upload"
BACKUP_DIR="/mnt/bak"
DB_NAME="immich"
DB_USER="postgres"
KEEP_DAYS=7
DATE=$(date +%Y-%m-%d_%H-%M)
LOG="/var/log/immich-backup.log"

# === LIB BETÖLTÉS (vagy fallback) ===
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$SCRIPT_DIR/backup-lib.sh" ]; then
    . "$SCRIPT_DIR/backup-lib.sh"
else
    BACKUP_LIB_LOADED=false
    blog()     { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG"; }
    blog_ok()  { blog "✓ $1"; }
    blog_warn(){ blog "⚠ $1"; }
    blog_err() { blog "✗ $1"; }
    acquire_lock() {
        LOCKFILE="/tmp/${1:-backup}-backup.lock"
        [ -f "$LOCKFILE" ] && { blog_err "Már fut egy backup"; exit 0; }
        echo $$ > "$LOCKFILE"
        trap 'rm -f "$LOCKFILE"' EXIT
    }
    setup_error_trap() {
        local sf="/tmp/backup-${1:-backup}.status"
        trap 'if [ $? -eq 0 ]; then echo "OK $(date +%Y-%m-%d_%H-%M)" > "'"$sf"'"; else echo "FAILED $(date +%Y-%m-%d_%H-%M)" > "'"$sf"'"; blog_err "Backup SIKERTELEN"; fi; rm -f "${LOCKFILE:-}"' EXIT
    }
    cleanup_old_dirs() {
        local dir="$1" days="${2:-$KEEP_DAYS}"
        local cutoff=$(date -d "@$(($(date +%s) - days * 86400))" +%Y-%m-%d)
        for d in "$dir"/20*; do
            [ -d "$d" ] || continue
            local d_date=$(basename "$d" | cut -d'_' -f1)
            [ "$d_date" \< "$cutoff" ] && rm -rf "$d" && blog "Törölve: $d"
        done
    }
    cleanup_old_files() {
        local dir="$1" prefix="$2" suffix="$3" days="${4:-$KEEP_DAYS}"
        local cutoff=$(date -d "@$(($(date +%s) - days * 86400))" +%Y-%m-%d)
        for f in "$dir/${prefix}"20*"${suffix}"; do
            [ -f "$f" ] || continue
            local f_date=$(basename "$f" | sed "s/${prefix}//" | cut -d'_' -f1)
            [ "$f_date" \< "$cutoff" ] && rm -f "$f" && blog "Törölve: $f"
        done
    }
    report_size() { blog "✓ ${2:-Backup}: $(du -sh "$1" 2>/dev/null | cut -f1)"; }
fi

# === INDÍTÁS ===
acquire_lock "immich"
setup_error_trap "immich"

blog "=== Immich backup START ==="
mkdir -p "$BACKUP_DIR/db"
mkdir -p "$BACKUP_DIR/upload"

# 1. PostgreSQL dump
blog "PostgreSQL dump..."
sudo -u "$DB_USER" pg_dump "$DB_NAME" | gzip > "$BACKUP_DIR/db/immich-$DATE.sql.gz"
report_size "$BACKUP_DIR/db/immich-$DATE.sql.gz" "DB dump"

# 2. Rsync upload mappa (link-dest = csak változások foglalnak helyet)
blog "Upload mappa mentése (rsync --link-dest)..."
LATEST=$(ls -dt "$BACKUP_DIR/upload"/20* 2>/dev/null | head -1)
TARGET="$BACKUP_DIR/upload/$DATE"

if [ -n "$LATEST" ] && [ -d "$LATEST" ]; then
    blog "Link-dest: $LATEST"
    ionice -c3 nice -n 19 rsync -a --delete --bwlimit=50000 --link-dest="$LATEST" "$UPLOAD_DIR/" "$TARGET/"
else
    blog "Első backup, nincs link-dest"
    ionice -c3 nice -n 19 rsync -a --delete --bwlimit=50000 "$UPLOAD_DIR/" "$TARGET/"
fi

# 3. Régi backupok törlése
blog "Retention: $KEEP_DAYS nap"
cleanup_old_files "$BACKUP_DIR/db" "immich-" ".sql.gz" "$KEEP_DAYS"
cleanup_old_dirs "$BACKUP_DIR/upload" "$KEEP_DAYS"

# 4. Kész
report_size "$TARGET" "Upload méret"
blog "=== Immich backup END ==="
