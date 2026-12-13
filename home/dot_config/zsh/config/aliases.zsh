alias sudo='sudo '

alias c='clear'
alias h='history'

alias ..="cd .."
alias ...="cd ../.."
alias ~="cd ~"

alias ls='lsd -lt --group-directories-first --header'
alias ll='ls -la'
alias l='ls -l'
alias tree='lsd --tree'
alias rm='rm -i'
alias p='ps -ef | rg -i '
alias cat='bat -pp'

# Utils
alias c.='(code $PWD &>/dev/null &)'
alias o.='open .'

# Git (aliases come from plugins/ohmyzsh-git; this overrides one)
alias gb='git branch -v'

# Github
alias ghw="gh browse"

# Kubernetes
alias k="kubectl"
alias kc="kubectx"
alias kn="kubens"
