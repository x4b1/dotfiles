# dotfiles

macOS setup: zsh + starship, git, ghostty, zed, vscode, k9s, Homebrew. Managed with [chezmoi](https://www.chezmoi.io).

## Install on a new machine

```sh
brew install chezmoi   # or: sh -c "$(curl -fsLS get.chezmoi.io)"
git clone ssh://git@github.com/x4b1/dotfiles.git ~/dotfiles
chezmoi init --source ~/dotfiles --apply
```

`apply` copies the configs into `$HOME`, runs the macOS defaults script once, and runs `brew bundle` plus the VS Code extension install whenever the `Brewfile` or `vscode-extensions.txt` change.

## Layout

- `home/` is the chezmoi source (set by `.chezmoiroot`): `dot_config/` becomes `~/.config`, `dot_zshenv` becomes `~/.zshenv`, `private_Library/` becomes `~/Library`.
- `home/.chezmoiscripts/` holds the run-once macOS defaults script and the package install script.
- `Brewfile`, `vscode-extensions.txt` and `dump.sh` stay at the repo root, outside `home/`.

## Daily use

```sh
chezmoi diff                  # what would change in $HOME
chezmoi apply                 # source -> $HOME
chezmoi re-add               # $HOME -> source, after editing a config in place (Zed rewrites its own)
chezmoi apply --exclude=scripts   # skip brew/defaults scripts
./dump.sh                     # refresh Brewfile and vscode-extensions.txt
```

Files are copies, not symlinks: edit in `~/dotfiles` and `chezmoi apply`, or edit in place and `chezmoi re-add`.

## Secrets

None live in this repo. Machine-specific env vars and tokens go in `~/.envrc`, which `.zshrc` sources.
