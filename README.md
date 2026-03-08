# dotfiles

Personal configuration files for Fedora Linux, managed with [GNU Stow](https://www.gnu.org/software/stow/). Werkstatt dark palette throughout.

## What's inside

| Package | Contents |
|---------|----------|
| **bash** | `.bashrc` – aliases, functions, `showme` system info, fzf/zoxide integration |
| **nvim** | Neovim config – Lazy.nvim, native LSP, Telescope, Treesitter, Werkstatt colorscheme |
| **starship** | Prompt config – Werkstatt palette, git metrics, Go/Rust detection, SSH indicator |
| **mise** | Dev tool manager – Go, Rust, Node version pinning |
| **gtk** | GTK 3/4 theme settings |
| **hyprland-werkstatt** | Hyprland WM – waybar, rofi, dunst, hyprlock, keybinds, scripts |
| **scripts** | DevOps bash scripts – system update, security audit, health check, backups |
| **studio** | Audio production – Ardour theme, PipeWire low-latency config |

## Install

```bash
git clone https://github.com/brtkcs/dotfiles.git ~/.files
cd ~/.files

# requires GNU Stow
sudo dnf install stow    # Fedora
sudo apt install stow    # Debian/Ubuntu

# link all packages
./install.sh

# or specific packages
./install.sh nvim starship bash
```

## How Stow works

Each top-level directory is a "package". Stow creates symlinks from the package contents into `$HOME`, mirroring the directory structure:

```
~/.files/nvim/.config/nvim/init.lua  →  ~/.config/nvim/init.lua
~/.files/bash/.bashrc                →  ~/.bashrc
~/.files/starship/.config/starship.toml  →  ~/.config/starship.toml
```

Edit through the symlink, changes go to the repo. Delete the symlink, the original stays in the repo.

## Werkstatt palette

A consistent dark color scheme used across all configs:

| Color | Hex | Usage |
|-------|-----|-------|
| olive | `#a8c830` | success, primary accent |
| rust | `#ff6b4a` | errors, warnings |
| purple | `#8b5cf6` | info, secondary accent |
| beige | `#f5f1e8` | text |
| muted | `#585048` | dimmed, separators |

Applied in: bash prompt (starship), Neovim colorscheme, Hyprland/waybar, terminal output of all scripts, GTK theme accents.

## Neovim

Lazy.nvim plugin manager with native LSP (Go, Rust, Bash, Lua, YAML). Key plugins: Telescope (fuzzy finder), Treesitter (syntax), blink.cmp (completion). Custom Werkstatt colorscheme.

## Starship prompt

Two-line prompt: info on top, input on bottom. Shows git branch/status/metrics, Go/Rust versions (only in project dirs), SSH indicator with purple background, battery warning under 50%, memory warning over 75%.

## Scripts

DevOps bash scripts with Werkstatt palette output:

| Script | Purpose |
|--------|---------|
| `sys-update.sh` | System package update |
| `docker-cleanup.sh` | Container/image cleanup |
| `sec-audit.sh` | Security audit |
| `health-check.sh` | System health overview |
| `container-update.sh` | Update running containers |
| `log-summary.sh` | Log analysis summary |
| `backup-lib.sh` | Shared backup library (lock, error trap, retention) |
| `vaultwarden-backup.sh` | Vaultwarden backup with lock/status |
| `gitea-backup.sh` | Gitea backup (Alpine compatible) |
| `immich-backup.sh` | Immich + PostgreSQL backup |

## Hyprland

Werkstatt-themed Hyprland setup: waybar with custom CSS, rofi launcher, dunst notifications, hyprlock, keybind cheatsheet script, screenshot script.

## Structure

```
~/.files/
├── bash/                   stow package
├── nvim/                   stow package
├── starship/               stow package
├── mise/                   stow package
├── gtk/                    stow package
├── hyprland-werkstatt/     setup.sh installer
├── studio/                 install.sh installer
├── scripts/                added to PATH
├── install.sh              stow wrapper
└── README.md
```

## Related

- [werkstatt-tools](https://github.com/brtkcs/werkstatt-tools) – 9 Go CLI tools for DevOps
- [homelab-monitoring](https://github.com/brtkcs/homelab-monitoring) – Prometheus + Grafana stack

## License

MIT
