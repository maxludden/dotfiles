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

> **Status:** migration in progress. Phases 0–2 (repo layout, chezmoi config, bootstrap,
> packages) are done. The weekly sync, Windows and CI follow in later phases.

## Installation

On a new machine:

1. Install [1Password](https://1password.com/downloads) and sign in. In **Settings → Developer**,
   turn on **Integrate with 1Password CLI** and **Use the SSH agent** (your GitHub SSH key lives
   in 1Password). On WSL, do this in the Windows app and run
   `winget install AgileBits.1Password.CLI` in Windows.
2. Run the public [bootstrap](https://github.com/maxludden/bootstrap) script:

   ```sh
   bash -c "$(curl -fsSL https://raw.githubusercontent.com/maxludden/bootstrap/main/bootstrap.sh)"
   ```

   It installs the build tools, Homebrew, gum, chezmoi and the 1Password and GitHub CLIs. It then
   points git at the 1Password SSH agent and runs `chezmoi init --apply` on this private repo.
   chezmoi asks a few questions once (name, git email, personal or work machine, a couple of setup
   options) and remembers the answers in `~/.config/chezmoi/chezmoi.toml`.

## Usage

| Task | Command |
| --- | --- |
| Preview what would change | `chezmoi diff` |
| Apply the repo to this machine | `chezmoi apply` |
| Pull from GitHub and apply | `chezmoi update` |
| Edit a managed file | `chezmoi edit ~/.config/.zsh/10-aliases.zsh` |
| Save a file you changed in place | `chezmoi re-add ~/.config/.zsh/p10k.zsh` |
| Push your committed changes | `chezmoi git push` |
| Re-answer the setup questions | `chezmoi init --prompt` |

Changes made with `chezmoi edit`, `add` or `re-add` are committed automatically; pushing is manual
so nothing reaches GitHub unreviewed.

### Layout

```text
.chezmoi.toml.tmpl     per-machine config: prompts, platform facts, 1Password mode
.chezmoiignore         what each OS skips
dot_zshenv             -> ~/.zshenv  (sets ZDOTDIR)
dot_config/dot_zsh/    -> ~/.config/.zsh  (zsh snippets, aliases, p10k config)
dot_config/git/        -> ~/.config/git   (SSH commit signing via 1Password)
dot_config/{atuin,zed,markdownlint,.prettier,.cspell}/   tool configs
.chezmoidata/packages.yaml   brew, apt and uv tool lists
.chezmoiscripts/       install scripts chezmoi runs (packages, folders, uv tools, login shell)
.chezmoitemplates/ui.sh      shared gum/ANSI output for those scripts
```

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
