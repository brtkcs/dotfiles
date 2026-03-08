#!/bin/sh
#==============================================================================
#  Vaultwarden backup
#  Cél: /srv/vault/vw-data/ -> /mnt/bak/vaultwarden/
#  Futtatás: cron-ból naponta, pl. 03:00-kor
#==============================================================================
set -e

# === KONFIGURÁCIÓ ===
SOURCE="/srv/vault/vw-data/"
BACKUP_DIR="/mnt/bak/vaultwarden"
CONTAINER="vaultwarden"
KEEP_DAYS=7
DATE=$(date +%Y-%m-%d_%H-%M)
LOG="/var/log/vaultwarden-backup.log"

# === LIB BETÖLTÉS (vagy fallback) ===
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$SCRIPT_DIR/backup-lib.sh" ]; then
    . "$SCRIPT_DIR/backup-lib.sh"
else
    # Standalone fallback – lib nélkül is működik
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
    report_size() { blog "✓ ${2:-Backup}: $(du -sh "$1" 2>/dev/null | cut -f1)"; }
fi

# === INDÍTÁS ===
acquire_lock "vaultwarden"
setup_error_trap "vaultwarden"

blog "=== Vaultwarden backup START ==="
mkdir -p "$BACKUP_DIR"

# 1. Konténer leállítása
blog "Vaultwarden leállítása..."
docker stop "$CONTAINER"

# 2. Rsync másolás
TARGET="$BACKUP_DIR/$DATE"
blog "Másolás: $SOURCE -> $TARGET"
rsync -a --delete "$SOURCE" "$TARGET/"

# 3. Konténer újraindítása
blog "Vaultwarden indítása..."
docker start "$CONTAINER"

# 4. Régi backupok törlése
blog "Retention: $KEEP_DAYS nap"
cleanup_old_dirs "$BACKUP_DIR" "$KEEP_DAYS"

# 5. Kész
report_size "$TARGET" "Backup méret"
blog "=== Vaultwarden backup END ==="
