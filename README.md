# Dotfiles

Shared interactive Zsh configuration for Ubuntu and Ubuntu on WSL. It uses Oh My Zsh with the `robbyrussell` theme, the bundled Git plugin, `zsh-autosuggestions`, and `zsh-syntax-highlighting`. The shared shortcuts include a Git command guide, alias expansion on stderr, and a Ctrl+L binding that clears the screen and scrollback.

## Setup

With a local checkout, run the following from its root as your regular user. The installer requires Bash, uses `sudo` and `apt-get` if Git or Zsh is missing, and needs access to GitHub to download missing Oh My Zsh components. Changing the login shell with `chsh` may prompt for your password.

```sh
./install.sh
./install.sh doctor
```

Open a new terminal after installation. From the checkout, run `shortcuts` to see the command guide and `gst -sb` to show the repository's short Git status.

The shared prompt hook currently calls `wslpath` on every prompt. On native Ubuntu, it can report a missing command. To disable that hook on that machine, add this line to `~/.zshrc.local`:

```zsh
precmd_functions=(${precmd_functions:#keep_current_path})
```

## Installation and diagnostics

- `./install.sh` installs missing components, links `~/.zshrc` to `zsh/.zshrc` in the checkout, and sets Zsh as the login shell when needed. Keep the checkout in place so the link continues to resolve.
- Before replacing an existing file or symlink, the installer copies it to a unique `.zshrc-backup.*` directory under your home directory and prints the backup path. Rerunning the installer reuses detected dependencies and plugins and leaves a correct symlink in place.
- `./install.sh doctor` and `./doctor.sh` run the same checks for Git, Zsh, the login shell, Oh My Zsh, plugins, the symlink, and whether a fresh interactive Zsh loads `shortcuts` and `gst`. A failed check produces a nonzero exit status.

## Repository layout

| Path | Purpose |
| --- | --- |
| `install.sh` | Installs the shell setup and accepts the `doctor` command. |
| `doctor.sh` | Runs diagnostics and reports the summary. |
| `zsh/.zshrc` | Loads Oh My Zsh, shared shortcuts, and optional local settings. It also loads NVM if present. |
| `zsh/shortcuts.zsh` | Defines shared aliases, the `shortcuts` guide, and key bindings. |
| `zsh/doctor.sh` | Defines the Zsh checks used by the root diagnostic script. |
| `AGENTS.md` | Records repository conventions and validation steps. |

## Docker shortcuts

The aliases use the Docker CLI and its `docker compose` subcommand. Run `shortcuts` to see the Docker and Docker Compose commands in your terminal.

| Alias | Command | Purpose |
| --- | --- | --- |
| `dps` | `docker ps` | List running containers. |
| `dpsa` | `docker ps -a` | List all containers. |
| `dstop` | `docker stop` | Stop the specified containers. |
| `dstopall` | `docker ps -q \| xargs -r docker stop` | Stop all running containers. |
| `dstats` | `docker stats` | Show live container resource usage. |
| `dcls` | `docker compose ls` | List running Compose projects. |
| `dcup` | `docker compose up -d` | Start services in the background. |
| `dcstop` | `docker compose stop` | Stop services. |
| `dcdown` | `docker compose down` | Stop services and remove project containers and networks. |
| `dcl` | `docker compose logs` | Show service logs. |
| `dclf` | `docker compose logs -f` | Follow service logs. |
| `dcupf` | `docker compose up -d && docker compose logs -f` | Start services in the background and follow their logs after startup succeeds. |

The Oh My Zsh Docker plugins are disabled in this setup. If you enable them, shared aliases take precedence because they load after the plugins. For example, the Docker plugin uses `dcls` for `docker container ls`, and the Docker Compose plugin defines `dcup` without `-d`.

## Extending the setup

Add shared Zsh settings to `zsh/.zshrc` and shared shortcuts to `zsh/shortcuts.zsh`. Put machine-specific settings in `~/.zshrc.local`, which is sourced last. For a new tool, create a top-level directory named for it and keep its configuration and scripts there. Wire installation or checks into the root entry points when needed.
