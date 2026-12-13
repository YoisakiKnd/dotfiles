# Login shell environment for Zsh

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
