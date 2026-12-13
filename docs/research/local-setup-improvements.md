# Local setup: improvements

Researched 2026-12-13 on macOS 27.2, arm64, Homebrew 7.0.21. Read-only inspection; nothing was changed. Dotfile managers, CI and bootstrap are covered in [dotfiles-approaches.md](dotfiles-approaches.md) and not repeated here.

Item 1 was fixed on 2026-12-13. Items 2 to 11 were applied the same day, except that Kap and Magnet stay (both in recent use) and Homebrew `vite-plus` was not added (it depends on Homebrew `node`).

Ranked by value against effort.

| # | Change | Value | Effort |
|---|---|---|---|
| 1 | Give `/etc/pam.d/sudo` back to root | Critical | 2 min |
| 2 | Stop running fastfetch in every shell | High | 1 min |
| 3 | Turn on fzf shell integration | High | 2 min |
| 4 | Stop git and less doing risky things | High | 2 min |
| 5 | Ask before agents run commands | High | 5 min |
| 6 | Remove disabled and unused Homebrew entries | High | 10 min |
| 7 | One Node manager instead of two, plus Homebrew copies | High | 30 min |
| 8 | Remove overlapping apps | Medium | 20 min |
| 9 | Put uv in the Brewfile, drop pipx and extra Python | Medium | 5 min |
| 10 | Fix broken or dead config lines | Medium | 20 min |
| 11 | Color production kube contexts red | Medium | 2 min |
| 12 | Verify signed commits locally; optionally move the key to 1Password | Low to medium | 10 min |

## 1. `/etc/pam.d/sudo` is writable by your user

**What.** The file that controls `sudo` authentication is owned by your user, mode 0600. It should be `root:wheel`, 0444.

- `stat -f '%Su:%Sg %Sp %N' /etc/pam.d/sudo` shows your user, `staff`, `-rw-------`.
- `diff /etc/pam.d/sudo.mole-backup /etc/pam.d/sudo` shows one added line: `auth sufficient pam_tid.so`. Nothing else was altered.
- There is no `/etc/pam.d/sudo_local`.

**Why.** Any process running as you (an npm postinstall script, a coding agent, any app) can rewrite the file and get root without a password. Older versions of Mole's `touchid` command caused exactly this by using `sudo mv`; the fix commit calls it a local privilege escalation ([tw93/Mole 6a2ed5ca](https://github.com/tw93/Mole/commit/6a2ed5ca), 2026-05-15). The installed 1.76.0 uses `install -o root -g wheel`, but it did not repair your file. Apple's PAM reads the policy with a plain `fopen`; a search of [openpam_configure.c](https://github.com/apple-oss-distributions/OpenPAM/blob/main/openpam/lib/openpam_configure.c) found no ownership check.

**Change.** `sudo_local` is the Apple file that survives updates ([Apple](https://support.apple.com/en-us/109030), `/etc/pam.d/sudo_local.template`).

```sh
sudo -s                 # keep this root shell open until the test passes
cd /etc/pam.d
sed 's/^#auth/auth/' sudo_local.template > sudo_local
chown root:wheel sudo_local && chmod 444 sudo_local
install -m 444 -o root -g wheel sudo.mole-backup sudo
# in a second tab: sudo -k; sudo -v   (expect a Touch ID prompt)
```

To cover a new Mac, add to `home/.chezmoiscripts/run_once_before_00-setup-mac.sh`:

```sh
[ -f /etc/pam.d/sudo_local ] ||
  sed 's/^#auth/auth/' /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local >/dev/null
```

**Risk.** A broken PAM file locks you out of `sudo`; the open root shell is the way back. Editing the run-once script makes chezmoi run all of it again. If the Mac is centrally managed, check policy and report the exposure to whoever manages it.

## 2. Every new terminal runs fastfetch and calls ipinfo.io

**What.** `.zshrc` runs `fastfetch` with a `publicip` module.

**Why.**
- `zsh -ic exit` took 0.23-0.28 s with it and 0.08-0.10 s without (three runs each, `/usr/bin/time -p`).
- The module sends a request to `ipinfo.io` on port 80, unencrypted ([publicip.c](https://github.com/fastfetch-cli/fastfetch/blob/dev/src/detection/publicip/publicip.c)).
- Public and local IPs are printed in each new window, including during screen sharing.

**Change.** Delete the `if ... fastfetch ... fi` block in `home/dot_config/zsh/dot_zshrc`; run `fastfetch` by hand when wanted. To keep the banner, delete only the `publicip` and `localip` modules in `fastfetch/config.jsonc`.

**Risk.** None.

## 3. fzf is installed but not connected to zsh

**What.** `bindkey` shows `^R` as plain incremental search, `^T` as `self-insert` and Alt-C as undefined. Nothing in the repo calls `fzf --zsh`.

**Why.** One line gives fuzzy history (Ctrl-R), file insert (Ctrl-T), directory jump (Alt-C) and `**<Tab>` completion ([fzf README](https://github.com/junegunn/fzf#setting-up-shell-integration), `man fzf`). This also removes most of the reason to add atuin or zoxide.

**Change.**
- In `dot_zshrc`, after `source $ZDOTDIR/config/bindings.zsh`, add `source <(fzf --zsh)`.
- In `bindings.zsh`, delete `bindkey "^r" history-incremental-search-backward`.
- While there, add `bindkey '^?' backward-delete-char`: in vi insert mode the default Backspace will not delete past the point where insert mode started (`man zshzle`, `vi-backward-delete-char`).

**Risk.** Low. If Alt-C types a character instead, set `macos-option-as-alt = true` in Ghostty; the default depends on the keyboard layout (`ghostty +show-config --default --docs`).

## 4. Two one-line safety fixes

**a. `help.autocorrect = 1` runs the guessed command immediately** (`man git-config`: `1`, `true` and `immediate` mean the same). A typo can run a command you did not type.
Change in `git/config.tmpl`: `autocorrect = prompt`. Risk: one extra keypress.

**b. `LESS` contains `-r`** (`variables.zsh`), which passes every control sequence from a file or log to the terminal. `man less`: "USE OF THE -r OPTION IS NOT RECOMMENDED".
Change: `export LESS="-+e -+f -R -+c -X -M -S"`. `-R` still keeps color and hyperlinks. Risk: output that relied on other escape sequences shows them as text.

## 5. Agents can run commands without asking

**What.**
- Zed: `agent.tool_permissions.default` is `"allow"`. The default is `"confirm"` ([settings reference](https://zed.dev/docs/reference/all-settings)).
- VS Code: `"chat.tools.terminal.autoApprove": { "pnpm": true }`.

**Why.** Under `allow`, only your own deny/confirm patterns, a few built-in blocks on recursive deletion and Zed's settings paths still stop a command ([Zed tool permissions](https://zed.dev/docs/ai/tool-permissions)). In VS Code a plain prefix matches any arguments, so `pnpm dlx <anything>` runs unprompted ([approvals](https://code.visualstudio.com/docs/agents/run/approvals)). `package.json` scripts are already auto-approved by default in VS Code, so the rule adds little.

**Change.**
- Zed: keep the global default and add `"tools": { "terminal": { "default": "confirm" } }` under `tool_permissions`.
- VS Code: delete the `chat.tools.terminal.autoApprove` block.

**Risk.** More prompts. Not verified: whether Zed's permissions apply to the external `claude-acp` agent.

## 6. Disabled and unused Homebrew entries

**What and why.**

| Entry | Evidence | Note |
|---|---|---|
| `brew "icu4c@76"` | `brew info`: disabled 2026-03-29 | `brew uses --installed icu4c@76` is empty |
| `cask "gstreamer-runtime"` | `brew info --cask`: disabled 2026-09-01, fails Gatekeeper | Could not verify whether any app of yours needs it |
| taps `ariga/tap`, `auth0/auth0-cli`, `bufbuild/buf`, `samwho/spacer`, `steipete/tap`, `tw93/tap` | `brew list --full-name` shows nothing installed from them; the local work Brewfile does not mention them | `buf`, `spacer` and `mole` come from homebrew/core |
| tap `domt4/autoupdate` | No autoupdate LaunchAgent exists; Homebrew refuses to load it as untrusted | Dead |

A disabled package cannot be installed ([Homebrew policy](https://docs.brew.sh/Deprecating-Disabling-and-Removing)), so `brew bundle` in your `set -e` script is likely to fail on a new Mac. I did not test a clean install.

**Change.** Delete those lines, then `brew uninstall icu4c@76`, `brew uninstall --cask gstreamer-runtime` and `brew untap <tap>`.

Two related facts: `chezmoi status` shows the packages script still pending, and `brew bundle cleanup` currently stops on an untrusted tap (`hashicorp/tap`). I expect `chezmoi apply` to record the `trusted: true` entries; not tested.

**Risk.** Low.

## 7. Five Node-related installs, one of them in use

**What.** `node`, `npm`, `pnpm` and `bun` all resolve to `~/.vite-plus/bin` (`whence -a node pnpm bun`). Behind it sit fnm, and Homebrew `node`, `pnpm` and `bun`. Vite+ itself is not in the Brewfile.

**Why.**
- `vp env doctor node` reports Node in "managed mode" and warns "fnm detected". So `fnm env --use-on-cd` in `.zshrc` does nothing for `node`.
- Vite+ reads `.node-version` and `.nvmrc` and documents this migration ([vp env](https://viteplus.dev/guide/env)).
- Disk: fnm 5.1 GB (25 versions, several end-of-life), Vite+ 8.1 GB (`du -sh`).
- Installed Vite+ is 0.3.1; Homebrew has 1.7.0 (`brew info vite-plus`).

**Change** (keep what already runs):
- Brewfile: add `brew "vite-plus"`; remove `brew "fnm"`, `brew "node"`, `brew "pnpm"`, `brew "oven-sh/bun/bun"` and `tap "oven-sh/bun"`.
- `dot_zshrc`: remove the `fnm env` line.
- Remove the script-installed Vite+, run `vp env setup`, then delete `~/.local/share/fnm`.

If you prefer fnm, run `vp env off` instead and uninstall Vite+.

**Risk.** Medium. Global npm packages installed under fnm disappear; list them first. Check project scripts and CI helpers for `fnm`. Vite+ 0.3 to 1.x may change behavior; I did not read its changelog.

## 8. Overlapping apps

| Remove | Keep | Why |
|---|---|---|
| `libracoder/kiri/kiri` (or Docker Desktop) | One container runtime | `docker` points to Docker Desktop. Kiri is not on `PATH`: its installer wrote to `~/.zshrc` and `~/.zprofile`, which zsh ignores because `ZDOTDIR` is set |
| `kap` | macOS screen recording (Shift-Cmd-5) | Last release 2022-10, last push 2024-11 ([wulkano/Kap](https://github.com/wulkano/Kap)); not deprecated in Homebrew |
| `mas "Magnet"` | [Raycast window management](https://manual.raycast.com/window-management) | Already installed; halves, thirds, quarters and custom hotkeys |
| Two of `mole`, `appcleaner`, `onyx`, `wiper` | One cleanup tool | Four tools for one job; several need admin rights (see item 1) |

Worth a decision, no recommendation: three non-Safari browsers (Dia, Ardia, Chrome); VS Code and Zed; `tunnelblick` when another VPN client is installed outside Homebrew; `php` and `libpq` (nothing depends on `php`, `libpq` is used only by it, and `postgresql@17` already provides `psql`); `postgresql@17` and `redis` running at every login although containers are available (`brew services list`).

**Risk.** Export Kiri or Docker volumes you need before removing either.

## 9. Python tooling

**What.** `uv` lives in `~/.local/bin` and is not in the Brewfile. `pipx` manages one package (`pipx list`). `python@3.13` and `python-setuptools` have no dependents (`brew uses --installed`).

**Change.** Add `brew "uv"`; remove `pipx`, `python@3.13`, `python-setuptools`. Reinstall the one pipx package with `uv tool install` ([uv tools](https://docs.astral.sh/uv/guides/tools/)). Delete the standalone `uv` and `uvx` so the Homebrew copy wins.

**Risk.** Low. A virtualenv built on Homebrew 3.13 must be recreated.

## 10. Broken or dead lines

| File | Problem (evidence) | Change |
|---|---|---|
| `git/config.tmpl` | `filter "lfs"` has `required = true` but `git-lfs` is not installed, so LFS checkouts fail | Add `brew "git-lfs"`, or delete the block |
| `git/config.tmpl` | `diff "json"` and `diff "word"` need a `diff=` attribute that no global file sets; `docx2txt` is missing | Delete both |
| `git/config.tmpl` | `compactionHeuristic` is not in `man git-config`; `indentHeuristic` is on by default; `credential.helper` repeats Homebrew's system config (`git config --show-origin`); `color.diff-highlight` is unused with delta | Delete |
| `git/config.tmpl` | delta's recommended `interactive.diffFilter` is missing, so `git add -p` is unhighlighted ([delta](https://dandavison.github.io/delta/get-started.html)) | Add `[interactive] diffFilter = delta --color-only` |
| `Brewfile` | `golangci-lint` is installed by brew and by `go install`; `~/go/bin` shadows brew. Upstream does not guarantee `go install` ([install docs](https://golangci-lint.run/docs/welcome/install/local/)) | Delete the `go ".../cmd/golangci-lint"` line and `~/go/bin/golangci-lint`. VS Code's `golangci-lint-v2` is a separate file |
| VS Code `settings.json` | `"*.yml": "dockercompose"` treats every `.yml` file as Compose | Use `"**/*compose*.yml": "dockercompose"` |
| `Brewfile` VS Code list | `shardulm94.trailing-spaces` duplicates the built-in `files.trimTrailingWhitespace`; Nord theme while the theme is Catppuccin | Remove both; set the built-in option |
| `ghostty/config` | `font-family-italic = "Cartograph CF Italic"` is not available (`ghostty +list-fonts`) | Delete the line |
| `zed/settings.json` | `buf beta lsp` is superseded (`buf lsp --help` names `buf lsp serve`); `mastra-docs` is disabled | `"arguments": ["lsp", "serve"]`; delete `mastra-docs` |
| `completions.zsh` | `compinit -C` skips the check for new completions (`man zshcompsys`) | Drop `-C` (startup cost not measured) |
| `~/.zshrc`, `~/.zprofile` | Never read because of `ZDOTDIR`; installers keep writing there | Delete after item 8 |
| `terraform` | `tfenv list` says no versions are installed | `tfenv install <version>`, or remove `tfenv` if unused. tfenv is still maintained (push 2026-07); switching to mise is not worth it |

**Risk.** Low. The `.yml` pattern may need widening for Compose files with other names.

## 11. Make production clusters visible in the prompt

**What.** starship shows the kube context in one style for every cluster.

**Change** in `starship.toml`, adjusting the pattern to your naming ([starship kubernetes](https://starship.rs/config/#kubernetes)):

```toml
[[kubernetes.contexts]]
context_pattern = ".*prod.*"
style = "bold red"
```

**Risk.** None. The pattern must match the whole context name.

## 12. Commit signing

**What.** Signing uses a key file, and `gpg.ssh.allowedSignersFile` is unset, so Git cannot verify your own signatures locally (`man git-config`).

**Change.** Add `allowedSignersFile = ~/.config/git/allowed_signers` under `[gpg "ssh"]` and put one line in that file: `<your git email> <contents of the .pub file>`.

Optional: keep the key in 1Password and set `gpg.ssh.program = /Applications/1Password.app/Contents/MacOS/op-ssh-sign` ([1Password](https://www.1password.dev/ssh/git-commit-signing/)). The private key then needs no file on disk. Your shell currently uses the macOS launchd SSH agent.

**Risk.** With 1Password, unattended commits (agents, scripts) wait for approval or fail while it is locked. I did not check whether the current key has a passphrase.

## Checked and fine

FileVault, System Integrity Protection, Gatekeeper and the firewall are on, and the screen locks immediately (`fdesetup`, `csrutil`, `spctl`, `socketfilterfw`, `sysadminctl`). No Intel-only apps were found in `/Applications`. The Ghostty config validates. Starship modules take under 10 ms here. The ripgrep config needs no change. Both `gh` extensions are installed. No new CLIs or a zsh plugin manager are recommended.

## Not verified

- Secret files were not opened, so SSH client config, key passphrases, cloud credentials and `~/.envrc` are unreviewed.
- The work Brewfile was only searched for the names in items 6 and 7.
- Full `brew bundle cleanup` drift, because of the untrusted tap.
- Whether any VS Code extension is abandoned on the Marketplace.
- App usage: items in section 8 are based on overlap, not on how often you open them.
