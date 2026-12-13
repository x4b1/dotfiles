# Dotfiles on macOS: approaches, examples, recommendation

Researched 2026-12-13. Primary sources are linked next to each claim. "Local" means observed in this repo or on this Mac. "Judgement" means my opinion, not a sourced fact.

## 1. Recommendation

**Keep chezmoi. Do not rewrite again. Fix the bootstrap bugs in section 7 and simplify.**

- Keep the default copy mode. Symlink only the files that applications rewrite (Zed and VS Code settings).
- Add no templates, encryption or password-manager integration until a second machine or a real secret needs them.
- Move VS Code extensions into the `Brewfile`; delete `vscode-extensions.txt`, the install loop and most of `dump.sh`.
- No zsh plugin manager. Remove `zplug`.
- Add one small CI job.

Why (judgement, based on sections 3 and 4):

- The migration is already staged. Moving to Stow would be a second migration for one gain: no apply step.
- Copies mean that state an application writes next to its config (for example `~/.config/gh/hosts.yml`) cannot land in the repo unless you add it. With Stow, a folded directory is a symlink into the repo, so new files appear there ([Stow manual, tree folding][stow]). `gh/hosts.yml` is already a staged deletion here (local).
- Multi-machine templates, secrets and run scripts exist if needed, without restructuring ([comparison table][cm-compare]).

**Close runner-up: GNU Stow plus a Makefile.** Pick it if you only ever have one Mac and the apply/re-add step annoys you. Use `--no-folding` ([Stow manual][stow]).

## 2. The two indexes

You suggested that [awesome-dotfiles][awesome] is more up to date than [dotfiles.github.io][dgi]. By commit activity it is not; by curation it is arguably better.

| | [awesome-dotfiles][awesome] | [dotfiles.github.io][dgi] ([source][dgi-src]) |
|---|---|---|
| Last commit (GitHub API) | 2026-10-11 | 2026-12-12 |
| Commits since 2025-12-13 | 12 | 114, of which 63 are not star-count updates |
| Stars | 10,974 | 1,519 |
| Curation | Has an "Archive/abandoned projects" section | Long lists (31 [utilities][dgi-util], 83 [inspiration repos][dgi-insp]) |

What awesome-dotfiles adds:

- Newer symlink managers: [lnk](https://github.com/yarlson/lnk) (658 stars, pushed 2026-08-24), [DotState](https://github.com/serkanyersen/dotstate) (397, 2026-12-01), [Tuckr](https://github.com/RaphGL/Tuckr) (501, 2026-08-01), [rotz](https://github.com/volllly/rotz) (436, 2026-12-12), and [OpenBoot](https://github.com/openbootdotdev/openboot) (286, 2026-12-10, a new-Mac setup tool). All are small next to chezmoi (22,548). None changes the recommendation.
- It marks vcsh and several older tools as abandoned ([list][awesome]).
- [Mackup](https://github.com/lra/mackup) is still listed as a tool and several repos use it, but its README warns that **link mode breaks preferences on macOS**; use copy mode if at all.
- [Anish Athalye's article](https://www.anishathalye.com/2014/08/03/managing-your-dotfiles/): dedicated repo (not `$HOME`), idempotent install, optional local override files. It prefers symlinks over copies, which is the main argument against my recommendation.
- [xdg-ninja](https://github.com/b3nj5m1n/xdg-ninja) finds files in `$HOME` that could move to XDG paths.
- More example repos: [nicksp/dotfiles](https://github.com/nicksp/dotfiles) (zsh, Ghostty, VS Code, Homebrew; 477 stars, 2026-06-09), [kdeldycke/dotfiles](https://github.com/kdeldycke/dotfiles) (macOS; 174, 2026-12-08), [geerlingguy/mac-dev-playbook](https://github.com/geerlingguy/mac-dev-playbook) (Ansible; 7,064, 2026-08-04). Ansible is a fourth approach: powerful, but it needs Python and Ansible before anything runs ([README](https://github.com/geerlingguy/mac-dev-playbook)).

The dotfiles.github.io [tutorials][dgi-tut] are mostly older posts; its [tips](https://dotfiles.github.io/tips/) (submodules, a branch per machine) are dated advice. Its [FAQ](https://dotfiles.github.io/faq/) points to [GitHub's guide for removing committed secrets][gh-remove].

## 3. Approaches

| Approach | Link or copy | Secrets | New machine | Per-machine differences | Daily edit | Complexity |
|---|---|---|---|---|---|---|
| [chezmoi][cm-compare] | Copy (symlink optional) | [age][cm-age], [1Password][cm-1p] and others | One command ([docs][cm-daily]) | [Templates][cm-machines] | `edit` + `apply`, or edit live + [`re-add`][cm-readd] | Medium: naming scheme, Go templates |
| [GNU Stow][stow] | Symlinks | None built in | Clone, install stow, run it | One package per variant, chosen by you | Edit in place | Low |
| [yadm][yadm] | Files in `$HOME` (git) | Encrypts listed files | `yadm clone`, optional bootstrap script | Alternate files and templates | `yadm add/commit` | Low to medium |
| [Bare git repo][atlassian] | Files in `$HOME` | None | Clone, move conflicting files aside, checkout | Branches | `config add/commit` | Lowest tooling, easy to get wrong |
| [Dotbot][dotbot] | Symlinks (hardlink optional) | None | `./install` | Separate config files or conditions | Edit in place | Low: YAML, submodule |
| [home-manager][hm] / [nix-darwin][nd] | Generated from Nix | Add-ons such as agenix ([example](https://github.com/dustinlyons/nixos-config)) | Install Nix, then switch | Modules per host | Edit Nix, then rebuild | High |
| [mise dotfiles][mise] | Track, symlink, copy or template | `fnox` mode | `mise bootstrap` ([docs][mise-boot]) | Config files per platform | Depends on mode | Medium, newest |

Notes:

- chezmoi explains that it copies so that templates, encryption, private and executable files work; the one advantage it grants Stow is that edits are live immediately ([design FAQ][cm-design]).
- Home Manager's own README warns that errors can be hard to understand and that you should be comfortable with Nix ([README][hm]). nix-darwin supports Apple silicon only after release 26.05 ([README][nd]).
- mise can cover dotfiles, packages, macOS defaults and tool versions in one config ([bootstrap][mise-boot]). It could later replace `fnm` and `tfenv` too. Worth watching; not worth a third migration now (judgement).

## 4. Public repositories

Stars and last push from the GitHub API on 2026-12-13; structure and install steps from shallow clones of each repo.

| Repo | Stars / last activity | Structure | Install | Copy this | Avoid this |
|---|---|---|---|---|---|
| [mathiasbynens/dotfiles](https://github.com/mathiasbynens/dotfiles) | 31,530 / pushed 2024-08-05 (last commit on default branch 2024-04-09) | Flat files at root, `.macos` defaults, `brew.sh` | `source bootstrap.sh`: `git pull` then `rsync` into `~` | `~/.extra` for private, untracked settings | rsync overwrites home files with no diff; old bash-era setup |
| [holman/dotfiles](https://github.com/holman/dotfiles) | 7,797 / 2026-12-11 | Topic folders; `*.symlink` linked, `*.zsh` auto-sourced | `script/bootstrap` | Group by topic; private `~/.localrc` | Globbing every `*.zsh` hides load order; custom link script to maintain |
| [twpayne/dotfiles](https://github.com/twpayne/dotfiles) (chezmoi author) | 472 / 2026-11-16 | `.chezmoiroot` -> `home/`, `.chezmoiscripts/{darwin,linux,windows}`, `.chezmoiexternal` | `chezmoi init twpayne` or `install.sh` | Your layout matches it; 1Password for secrets; `run_onchange_` scripts | Three-OS templating you do not need; uses oh-my-zsh |
| [felipecrs/dotfiles](https://github.com/felipecrs/dotfiles) | 398 / 2026-12-08 | chezmoi `home/`, many scripts and templates | One `curl`/`wget` script | [CI matrix](https://github.com/felipecrs/dotfiles/blob/master/.github/workflows/ci.yaml) that really installs; `modify_` files for app-owned JSON | Heavy: many `run_after_` scripts run on every apply |
| [narze/dotfiles](https://github.com/narze/dotfiles) | 177 / 2026-12-12 | chezmoi `chezmoi/`, `tests/`, `Makefile` | `remote_install.sh` | Tests for shell config in CI on Linux and macOS | README says the first run often does not complete |
| [webpro/dotfiles](https://github.com/webpro/dotfiles) | 1,253 / 2026-11-23 | `runcom/`, `config/`, `install/` | `make` (Stow) | [Weekly install test on real macOS runners](https://github.com/webpro/dotfiles/blob/main/.github/workflows/dotfiles-installation.yml); idempotent Makefile | `brew bundle ... \|\| true` hides failures |
| [xero/dotfiles](https://github.com/xero/dotfiles) | 2,400 / 2026-11-20 | One Stow package per tool | `stow zsh git ... -t ~` | Simplest layout to read; install only what you want | Manual package list; README notes Stow refuses existing files |
| [driesvints/dotfiles](https://github.com/driesvints/dotfiles) | 2,738 / 2026-12-04 | 24 tracked files | `./fresh.sh` | HTTPS clone first, switch to SSH later; identity in untracked `~/.gitconfig.local`; installer backs up existing files | `rm -rf ~/.zshrc`; oh-my-zsh |
| [anishathalye/dotfiles](https://github.com/anishathalye/dotfiles) | 759 / 2026-08-26 | Flat, `.install.conf.yaml`, Dotbot submodule | `./install` | `*_local` override files; CI runs install into a temp `HOME` | Submodules to keep in sync |
| [Siilwyn/my-dotfiles](https://github.com/Siilwyn/my-dotfiles) | 92 / 2026-12-06 | Bare repo over `$HOME` | `git init --bare`, or clone and `rsync` | Fine for a handful of files | No packages, scripts or tests |
| [durdn/cfg](https://github.com/durdn/cfg) | 360 / 2019-01-18 | Bare repo, by the author of the [Atlassian tutorial][atlassian] | `curl \| bash` | Nothing beyond the technique | Stale |
| [mitchellh/nixos-config](https://github.com/mitchellh/nixos-config) | 3,144 / 2026-12-11 | Flake: `machines/`, `users/`, `Makefile` | `make` | `make test` / `make switch` loop | Its README says it is not a turnkey example |
| [dustinlyons/nixos-config](https://github.com/dustinlyons/nixos-config) | 3,657 / 2026-12-10 | Flake: `hosts/`, `modules/`, `apps/`, `templates/` | Multi-step (Nix, flakes, template) | CI builds and lints the config | 232 files; far more than this setup needs |
| [yutkat/dotfiles](https://github.com/yutkat/dotfiles) | 1,006 / 2026-12-12 | Nix/home-manager, mise | Clone and edit (NixOS) | [CI that benchmarks shell startup](https://github.com/yutkat/dotfiles/blob/main/.github/workflows/benchmark.yml) | Linux-focused |

I found no popular, recently active bare-repo example; the two above are small or stale.

## 5. Proposed shape for this repo

```
dotfiles/
  .chezmoiroot
  Brewfile                      # includes vscode "..." lines
  files/                        # app-rewritten files, symlinked into place
    zed/settings.json
    vscode/settings.json
  home/
    .chezmoiscripts/            # macOS defaults, brew bundle
    dot_zshenv
    dot_config/zsh/dot_zprofile # new: brew shellenv
    dot_config/zsh/dot_zshrc
    dot_config/...
  .github/workflows/ci.yml
```

**Daily loop**

```sh
chezmoi edit --apply ~/.config/zsh/.zshrc   # or edit in the repo, then: chezmoi diff && chezmoi apply
chezmoi re-add                              # pull back in-place edits (never overwrites templates)
brew bundle add <name>                      # record a new package
chezmoi update                              # other machine: pull and apply
```

Sources: [daily operations][cm-daily], [re-add][cm-readd], [brew bundle][bundle].

**App-rewritten files.** chezmoi warns that changes a program makes are lost on the next apply and documents a [`modify_` template for VS Code settings][cm-extmod]. Simpler here (judgement): a `symlink_settings.json.tmpl` containing `{{ .chezmoi.workingTree }}/files/zed/settings.json`. Symlinks are first-class in chezmoi ([design FAQ][cm-design]). Not tested: whether Zed or VS Code replaces a symlink with a regular file on save. Check once with `ls -l` after changing a setting in the UI.

**New machine**

```sh
xcode-select --install
# install Homebrew, then:
eval "$(/opt/homebrew/bin/brew shellenv)"
brew install chezmoi
git clone https://github.com/<you>/dotfiles.git ~/dotfiles   # HTTPS: no SSH key yet
chezmoi init --source ~/dotfiles --apply
```

## 6. Best practices

### zsh structure

- Read order: `/etc/zshenv`, `$ZDOTDIR/.zshenv`, then for login shells `/etc/zprofile` and `.zprofile`, then for interactive shells `/etc/zshrc` and `.zshrc`, then `.zlogin`. Keep `.zshenv` minimal because every zsh reads it ([zsh manual][zsh-files]).
- On macOS, `/etc/zprofile` runs `path_helper` after `.zshenv` (local file), so set `PATH` in `.zprofile`.
- Put `eval "$(/opt/homebrew/bin/brew shellenv)"` there. It also adds Homebrew completions to `FPATH`, and must run before `compinit` ([Homebrew shell completion](https://docs.brew.sh/Shell-Completion)).
- XDG defaults are `~/.config`, `~/.local/share`, `~/.local/state`; history belongs in state ([XDG spec][xdg]).

### zsh startup speed

Re-measured later the same day, 5 warm runs: `zsh -i -c exit` and `zsh -l -i -c exit` take about 0.14 s, and `kubectl completion zsh` alone about 40 ms (about 290 ms on its first runs). The 338 ms below did not reproduce. Removing the `kubectl` line needs `brew shellenv` before `compinit`, because `/opt/homebrew/share/zsh/site-functions` is not on the current `fpath`.

Measured here, mean of 5 (local): `zsh -lic exit` 338 ms; `zsh -f -c exit` 7 ms; `kubectl completion zsh` 139 ms; `brew --prefix python` 29 ms; `starship init` 7 ms; `fnm env` 7 ms.

- [zsh-bench](https://github.com/romkatv/zsh-bench) says `zsh -lic exit` is meaningless as a measure of perceived latency. Use it only to spot expensive lines. zsh-bench's "imperceptible" thresholds are 50 ms first prompt, 150 ms first command, 10 ms command and 20 ms input lag. I did not run zsh-bench.
- Delete `source <(kubectl completion zsh)`: `_kubectl` is already in `/opt/homebrew/share/zsh/site-functions` (local), which `brew shellenv` puts on `FPATH`.
- Replace `$(brew --prefix python)` with `/opt/homebrew/opt/python/libexec/bin` (path exists locally).
- `compinit -C` skips the new-function check and the security check, so after adding completions delete the dump file ([zsh manual][zsh-comp]). Keeping `-C` is fine if you know this.
- Profile with `zmodload zsh/zprof` at the top and `zprof` at the bottom.
- [`zcompile`][zsh-zcompile] exists, but is not worth the upkeep here (judgement).

### Plugins

- You use two plugins from Homebrew plus a vendored oh-my-zsh git plugin. That needs no manager.
- `zsh-syntax-highlighting` must be sourced last ([install notes][zsh-hl]). Your `.zshrc` sources it before several later lines (local); move it to the very end.
- If the list grows, [antidote](https://github.com/mattmc3/antidote) (plain text plugin list) or [sheldon](https://github.com/rossmacarthur/sheldon). `zplug` is installed by the `Brewfile` but never loaded (local).
- Keeping the git plugin vendored is fine; [`.chezmoiexternal`][cm-ext] can fetch it instead if you want updates.

### Secrets

- Keep them out of the repo. Your untracked `~/.envrc` approach works; guard it: `[[ -r ~/.envrc ]] && source ~/.envrc`.
- When a secret must be in a managed file, use a [password-manager template function][cm-1p] or [age encryption][cm-age]. 1Password is already in your `Brewfile`.
- `gh auth login` stores the token in the system credential store and falls back to plain text ([source](https://github.com/cli/cli/blob/trunk/pkg/cmd/auth/login/login.go)). Never track `hosts.yml`.
- Do not enable chezmoi `autoPush` ([warning][cm-daily]).
- Scan history once and then in CI or pre-commit with [gitleaks](https://github.com/gitleaks/gitleaks). If something leaked, rotate it first, then see [GitHub's guide][gh-remove].

### Brewfile hygiene

- `brew bundle` also handles `mas`, `vscode`, `go`, `cargo`, `uv` and `npm` entries ([docs][bundle]). So drop `--no-vscode`, `vscode-extensions.txt` and the install loop.
- It upgrades outdated packages by default. In the apply script use `brew bundle --no-upgrade` and upgrade on purpose ([docs][bundle]).
- Curate by hand with `brew bundle add` / `remove`. `brew bundle dump --force` snapshots everything installed, including experiments ([docs][bundle]).
- `brew bundle cleanup` shows what is installed but not listed. Read the list before confirming; it uninstalls and also resets tap trust to what the file declares ([docs][bundle]).
- `brew bundle check` verifies a machine ([docs][bundle]). There is no lock file ([docs][bundle]).
- Prune language build dependencies and per-project tools that Homebrew pulled into the dump (judgement; e.g. `icu4c@76`, `python-setuptools`, `yyjson`).

### CI and testing

One macOS job is enough (judgement):

```yaml
# .github/workflows/ci.yml
on: [push]
jobs:
  test:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      - run: brew install chezmoi shellcheck
      - run: shellcheck home/.chezmoiscripts/*.sh
      - run: HOME="$RUNNER_TEMP/h" chezmoi --source "$PWD" --destination "$RUNNER_TEMP/h" apply --exclude=scripts
      - run: zsh -n home/dot_config/zsh/dot_zshrc home/dot_config/zsh/config/*.zsh
      - run: brew bundle list --file=Brewfile --all
```

I ran the `chezmoi ... apply --exclude=scripts` step locally into a temporary directory and it succeeded. I did not run the workflow itself, shellcheck or `brew bundle list`. The check for `.sh.tmpl` files would need `chezmoi execute-template` first. For a fuller test, see webpro's [weekly real install](https://github.com/webpro/dotfiles/blob/main/.github/workflows/dotfiles-installation.yml). Never run your `sudo pmset` script in CI without a guard.

## 7. Problems found in the current repo

From reading the files; the bootstrap was not run on a clean machine.

| # | Problem | Fix |
|---|---|---|
| 1 | The git config rewrites `https://github.com/` to SSH, and is applied before the `after_` package script. On a new Mac with no SSH key, HTTPS clones (including taps) would likely fail | Use `pushInsteadOf`, or drop the rewrite (there are also two competing GitHub rules) |
| 2 | `commit.gpgsign = true` with an SSH key that a new machine does not have: commits fail until the key exists | Document the step, or keep signing in an untracked include |
| 3 | The package script installs Homebrew and then calls `brew`, but the script's `PATH` is not updated | Add `eval "$(/opt/homebrew/bin/brew shellenv)"` |
| 4 | No managed `.zprofile` | Add it (section 6) |
| 5 | `.zshrc` sources `~/.envrc`, `~/.local/bin/env` and `~/.vite-plus/env` unconditionally | Guard each with `[[ -r ... ]]` |
| 6 | `/usr/local/opt/libpq/bin` is the Intel prefix and does not exist here | `/opt/homebrew/opt/libpq/bin` |
| 7 | `SHELL_SESSIONS_DISABLE=1` is set in `.zshrc`, but `/etc/zshrc` loads Terminal's session support before it (local) | Move it to `.zshenv` |
| 8 | fastfetch runs only when `TERM_PROGRAM` is empty, and Ghostty sets it to `ghostty` ([source](https://github.com/ghostty-org/ghostty/blob/main/src/termio/Exec.zig)) | Fix the condition or delete the block |
| 9 | `fpath` lists `zsh-completions`, which the `Brewfile` does not install | Add the formula or remove the path |
| 10 | One `mas` entry has `id: 0`, which is probably not installable | Remove it |
| 11 | `HISTFILE=~/.zhistory` and the completion cache under `~/.zsh/` ignore your XDG setup | Move to `$XDG_STATE_HOME` and `$XDG_CACHE_HOME` |
| 12 | The README clone command uses SSH | Use HTTPS for first install |

## 8. Not verified

- No bootstrap on a clean Mac or VM. Items 1, 2, 3 and 10 are reasoned from the files.
- Zed and VS Code behaviour with symlinked settings.
- Perceived shell latency (no zsh-bench run).
- Secrets: I only searched the history of `.config/gh/hosts.yml` for `oauth_token` (no match). No full history scan.
- Stars and dates are a snapshot. A recent push does not prove maintenance quality.
- Some pages were read through a summarising fetcher (dotfiles.github.io pages, two blog posts), so I do not quote them.
- I did not open every link in either index; I followed the ones relevant to macOS and zsh. Linux, Windows, Fish and editor-framework entries were skipped.
- chezmoi docs are cited from their source files on GitHub, not the rendered site.

[dgi]: https://dotfiles.github.io/
[dgi-src]: https://github.com/dotfiles/dotfiles.github.com
[dgi-util]: https://dotfiles.github.io/utilities/
[dgi-tut]: https://dotfiles.github.io/tutorials/
[dgi-insp]: https://dotfiles.github.io/inspiration/
[awesome]: https://github.com/webpro/awesome-dotfiles
[cm-compare]: https://github.com/twpayne/chezmoi/blob/master/assets/chezmoi.io/docs/comparison-table.md
[cm-design]: https://github.com/twpayne/chezmoi/blob/master/assets/chezmoi.io/docs/faq/design.md
[cm-daily]: https://github.com/twpayne/chezmoi/blob/master/assets/chezmoi.io/docs/user-guide/daily-operations.md
[cm-machines]: https://github.com/twpayne/chezmoi/blob/master/assets/chezmoi.io/docs/user-guide/manage-machine-to-machine-differences.md
[cm-readd]: https://github.com/twpayne/chezmoi/blob/master/assets/chezmoi.io/docs/reference/commands/re-add.md
[cm-extmod]: https://github.com/twpayne/chezmoi/blob/master/assets/chezmoi.io/docs/user-guide/manage-different-types-of-file.md
[cm-ext]: https://github.com/twpayne/chezmoi/blob/master/assets/chezmoi.io/docs/user-guide/include-files-from-elsewhere.md
[cm-age]: https://github.com/twpayne/chezmoi/blob/master/assets/chezmoi.io/docs/user-guide/encryption/age.md
[cm-1p]: https://github.com/twpayne/chezmoi/blob/master/assets/chezmoi.io/docs/user-guide/password-managers/1password.md
[stow]: https://git.savannah.gnu.org/cgit/stow.git/plain/doc/stow.texi
[yadm]: https://github.com/yadm-dev/yadm/blob/master/yadm.md
[atlassian]: https://www.atlassian.com/git/tutorials/dotfiles
[dotbot]: https://github.com/anishathalye/dotbot
[hm]: https://github.com/nix-community/home-manager
[nd]: https://github.com/nix-darwin/nix-darwin
[mise]: https://github.com/jdx/mise/blob/main/docs/dotfiles.md
[mise-boot]: https://github.com/jdx/mise/blob/main/docs/bootstrap.md
[bundle]: https://docs.brew.sh/Brew-Bundle-and-Brewfile
[zsh-files]: https://zsh.sourceforge.io/Doc/Release/Files.html
[zsh-comp]: https://zsh.sourceforge.io/Doc/Release/Completion-System.html
[zsh-zcompile]: https://zsh.sourceforge.io/Doc/Release/Shell-Builtin-Commands.html
[zsh-hl]: https://github.com/zsh-users/zsh-syntax-highlighting/blob/master/INSTALL.md
[xdg]: https://specifications.freedesktop.org/basedir/latest/
[gh-remove]: https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository
