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

`apply` links the configs into `$HOME`, runs the macOS defaults script once, and runs `brew bundle` whenever the `Brewfile` changes.

Then create `~/.ssh/id_ed25519` (`ssh-keygen -t ed25519`), add it to GitHub for authentication and signing, and run `chezmoi apply` again. That turns on commit signing and the HTTPS to SSH rewrite.

## Layout

- `home/` is the chezmoi source (set by `.chezmoiroot`): `dot_config/` becomes `~/.config`, `private_Library/` becomes `~/Library`.
- `home/.chezmoiscripts/` holds the macOS defaults and package scripts.
- `Brewfile` lists formulae, casks, App Store apps and VS Code extensions.
- Work packages go in `~/.config/homebrew/work.Brewfile`, which stays out of Git. The `Brewfile` loads it if present; after editing it, run `brew bundle --file Brewfile`.

## Daily use

Files in `$HOME` are symlinks into `home/`, so a change made in an app or in the repo is live at once and shows in `git diff`. Templates (the git config) are copies: edit them here, then `chezmoi apply`.

```sh
chezmoi add ~/.config/app/config    # start tracking a file
chezmoi apply                       # after adding files or editing a template
chezmoi apply --exclude=scripts     # same, without brew and defaults scripts
chezmoi status                      # shows links an app replaced with a real file
brew bundle add --file Brewfile <name>   # record a package (--cask, --vscode)
```

This repo is public and app changes land in it, so read `git diff` before committing.

## Manual steps

Containers run on Kiri: run `~/.kiri/bin/kiri setup --use --no-profiles` once after installing it.

Install [Vite+](https://viteplus.dev/guide/), which provides Node, npm, pnpm and bun.

After `gh auth login`, install the GitHub CLI extensions: `gh extension install dlvhdr/gh-dash` and `gh extension install seachicken/gh-poi`.

## Secrets

None live in this repo. Machine-specific env vars and tokens go in `~/.envrc`, which `.zshrc` sources.
