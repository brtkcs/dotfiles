#!/usr/bin/env bash
# health-check.sh – Szolgáltatások elérhetőség ellenőrzése
# YAML-szerű konfig a szkript elején, curl-lel HTTP ellenőrzés
# Használat: health-check.sh [--quiet] (quiet: csak hibáknál ír ki)

set -euo pipefail

# ── Werkstatt dark palette ────────────────────────────────────────────
olive='\033[38;2;168;200;48m'
red='\033[38;2;255;107;74m'
purple='\033[38;2;139;92;246m'
muted='\033[38;2;88;80;72m'
reset='\033[0m'
bold='\033[1m'

QUIET=false
[[ "${1:-}" == "--quiet" ]] && QUIET=true

TIMEOUT=5
DOWN=0

# ── Szolgáltatások listája ────────────────────────────────────────────
# Formátum: "név|url|elvárt_http_kód"
# Írd át a saját szolgáltatásaidra!
SERVICES=(
    "Gitea|http://localhost:3000/api/v1/version|200"
    "Immich|http://localhost:2283/api/server-info/ping|200"
    "Vaultwarden|http://localhost:8080/alive|200"
    "Uptime Kuma|http://localhost:3001/|200"
    "Traefik|http://localhost:8081/ping|200"
)

# ── Ellenőrzés ───────────────────────────────────────────────────────
check_service() {
    local name="$1"
    local url="$2"
    local expected="$3"

    start=$(date +%s%N)
    http_code=$(curl -s -o /dev/null -w "%{http_code}" --connect-timeout "$TIMEOUT" "$url" 2>/dev/null || echo "000")
    end=$(date +%s%N)
    ms=$(( (end - start) / 1000000 ))

    if [ "$http_code" = "$expected" ]; then
        if ! $QUIET; then
            echo -e "  ${olive}●${reset} %-20s ${muted}${ms}ms${reset}" "$name"
        fi
    else
        echo -e "  ${red}●${reset} %-20s ${red}HTTP ${http_code}${reset} ${muted}(elvárt: ${expected})${reset}" "$name"
        ((DOWN++))
    fi
}

if ! $QUIET; then
    echo -e "\n${olive}${bold}health-check${reset}"
    echo -e "${muted}$(date '+%Y-%m-%d %H:%M')${reset}\n"
fi

for service in "${SERVICES[@]}"; do
    IFS='|' read -r name url code <<< "$service"
    check_service "$name" "$url" "$code"
done

# ── Összegzés ────────────────────────────────────────────────────────
total=${#SERVICES[@]}
up=$((total - DOWN))

if ! $QUIET || [ "$DOWN" -gt 0 ]; then
    echo ""
    if [ "$DOWN" -eq 0 ]; then
        echo -e "  ${olive}${bold}✓ ${up}/${total} szolgáltatás elérhető${reset}"
    else
        echo -e "  ${red}${bold}✗ ${DOWN} szolgáltatás nem elérhető (${up}/${total})${reset}"
    fi
    echo ""
fi

exit "$DOWN"
