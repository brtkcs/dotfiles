#!/usr/bin/env bash
#==============================================================================
#  Zen Browser — natív frissítés
#  Letölti a legújabb Zen verziót és frissíti az /opt/zen/-t
#  Használat:  doas ~/.files/scripts/zen-update.sh
#==============================================================================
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

ZEN_DIR="/opt/zen"
TMP_DIR="$(mktemp -d)"
DOWNLOAD_URL="https://github.com/zen-browser/desktop/releases/latest/download/zen.linux-x86_64.tar.xz"

echo -e "\n${olive}${bold}zen-update${reset}"
echo -e "${muted}$(date '+%Y-%m-%d %H:%M')${reset}\n"

# ── Jelenlegi verzió ─────────────────────────────────────────────────
CURRENT=$("$ZEN_DIR/zen" --version 2>/dev/null | tail -1 || echo "ismeretlen")
log "Jelenlegi verzió: $CURRENT"

# ── Letöltés ─────────────────────────────────────────────────────────
log "Legújabb verzió letöltése..."
curl -L --progress-bar -o "$TMP_DIR/zen.tar.xz" "$DOWNLOAD_URL"

if [[ ! -s "$TMP_DIR/zen.tar.xz" ]]; then
    err "Letöltés sikertelen!"
    rm -rf "$TMP_DIR"
    exit 1
fi

# ── Kicsomagolás ─────────────────────────────────────────────────────
log "Kicsomagolás..."
mkdir -p "$TMP_DIR/zen"
tar xf "$TMP_DIR/zen.tar.xz" -C "$TMP_DIR/zen" --strip-components=1

# ── Új verzió ellenőrzése ────────────────────────────────────────────
NEW=$("$TMP_DIR/zen/zen" --version 2>/dev/null | tail -1 || echo "ismeretlen")
log "Új verzió: $NEW"

if [[ "$CURRENT" == "$NEW" ]]; then
    log "Már a legújabb verzió van telepítve ✓"
    rm -rf "$TMP_DIR"
    exit 0
fi

# ── Zen bezárása ha fut ──────────────────────────────────────────────
if pgrep -x "zen" > /dev/null 2>&1 || pgrep -x "zen-bin" > /dev/null 2>&1; then
    warn "Zen bezárása..."
    pkill -x "zen" 2>/dev/null || true
    pkill -x "zen-bin" 2>/dev/null || true
    sleep 2
fi

# ── Csere ────────────────────────────────────────────────────────────
warn "Frissítés: $CURRENT → $NEW"
rm -rf "$ZEN_DIR"/*
cp -r "$TMP_DIR/zen/"* "$ZEN_DIR/"

# ── Takarítás ────────────────────────────────────────────────────────
rm -rf "$TMP_DIR"

# ── Kész ─────────────────────────────────────────────────────────────
INSTALLED=$("$ZEN_DIR/zen" --version 2>/dev/null | tail -1 || echo "ismeretlen")
echo -e "\n${olive}${bold}✓ Telepítve: $INSTALLED${reset}\n"
