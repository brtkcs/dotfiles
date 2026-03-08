#!/bin/bash
# hyprland-werkstatt · keybinds-cheatsheet.sh

if pgrep -f "rofi.*keybinds" >/dev/null; then
    pkill -f "rofi.*keybinds"
    exit 0
fi

CHEATSHEET=" ALKALMAZASOK
 Super + Enter       Terminal
 Super + D           App launcher
 Super + E           Fajlkezelo
 Super + B           Bongeszo
 Super + M           Thunderbird
 Super + A           Ardour

 ABLAKKEZELES
 Super + Q           Ablak bezarasa
 Super + F           Fullscreen
 Super + V           Floating toggle
 Super + T           Split irany valtas
 Super + bal klikk   Ablak mozgatas
 Super + jobb klikk  Ablak atmeretezes

 FOKUSZ
 Super + nyilak      Fokusz mozgatas
 Super + H/J/K/L     Fokusz (vim)
 Super + Shift + ny  Ablak mozgatas
 Super + Ctrl + ny   Atmeretezes

 WORKSPACE
 Super + 1-9         Workspace valtas
 Super + Shift+1-9   Ablak athelyezes

 RENDSZER
 Super + Escape      Kepernyozar
 Super + Shift + S   Kepernykep
 Super + Shift + V   Clipboard history
 Super + Shift + E   Power menu
 Super + Shift + R   Konfig ujratoltes"

echo "$CHEATSHEET" | rofi \
    -dmenu \
    -p "" \
    -theme-str 'window { width: 420px; background-color: #1a1a1af2; border: 1px solid; border-color: #d7d4cd; border-radius: 8px; padding: 20px; }' \
    -theme-str 'mainbox { background-color: transparent; spacing: 0; }' \
    -theme-str 'inputbar { enabled: false; }' \
    -theme-str 'listview { background-color: transparent; columns: 1; lines: 30; fixed-height: true; scrollbar: false; spacing: 0; }' \
    -theme-str 'element { background-color: transparent; text-color: #d7d4cd; padding: 2px 8px; }' \
    -theme-str 'element-text { background-color: transparent; text-color: inherit; font: "Mononoki Nerd Font 11"; }' \
    -theme-str 'element selected.normal { background-color: transparent; text-color: #d7d4cd; }' \
    -window-title "keybinds" \
    > /dev/null 2>&1
