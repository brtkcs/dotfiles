# hyprland-werkstatt

> Werkstatt Design System → Hyprland rice
> Fedora 43 · Hyprland 0.53+ · Waybar · rofi · dunst · hyprlock
> Font: Mononoki Nerd Font · Színek: Werkstatt paletta

## Előfeltételek

- Fedora 43 (GNOME-mal együtt, nem kell eltávolítani)
- Hyprland a `sdegler/hyprland` COPR repóból (az `install.sh` hozzáadja)
- Flatpak alkalmazások: Zen Browser, Thunderbird, Ardour

## Struktúra

```
~/.dotfiles/hyprland-werkstatt/
├── install.sh                         # dnf csomagok + COPR + fontok
├── setup.sh                           # symlink: config/ → ~/.config/
├── setup.sh --remove                  # symlinkek törlése, backup visszaállítás
├── config/
│   ├── hypr/
│   │   ├── hyprland.conf              # fő konfig (monitor, input, layout)
│   │   ├── keybinds.conf              # billentyűkombinációk
│   │   ├── theme.conf                 # színek, border, animációk
│   │   ├── windowrules.conf           # ablakszabályok (0.53+ szintaxis)
│   │   ├── autostart.conf             # autostart programok
│   │   ├── hypridle.conf              # idle → zár → alvás
│   │   └── scripts/
│   │       ├── keybinds-cheatsheet.sh # Super elengedés → overlay
│   │       └── hide-lsp-plugins.sh    # LSP audio pluginek elrejtése rofi-ból
│   ├── waybar/
│   │   ├── config.jsonc               # modulok (óra, hálózat, VPN, BT, akku)
│   │   └── style.css                  # Werkstatt téma
│   ├── rofi/
│   │   ├── config.rasi                # launcher konfig + téma (dark olive)
│   │   └── power-menu.sh             # zárolás / alvás / kikapcsolás
│   ├── dunst/
│   │   └── dunstrc                    # értesítések
│   └── hyprlock/
│       └── hyprlock.conf              # lockscreen
└── README.md
```

## Telepítés

```bash
cd ~/.dotfiles/hyprland-werkstatt
chmod +x install.sh setup.sh
./install.sh          # COPR repó + csomagok + Mononoki font
./setup.sh            # symlinkek létrehozása
```

Kijelentkezés → GDM → „Hyprland" session.

GNOME továbbra is elérhető a GDM-en, nem módosul.

## Visszaállítás

```bash
./setup.sh --remove   # symlinkek törlése, .werkstatt-bak visszaállítása
```

## LSP audio pluginek elrejtése

Az Ardour/DAW standalone LSP pluginek (~150 db) elárasztják a rofi-t.
Elrejtés:

```bash
~/.config/hypr/scripts/hide-lsp-plugins.sh
```

Visszavonás:

```bash
~/.config/hypr/scripts/hide-lsp-plugins.sh --undo
```

## Billentyűkombinációk

### Alkalmazások

| Kombináció | Funkció |
|---|---|
| `Super + Return` | Terminál (BlackBox) |
| `Super + D` | App launcher (rofi) |
| `Super + E` | Fájlkezelő (Nautilus, home) |
| `Super + B` | Böngésző (Zen, flatpak) |
| `Super + M` | Thunderbird (flatpak) |
| `Super + A` | Ardour (flatpak) |

### Ablakkezelés

| Kombináció | Funkció |
|---|---|
| `Super + Q` | Ablak bezárása |
| `Super + F` | Fullscreen (maximalizált) |
| `Super + Shift + F` | Valódi fullscreen |
| `Super + V` | Floating toggle |
| `Super + T` | Split irány váltás |
| `Super + bal klikk` | Ablak mozgatás |
| `Super + jobb klikk` | Ablak átméretezés |

### Fókusz és mozgatás

| Kombináció | Funkció |
|---|---|
| `Super + nyilak` | Fókusz mozgatás |
| `Super + H/J/K/L` | Fókusz mozgatás (vim) |
| `Super + Shift + nyilak` | Ablak mozgatás |
| `Super + Ctrl + nyilak` | Ablak átméretezés |

### Workspace

| Kombináció | Funkció |
|---|---|
| `Super + 1-9` | Workspace váltás |
| `Super + Shift + 1-9` | Ablak áthelyezése workspace-re |
| `Super + scroll` | Workspace léptetés |
| 3 ujjas swipe | Workspace váltás (touchpad) |

### Rendszer

| Kombináció | Funkció |
|---|---|
| `Super + Escape` | Képernyőzár (hyprlock) |
| `Super + Shift + S` | Képernyőkép (terület → vágólap) |
| `Super + Shift + V` | Clipboard history |
| `Super + Shift + E` | Power menü (zár/alvás/újraindítás/kikapcsolás) |
| `Super + Shift + R` | Konfig + Waybar újratöltés |
| `Super + Shift + Q` | Hyprland kilépés |
| `Super` (elengedés) | Keybind cheatsheet overlay |
| `Print` | Teljes képernyőkép → vágólap |

### Hardver gombok

| Gomb | Funkció |
|---|---|
| `XF86Audio*` | Hangerő fel/le/némítás |
| `XF86MonBrightness*` | Fényerő fel/le |
| `XF86AudioPlay/Next/Prev` | Média vezérlés |

## Waybar modulok

Bal oldal: workspaces, aktív ablak címe

Közép: óra (német locale, kattintásra gnome-calendar)

Jobb oldal: tray, hangerő, hálózat csoport, akkumulátor, power gomb

### Hálózat csoport

Egy csoportban egymás mellett:

- **WiFi** (`wl*`): SSID + jelzerősség, hover-re sebesség és IP
- **LAN** (`en*`): IP cím, hover-re sebesség
- **VPN**: Netbird (`wt0`), lakat ikon ha csatlakozva, hover-re státusz
- **Bluetooth**: ikon ha aktív, kattintásra blueman-manager

Ha egy interfész nincs csatlakozva, eltűnik.

## Ablakszabályok

| App | Viselkedés |
|---|---|
| Zen Browser | → workspace 2 |
| Ardour | → workspace 4 |
| Kdenlive | → workspace 5 |
| OBS | → workspace 6 |
| pavucontrol | floating, középen |
| PiP | floating, pin, jobb alsó sarok |
| BlackBox | opacity 0.92/0.88 |

## Werkstatt színek

### Dark mode (Hyprland)

| Szín | Hex | Használat |
|---|---|---|
| Olive | `#a8c830` | Accent, aktív workspace, WiFi, akku |
| Olive dark | `#848B23` | Rofi border |
| Rust | `#ff6b4a` | Kritikus akku, hibás jelszó |
| Purple | `#8b5cf6` | Hálózat linked |
| Beige | `#d7d4cd` | Aktív ablak border |
| Bg | `#0a0a0a` | Panel háttér, lockscreen |
| Surface | `#1a1a1a` | Rofi, dunst, tooltip háttér |
| Text | `#f5f5f5` | Elsődleges szöveg |

## Animációk

Gyors, pattanós bezier (`werkstattSnap`): 2-es duration, azonnali visszajelzés.
Nincs border gradient forgás, nincs lassú slide.

## Idle és zárolás

| Idő | Esemény |
|---|---|
| 5 perc | hyprlock (képernyőzár) |
| 5.5 perc | képernyő kikapcsolás |
| 15 perc | suspend (alvás) |

## Függőségek

Az `install.sh` telepíti:

- **COPR**: `sdegler/hyprland`
- **Hyprland ökoszisztéma**: hyprland, hyprlock, hypridle, hyprpaper, xdg-desktop-portal-hyprland
- **Panel + launcher**: waybar, rofi-wayland, dunst
- **Segédeszközök**: grim, slurp, wl-clipboard, cliphist, brightnessctl, playerctl, pavucontrol, nwg-look, polkit-gnome, nm-applet
- **Fontok**: Mononoki Nerd Font (GitHub release), IBM Plex Mono/Sans (dnf)

Kézzel telepítendő:
- `blueman` (Bluetooth GUI)
- Flatpak alkalmazások: Zen Browser, Thunderbird, Ardour

## Kurzor

Bibata Modern Ice — beállítva `hyprland.conf` env változókkal és `autostart.conf`-ban.
Ha nincs telepítve:

```bash
sudo dnf install bibata-cursor-themes
```

## GNOME Keyring

Az `autostart.conf` elindítja a `gnome-keyring-daemon`-t, így a Chrome/Chromium
nem kér jelszót minden indításnál. A GDM PAM modulja feloldja a login keyringet.

## Később hozzáadható

- greetd + tuigreet (GDM lecserélése)
- fprintd ujjlenyomat (Lenovo X1 Carbon 13th gen)
- dark/light mode váltó script
