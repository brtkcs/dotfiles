#!/bin/bash
# hyprland-werkstatt · power-menu.sh
# Egyetlen kattintásos power menü

OPTIONS="  Zárolás\n  Alvás\n  Kilépés\n  Újraindítás\n  Kikapcsolás"

CHOSEN=$(echo -e "$OPTIONS" | rofi -dmenu \
    -p "Power" \
    -theme-str 'window { width: 240px; background-color: #1a1a1af2; border: 1px solid; border-color: #848B23; border-radius: 8px; padding: 12px; location: center; anchor: center; }' \
    -theme-str 'mainbox { background-color: transparent; spacing: 8px; }' \
    -theme-str 'inputbar { enabled: false; }' \
    -theme-str 'listview { background-color: transparent; columns: 1; lines: 5; fixed-height: true; spacing: 4px; }' \
    -theme-str 'element { background-color: transparent; text-color: #d7d4cd; padding: 10px 16px; border-radius: 6px; }' \
    -theme-str 'element-text { background-color: transparent; text-color: inherit; font: "Mononoki Nerd Font 13"; }' \
    -theme-str 'element selected.normal { background-color: #252525; text-color: #a8c830; }' \
    -me-select-entry "" \
    -me-accept-entry "MousePrimary" \
)

case "$CHOSEN" in
    *Zárolás*)    hyprlock ;;
    *Alvás*)      systemctl suspend ;;
    *Kilépés*)    hyprctl dispatch exit ;;
    *Újraindítás*) systemctl reboot ;;
    *Kikapcsolás*) systemctl poweroff ;;
esac
