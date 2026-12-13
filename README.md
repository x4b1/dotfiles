# dotfiles

macOS setup: zsh + starship, git, ghostty, zed, vscode, k9s, Homebrew. Managed with [chezmoi](https://www.chezmoi.io).

## Install on a new machine

```sh
xcode-select --install
# install Homebrew from https://brew.sh, then:
eval "$(/opt/homebrew/bin/brew shellenv)"
brew install chezmoi
git clone https://github.com/x4b1/dotfiles.git ~/dotfiles   # HTTPS: no SSH key yet
chezmoi init --source ~/dotfiles --apply
```

`apply` writes the configs into `$HOME`, runs the macOS defaults script once, and runs `brew bundle` whenever the `Brewfile` changes.

Then create `~/.ssh/id_ed25519` (`ssh-keygen -t ed25519`), add it to GitHub for authentication and signing, and run `chezmoi apply` again. That turns on commit signing and the HTTPS to SSH rewrite.

## Layout

- `home/` is the chezmoi source (set by `.chezmoiroot`): `dot_config/` becomes `~/.config`, `private_Library/` becomes `~/Library`.
- `home/.chezmoiscripts/` holds the macOS defaults and package scripts.
- `files/` holds the Zed and VS Code settings. Those apps rewrite them, so `$HOME` has symlinks to these files.
- `Brewfile` lists formulae, casks, App Store apps and VS Code extensions.
- Work packages go in `~/.config/homebrew/work.Brewfile`, which stays out of Git. The `Brewfile` loads it if present; after editing it, run `brew bundle --file Brewfile`.

## Daily use

```sh
chezmoi diff                        # what would change in $HOME
chezmoi apply                       # source -> $HOME
chezmoi re-add                      # $HOME -> source (skips templates such as the git config)
chezmoi apply --exclude=scripts     # skip brew and defaults scripts
brew bundle add --file Brewfile <name>   # record a package (--cask, --vscode)
```

Everything else is a copy: edit in `~/dotfiles`, then `chezmoi apply`.

## Secrets

None live in this repo. Machine-specific env vars and tokens go in `~/.envrc`, which `.zshrc` sources.
