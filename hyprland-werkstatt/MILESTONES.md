# hyprland-werkstatt · Milestones

## v0.2 — Rendszer karbantartás

- [x] Software frissítés indikátor (Waybar modul, `dnf check-update` + flatpak)
- [x] GNOME függőségek minimalizálása (csak ami kell: keyring, polkit, nautilus)
- [x] greetd + tuigreet (GDM lecserélése)
- [ ] fprintd ujjlenyomat (hyprlock + sudo)

## v0.3 — Vizuális finomítások (új laptop érkezésekor)

- [ ] Workspace indikátor stílus (pontok/számok/ikonok)
- [ ] Waybar méret/padding hangolás
- [ ] Bar és rofi ikon téma
- [ ] Aktív ablak cím formázás
- [ ] dunst értesítések finomhangolás (app-specifikus szabályok)

## v0.4 — Dark/light mode

- [ ] Váltó script (Werkstatt light paletta)
- [ ] Waybar, rofi, dunst, hyprlock téma váltás
- [ ] GTK téma váltás (nwg-look vagy gsettings)
- [ ] Keybind: Super + Shift + T (vagy hasonló)

## v0.5 — Backup és portolhatóság

- [x] `setup.sh --check` → `symlink.sh` (idempotens symlink kezelő)
- [ ] Gép-specifikus konfig (monitor, touchpad érzékenység) szétválasztás
- [x] `install.sh` idempotens futtatás (ne törjön ha újra futtatod)
- [x] Dokumentáció: új gépre telepítés lépései (README frissítve)

## Ötletek (később)

- [ ] Scratchpad (rejtett floating workspace)
- [ ] Window grouping / tabbed layout
- [ ] Hangerő OSD (progress bar dunst-tal)
- [ ] Swayidle → hypridle finomhangolás
