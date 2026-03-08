#!/usr/bin/env bash
# log-summary.sh – Napi log összefoglaló
# Összegyűjti a fontos eseményeket az utolsó 24 órából
# Használat: log-summary.sh [--hours 48]

set -euo pipefail

# ── Werkstatt dark palette ────────────────────────────────────────────
olive='\033[38;2;168;200;48m'
red='\033[38;2;255;107;74m'
purple='\033[38;2;139;92;246m'
muted='\033[38;2;88;80;72m'
reset='\033[0m'
bold='\033[1m'

ok()   { echo -e "  ${olive}▸${reset} $1"; }
warn() { echo -e "  ${purple}▸${reset} $1"; }
fail() { echo -e "  ${red}▸${reset} $1"; }
step() { echo -e "\n${bold}── $1 ──${reset}"; }

# ── Paraméterek ──────────────────────────────────────────────────────
HOURS=24
if [[ "${1:-}" == "--hours" ]] && [[ -n "${2:-}" ]]; then
    HOURS="$2"
fi

SINCE="$HOURS hours ago"

echo -e "\n${olive}${bold}log-summary${reset} – $(hostname)"
echo -e "${muted}Utolsó ${HOURS} óra | $(date '+%Y-%m-%d %H:%M')${reset}"

# ── Runtime detektálás ───────────────────────────────────────────────
if command -v docker &>/dev/null; then
    RT="docker"
elif command -v podman &>/dev/null; then
    RT="podman"
else
    RT=""
fi

# ── 1. SSH események ─────────────────────────────────────────────────
step "SSH"

if command -v journalctl &>/dev/null; then
    failed=$(journalctl -u sshd --since "$SINCE" --no-pager 2>/dev/null | grep -c "Failed password" || echo 0)
    accepted=$(journalctl -u sshd --since "$SINCE" --no-pager 2>/dev/null | grep -c "Accepted" || echo 0)
    
    if [ "$failed" -gt 0 ]; then
        fail "$failed sikertelen bejelentkezés"
        # Top 5 IP cím
        journalctl -u sshd --since "$SINCE" --no-pager 2>/dev/null \
            | grep "Failed password" \
            | grep -oP 'from \K[\d.]+' \
            | sort | uniq -c | sort -rn | head -5 \
            | while read -r count ip; do
                echo -e "    ${muted}${count}x${reset} $ip"
            done
    else
        ok "Nincs sikertelen bejelentkezés"
    fi

    if [ "$accepted" -gt 0 ]; then
        ok "$accepted sikeres bejelentkezés"
        journalctl -u sshd --since "$SINCE" --no-pager 2>/dev/null \
            | grep "Accepted" \
            | grep -oP 'for \K\S+' \
            | sort | uniq -c | sort -rn \
            | while read -r count user; do
                echo -e "    ${muted}${count}x${reset} $user"
            done
    fi
else
    warn "journalctl nem elérhető"
fi

# ── 2. Rendszer események ────────────────────────────────────────────
step "Rendszer"

if command -v journalctl &>/dev/null; then
    # Kernel hibák
    kernel_errors=$(journalctl -k --since "$SINCE" --priority err --no-pager 2>/dev/null | grep -c "" || echo 0)
    if [ "$kernel_errors" -gt 0 ]; then
        fail "$kernel_errors kernel hiba"
        journalctl -k --since "$SINCE" --priority err --no-pager 2>/dev/null \
            | tail -3 \
            | while IFS= read -r line; do
                echo -e "    ${muted}${line}${reset}"
            done
    else
        ok "Nincs kernel hiba"
    fi

    # OOM killer
    oom=$(journalctl --since "$SINCE" --no-pager 2>/dev/null | grep -c "Out of memory" || echo 0)
    if [ "$oom" -gt 0 ]; then
        fail "$oom OOM kill esemény!"
    else
        ok "Nincs OOM esemény"
    fi

    # Szolgáltatás hibák
    svc_failed=$(systemctl --failed --no-pager 2>/dev/null | grep -c "failed" || echo 0)
    if [ "$svc_failed" -gt 0 ]; then
        fail "$svc_failed hibás szolgáltatás"
        systemctl --failed --no-pager 2>/dev/null | grep "failed" \
            | while IFS= read -r line; do
                echo -e "    ${muted}${line}${reset}"
            done
    else
        ok "Minden szolgáltatás rendben"
    fi
fi

# ── 3. Konténer események ────────────────────────────────────────────
if [ -n "$RT" ]; then
    step "Konténerek"

    # Újraindult konténerek
    restarted=0
    while IFS= read -r line; do
        name=$(echo "$line" | awk '{print $1}')
        restarts=$(echo "$line" | awk '{print $2}')
        if [ "$restarts" -gt 0 ]; then
            warn "$name – $restarts újraindulás"
            ((restarted++))
        fi
    done < <($RT ps --format "{{.Names}} {{.RestartCount}}" 2>/dev/null || true)

    if [ "$restarted" -eq 0 ]; then
        ok "Nincs konténer újraindulás"
    fi

    # Leállt konténerek
    stopped=$($RT ps -a -f status=exited --format "{{.Names}} {{.Status}}" 2>/dev/null || true)
    if [ -n "$stopped" ]; then
        warn "Leállt konténerek:"
        echo "$stopped" | while IFS= read -r line; do
            echo -e "    ${muted}${line}${reset}"
        done
    fi
fi

# ── 4. Lemezhasználat ───────────────────────────────────────────────
step "Lemez"

while IFS= read -r line; do
    usage=$(echo "$line" | awk '{print $5}' | tr -d '%')
    mount=$(echo "$line" | awk '{print $6}')
    avail=$(echo "$line" | awk '{print $4}')
    if [ "$usage" -gt 90 ]; then
        fail "$mount: ${usage}% (${avail} szabad)"
    elif [ "$usage" -gt 80 ]; then
        warn "$mount: ${usage}% (${avail} szabad)"
    else
        ok "$mount: ${usage}% (${avail} szabad)"
    fi
done < <(df -h | grep '^/' | grep -v tmpfs)

# ── 5. Uptime & load ────────────────────────────────────────────────
step "Terhelés"

uptime_str=$(uptime -p 2>/dev/null || uptime | awk -F'up ' '{print $2}' | cut -d, -f1-2)
load=$(cat /proc/loadavg | awk '{print $1, $2, $3}')
cpu_count=$(nproc)
load_1m=$(echo "$load" | awk '{print $1}')

ok "Uptime: $uptime_str"

# Load átlag összehasonlítás CPU számmal
high_load=$(echo "$load_1m $cpu_count" | awk '{if ($1 > $2) print 1; else print 0}')
if [ "$high_load" -eq 1 ]; then
    warn "Load: $load (CPU: $cpu_count) – magas!"
else
    ok "Load: $load (CPU: $cpu_count)"
fi

# ── Összegzés ────────────────────────────────────────────────────────
echo -e "\n${muted}─────────────────────────────────────${reset}"
echo -e "${olive}${bold}log-summary kész${reset}\n"
