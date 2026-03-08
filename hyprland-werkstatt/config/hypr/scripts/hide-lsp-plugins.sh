#!/bin/bash
# hyprland-werkstatt · hide-lsp-plugins.sh
# Használat:  ./hide-lsp-plugins.sh
# Visszavonás: ./hide-lsp-plugins.sh --undo

OVERRIDE_DIR="$HOME/.local/share/applications"
mkdir -p "$OVERRIDE_DIR"

if [ "$1" = "--undo" ]; then
    rm -f "$OVERRIDE_DIR"/in.lsp_plug.*.desktop
    update-desktop-database "$OVERRIDE_DIR" 2>/dev/null
    echo "LSP plugin override-ok törölve."
    exit 0
fi

COUNT=0
for desktop_file in /usr/share/applications/in.lsp_plug.*.desktop; do
    [ -f "$desktop_file" ] || continue
    filename="$(basename "$desktop_file")"
    cat > "$OVERRIDE_DIR/$filename" << EOF
[Desktop Entry]
Type=Application
Name=$(grep -m1 '^Name=' "$desktop_file" | cut -d= -f2-)
NoDisplay=true
Hidden=true
EOF
    COUNT=$((COUNT + 1))
done

update-desktop-database "$OVERRIDE_DIR" 2>/dev/null
echo "$COUNT LSP plugin elrejtve. Visszavonás: $0 --undo"
