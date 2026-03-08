#!/bin/bash
# hyprland-werkstatt · setup.sh
# Symlinkelés: ~/dotfiles/hyprland-werkstatt/config/* → ~/.config/*
#
# Használat:
#   cd ~/dotfiles/hyprland-werkstatt
#   ./setup.sh          ← linkelés
#   ./setup.sh --remove ← linkek törlése (backup visszaállítás)

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${GREEN}[werkstatt]${NC} $1"; }
warn()  { echo -e "${YELLOW}[werkstatt]${NC} $1"; }
error() { echo -e "${RED}[werkstatt]${NC} $1"; }

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_SRC="$SCRIPT_DIR/config"
CONFIG_DST="$HOME/.config"

# ── Linkek definíciója ────────────────────────────────
# forrás (relatív config/-hoz) → cél (relatív ~/.config/-hoz)
LINKS=(
    "hypr:hypr"
    "waybar:waybar"
    "rofi:rofi"
    "dunst:dunst"
    "hyprlock/hyprlock.conf:hypr/hyprlock.conf"
)

# ── Link / unlink függvények ──────────────────────────
link_item() {
    local src="$1"
    local dst="$2"
    local name="$(basename "$dst")"

    mkdir -p "$(dirname "$dst")"

    if [ -L "$dst" ]; then
        local current_target
        current_target="$(readlink "$dst")"
        if [ "$current_target" = "$src" ]; then
            info "$name: már a megfelelő helyre mutat ✓"
            return
        fi
        info "$name: meglévő symlink → frissítés..."
        rm "$dst"
    elif [ -e "$dst" ]; then
        warn "$name: meglévő konfig → backup: ${dst}.werkstatt-bak"
        mv "$dst" "${dst}.werkstatt-bak"
    fi

    ln -s "$src" "$dst"
    info "$name: ✓  $dst → $src"
}

unlink_item() {
    local src="$1"
    local dst="$2"
    local name="$(basename "$dst")"

    if [ -L "$dst" ]; then
        rm "$dst"
        info "$name: symlink törölve"
        if [ -e "${dst}.werkstatt-bak" ]; then
            mv "${dst}.werkstatt-bak" "$dst"
            info "$name: backup visszaállítva"
        fi
    else
        warn "$name: nem symlink, kihagyva"
    fi
}

# ── Fő logika ─────────────────────────────────────────
echo ""
echo "┌──────────────────────────────────────┐"
echo "│  ~/werkstatt — Köztes tér. Mozgásban.│"
echo "└──────────────────────────────────────┘"
echo ""

if [ "$1" = "--remove" ]; then
    info "Linkek eltávolítása..."
    echo ""
    for entry in "${LINKS[@]}"; do
        src_rel="${entry%%:*}"
        dst_rel="${entry##*:}"
        unlink_item "$CONFIG_SRC/$src_rel" "$CONFIG_DST/$dst_rel"
    done
    echo ""
    info "Kész! A .werkstatt-bak fájlok visszaállítva."
else
    info "Konfigfájlok linkelése..."
    info "Forrás: $CONFIG_SRC"
    info "Cél:    $CONFIG_DST"
    echo ""
    for entry in "${LINKS[@]}"; do
        src_rel="${entry%%:*}"
        dst_rel="${entry##*:}"
        link_item "$CONFIG_SRC/$src_rel" "$CONFIG_DST/$dst_rel"
    done
    echo ""
    echo "┌──────────────────────────────────────┐"
    echo "│  ✓ Setup kész!                       │"
    echo "│                                      │"
    echo "│  Jelentkezz ki → GDM → Hyprland      │"
    echo "│                                      │"
    echo "│  Visszaállítás:                      │"
    echo "│    ./setup.sh --remove               │"
    echo "└──────────────────────────────────────┘"
fi
