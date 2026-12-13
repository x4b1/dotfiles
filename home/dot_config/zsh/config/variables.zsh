# Global variables
# --------------------------------------
export GOPATH="$HOME/go"
export GOBIN=$HOME/go/bin

typeset -U path
path=(
  "$HOME/bin"
  "$GOPATH/bin"
  /opt/homebrew/bin
  /usr/local/bin
  /usr/local/sbin
  $path
)

export KUBECONFIG="$HOME/.kube/config"

# Terminal config
export WORDCHARS='*?_[]~=&;!#$%^(){}'

# Disable Apple's save/restore mechanism.
export SHELL_SESSIONS_DISABLE=1

# History limits
export HISTFILE=$HOME/.zhistory
export HISTSIZE=1000000
export SAVEHIST=1000000

# Utilities
export PAGER='less'
export DELTA_PAGER='less -R'
export EDITOR='vim'
export GIT_EDITOR='vim'
export BROWSER='open'
export LESS="-+e -+f -R -+c -X -M -S -r"

# Ripgrep
export RIPGREP_CONFIG_PATH="$XDG_CONFIG_HOME/ripgrep/config"

# Locales
export LANG="en_US.UTF-8"
