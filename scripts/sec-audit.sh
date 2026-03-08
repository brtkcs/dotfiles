#!/usr/bin/env bash
# sec-audit.sh – Biztonsági audit
# Ellenőrzi: nyitott portok, SSH loginok, elavult csomagok, tűzfal, jogosultságok
# Használat: sec-audit.sh [--json]

set -euo pipefail

# ── Werkstatt dark palette ────────────────────────────────────────────
olive='\033[38;2;168;200;48m'
red='\033[38;2;255;107;74m'
purple='\033[38;2;139;92;246m'
muted='\033[38;2;88;80;72m'
reset='\033[0m'
bold='\033[1m'

ok()   { echo -e "  ${olive}✓${reset} $1"; }
warn() { echo -e "  ${purple}⚠${reset} $1"; }
fail() { echo -e "  ${red}✗${reset} $1"; }
step() { echo -e "\n${bold}── $1 ──${reset}"; }

issues=0

echo -e "\n${olive}${bold}sec-audit${reset} – $(hostname)"
echo -e "${muted}$(date '+%Y-%m-%d %H:%M') | $(uname -r)${reset}"

# ── 1. Nyitott portok ────────────────────────────────────────────────
step "Nyitott portok"

if command -v ss &>/dev/null; then
    listening=$(ss -tulnp | grep LISTEN)
    port_count=$(echo "$listening" | wc -l)
    ok "$port_count port hallgatózik"
    echo -e "${muted}"
    echo "$listening" | awk '{printf "    %-8s %s\n", $1, $5}'
    echo -e "${reset}"
else
    warn "ss nem elérhető"
fi

# ── 2. SSH biztonság ─────────────────────────────────────────────────
step "SSH"

# Jelszavas autentikáció
if [ -f /etc/ssh/sshd_config ]; then
    if grep -qE '^\s*PasswordAuthentication\s+yes' /etc/ssh/sshd_config 2>/dev/null; then
        fail "Jelszavas SSH bejelentkezés engedélyezve"; ((issues++))
    else
        ok "Jelszavas SSH bejelentkezés tiltva"
    fi

    if grep -qE '^\s*PermitRootLogin\s+yes' /etc/ssh/sshd_config 2>/dev/null; then
        fail "Root SSH login engedélyezve"; ((issues++))
    else
        ok "Root SSH login tiltva"
    fi
else
    warn "sshd_config nem található"
fi

# Sikertelen SSH kísérletek (utolsó 24 óra)
if command -v journalctl &>/dev/null; then
    failed_ssh=$(journalctl -u sshd --since "24 hours ago" --no-pager 2>/dev/null | grep -c "Failed password" || echo 0)
    if [ "$failed_ssh" -gt 50 ]; then
        fail "$failed_ssh sikertelen SSH kísérlet (24h) – brute force?"; ((issues++))
    elif [ "$failed_ssh" -gt 0 ]; then
        warn "$failed_ssh sikertelen SSH kísérlet (24h)"
    else
        ok "Nincs sikertelen SSH kísérlet (24h)"
    fi
fi

# ── 3. Tűzfal ───────────────────────────────────────────────────────
step "Tűzfal"

if command -v firewall-cmd &>/dev/null; then
    if firewall-cmd --state &>/dev/null; then
        ok "firewalld aktív"
        zones=$(firewall-cmd --get-active-zones 2>/dev/null | head -5)
        echo -e "  ${muted}$zones${reset}"
    else
        fail "firewalld nem fut"; ((issues++))
    fi
elif command -v ufw &>/dev/null; then
    if ufw status | grep -q "active"; then
        ok "ufw aktív"
    else
        fail "ufw nem aktív"; ((issues++))
    fi
elif command -v iptables &>/dev/null; then
    rules=$(iptables -L -n 2>/dev/null | grep -c "ACCEPT\|DROP\|REJECT" || echo 0)
    if [ "$rules" -gt 3 ]; then
        ok "iptables $rules szabály aktív"
    else
        warn "iptables – kevés szabály ($rules)"
    fi
else
    fail "Nincs tűzfal telepítve"; ((issues++))
fi

# ── 4. Frissítések ──────────────────────────────────────────────────
step "Elavult csomagok"

if command -v dnf &>/dev/null; then
    updates=$(dnf check-update --quiet 2>/dev/null | grep -c "^\S" || echo 0)
    if [ "$updates" -gt 0 ]; then
        warn "$updates csomag frissíthető"
    else
        ok "Minden csomag naprakész"
    fi
elif command -v apt &>/dev/null; then
    updates=$(apt list --upgradable 2>/dev/null | grep -c "upgradable" || echo 0)
    if [ "$updates" -gt 0 ]; then
        warn "$updates csomag frissíthető"
    else
        ok "Minden csomag naprakész"
    fi
elif command -v apk &>/dev/null; then
    updates=$(apk version -l '<' 2>/dev/null | wc -l || echo 0)
    if [ "$updates" -gt 1 ]; then
        warn "$((updates - 1)) csomag frissíthető"
    else
        ok "Minden csomag naprakész"
    fi
fi

# ── 5. Lemezhasználat ───────────────────────────────────────────────
step "Lemezhasználat"

while IFS= read -r line; do
    usage=$(echo "$line" | awk '{print $5}' | tr -d '%')
    mount=$(echo "$line" | awk '{print $6}')
    if [ "$usage" -gt 90 ]; then
        fail "$mount: ${usage}% – kritikus!"; ((issues++))
    elif [ "$usage" -gt 80 ]; then
        warn "$mount: ${usage}%"
    else
        ok "$mount: ${usage}%"
    fi
done < <(df -h | grep '^/' | grep -v tmpfs)

# ── 6. SUID/SGID fájlok ─────────────────────────────────────────────
step "SUID/SGID fájlok"

suid_count=$(find /usr -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null | wc -l)
if [ "$suid_count" -gt 30 ]; then
    warn "$suid_count SUID/SGID fájl – érdemes átnézni"
else
    ok "$suid_count SUID/SGID fájl"
fi

# ── 7. Futó szolgáltatások ──────────────────────────────────────────
step "Konténerek"

if command -v docker &>/dev/null; then
    running=$(docker ps -q | wc -l)
    stopped=$(docker ps -a -f status=exited -q | wc -l)
    ok "$running futó konténer"
    [ "$stopped" -gt 0 ] && warn "$stopped leállt konténer"
elif command -v podman &>/dev/null; then
    running=$(podman ps -q | wc -l)
    stopped=$(podman ps -a -f status=exited -q | wc -l)
    ok "$running futó konténer"
    [ "$stopped" -gt 0 ] && warn "$stopped leállt konténer"
else
    warn "Sem docker, sem podman nem elérhető"
fi

# ── Összegzés ────────────────────────────────────────────────────────
echo -e "\n${bold}── Összegzés ──${reset}"

if [ "$issues" -eq 0 ]; then
    echo -e "  ${olive}${bold}✓ Nincs kritikus probléma${reset}"
else
    echo -e "  ${red}${bold}✗ $issues probléma találva${reset}"
fi
echo ""
