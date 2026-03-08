#!/usr/bin/env bash
#==============================================================================
#  backup-lib.sh – Közös backup függvények
#  ──────────────────────────────────────
#  Source-old a backup szkriptekből: source backup-lib.sh
#  Önállóan is működő szkriptek – ha a lib nem elérhető,
#  a szkriptek saját fallback függvényeket használnak.
#==============================================================================

# ── Werkstatt dark palette ────────────────────────────────────────────
_BL_OLIVE='\033[38;2;168;200;48m'
_BL_RED='\033[38;2;255;107;74m'
_BL_PURPLE='\033[38;2;139;92;246m'
_BL_MUTED='\033[38;2;88;80;72m'
_BL_RESET='\033[0m'
_BL_BOLD='\033[1m'

# ── Alapértékek ──────────────────────────────────────────────────────
KEEP_DAYS="${KEEP_DAYS:-7}"
DATE="${DATE:-$(date +%Y-%m-%d_%H-%M)}"
BACKUP_LIB_LOADED=true

# ── Logolás ──────────────────────────────────────────────────────────
blog() {
    local msg="[$(date '+%Y-%m-%d %H:%M:%S')] $1"
    if [ -n "${LOG:-}" ]; then
        echo "$msg" | tee -a "$LOG"
    else
        echo "$msg"
    fi
}

blog_ok()   { blog "${_BL_OLIVE}✓${_BL_RESET} $1"; }
blog_warn() { blog "${_BL_PURPLE}⚠${_BL_RESET} $1"; }
blog_err()  { blog "${_BL_RED}✗${_BL_RESET} $1"; }

# ── Lock kezelés ─────────────────────────────────────────────────────
# Megakadályozza hogy két backup egyszerre fusson
# Használat: acquire_lock "vaultwarden"
acquire_lock() {
    local name="${1:-backup}"
    LOCKFILE="/tmp/${name}-backup.lock"

    if [ -f "$LOCKFILE" ]; then
        local lock_pid
        lock_pid=$(cat "$LOCKFILE" 2>/dev/null || echo "")
        # Ellenőrizzük hogy a process még fut-e
        if [ -n "$lock_pid" ] && kill -0 "$lock_pid" 2>/dev/null; then
            blog_err "Már fut egy backup (PID: $lock_pid), kilépés"
            exit 0
        else
            blog_warn "Régi lock fájl törölve (PID: $lock_pid már nem fut)"
            rm -f "$LOCKFILE"
        fi
    fi

    echo $$ > "$LOCKFILE"
    trap 'rm -f "$LOCKFILE"' EXIT
}

# ── Hiba értesítés ───────────────────────────────────────────────────
# Trap-ként használd: setup_error_trap "vaultwarden"
# Hibánál /tmp/backup-NAME.status fájlba ír
setup_error_trap() {
    local name="${1:-backup}"
    local status_file="/tmp/backup-${name}.status"

    # Siker esetén is írunk státuszt
    trap '
        if [ $? -eq 0 ]; then
            echo "OK $(date +%Y-%m-%d_%H-%M)" > "'"$status_file"'"
        else
            echo "FAILED $(date +%Y-%m-%d_%H-%M)" > "'"$status_file"'"
            blog_err "Backup SIKERTELEN: '"$name"'"
        fi
        rm -f "${LOCKFILE:-}"
    ' EXIT
}

# ── Retention – régi backupok törlése ────────────────────────────────
# Használat: cleanup_old_dirs "/mnt/bak/vaultwarden" 7
cleanup_old_dirs() {
    local dir="$1"
    local days="${2:-$KEEP_DAYS}"
    local cutoff
    cutoff=$(date -d "@$(($(date +%s) - days * 86400))" +%Y-%m-%d)

    local deleted=0
    for d in "$dir"/20*; do
        [ -d "$d" ] || continue
        local d_date
        d_date=$(basename "$d" | cut -d'_' -f1)
        if [ "$d_date" \< "$cutoff" ]; then
            rm -rf "$d"
            blog "Törölve: $d"
            ((deleted++))
        fi
    done

    [ "$deleted" -gt 0 ] && blog "$deleted régi backup törölve"
    [ "$deleted" -eq 0 ] && blog "Nincs törlendő backup"
}

# Használat: cleanup_old_files "/mnt/bak/db" "immich-" ".sql.gz" 7
cleanup_old_files() {
    local dir="$1"
    local prefix="$2"
    local suffix="$3"
    local days="${4:-$KEEP_DAYS}"
    local cutoff
    cutoff=$(date -d "@$(($(date +%s) - days * 86400))" +%Y-%m-%d)

    local deleted=0
    for f in "$dir/${prefix}"20*"${suffix}"; do
        [ -f "$f" ] || continue
        local f_date
        f_date=$(basename "$f" | sed "s/${prefix}//" | cut -d'_' -f1)
        if [ "$f_date" \< "$cutoff" ]; then
            rm -f "$f"
            blog "Törölve: $f"
            ((deleted++))
        fi
    done

    [ "$deleted" -gt 0 ] && blog "$deleted régi fájl törölve"
}

# ── Backup méret kiírása ─────────────────────────────────────────────
report_size() {
    local path="$1"
    local label="${2:-Backup}"
    if [ -e "$path" ]; then
        local size
        size=$(du -sh "$path" 2>/dev/null | cut -f1)
        blog_ok "$label: $size"
    fi
}
