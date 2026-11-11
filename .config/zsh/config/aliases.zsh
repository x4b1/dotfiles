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

# Git
alias g='git'
alias ga='git add'
alias gaa='git add --all'
alias gapa='git add --patch'
alias gb='git branch -v'
alias gba='git branch --all'
alias gbd='git branch --delete'
alias gbD='git branch --delete --force'
alias gc='git commit --verbose'
alias gca='git commit --verbose --all'
alias gcam='git commit --all --message'
alias gcmsg='git commit --message'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gcm='git checkout main'
alias gcp='git cherry-pick'
alias gcl='git clone --recurse-submodules'
alias gd='git diff'
alias gds='git diff --staged'
alias gf='git fetch'
alias gl='git pull'
alias gm='git merge'
alias gp='git push'
alias gpf='git push --force-with-lease'
alias glog='git log --oneline --decorate --graph'
alias grb='git rebase'
alias grbi='git rebase --interactive'
alias grhh='git reset --hard'
alias gsh='git show'
alias gst='git status'
alias gsta='git stash push'
alias gstp='git stash pop'
alias gsw='git switch'
alias gswc='git switch --create'

# Github
alias ghw="gh browse"

# Kubernetes
alias k="kubectl"
alias kc="kubectx"
alias kn="kubens"
