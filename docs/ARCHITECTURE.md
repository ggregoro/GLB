# GLB Architecture

## Overview

GLB is a single `glb` dispatcher script that sources a set of focused
library modules from `lib/`, each responsible for one concern. There is no
separate build step or compiled binary — `glb` is meant to be run directly
(or via a symlink into `~/.local/bin/glb`, which `lib/completions.sh`
sets up).

```
GLB/
├── glb                  # dispatcher: parses the command, sources lib/*, dispatches
├── install.sh            # curl-install bootstrap script (clones GLB itself)
├── VERSION               # current GLB_VERSION, read by glb and embedded in exports
├── lib/                  # library modules (see below)
├── profiles/              # named profiles: packages.txt, extras.txt, dotfiles/, description.txt
├── completions/           # bash/zsh/fish completion scripts, installed by lib/completions.sh
├── snapshots/              # glb export output (machine-state snapshots), when present; git-ignored
├── tests/                  # bats test suite, one file per lib module + dispatcher.bats
└── docs/                   # this documentation, including docs/design/ for feature design docs
```

## The dispatcher (`glb`)

`glb` resolves its own real path (following the `~/.local/bin/glb` symlink
so `GLB_ROOT` is always the actual repo, not the symlink's directory),
reads `VERSION`, sources every `lib/*.sh` module, then dispatches on
`$1` (`help`, `version`, `info`, `install`, `remove`, `update`, `restore`,
`profiles`, `prompt`, `export`, `diff`, `repair`). Each case is a thin
wrapper calling into the relevant `lib/` function — the dispatcher itself
has no business logic beyond argument parsing (e.g. `restore`'s
`--dry-run`/`--undo`/`--from-snapshot <name>`/`--from-manifest <path>`
flags).

## The installer (`install.sh`)

A standalone bootstrap script, independent of everything above — it
runs *before* GLB exists on a machine, so it can't depend on `lib/` or
`GLB_ROOT`. `curl -fsSL <url>/install.sh | bash` clones the repo into
`~/.local/share/glb` (or `git pull`s it if already there), then prints
the next command to run. It deliberately does not invoke `glb restore`
itself — that's a separate, interactive, opinionated step (package
installs, dotfile changes), not something that should happen as a
side effect of "get GLB onto my machine." Requires the source repo to
be publicly reachable, since a fresh machine has no GitHub credentials
to clone a private one.

## Library modules (`lib/`)

| Module | Responsibility |
|---|---|
| `banner.sh` | Displays the GLB banner shown at the start of every invocation. |
| `logging.sh` | Consistent `glb_log_info`/`_success`/`_warn`/`_error` output — all user-facing messages go through here, not raw `echo`. |
| `utils.sh` | Small reusable helpers (e.g. directory creation) shared across modules. |
| `detect.sh` | Detects the distro, distro version, package manager (apt/dnf/pacman/zypper), current shell, and whether it's running under WSL. |
| `package.sh` | Package management abstraction: install/remove/list, per-distro name resolution (`_GLB_PACKAGE_OVERRIDES`) and its reverse for `glb export`, and the sudo-gated manual-step pause/resume. |
| `extras.sh` | Installs software outside the package-manager model — curl-install scripts, Flatpak apps, and Nerd Font archives — driven by a profile's `extras.txt`. |
| `timers.sh` | Enables the user systemd timers a profile lists in `timers.txt` (optionally restricted to one package manager), after the dotfiles that ship their unit files are linked. A timer that can't be enabled — no reachable user session, missing unit — warns with the exact command to run later; it never fails the restore. |
| `profile.sh` | Applies a profile: packages, dotfiles (symlink + backup), the interactive picker (`glb restore` with no profile name), `--undo` rollback, and `--from-manifest <path>` for applying a profile-shaped directory from anywhere on disk. |
| `prompt.sh` | Installs and configures the Starship prompt (`glb prompt`), including the update path. |
| `plugins.sh` | Vendors a curated set of zsh plugins (`zsh-autosuggestions`, `zsh-syntax-highlighting`) by git-cloning them directly — framework-free, no Oh My Zsh/Fisher dependency. |
| `completions.sh` | Symlinks `glb` itself onto `PATH` and installs its bash/zsh/fish completion scripts. |
| `selfcheck.sh` | Tells the user when this copy of GLB is behind its remote (`glb update`/`restore`/`repair`), with the command that updates it, and repeats that if the command fails. A notice only — GLB never updates itself. Silent when it can't check. |
| `export.sh` | Captures the current machine's state (installed packages reverse-mapped to canonical names, tracked dotfiles, shell/prompt setup) into a profile-shaped `snapshots/<hostname>-<date>/` directory; also applies a snapshot the same way a profile is applied. |
| `diff.sh` | Compares two profile-shaped directories — a profile, a snapshot, or either against the other — for package and dotfile drift. |
| `repair.sh` | Checks the current machine against a profile (via an ephemeral export + diff, nothing saved to disk) and offers to re-run `restore` if drift is found. |

Every module begins with a `# Purpose:` header comment and guards against
direct execution (it must be sourced by `glb`, not run standalone).

## Profiles (`profiles/<name>/`)

A profile is a directory containing:

- **`packages.txt`** — one package per line (generic names; per-distro
  overrides are resolved via `lib/package.sh`).
- **`extras.txt`** *(optional)* — `<method> <name> <spec>` lines for
  curl/Flatpak/font installs, parsed by `lib/extras.sh`.
- **`timers.txt`** *(optional)* — `<unit> [package-manager]` lines: user
  systemd timers to enable once the dotfiles are linked, optionally
  only on one package manager; parsed by `lib/timers.sh`.
- **`dotfiles/`** — files copied verbatim into the same relative path under
  `$HOME`, applied as symlinks (existing files backed up to `*.glb-backup`
  first).
- **`description.txt`** *(optional)* — one line shown by the interactive
  picker.

Every profile's `dotfiles/.config/nvim/` vendors the real, public
[LazyVim/starter](https://github.com/LazyVim/starter) template — a
Neovim + LazyVim setup ships built in, applied the same way as every
other dotfile (symlinked, backed up on first touch), no external repo
or credentials involved. See `docs/design/nvim-lazyvim.md`.

`glb restore <profile>` runs, in order: packages → extras → Starship →
zsh plugins → self-symlink + completions → dotfiles → timers. `glb export` and
`glb diff`/`glb repair` all operate on this same shape, so a snapshot
captured by `glb export` can be diffed against or restored from exactly
like a profile.

## Testing (`tests/`)

A [bats](https://github.com/bats-core/bats-core) suite, roughly one file
per `lib/` module plus `dispatcher.bats` for end-to-end command coverage.
Tests run against an isolated `GLB_ROOT`/`HOME` with `sudo` and the
package managers stubbed out, so nothing touches the real system —
real-machine verification (documented per-session in `CLAUDE.md`) happens
separately, by hand, on actual test VMs and daily-driver machines.
