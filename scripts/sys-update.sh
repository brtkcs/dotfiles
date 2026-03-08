#!/usr/bin/env bash
# sys-update.sh – Rendszer frissítés (OS agnosztikus)
# Támogatott: Fedora/RHEL (dnf), Debian/Ubuntu (apt), Alpine (apk)
# Frissít: csomagkezelő + flatpak + mise + nvim pluginok
# Használat: sys-update.sh [--reboot]

set -euo pipefail

# ── Werkstatt dark palette ────────────────────────────────────────────
olive='\033[38;2;168;200;48m'
red='\033[38;2;255;107;74m'
purple='\033[38;2;139;92;246m'
muted='\033[38;2;88;80;72m'
reset='\033[0m'
bold='\033[1m'

# ── Logging ───────────────────────────────────────────────────────────
log()  { echo -e "${olive}▸${reset} $1"; }
warn() { echo -e "${purple}▸${reset} $1"; }
err()  { echo -e "${red}✗${reset} $1"; }
step() { echo -e "\n${bold}── $1 ──${reset}"; }

# ── OS detektálás ─────────────────────────────────────────────────────
detect_os() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        echo "$ID"
    else
        err "Nem támogatott OS"
        exit 1
    fi
}

OS=$(detect_os)
REBOOT=false
[[ "${1:-}" == "--reboot" ]] && REBOOT=true

echo -e "\n${olive}${bold}sys-update${reset} – $(date '+%Y-%m-%d %H:%M')"
echo -e "${muted}OS: $OS $(uname -r)${reset}\n"

# ── 1. Csomagkezelő frissítés ────────────────────────────────────────
step "Csomagkezelő"

case "$OS" in
    fedora|rhel|centos|rocky|alma)
        log "dnf upgrade..."
        sudo dnf upgrade -y --refresh
        ;;
    debian|ubuntu|pop|mint)
        log "apt update + upgrade..."
        sudo apt update -y && sudo apt upgrade -y
        sudo apt autoremove -y
        ;;
    alpine)
        log "apk upgrade..."
        sudo apk update && sudo apk upgrade
        ;;
    *)
        warn "Ismeretlen csomagkezelő: $OS – kihagyva"
        ;;
esac

# ── 2. Flatpak ───────────────────────────────────────────────────────
if command -v flatpak &>/dev/null; then
    step "Flatpak"
    log "flatpak update..."
    flatpak update -y
else
    step "Flatpak"
    warn "nincs telepítve – kihagyva"
fi

# ── 3. Mise ──────────────────────────────────────────────────────────
if command -v mise &>/dev/null; then
    step "Mise"
    log "mise self-update..."
    mise self-update -y 2>/dev/null || warn "mise self-update nem sikerült"
    log "mise upgrade..."
    mise upgrade -y 2>/dev/null || mise upgrade
else
    step "Mise"
    warn "nincs telepítve – kihagyva"
fi

# ── 4. Neovim pluginok ──────────────────────────────────────────────
if command -v nvim &>/dev/null; then
    step "Neovim"
    log "Lazy sync..."
    nvim --headless "+Lazy! sync" +qa 2>/dev/null
    log "Mason update..."
    nvim --headless "+MasonUpdate" +qa 2>/dev/null
else
    step "Neovim"
    warn "nincs telepítve – kihagyva"
fi

# ── 5. Firmware (fwupd) ─────────────────────────────────────────────
if command -v fwupdmgr &>/dev/null; then
    step "Firmware"
    log "fwupd refresh..."
    sudo fwupdmgr refresh --force 2>/dev/null || true
    sudo fwupdmgr get-updates 2>/dev/null || log "nincs firmware frissítés"
else
    step "Firmware"
    warn "fwupd nincs telepítve – kihagyva"
fi

# ── Összegzés ────────────────────────────────────────────────────────
echo -e "\n${olive}${bold}✓ Frissítés kész${reset}\n"

# Reboot szükséges?
if [ -f /var/run/reboot-required ] || needs-restarting -r &>/dev/null; then
    warn "Újraindítás szükséges"
    if $REBOOT; then
        log "Újraindítás 10 másodperc múlva..."
        sleep 10
        sudo reboot
    else
        warn "Futtasd: sudo reboot (vagy sys-update.sh --reboot)"
    fi
fi
