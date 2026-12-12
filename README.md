# Dotfiles

Shared interactive Zsh configuration for Ubuntu and Ubuntu on WSL. It uses Oh My Zsh with the `robbyrussell` theme, the bundled Git plugin, `zsh-autosuggestions`, and `zsh-syntax-highlighting`. The shared shortcuts include a categorized shortcut guide, alias expansion on stderr, and a Ctrl+L binding that clears the screen and scrollback.

## Setup

With a local checkout, run the following from its root as your regular user. The installer requires Bash, uses `sudo` and `apt-get` if Git or Zsh is missing, and needs access to GitHub to download missing Oh My Zsh components. Changing the login shell with `chsh` may prompt for your password.

```sh
./install.sh
./install.sh doctor
```

Open a new terminal after installation. From the checkout, run `shortcuts` to see the command guide and `gst -sb` to show the repository's short Git status.

The shared prompt hook calls WSL's `wslpath` on every prompt. On native Linux or macOS, disable the hook by adding this line to `~/.zshrc.local`:

```zsh
precmd_functions=(${precmd_functions:#keep_current_path})
```

## Installation and diagnostics

- `./install.sh` installs missing components, links `~/.zshrc` to `zsh/.zshrc` in the checkout, and sets Zsh as the login shell when needed. Keep the checkout in place so the link continues to resolve.
- Before replacing an existing file or symlink, the installer copies it to a unique `.zshrc-backup.*` directory under your home directory and prints the backup path. Rerunning the installer reuses detected dependencies and plugins and leaves a correct symlink in place.
- Run `./install.sh doctor` or `./doctor.sh` from the checkout. Both check Git, Zsh, the login shell, Oh My Zsh, plugins, and the symlink. They run `zsh -n` on the repository's Zsh files and verify the shortcut guide, error handling, and completion candidates in a fresh interactive Zsh session. A failed check produces a nonzero exit status.

## Repository layout

| Path | Purpose |
| --- | --- |
| `install.sh` | Installs the shell setup and accepts the `doctor` command. |
| `doctor.sh` | Runs diagnostics and reports the summary. |
| `zsh/.zshrc` | Loads Oh My Zsh, optional NVM, shared Zsh files, and local settings. |
| `zsh/aliases.zsh` | Defines custom Git, GitHub, Docker, and Docker Compose aliases. |
| `zsh/shortcuts.zsh` | Defines the `shortcuts` guide and its completion. |
| `zsh/hooks.zsh` | Registers alias tracing and the WSL prompt hook. |
| `zsh/keybindings.zsh` | Defines Zsh widgets and key bindings. |
| `zsh/doctor.sh` | Defines the Zsh checks used by the root diagnostic script. |
| `AGENTS.md` | Records repository conventions and validation steps. |

## Shortcut guide

Use `shortcuts [-v|--verbose] [--] [category ...]` to browse the guide or `shortcuts [-v|--verbose] [--] alias` to look up one alias. The categories are `git`, `docker`, and `terminal`.

```zsh
shortcuts                # Show all sections with category tags
shortcuts -v             # Show the full guide with commands
shortcuts -v docker      # Show Docker and Docker Compose shortcuts with commands
shortcuts dcup           # Show the description for dcup
shortcuts -v dcup        # Show the definition, description, category, and section
shortcuts git docker     # Show both Git and Docker categories
shortcuts -v -- docker   # End option parsing before the category
shortcuts --help         # Show syntax, options, categories, and examples
```

`--verbose` is equivalent to `-v`. The trailing forms `shortcuts dcup -v` and `shortcuts docker -v` also work before the end-of-options marker. After `--`, all arguments are treated as operands. Press Tab to complete options, categories, and alias names. The guide displays command definitions as text.

## Docker shortcuts

The aliases use the Docker CLI and its `docker compose` subcommand. Run `shortcuts docker` to see both sections in your terminal.

Run `dexec <container> sh` to open an interactive shell in a running container. Replace `<container>` with its name or ID.

The Oh My Zsh Docker plugins are disabled in this setup. If you enable them, names such as `dcls` and `dcup` can overlap. The custom aliases take precedence because they load after the plugins.

## Extending the setup

Add shared aliases to `zsh/aliases.zsh` and guide entries to `zsh/shortcuts.zsh`. Put machine-specific settings in `~/.zshrc.local`, which is sourced last. For a new tool, create a top-level directory named for it and keep its configuration and scripts there. Wire installation or checks into the root entry points when needed.
