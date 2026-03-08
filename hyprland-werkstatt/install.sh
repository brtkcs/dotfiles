#!/bin/bash
# hyprland-werkstatt install script — Fedora 43
# Telepíti az összes szükséges csomagot
#
# FONTOS: Fedora 43-on a Hyprland NINCS a hivatalos repóban!
# COPR repóból kell telepíteni (community repo, hasonló az AUR-hoz Arch-on).

set -e

echo "┌──────────────────────────────────────┐"
echo "│  hyprland-werkstatt · install        │"
echo "│  ~/ Werkstatt — Köztes tér.          │"
echo "└──────────────────────────────────────┘"
echo ""

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info() { echo -e "${GREEN}[werkstatt]${NC} $1"; }
warn() { echo -e "${YELLOW}[werkstatt]${NC} $1"; }
error() { echo -e "${RED}[werkstatt]${NC} $1"; }

# ── 0. Ellenőrzés ────────────────────────────────────
if ! command -v dnf &>/dev/null; then
    error "Ez a script Fedora-hoz készült (dnf szükséges)."
    exit 1
fi

FEDORA_VERSION=$(rpm -E %fedora)
info "Fedora verzió: $FEDORA_VERSION"

# ── 1. COPR repó hozzáadása ──────────────────────────
# A Hyprland és eszközei (hyprlock, hypridle, hyprpaper stb.)
# a sdegler/hyprland COPR-ból érhetők el Fedora 43-on.
#
# Mi az a COPR?
#   - Community Projects repo, hasonló az AUR-hoz Arch-on
#   - Fedora felhasználók által buildelt csomagok
#   - "dnf copr enable" hozzáadja a repót, utána dnf install-lal telepíthető
#
# Miért sdegler/hyprland?
#   - A korábban ajánlott solopasha/hyprland már nem karbantartott
#   - Az sdegler fork aktívan frissül
info "Hyprland COPR repó hozzáadása (sdegler/hyprland)..."

if dnf copr list 2>/dev/null | grep -q "sdegler/hyprland"; then
    info "sdegler/hyprland COPR már engedélyezve van."
else
    # Régi, elhagyott COPR eltávolítása ha van
    if dnf copr list 2>/dev/null | grep -q "solopasha/hyprland"; then
        warn "Régi solopasha/hyprland COPR eltávolítása..."
        sudo dnf copr remove -y solopasha/hyprland
    fi
    sudo dnf copr enable -y sdegler/hyprland
    info "COPR repó hozzáadva ✓"
fi

echo ""

# ── 2. Hyprland és alapeszközök ───────────────────────
info "Hyprland és alapeszközök telepítése..."
sudo dnf install -y \
    hyprland \
    hyprlock \
    hypridle \
    hyprpaper \
    xdg-desktop-portal-hyprland

# ── 3. Panel, launcher, értesítések ──────────────────
info "Waybar, rofi, dunst telepítése..."
sudo dnf install -y \
    waybar \
    rofi-wayland \
    dunst

# ── 4. Segédeszközök ─────────────────────────────────
info "Segédeszközök telepítése..."
sudo dnf install -y \
    foot \
    grim \
    slurp \
    wl-clipboard \
    cliphist \
    brightnessctl \
    playerctl \
    pavucontrol \
    NetworkManager-tui \
    network-manager-applet \
    nwg-look \
    polkit-gnome

# ── 5. PipeWire (Fedorán valószínűleg már megvan) ────
info "PipeWire ellenőrzése..."
if rpm -q pipewire &>/dev/null; then
    info "PipeWire már telepítve van ✓"
else
    sudo dnf install -y pipewire pipewire-pulseaudio wireplumber
fi

# ── 6. Mononoki Nerd Font ────────────────────────────
info "Mononoki Nerd Font ellenőrzése..."
FONT_DIR="$HOME/.local/share/fonts/MononokiNerdFont"
if fc-list | grep -qi "mononoki"; then
    info "Mononoki Nerd Font már telepítve van ✓"
else
    mkdir -p "$FONT_DIR"
    NERD_VERSION="v3.3.0"
    NERD_URL="https://github.com/ryanoasis/nerd-fonts/releases/download/${NERD_VERSION}/Mononoki.zip"
    warn "Mononoki Nerd Font letöltése..."
    if curl -fLo /tmp/Mononoki.zip "$NERD_URL"; then
        unzip -o /tmp/Mononoki.zip -d "$FONT_DIR"
        rm /tmp/Mononoki.zip
        fc-cache -fv
        info "Mononoki Nerd Font telepítve ✓"
    else
        error "Font letöltés sikertelen. Telepítsd manuálisan:"
        error "  https://www.nerdfonts.com/font-downloads → Mononoki"
    fi
fi

# ── 7. IBM Plex fontok (opcionális, Werkstatt body text) ─
info "IBM Plex fontok telepítése..."
sudo dnf install -y \
    ibm-plex-mono-fonts \
    ibm-plex-sans-fonts \
    2>/dev/null || warn "IBM Plex fontok nem találhatók a repóban — nem kritikus."

echo ""
echo "┌──────────────────────────────────────┐"
echo "│  ✓ Telepítés kész!                   │"
echo "│                                      │"
echo "│  Következő lépés:                    │"
echo "│    ./setup.sh                        │"
echo "│                                      │"
echo "│  Aztán jelentkezz ki, és a GDM-en    │"
echo "│  válaszd a 'Hyprland' session-t.     │"
echo "└──────────────────────────────────────┘"
