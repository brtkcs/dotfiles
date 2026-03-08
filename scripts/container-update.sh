#!/usr/bin/env bash
# container-update.sh – Konténer image frissítések ellenőrzése
# Összehasonlítja a futó image-ek digest-jét a registry-vel
# Használat: container-update.sh [--pull]
# A --pull automatikusan lehúzza az új image-eket (nem indítja újra!)

set -euo pipefail

# ── Werkstatt dark palette ────────────────────────────────────────────
olive='\033[38;2;168;200;48m'
red='\033[38;2;255;107;74m'
purple='\033[38;2;139;92;246m'
muted='\033[38;2;88;80;72m'
reset='\033[0m'
bold='\033[1m'

log()  { echo -e "  ${olive}●${reset} $1"; }
warn() { echo -e "  ${purple}●${reset} $1"; }
new()  { echo -e "  ${red}●${reset} $1"; }

# ── Runtime detektálás ────────────────────────────────────────────────
if command -v docker &>/dev/null; then
    RT="docker"
elif command -v podman &>/dev/null; then
    RT="podman"
else
    echo -e "${red}✗${reset} Sem docker, sem podman nem található"
    exit 1
fi

PULL=false
[[ "${1:-}" == "--pull" ]] && PULL=true

echo -e "\n${olive}${bold}container-update${reset} – $RT"
echo -e "${muted}$(date '+%Y-%m-%d %H:%M')${reset}\n"

# ── Futó konténerek image-einek lekérdezése ──────────────────────────
updates=0
checked=0
declare -A seen_images

while IFS= read -r line; do
    name=$(echo "$line" | awk '{print $1}')
    image=$(echo "$line" | awk '{print $2}')

    # Skipeljük ha már ellenőriztük ezt az image-et
    [ -n "${seen_images[$image]:-}" ] && continue
    seen_images[$image]=1

    ((checked++))

    # Lokális digest
    local_digest=$($RT image inspect "$image" --format '{{index .RepoDigests 0}}' 2>/dev/null | cut -d@ -f2)

    if [ -z "$local_digest" ]; then
        warn "%-25s ${muted}nem ellenőrizhető${reset}" "$name"
        continue
    fi

    # Registry digest – pull --quiet csak az új digest-et adja vissza
    remote_digest=$($RT pull "$image" --quiet 2>/dev/null | xargs $RT image inspect --format '{{index .RepoDigests 0}}' 2>/dev/null | cut -d@ -f2)

    if [ -z "$remote_digest" ]; then
        # Ha a pull nem sikerült, próbáljuk manifest inspect-tel
        remote_digest=$($RT manifest inspect "$image" 2>/dev/null | grep -m1 '"digest"' | cut -d'"' -f4 || echo "")
    fi

    if [ -z "$remote_digest" ]; then
        warn "$(printf '%-25s' "$name") ${muted}registry nem elérhető${reset}"
    elif [ "$local_digest" = "$remote_digest" ]; then
        log "$(printf '%-25s' "$name") ${muted}naprakész${reset}"
    else
        new "$(printf '%-25s' "$name") ${bold}frissítés elérhető${reset}"
        ((updates++))

        if $PULL; then
            echo -e "    ${muted}pulling $image...${reset}"
            $RT pull "$image"
        fi
    fi

done < <($RT ps --format "{{.Names}} {{.Image}}")

# ── Összegzés ────────────────────────────────────────────────────────
echo ""
if [ "$checked" -eq 0 ]; then
    echo -e "  ${muted}Nincs futó konténer${reset}"
elif [ "$updates" -eq 0 ]; then
    echo -e "  ${olive}${bold}✓ $checked image ellenőrizve, minden naprakész${reset}"
else
    echo -e "  ${purple}${bold}$updates/$checked image-hez elérhető frissítés${reset}"
    if ! $PULL; then
        echo -e "  ${muted}Futtasd --pull kapcsolóval az automatikus letöltéshez${reset}"
    else
        echo -e "  ${muted}Image-ek lehúzva. Indítsd újra a stack-eket: docker compose up -d${reset}"
    fi
fi
echo ""
