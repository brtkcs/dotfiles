#!/usr/bin/env bash
#==============================================================================
#  Waybar frissítés-ellenőrző modul
#  dnf + flatpak frissítések száma
#==============================================================================

dnf_count=$(dnf check-update --quiet 2>/dev/null | grep -c '^\S' || true)
flatpak_count=$(flatpak remote-ls --updates 2>/dev/null | wc -l || true)
total=$((dnf_count + flatpak_count))

if [[ $total -eq 0 ]]; then
    echo ''
else
    tooltip="${dnf_count} dnf, ${flatpak_count} flatpak"
    echo "{\"text\":\"󰏔 ${total}\",\"tooltip\":\"${tooltip} frissítés elérhető\",\"class\":\"has-updates\"}"
fi
