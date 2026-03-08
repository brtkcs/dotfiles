#!/usr/bin/env bash
#==============================================================================
#  Screenshot & Screen Recording – grim + slurp + wf-recorder + rofi + dunst
#  ─────────────────────────────────────────────────────────────────────────────
#  Super+Shift+S → rofi választó:
#    - Terület kijelölés (screenshot)
#    - Aktív ablak (screenshot)
#    - Teljes képernyő (screenshot)
#    - Videó felvétel indítás/leállítás
#
#  Mentés: ~/.screen/
#  Vágólapra másolás (screenshotnál)
#  Dunst értesítés előnézettel
#==============================================================================

set -euo pipefail

SAVE_DIR="$HOME/.screen"
mkdir -p "$SAVE_DIR"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
PID_FILE="/tmp/wf-recorder.pid"

# ── Ha fut videó felvétel, leállítás ────────────────────────────────────────
if [[ -f "$PID_FILE" ]]; then
    kill "$(cat "$PID_FILE")" 2>/dev/null || true
    rm -f "$PID_FILE"
    dunstify -a "Screenshot" "  Felvétel leállítva" "$SAVE_DIR" -t 4000
    exit 0
fi

# ── Rofi választó ────────────────────────────────────────────────────────────
CHOICE=$(echo -e "\uf247  Terület\n\uf2d2  Ablak\n\uf26c  Teljes\n\uf008  Videó" | \
    rofi -dmenu -i -p " Screenshot" -theme-str 'window {width: 250px;}') || exit 0

case "$CHOICE" in
    *"Terület"*)
        FILENAME="$SAVE_DIR/screenshot_${TIMESTAMP}.png"
        grim -g "$(slurp)" "$FILENAME"
        wl-copy < "$FILENAME"
        dunstify -i "$FILENAME" -a "Screenshot" "Terület mentve" "$FILENAME" -t 4000
        ;;
    *"Ablak"*)
        FILENAME="$SAVE_DIR/screenshot_${TIMESTAMP}.png"
        GEOM=$(hyprctl activewindow -j | \
            jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')
        grim -g "$GEOM" "$FILENAME"
        wl-copy < "$FILENAME"
        dunstify -i "$FILENAME" -a "Screenshot" "Ablak mentve" "$FILENAME" -t 4000
        ;;
    *"Teljes"*)
        FILENAME="$SAVE_DIR/screenshot_${TIMESTAMP}.png"
        grim "$FILENAME"
        wl-copy < "$FILENAME"
        dunstify -i "$FILENAME" -a "Screenshot" "Teljes képernyő mentve" "$FILENAME" -t 4000
        ;;
    *"Videó"*)
        FILENAME="$SAVE_DIR/recording_${TIMESTAMP}.mp4"
        GEOM=$(slurp) || exit 0
        wf-recorder -g "$GEOM" -f "$FILENAME" &
        echo $! > "$PID_FILE"
        dunstify -a "Screenshot" "  Felvétel indítva" "Leállítás: Super+Shift+S" -t 4000
        ;;
esac
