<div align="center">
  <img src="docs/img/banner.svg" alt="~/dotfiles banner" width="100%" />

  [![GitHub repo](https://img.shields.io/badge/github-maxludden%2Fdotfiles-181717?logo=github)](https://github.com/maxludden/dotfiles)
  [![chezmoi](https://img.shields.io/badge/managed%20with-chezmoi-4B91E2)](https://www.chezmoi.io)
  [![1Password](https://img.shields.io/badge/secrets-1Password-0094F5?logo=1password&logoColor=white)](https://developer.1password.com/docs/cli/)
  [![Platforms](https://img.shields.io/badge/platforms-macOS%20%7C%20WSL2%20Ubuntu%20%7C%20Windows%2011-555)](#)
  [![zsh](https://img.shields.io/badge/shell-zsh-F15A24?logo=zsh&logoColor=white)](https://www.zsh.org)
  [![uv](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/astral-sh/uv/main/assets/badge/v0.json)](https://github.com/astral-sh/uv)
</div>

# dotfiles

My development environment for every machine I use, managed by [chezmoi](https://www.chezmoi.io).
It replaces the old `setup.sh` bootstrap script and the separate `zsh-config` repo (whose history
lives on here under `dot_config/dot_zsh/`).

- **zsh** reads its config from `~/.config/.zsh` (`ZDOTDIR`, set in `~/.zshenv`).
- **Secrets** stay in 1Password and are read on demand with `op`; none are stored in this repo.
- **Machine differences** (macOS, WSL2, Windows) are handled by templates and `.chezmoiignore`.

> **Status:** migration in progress. Phases 0–4, 6 and 9 (repo layout, chezmoi config, bootstrap,
> packages, app configs, secrets, weekly sync, CI) are done. Windows support and the cutover follow.

## Installation

On a new machine:

Where each step runs:

- **macOS:** everything runs in Terminal.
- **Windows 11 + WSL2:** step 1 runs in Windows (the 1Password app and an administrator
  PowerShell). Step 2 runs **inside your WSL Ubuntu terminal**, not PowerShell.

1. Install [1Password](https://1password.com/downloads) and sign in. In **Settings → Developer**,
   turn on **Integrate with 1Password CLI** and **Use the SSH agent** (your GitHub SSH key lives
   in 1Password).
   - **Windows (for WSL):** in an **administrator PowerShell**, install the CLI and stop Windows'
     own SSH agent, which blocks 1Password's:

     ```powershell
     winget install AgileBits.1Password.CLI
     Stop-Service ssh-agent; Set-Service ssh-agent -StartupType Disabled
     ```

     Then turn **Use the SSH agent** off and on in 1Password once.
   - Your GitHub SSH key must be on GitHub as an **Authentication** key
     ([github.com/settings/keys](https://github.com/settings/keys)), not only a Signing key.
2. In Terminal (macOS) or your WSL Ubuntu terminal (Windows), run the public
   [bootstrap](https://github.com/maxludden/bootstrap) script:

   ```sh
   bash -c "$(curl -fsSL https://raw.githubusercontent.com/maxludden/bootstrap/main/bootstrap.sh)"
   ```

   It installs the build tools, Homebrew, gum, chezmoi and the 1Password and GitHub CLIs. It then
   points git at the 1Password SSH agent and runs `chezmoi init --apply` on this private repo.
   chezmoi asks a few questions once (name, git email, personal or work machine, a couple of setup
   options) and remembers the answers in `~/.config/chezmoi/chezmoi.toml`.

### Moving an existing machine over

On a machine that already runs the old `setup.sh` / zsh-config setup, look before applying:

1. Retire the old repo inside the config folder, so nothing pulls it any more:
   `mv ~/.config/.zsh/.git ~/.config/.zsh-config.git.bak`
2. Check for a `~/.gitconfig`: its settings override `~/.config/git/config` (signing, editor,
   name). Run `git config --global --list --show-origin`, move anything you want to keep into
   this repo's `dot_config/git/config.tmpl`, then rename `~/.gitconfig`.
3. `chezmoi init git@github.com:maxludden/dotfiles.git` and answer the questions.
4. `chezmoi diff`. On maxbook (checked 2026-12-21) expect only: new `34-secrets.zsh`,
   `95-dotsync.zsh`, `~/.config/git/config` and `allowed_signers`, `~/.local/bin/dotsync` and the
   launchd job; a changed `35-1password.zsh`; and `95-zsync.zsh` removed (listed in
   `.chezmoiremove`). Every other file already matches.
5. `chezmoi apply`, which also runs the install scripts (brew bundle, uv tools, weekly schedule).
6. `exec zsh`, then `dotsync` should report "in step".

## Usage

| Task | Command |
| --- | --- |
| Preview what would change | `chezmoi diff` |
| Apply the repo to this machine | `chezmoi apply` |
| Pull from GitHub and apply | `chezmoi update` (or `dotsync`) |
| Check the weekly sync | `dotsync` (report), `dotsync --check` (problems only) |
| Edit a managed file | `chezmoi edit ~/.config/.zsh/10-aliases.zsh` |
| Save a file you changed in place | `chezmoi re-add ~/.config/.zsh/p10k.zsh` |
| Push your committed changes | `chezmoi git push` |
| Re-answer the setup questions | `chezmoi init --prompt` |
| Load secrets from 1Password | `secrets load` (see [Secrets](#secrets)) |

Changes made with `chezmoi edit`, `add` or `re-add` are committed automatically; pushing is manual
so nothing reaches GitHub unreviewed.

### Layout

```text
.chezmoi.toml.tmpl     per-machine config: prompts, platform facts, 1Password mode
.chezmoiignore         what each OS skips
.chezmoiremove         old files chezmoi deletes (zsync)
dot_zshenv             -> ~/.zshenv  (sets ZDOTDIR)
dot_config/dot_zsh/    -> ~/.config/.zsh  (zsh snippets, aliases, p10k config)
dot_config/git/        -> ~/.config/git   (SSH commit signing via 1Password)
dot_config/{atuin,zed,markdownlint,.prettier,.cspell}/   tool configs
.chezmoidata/packages.yaml   brew, apt and uv tool lists
.chezmoidata/secrets.yaml    1Password references for `secrets` (never values)
.chezmoiscripts/       install scripts chezmoi runs (packages, folders, uv tools, login shell)
.chezmoitemplates/ui.sh      shared gum/ANSI output for those scripts
dot_local/bin/dotsync  -> ~/.local/bin/dotsync  (the weekly sync)
private_Library/LaunchAgents/, dot_config/systemd/user/   its macOS / Linux schedules
```

### Weekly sync

Every Monday at 10:00, `dotsync --scheduled` pulls this repo and applies it: launchd runs it
on macOS, and a systemd user timer on Linux and WSL. If the machine was off or asleep, it runs at
the next start. Where WSL has no systemd, your shell catches up instead: it syncs in the background
when the last sync is more than 8 days old.

It is careful by design:

- It only fast-forwards. Uncommitted changes or unpushed commits in the source repo stop the pull.
- A managed file you edited in place is never overwritten. Keep yours with `chezmoi re-add`, or
  take the repo's with `chezmoi apply <file>`.
- Install scripts (packages, sudo) never run unattended. When the package list changes, run
  `chezmoi apply` yourself.
- It reaches GitHub over HTTPS with `gh`'s token, so 1Password never prompts while you're away.

At most once a week, the first prompt of a shell tells you about anything stuck for more than
7 days (on macOS you also get a notification). Run `dotsync` for the full report.

### Secrets

No secret is stored in this repo or written to disk. `.chezmoidata/secrets.yaml` maps
environment variable names to 1Password references (`op://vault/item/field`), and the
`secrets` command reads them only when you ask:

| Command | What it does |
| --- | --- |
| `secrets` | List each secret and whether this shell has it loaded |
| `secrets load [NAME...]` | Export them into this shell (all when no name is given) |
| `secrets run NAME... -- CMD` | Run one command with them set; they vanish afterwards |
| `secrets unload [NAME...]` | Remove them from this shell |

To add one, copy its reference in 1Password (field menu → **Copy Secret Reference**), add a
line to `secrets.yaml`, and run `chezmoi apply`. `uv publish` fetches the PyPI token the same
way by itself. On macOS, `op` first tries the service-account token kept in the login Keychain
(no prompt) and falls back to the 1Password app (Touch ID) for vaults the service account can't
see, such as Personal. This replaces the old `op-secrets.zsh` and `~/.config/op/secrets.env`.

### Tests

Before every `git push` from your machine, `.github/hooks/pre-push` runs the tests (about 5
seconds) and stops the push if one fails. They apply the repo to a throwaway home, shellcheck
every install script as rendered for this OS, syntax-check each zsh file, start an interactive
zsh, and run the weekly sync against a local stand-in for GitHub. Skip them once with
`git push --no-verify`. chezmoi turns the hook on (`core.hooksPath`) the first time it runs its
scripts; `shellcheck` comes with the package list.

GitHub Actions doesn't run on this private repo for free, so `.github/workflows/test.yml` (the
same tests on Ubuntu, plus macOS if ticked) only runs when you start it from **Actions → test →
Run workflow**.

### Adding a package

Add it to `.chezmoidata/packages.yaml` and run `chezmoi apply`. The install script re-runs
only when that file changes, and `brew bundle` installs just what is missing.

<div align="center">
  <a href="https://github.com/maxludden/maxludden" style="text-decoration:none; color:inherit;">
    <p>Designed by Max Ludden</p>
  </a>
  <br />
  <a href="https://github.com/maxludden/maxludden" style="text-decoration:none; color:inherit;">
    <img src="docs/img/maxlogo.svg" alt="Max Ludden's Logo" width="20%" />
  </a>
</div>
