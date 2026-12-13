# Zsh configuration - Fedora 45 + Niri + congminal (Sage Obsidian #a6d189)

# -----------------------------------------------------------------------------
# 1. PATH & Environment
# -----------------------------------------------------------------------------
typeset -U path PATH
path=(
  "$HOME/.local/bin"
  "$HOME/bin"
  "$HOME/.lmstudio/bin"
  $path
)
if [[ -d "$HOME/.sdkman/candidates/java/current/bin" ]]; then
  path=("$HOME/.sdkman/candidates/java/current/bin" $path)
fi
export PATH

export EDITOR="nvim"
export VISUAL="nvim"
export PAGER="less"
export LESS="-R -F -X"
export BAT_THEME="ansi"

# -----------------------------------------------------------------------------
# 2. History
# -----------------------------------------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=20000
SAVEHIST=20000

setopt EXTENDED_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_SAVE_NO_DUPS
setopt SHARE_HISTORY
setopt APPEND_HISTORY

# -----------------------------------------------------------------------------
# 3. Shell Options & Keybindings
# -----------------------------------------------------------------------------
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP
setopt COMPLETE_IN_WORD
setopt ALWAYS_TO_END
setopt PROMPT_SUBST

bindkey -e
zmodload zsh/terminfo 2>/dev/null || true

# Standard navigation keys across terminals
bindkey '\e[H'   beginning-of-line
bindkey '\eOH'   beginning-of-line
bindkey '\e[1~'  beginning-of-line
bindkey '\e[F'   end-of-line
bindkey '\eOF'   end-of-line
bindkey '\e[4~'  end-of-line
bindkey '\e[3~'  delete-char
bindkey '\e[1;5C' forward-word
bindkey '\e[1;5D' backward-word
bindkey '\e[5C'  forward-word
bindkey '\e[5D'  backward-word

[[ -n ${terminfo[khome]-} ]] && bindkey "${terminfo[khome]}" beginning-of-line
[[ -n ${terminfo[kend]-}  ]] && bindkey "${terminfo[kend]}"  end-of-line
[[ -n ${terminfo[kdch1]-} ]] && bindkey "${terminfo[kdch1]}" delete-char

# Prefix history search with Up/Down arrows
bindkey '\e[A' history-beginning-search-backward
bindkey '\e[B' history-beginning-search-forward
bindkey '\eOA' history-beginning-search-backward
bindkey '\eOB' history-beginning-search-forward
[[ -n ${terminfo[kcuu1]-} ]] && bindkey "${terminfo[kcuu1]}" history-beginning-search-backward
[[ -n ${terminfo[kcud1]-} ]] && bindkey "${terminfo[kcud1]}" history-beginning-search-forward

# -----------------------------------------------------------------------------
# 4. Completion (daily cached ~/.zcompdump)
# -----------------------------------------------------------------------------
autoload -Uz compinit
if [[ -f "$HOME/.zcompdump" && -z "$HOME/.zcompdump"(#qNmh+24) ]]; then
  compinit -C
else
  compinit
fi

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
(( $+commands[dircolors] )) && eval "$(dircolors -b)"
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:descriptions' format '%F{#a6d189}-- %d --%f'
zstyle ':completion:*:warnings' format '%F{#e78284}-- no matches --%f'
zstyle ':completion:*' group-name ''

# -----------------------------------------------------------------------------
# 5. Sage Obsidian (#a6d189) Prompt
# -----------------------------------------------------------------------------
autoload -Uz add-zsh-hook
typeset -g _PROMPT_GIT=''
typeset -g _PROMPT_PROXY=''

_sage_git_info() {
  if [[ -n ${http_proxy:-${https_proxy:-${all_proxy:-}}} ]]; then
    _PROMPT_PROXY='%F{#e5c890}󰒍 proxy%f '
  else
    _PROMPT_PROXY=''
  fi

  (( $+commands[git] )) || { _PROMPT_GIT=''; return 0; }
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { _PROMPT_GIT=''; return 0; }

  local branch dirty=''
  branch=$(git symbolic-ref --short HEAD 2>/dev/null) || branch=$(git rev-parse --short HEAD 2>/dev/null) || branch=''
  if [[ -n "$branch" ]]; then
    if [[ -n "$(git status --porcelain --ignore-submodules=dirty 2>/dev/null | head -n1)" ]]; then
      dirty="%F{#e5c890}*%f"
    fi
    _PROMPT_GIT=" %F{#7c8e80}on%f %F{#ca9ee6}󰘬 ${branch}%f${dirty}"
  else
    _PROMPT_GIT=''
  fi
}
add-zsh-hook precmd _sage_git_info

PS1=$'%F{#a6d189}╭─%f %F{#a6d189}%n%f%F{#7c8e80}@%m%f %F{#81c8be}%~%f${_PROMPT_GIT}\n%F{#a6d189}╰─%f%(?.%F{#a6d189}❯%f.%F{#e78284}❯%f) '
RPROMPT='${_PROMPT_PROXY}%(?..%F{#e78284}✘ %?%f)'

# -----------------------------------------------------------------------------
# 6. Lazy-loaded SDKMAN
# -----------------------------------------------------------------------------
if [[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]]; then
  sdk() {
    unfunction sdk
    source "$HOME/.sdkman/bin/sdkman-init.sh"
    sdk "$@"
  }
fi

# -----------------------------------------------------------------------------
# 7. Aliases
# -----------------------------------------------------------------------------
if (( $+commands[eza] )); then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -la --icons --group-directories-first --git'
  alias la='eza -a --icons --group-directories-first'
  alias lt='eza --tree --level=2 --icons'
else
  alias ls='ls --color=auto'
  alias ll='ls -lah --color=auto'
  alias la='ls -A --color=auto'
fi

alias ..='cd ..'
alias ...='cd ../..'
alias v='nvim'
alias N='nvim'
alias n='nvim'
alias AM='appman'
alias am='appman'
alias gs='git status -sb'
alias gd='git diff'
alias gl='git log --oneline --graph -n 20'
alias reload='exec zsh'
alias waybar-reload='pkill waybar; niri msg action spawn -- waybar'

# Proxy helpers (default port: 10808)
proxy() {
  local port="${1:-10808}"
  export http_proxy="http://127.0.0.1:${port}"
  export https_proxy="http://127.0.0.1:${port}"
  export all_proxy="http://127.0.0.1:${port}"
  export HTTP_PROXY="http://127.0.0.1:${port}"
  export HTTPS_PROXY="http://127.0.0.1:${port}"
  export ALL_PROXY="http://127.0.0.1:${port}"
  export no_proxy="localhost,127.0.0.1,::1,.local"
  export NO_PROXY="localhost,127.0.0.1,::1,.local"
  print -P "%F{#a6d189}Proxy enabled -> 127.0.0.1:${port}%f"
}

noproxy() {
  unset http_proxy https_proxy all_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY no_proxy NO_PROXY
  print -P "%F{#e5c890}Proxy disabled%f"
}

mkcd() {
  mkdir -p -- "$1" && cd -- "$1"
}

# Directory bookmarks (e.g. cd ~ws, N ~niri/config.kdl)
hash -d ws="$HOME/Workspace"
hash -d dot="$HOME/Codes/dotfiles"
hash -d cfg="$HOME/.config"
hash -d niri="$HOME/.config/niri"
hash -d apps="$HOME/Applications"

# Suffix aliases: type filename directly to open in nvim
alias -s {md,txt,toml,kdl,json,jsonc,yaml,yml,ini,conf,sh,zsh,py,rs,lua}=nvim

# -----------------------------------------------------------------------------
# 8. Optional Tools & Plugins (gracefully skipped if not installed)
# -----------------------------------------------------------------------------
export FZF_DEFAULT_OPTS=$'--color=bg+:#26322b,bg:#141916,spinner:#81c8be,hl:#a6d189 --color=fg:#eef5ee,header:#a6d189,info:#85c1dc,pointer:#a6d189 --color=marker:#bde6a1,fg+:#eef5ee,prompt:#a6d189,hl+:#bde6a1 --color=border:#a6d189'

if (( $+commands[fzf] )); then
  if fzf --zsh >/dev/null 2>&1; then
    source <(fzf --zsh)
  elif [[ -r /usr/share/fzf/shell/key-bindings.zsh ]]; then
    source /usr/share/fzf/shell/key-bindings.zsh
  fi
fi

if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

if [[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#7c8e80'
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

if [[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  typeset -gA ZSH_HIGHLIGHT_STYLES
  ZSH_HIGHLIGHT_STYLES[command]='fg=#a6d189,bold'
  ZSH_HIGHLIGHT_STYLES[builtin]='fg=#a6d189,bold'
  ZSH_HIGHLIGHT_STYLES[alias]='fg=#a6d189,bold'
  ZSH_HIGHLIGHT_STYLES[function]='fg=#a6d189,bold'
  ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#e78284,bold'
  ZSH_HIGHLIGHT_STYLES[path]='fg=#81c8be,underline'
  ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#e5c890'
  ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#e5c890'
  ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#85c1dc'
  ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#85c1dc'
  ZSH_HIGHLIGHT_STYLES[comment]='fg=#7c8e80'
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# -----------------------------------------------------------------------------
# 9. Congminal Shell Integration (keep last)
# -----------------------------------------------------------------------------
if [[ -r "$HOME/.config/congminal/shell-integration.zsh" ]]; then
  source "$HOME/.config/congminal/shell-integration.zsh"
fi
