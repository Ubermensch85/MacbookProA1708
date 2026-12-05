#!/usr/bin/env zsh

# ======================
# 0) Sicurezza, silenzio e qualità di vita
# ======================
set -o noclobber
setopt no_beep
setopt autocd
setopt correct

# ======================
# 1) Ambiente e colori (PRIMA di compinit)
# ======================
export EDITOR='micro'
export VISUAL='micro'
export GOPATH="$HOME/.local/share/go"
[[ -z "$TERM" ]] && export TERM='xterm-256color'

typeset -U path
path+=("$HOME/.local/bin")

# Carica i colori Nord per ls e completamento file (serve prima di zstyle list-colors)
if [ -r "$HOME/.dir_colors" ] && command -v dircolors &>/dev/null; then
  eval "$(dircolors -b "$HOME/.dir_colors")"
fi

# Tweak FZF per il Tema Nord ad alto contrasto
export FZF_DEFAULT_OPTS="--color=fg:#D8DEE9,bg:#2E3440,hl:#A3BE8C --color=fg+:#2E3440,bg+:#8FBCBB,hl+:#EBCB8B --color=info:#81A1C1,prompt:#8FBCBB,pointer:#BF616A,marker:#A3BE8C --border=none"

# ATTENZIONE: Caricare chiavi API direttamente nello zshrc è sconsigliato per sicurezza.
# Considera di spostarla in un file protetto (es. ~/.env) e caricarlo con 'source'.
export GEMINI_API_KEY="AIzaSyDZaPUqsx9A3r55iRk2HVGpr0zPukVrJ-M"

# ======================
# 2) History avanzata (PRIMA dei plugin)
# ======================
HISTFILE=$HOME/.zsh_history
HISTSIZE=50000
SAVEHIST=50000

setopt appendhistory
setopt incappendhistory
setopt sharehistory
setopt extended_history
setopt histignorealldups
setopt histignorespace
setopt histreduceblanks
setopt histverify

# ======================
# 3) Completamento potente (PRIMA dei plugin)
# ======================
zmodload zsh/complist
autoload -Uz compinit bashcompinit
ZSH_COMPDUMP=${ZSH_COMPDUMP:-$HOME/.zcompdump}

# Rigenera se corrotto o più vecchio di 24 ore
if [[ ! -s $ZSH_COMPDUMP || $(( $(date +%s) - $(stat -c %Y "$ZSH_COMPDUMP" 2>/dev/null || echo 0) )) -gt 86400 ]]; then
  compinit -i
else
  compinit -C -i
fi
bashcompinit 2>/dev/null

setopt auto_menu
setopt complete_in_word
setopt always_to_end

# Menu interattivo nativo se fzf-tab non è installato; altrimenti delega a fzf-tab
if [ -r /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh ]; then
  zstyle ':completion:*' menu no
else
  zstyle ':completion:*' menu select
fi

# Cache e completamento fuzzy migliorato
mkdir -p "$HOME/.cache/zsh"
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

# Completamento per opzioni comandi
zstyle ':completion:*' complete-options true
zstyle ':completion:*:options' description yes
zstyle ':completion:*:options' auto-description '%d'

# ======================
# 4) Prompt (INVARIATO)
# ======================
autoload -Uz colors && colors
PROMPT='%F{blue}%~%f %F{red}>%F{yellow}>%F{cyan}>%f '

# ======================
# 5) Key bindings base
# ======================
bindkey -e
bindkey '^[f' forward-word
bindkey '^[b' backward-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^R' history-incremental-search-backward

# ======================
# 6) Alias
# ======================
if command -v eza &>/dev/null; then
  alias ls='eza -lgh --icons --group-directories-first'
  alias ll='eza -lgha --icons --group-directories-first'
elif command -v exa &>/dev/null; then
  alias ls='exa -lgh --icons --group-directories-first'
  alias ll='exa -lgha --icons --group-directories-first'
else
  alias ls='ls --color=auto'
  alias ll='ls -la'
fi
alias update='sudo pacman -Syu'

# Mount helper
alias mountntfs='sudo mount -t ntfs-3g -o big_writes,uid=1000,gid=1000,umask=022'
alias mountfat='sudo mount -t vfat -o uid=1000,gid=1000,umask=022'
alias mountexfat='sudo mount -t exfat -o uid=1000,gid=1000,umask=022'
alias feh='feh --scale-down'
alias pomodoro='ssh pomo.sairashgautam.com.np'

# VPN UniPG
alias vpn='sudo openfortivpn'
alias vpn-stop='sudo pkill -2 openfortivpn'
alias vpn-status='pgrep -a openfortivpn'

# TV / Streaming
alias skytg24='bash ~/scripts/skytg24.sh'
alias telemia='bash ~/scripts/telemia.sh'
bugalalla() { bash ~/scripts/bugalalla.sh "${1:-best}"; }
alias fastfetch='echo "" && fastfetch --logo /home/ubermensch/Immagini/Me.jpeg \
  --logo-type kitty \
  --logo-width 25 \
  --logo-preserve-aspect-ratio true \
  --logo-padding-left 5 \
  --logo-position left'

# ======================
# 7) Plugin (IN FONDO AL FILE — ORDINE FONDAMENTALE!)
# ======================

# 7.1 fzf (key-bindings e completamento **<TAB>)
if [ -r /usr/share/fzf/key-bindings.zsh ]; then
  source /usr/share/fzf/key-bindings.zsh
fi
if [ -r /usr/share/fzf/completion.zsh ]; then
  source /usr/share/fzf/completion.zsh
fi

# 7.2 fzf-tab (se installato, dopo compinit e prima di autosuggestions/syntax-highlighting)
if [ -r /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh ]; then
  source /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh

  zstyle ':fzf-tab:complete:*' fzf-preview ''
  zstyle ':fzf-tab:complete:*' fzf-flags '--height=40%'
  zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath 2>/dev/null || ls -1 --color=always $realpath'
  zstyle ':fzf-tab:complete:systemctl-*:*' fzf-preview 'SYSTEMD_COLORS=1 systemctl status $word 2>/dev/null'
  zstyle ':fzf-tab:complete:(-command-|-parameter-|-brace-parameter-):*' fzf-preview 'echo ${(P)word}'
fi

# 7.3 zsh-autosuggestions (colore Nord leggibile + asincrono)
if [ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
  ZSH_AUTOSUGGEST_STRATEGY=(history completion)
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#7B88A1'
  ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=50
  ZSH_AUTOSUGGEST_USE_ASYNC=1

  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

  # Accetta suggerimento con Ctrl-E, End o Freccia Destra (gestita automaticamente a fine riga)
  bindkey '^E' autosuggest-accept
  bindkey '^[[F' autosuggest-accept
  bindkey '^[OF' autosuggest-accept
fi

# 7.4 zsh-syntax-highlighting (dopo tutti i widget/bindkey, prima solo di history-substring-search)
if [ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# 7.5 zsh-history-substring-search (ULTIMO, dopo syntax-highlighting)
if [ -r /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh ]; then
  HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND='bg=#434C5E,fg=#88C0D0,bold'
  HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_NOT_FOUND='bg=#BF616A,fg=#ECEFF4,bold'

  source /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh

  # Frecce Su/Giù (sia normal mode che application mode)
  bindkey '^[[A' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
  bindkey '^[OA' history-substring-search-up
  bindkey '^[OB' history-substring-search-down
fi
