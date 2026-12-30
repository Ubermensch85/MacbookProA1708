# ==============================================================================
# ~/.zshrc
# Zsh 5.9.2 — MacBook Pro A1708 / Arch Linux / Hyprland 0.57.2
#
# Ordine ufficiale di caricamento:
#   1. Opzioni core, ambiente, colori e PATH (typeset -U)
#   2. History avanzata
#   3. Completamento (compinit con cache 24h zero-fork via zstat/EPOCHSECONDS)
#   4. Prompt
#   5. Keybindings base, FZF options
#   6. Alias e funzioni utili
#   7. Plugin nell'ordine canonico:
#        fzf -> fzf-tab (dopo compinit) -> zsh-autosuggestions (async)
#        -> zsh-syntax-highlighting -> zsh-history-substring-search (ultimo)
# ==============================================================================

# ── 1) Opzioni Core, Sicurezza & Ambiente ────────────────────────────────────
setopt no_clobber       # Impedisce sovrascrittura accidentale con '>' (usa '>|' per forzare)
setopt no_beep          # Disattiva il bell sonoro
setopt auto_cd          # Consente di entrare nelle directory digitando solo il percorso
setopt correct          # Suggerisce correzioni per errori di battitura nei comandi
setopt no_check_jobs    # Non avvisa di job in background alla chiusura della shell
setopt no_hup           # Non invia SIGHUP ai job in background alla chiusura

# PATH deduplicato nativamente da Zsh
typeset -U path PATH
path+=("$HOME/.local/bin")

export EDITOR='micro'
export VISUAL='micro'
export COLORTERM='truecolor'
export GOPATH="$HOME/.local/share/go"
[[ -z "$TERM" ]] && export TERM='xterm-256color'

# Colori Nord per ls e completamento file (prima di zstyle list-colors)
if [[ -r "$HOME/.dir_colors" ]] && command -v dircolors &>/dev/null; then
    eval "$(dircolors -b "$HOME/.dir_colors")"
fi

# Segreti / API keys locali (fuori da Git, permessi 600)
[[ -r "$HOME/.zsh_secrets" ]] && source "$HOME/.zsh_secrets"

# ── 2) History Avanzata ──────────────────────────────────────────────────────
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

setopt share_history        # Condivide e salva incrementalmente la history tra sessioni
setopt extended_history     # Salva timestamp e durata dei comandi
setopt hist_ignore_all_dups # Rimuove duplicati meno recenti dalla history
setopt hist_ignore_space    # Ignora comandi che iniziano con spazio
setopt hist_reduce_blanks   # Normalizza spazi superflui
setopt hist_verify          # Mostra il comando espanso prima di eseguirlo

# ── 3) Completamento (compinit con cache giornaliera zero-fork) ──────────────
fpath=("$HOME/.local/share/zsh/site-functions" $fpath)
zmodload zsh/complist
zmodload -F zsh/stat b:zstat
zmodload zsh/datetime
autoload -Uz compinit bashcompinit

ZSH_COMPDUMP="${ZSH_COMPDUMP:-$HOME/.zcompdump}"
if [[ -s "$ZSH_COMPDUMP" ]] && (( EPOCHSECONDS - $(zstat +mtime "$ZSH_COMPDUMP") < 86400 )); then
    compinit -C -i -d "$ZSH_COMPDUMP"
else
    compinit -i -d "$ZSH_COMPDUMP"
fi
bashcompinit 2>/dev/null

setopt auto_menu
setopt complete_in_word
setopt always_to_end

# Delega il menu a fzf-tab se installato; altrimenti usa il menu interattivo nativo
if [[ -r /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh ]]; then
    zstyle ':completion:*' menu no
else
    zstyle ':completion:*' menu select
fi

# Cache completamenti e matching fuzzy
[[ -d "$HOME/.cache/zsh" ]] || mkdir -p "$HOME/.cache/zsh"
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.cache/zsh/zcompcache"
zstyle ':completion:*' matcher-list \
    'm:{a-zA-Z}={A-Za-z}' \
    'r:|[._-]=* r:|=*' \
    'l:|=* r:|=*' \
    'r:|?=**'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}%d%f'
zstyle ':completion:*:warnings' format '%F{red}nessun risultato%f'
zstyle ':completion:*' complete-options true
zstyle ':completion:*:options' description yes
zstyle ':completion:*:options' auto-description '%d'

# ── 4) Prompt (INVARIATO) ────────────────────────────────────────────────────
autoload -Uz colors && colors
PROMPT='%F{blue}%~%f %F{red}>%F{yellow}>%F{cyan}>%f '

# ── 5) Keybindings Base & FZF Options ────────────────────────────────────────
bindkey -e
bindkey '^[f' forward-word
bindkey '^[b' backward-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^R' history-incremental-search-backward

# Tema Nord ad alto contrasto + preview con bat/eza
export FZF_DEFAULT_OPTS="\
  --color=fg:#D8DEE9,bg:#2E3440,hl:#A3BE8C \
  --color=fg+:#2E3440,bg+:#8FBCBB,hl+:#EBCB8B \
  --color=info:#81A1C1,prompt:#8FBCBB,pointer:#BF616A,marker:#A3BE8C \
  --height=60% --layout=reverse --border=rounded \
  --preview-window=right:50%:wrap \
  --bind='ctrl-/:toggle-preview' \
  --bind='ctrl-y:preview-up' \
  --bind='ctrl-e:preview-down'"

export FZF_CTRL_T_OPTS="\
  --preview 'bat --color=always --style=numbers --line-range=:50 {} 2>/dev/null || eza --tree --icons --level=1 {} 2>/dev/null || cat {}'"

export FZF_ALT_C_OPTS="\
  --preview 'eza --tree --icons --level=2 --color=always {}'"

# ── 6) Alias Moderni ─────────────────────────────────────────────────────────
if command -v eza &>/dev/null; then
    alias ls='eza -lgh --icons --group-directories-first'
    alias ll='eza -lgha --icons --group-directories-first'
    alias lt='eza --tree --icons --level=2'
    alias lta='eza --tree --icons --level=2 -a'
else
    alias ls='ls --color=auto'
    alias ll='ls -la'
fi

if command -v bat &>/dev/null; then
    alias cat='bat --paging=never'
    alias less='bat --paging=always'
fi

# Sistema & pacchetti
alias update='sudo pacman -Syu'
alias cleanup='sudo pacman -Sc && yay -Sc'

# Mount helpers
alias mountntfs='sudo mount -t ntfs-3g -o big_writes,uid=1000,gid=1000,umask=022'
alias mountfat='sudo mount -t vfat -o uid=1000,gid=1000,umask=022'
alias mountexfat='sudo mount -t exfat -o uid=1000,gid=1000,umask=022'

# VPN UniPG
alias vpn='sudo openfortivpn'
alias vpn-stop='sudo pkill -2 openfortivpn'
alias vpn-status='pgrep -a openfortivpn'

# App & streaming
alias feh='feh --scale-down'
alias mpvhdmi='mpv --profile=hdmi'
alias pomodoro='ssh pomo.sairashgautam.com.np'
alias skytg24='bash ~/scripts/skytg24.sh'
alias telemia='bash ~/scripts/telemia.sh'
alias fastfetch='echo "" && fastfetch --logo /home/ubermensch/Immagini/Me.jpeg \
  --logo-type kitty \
  --logo-width 25 \
  --logo-preserve-aspect-ratio true \
  --logo-padding-left 5 \
  --logo-position left'

# ── 7) Funzioni Utili ────────────────────────────────────────────────────────
# Notifica immediata a Waybar (custom/pacman, signal 8) al termine di yay
yay() {
    command yay "$@"
    local ret=$?
    pkill -RTMIN+8 -x waybar 2>/dev/null || true
    return $ret
}

bugalalla() {
    bash ~/scripts/bugalalla.sh "${1:-best}"
}

mkcd() {
    mkdir -p "$1" && cd "$1"
}

extract() {
    if [[ ! -f "$1" ]]; then
        echo "'$1' is not a valid file" >&2
        return 1
    fi
    case "$1" in
        *.tar.bz2|*.tbz2) tar xjf "$1" ;;
        *.tar.gz|*.tgz)   tar xzf "$1" ;;
        *.tar.xz)         tar xJf "$1" ;;
        *.tar.zst)        tar --zstd -xf "$1" ;;
        *.tar)            tar xf "$1" ;;
        *.bz2)            bunzip2 "$1" ;;
        *.gz)             gunzip "$1" ;;
        *.zst)            unzstd "$1" ;;
        *.rar)            unrar x "$1" ;;
        *.zip)            unzip "$1" ;;
        *.Z)              uncompress "$1" ;;
        *.7z)             7z x "$1" ;;
        *)                echo "'$1' cannot be extracted via extract()" >&2; return 1 ;;
    esac
}

# ── 8) Plugin (Ordine Canonico Ufficiale) ────────────────────────────────────
# 8.1) fzf (key-bindings e completamento **<TAB>)
[[ -r /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
[[ -r /usr/share/fzf/completion.zsh ]]   && source /usr/share/fzf/completion.zsh

# 8.2) fzf-tab (dopo compinit e prima dei plugin che wrappano widget)
if [[ -r /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh ]]; then
    source /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh

    zstyle ':fzf-tab:complete:*' fzf-preview ''
    zstyle ':fzf-tab:complete:*' fzf-flags '--height=60% --layout=reverse'
    zstyle ':fzf-tab:complete:(cd|ls):*' fzf-preview 'eza -1 --color=always --icons $realpath 2>/dev/null || ls -1 --color=always $realpath'
    zstyle ':fzf-tab:complete:(cat|less|nvim|vim|micro|code):*' fzf-preview 'bat --color=always --style=numbers --line-range=:50 $realpath 2>/dev/null || cat $realpath'
    zstyle ':fzf-tab:complete:systemctl-*:*' fzf-preview 'SYSTEMD_COLORS=1 systemctl status $word 2>/dev/null'
    zstyle ':fzf-tab:complete:(-command-|-parameter-|-brace-parameter-):*' fzf-preview 'echo ${(P)word}'
    zstyle ':fzf-tab:complete:kill:argument-rest' fzf-preview 'ps --pid=$word -o pid,ppid,cmd,etime,%mem,%cpu --no-headers'
    zstyle ':fzf-tab:complete:kill:*' fzf-flags '--preview-window=down:3:wrap'
fi

# 8.3) zsh-autosuggestions (colore Nord leggibile + asincrono)
if [[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
    ZSH_AUTOSUGGEST_STRATEGY=(history completion)
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#7B88A1'
    ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=50
    ZSH_AUTOSUGGEST_USE_ASYNC=1

    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

    bindkey '^E' autosuggest-accept
    bindkey '^[[F' autosuggest-accept
    bindkey '^[OF' autosuggest-accept
fi

# 8.4) zsh-syntax-highlighting (penultimo, dopo tutti i widget/bindkey)
if [[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# 8.5) zsh-history-substring-search (ULTIMO, dopo syntax-highlighting come da docs)
if [[ -r /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh ]]; then
    HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND='bg=#434C5E,fg=#88C0D0,bold'
    HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_NOT_FOUND='bg=#BF616A,fg=#ECEFF4,bold'

    source /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh

    # Frecce Su/Giù (sia normal mode che application mode)
    bindkey '^[[A' history-substring-search-up
    bindkey '^[[B' history-substring-search-down
    bindkey '^[OA' history-substring-search-up
    bindkey '^[OB' history-substring-search-down
fi
