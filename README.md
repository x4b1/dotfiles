# dotfiles

macOS setup: zsh + starship, git, ghostty, zed, vscode, k9s, Homebrew.

## Install

```sh
git clone ssh://git@github.com/x4b1/dotfiles.git ~/dotfiles
cd ~/dotfiles && ./install.sh
```

This links the configs, runs `setup_mac.sh`, installs Homebrew and the `Brewfile`, and installs VS Code extensions.

## Update the package lists

```sh
./dump.sh   # rewrites Brewfile and .config/vscode/extensions
```

## Secrets

None live in this repo. Machine-specific env vars and tokens go in `~/.envrc`, which `.zshrc` sources.
