#!/usr/bin/env bash
# docker-cleanup.sh – Docker/Podman takarítás
# Törli: leállt konténerek, nem használt image-ek, volume-ok, network-ök
# Használat: docker-cleanup.sh [--force]
# A --force nem kérdez rá, cron-ból hasznos

set -euo pipefail

# ── Werkstatt dark palette ────────────────────────────────────────────
olive='\033[38;2;168;200;48m'
red='\033[38;2;255;107;74m'
purple='\033[38;2;139;92;246m'
muted='\033[38;2;88;80;72m'
reset='\033[0m'
bold='\033[1m'

log()  { echo -e "${olive}▸${reset} $1"; }
warn() { echo -e "${purple}▸${reset} $1"; }
err()  { echo -e "${red}✗${reset} $1"; }

# ── Runtime detektálás ────────────────────────────────────────────────
if command -v docker &>/dev/null; then
    RT="docker"
elif command -v podman &>/dev/null; then
    RT="podman"
else
    err "Sem docker, sem podman nem található"
    exit 1
fi

FORCE=false
[[ "${1:-}" == "--force" ]] && FORCE=true

echo -e "\n${olive}${bold}docker-cleanup${reset} – $RT"
echo -e "${muted}$(date '+%Y-%m-%d %H:%M')${reset}\n"

# ── Állapot felmérés ─────────────────────────────────────────────────
stopped=$($RT ps -a -f status=exited -q | wc -l)
dangling=$($RT images -f dangling=true -q | wc -l)
unused_vol=$($RT volume ls -f dangling=true -q | wc -l)

echo -e "${muted}Leállt konténerek:${reset}  $stopped"
echo -e "${muted}Dangling image-ek:${reset}  $dangling"
echo -e "${muted}Nem használt volume:${reset} $unused_vol"
echo ""

if [ "$stopped" -eq 0 ] && [ "$dangling" -eq 0 ] && [ "$unused_vol" -eq 0 ]; then
    log "Nincs mit takarítani ✓"
    exit 0
fi

# ── Megerősítés ──────────────────────────────────────────────────────
if ! $FORCE; then
    echo -ne "${purple}Folytatod a törlést? [y/N]${reset} "
    read -r confirm
    if [[ "$confirm" != [yY] ]]; then
        warn "Megszakítva"
        exit 0
    fi
    echo ""
fi

# ── Takarítás ────────────────────────────────────────────────────────
# 1. Leállt konténerek
if [ "$stopped" -gt 0 ]; then
    log "Leállt konténerek törlése..."
    $RT container prune -f
fi

# 2. Dangling image-ek
if [ "$dangling" -gt 0 ]; then
    log "Dangling image-ek törlése..."
    $RT image prune -f
fi

# 3. Nem használt volume-ok
if [ "$unused_vol" -gt 0 ]; then
    log "Nem használt volume-ok törlése..."
    $RT volume prune -f
fi

# 4. Nem használt network-ök
log "Nem használt network-ök törlése..."
$RT network prune -f 2>/dev/null || true

# ── Felszabadított hely ──────────────────────────────────────────────
echo ""
log "Lemezhasználat:"
echo -e "${muted}$($RT system df 2>/dev/null || echo "system df nem elérhető")${reset}"

echo -e "\n${olive}${bold}✓ Takarítás kész${reset}\n"
