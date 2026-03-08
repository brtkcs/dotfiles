# ══════════════════════════════════════════════════════════════════════
# ~/.bashrc – Werkstatt Studio
# ══════════════════════════════════════════════════════════════════════

# System defaults
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# ── PATH ─────────────────────────────────────────────────────────────
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]; then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi

# Non-interactive: stop here
if [ -z "$PS1" ]; then
    return
fi

# ── Environment ──────────────────────────────────────────────────────
export EDITOR="nvim"
export PAGER="less"
export GREP_COLORS='mt=1;32'
export GOPATH="$HOME/.local/share/go"
export GOBIN="$HOME/.local/bin"
export IGNOREEOF="0"
export PODMAN_COMPOSE_WARNING_LOGS=false

# ── History ──────────────────────────────────────────────────────────
export HISTSIZE="10000"
export HISTFILESIZE="10000"
export HISTCONTROL="ignoreboth"
shopt -s histappend

# ── Shell behavior ───────────────────────────────────────────────────
shopt -s cmdhist         # multiline commands as single history entry
shopt -s checkwinsize    # update LINES/COLUMNS after resize
shopt -s cdspell         # autocorrect minor cd typos

# ── Tab completion ───────────────────────────────────────────────────
complete -c command type which
complete -d cd
complete -cf doas

# ── Aliases ──────────────────────────────────────────────────────────
alias ls="ls --color=auto"
alias ll="ls -lah"
alias ..="cd .."
alias ...="cd ../.."

# Git – add, commit (GPG signed), push
alias gup='git add . && git commit -S 2>/dev/null && git push'

# History search
alias history="fc -l 1"

# ── Functions ────────────────────────────────────────────────────────

# System info in Werkstatt palette
function showme () {
    local olive='\033[38;2;168;200;48m'
    local rust='\033[38;2;255;107;74m'
    local purple='\033[38;2;139;92;246m'
    local beige='\033[38;2;245;241;232m'
    local muted='\033[38;2;88;80;72m'
    local bold='\033[1m'
    local reset='\033[0m'

    local sep="${muted}──────────────────────────────────────${reset}"

    echo -e "${bold}${olive}  Werkstatt Studio${reset}"
    echo -e "$sep"

    echo -e "${purple}OS${reset}        $(source /etc/os-release && echo "$PRETTY_NAME")"
    echo -e "${purple}Kernel${reset}    $(uname -r)"
    echo -e "${purple}Uptime${reset}    $(uptime -p | sed 's/up //')"

    echo -e "$sep"

    echo -e "${purple}CPU${reset}       $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | xargs)"
    echo -e "${purple}Memory${reset}    $(free -h | awk '/Mem:/ {printf "%s / %s (%s used)", $3, $2, $5}')"

    echo -e "$sep"

    local go_ver=$(go version 2>/dev/null | awk '{print $3}' | sed 's/go//')
    local rust_ver=$(rustc --version 2>/dev/null | awk '{print $2}')
    local mise_ver=$(mise --version 2>/dev/null | awk '{print $1}')

    [ -n "$go_ver" ]   && echo -e "${olive}Go${reset}        ${go_ver}"
    [ -n "$rust_ver" ]  && echo -e "${rust}Rust${reset}      ${rust_ver}"
    [ -n "$mise_ver" ]  && echo -e "${purple}mise${reset}      ${mise_ver}"

    echo -e "$sep"
}

# Fuzzy note search – requires fzf
# notes: search by filename, preview, Enter opens in nvim
notes() {
    find ~/notes -name "*.md" 2>/dev/null \
        | fzf --preview "head -40 {}" \
        | xargs -r nvim
}

# Grep inside notes
ngrep() {
    rg "$1" ~/notes -g "*.md" --files-with-matches 2>/dev/null \
        | fzf --preview "rg --color=always '$1' {}" \
        | xargs -r nvim
}

# mkdir + cd
mkcd() { mkdir -p "$1" && cd "$1"; }

# tree without noise
tre() { tree -I '.git|node_modules|__pycache__|.obsidian' --dirsfirst -L "${1:-3}" "${2:-.}"; }

# ── Tool initialization ─────────────────────────────────────────────
eval "$(starship init bash)"
eval "$(~/.local/bin/mise activate bash)"
eval "$(fzf --bash)"
eval "$(zoxide init bash)"

# ── Additional scripts ───────────────────────────────────────────────
if [ -d ~/.bashrc.d ]; then
    for rc in ~/.bashrc.d/*; do
        [ -f "$rc" ] && . "$rc"
    done
fi
unset rc
