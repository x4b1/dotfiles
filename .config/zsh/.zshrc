# Plugins (installed via Brewfile)
# --------------------------------------
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Configuration
# --------------------------------------
source $ZDOTDIR/config/options.zsh
source $ZDOTDIR/config/completions.zsh
source $ZDOTDIR/config/variables.zsh
source $ZDOTDIR/config/aliases.zsh
source $ZDOTDIR/config/bindings.zsh
source $ZDOTDIR/config/syntax-highlighting.zsh
source $ZDOTDIR/config/suggestions.zsh

# Explicit machine configuration
# --------------------------------------
source $HOME/.envrc

# zsh modules autoloading
# --------------------------------------
zmodload -a zsh/stat stat
zmodload -a zsh/zpty zpty
zmodload -a zsh/zprof zprof
zmodload -a zsh/mapfile mapfile

# Starship
eval "$(starship init zsh)"

eval "$(fnm env --use-on-cd --shell zsh)"

# Must be sourced last
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Output cool information
# --------------------------------------
# Only run fastfetch if not in an IDE terminal
if [[ -z "$VSCODE_INJECTION" && -z "$TERM_PROGRAM" ]]; then
    fastfetch -c ~/.config/fastfetch/config.jsonc
fi
export PATH="/usr/local/opt/libpq/bin:$PATH"
export PATH="$(brew --prefix python)/libexec/bin:$PATH"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

. "$HOME/.local/bin/env"

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# Vite+ bin (https://viteplus.dev)
. "$HOME/.vite-plus/env"
