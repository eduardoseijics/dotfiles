# Dotfiles

Shared interactive Zsh configuration for Ubuntu and Ubuntu on WSL.

## Installation and diagnostics

From the checkout root, run as your regular user:

```sh
./install.sh
./install.sh doctor
```

Open a new terminal. Run `shortcuts` to check that the guide loads.

The Bash installer uses `sudo apt-get` if Git or Zsh is missing and needs GitHub access to download missing Oh My Zsh components. It backs up an existing `~/.zshrc` before replacing it and prints the backup path. Keep the checkout in place so the symlink from `~/.zshrc` to `zsh/.zshrc` keeps working. Reruns leave a correct symlink in place. If the installer needs to change your login shell, `chsh` may prompt for your password.

`./doctor.sh` runs the same checks as `./install.sh doctor`, including Zsh syntax and shortcut behavior in a fresh shell.

## Shortcut guide

```zsh
shortcuts             # Show the full guide
shortcuts -v docker   # Show Docker and Docker Compose commands and descriptions
shortcuts -v dcup     # Show the command and details for dcup
shortcuts git docker  # Show the Git and Docker categories
```

Run `shortcuts --help` for syntax, options, and categories. Press Tab to complete options, categories, and alias names.

## Docker shortcuts

- Run `dpss` from any directory to list running containers with their names, Compose services, Compose projects, status, and ports. Compose fields are blank for containers created outside Compose.
- `dpss -a` includes stopped containers.
- `dpss --filter name=docs` filters containers by name.
- `dexec <container> sh` opens an interactive shell in a running container. Replace `<container>` with its name or ID.

## Ubuntu and WSL

The prompt hook uses WSL's `wslpath` to report the current directory to the terminal. On native Ubuntu, disable the hook in `~/.zshrc.local`:

```zsh
precmd_functions=(${precmd_functions:#keep_current_path})
```

## Repository layout

| Path | Purpose |
| --- | --- |
| `install.sh`, `doctor.sh` | Installation and diagnostics entry points |
| `zsh/.zshrc` | Loads Oh My Zsh, optional NVM, shared Zsh files, and local settings |
| `zsh/aliases.zsh`, `zsh/shortcuts.zsh` | Shared aliases, the shortcut guide, and completion |
| `zsh/hooks.zsh`, `zsh/keybindings.zsh` | Prompt hooks, alias tracing, and key bindings |
| `zsh/doctor.sh`, `zsh/check-shortcuts.zsh` | Zsh diagnostics and shortcut checks |
| `AGENTS.md` | Repository conventions and validation steps |

## Extending the setup

Add shared aliases to `zsh/aliases.zsh` and guide entries to `zsh/shortcuts.zsh`. The Oh My Zsh Docker plugins are disabled by default. If enabled, shared aliases such as `dcls` and `dcup` take precedence.

Put machine-specific settings in `~/.zshrc.local`, which is sourced last. Keep each new tool's files in its own top-level directory and wire installation or checks into the root entry points as needed.
