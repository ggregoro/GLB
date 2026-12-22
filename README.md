# Greg's Linux Bootstrap (GLB)

Make the terminal the easiest part of using Linux, not the scariest.
GLB configures a curated shell, prompt, and set of CLI tools inside
whatever terminal your distro already has — in one command, instead of
piecing it together by hand every time a distro gets reinstalled.

## Why GLB?

The terminal is one of the biggest barriers for anyone coming from
Windows or macOS — a blank prompt with no hints, no colors, no context.
GLB closes that gap: a good prompt (branch info, clear directory context),
modern replacements for basic commands (`eza`, `bat`, `zoxide`, `fzf`),
and a shell that's actually pleasant to live in, all applied in one pass
as a reusable **profile** — a package list, dotfiles, and any extra
install steps — to any fresh install of a supported distro.

Reinstalling or distro-hopping is the other half of the problem GLB
solves: redoing the same terminal setup from memory every time, hoping
you remembered everything. A profile captures it once and reapplies it
identically anywhere.

GLB is terminal-first: it enhances whatever terminal you already have
rather than replacing it, and its focus stays the shell and CLI. GUI
apps are added only when they're a deliberate pick that complements that
focus (Ghostty, so Yazi's image preview works where a distro's default
terminal can't draw one; Kitty, a ready-configured terminal) — never a
general app menu. See
[`docs/PHILOSOPHY.md`](docs/PHILOSOPHY.md) for the reasoning.

## Features

- **Package installation** across apt, dnf, pacman, and zypper, with
  per-distro name overrides (e.g. `fd` → `fd-find` on apt) handled
  automatically.
- **Non-package-manager installs** (`extras.txt`) for software that only
  ships as a curl-install script, a Flatpak app, or a font archive.
- **Dotfile management** — symlinks a profile's dotfiles into `$HOME`,
  backing up anything already there first.
- **Update notifications (Arch only)** — the `default` profile installs
  a small systemd user timer that checks for pacman and AUR updates
  every 6 hours and sends a desktop notification when there are new
  ones. Other distros skip it. See
  [`docs/design/update-notifier.md`](docs/design/update-notifier.md).
- **Neovim + LazyVim, built in** — every profile vendors the real,
  public [LazyVim/starter](https://github.com/LazyVim/starter) config,
  set up automatically alongside every other opinionated default. No
  external repo or credentials required.
- **Sudo-gated install pause/resume** — if a package needs a password GLB
  can't supply (no TTY), it pauses, prints the exact command to run
  yourself, and continues once you confirm.
- **Dry-run previews**, **rollback/undo**, and an **interactive profile
  picker** with descriptions and a preview before applying.
- **State export/import** — `glb export` snapshots a machine's current
  packages and dotfiles; `glb diff` compares two profiles or snapshots for
  drift; `glb restore --from-snapshot` reapplies a captured snapshot.
- **External manifests** — `glb restore --from-manifest <path>` applies a
  profile-shaped directory from anywhere on disk, for a one-off custom
  install without adding a profile to the repo.
- **`glb repair`** — checks a machine against a profile and offers to fix
  any drift it finds.
- **`glb update`** — updates system packages, the Starship prompt, vendored
  zsh plugins, and (with a profile name) that profile's `extras.txt`
  entries.
- **Shell completions** for `glb` itself (bash, zsh, fish).

## Installation

**Prerequisite: `git`.** GLB is installed by cloning it, so `git` has to
already be on the machine — a genuinely minimal/server install on any
of GLB's four supported distro families may not have it by default
(desktop spins usually do, but it isn't guaranteed). If it's missing:
`sudo apt install git` / `sudo dnf install git` / `sudo pacman -S git` /
`sudo zypper install git`. `install.sh` below checks for this itself
and exits with a clear message if `git` isn't found, rather than
failing partway through.

The quickest way — a one-line installer that clones GLB into
`~/.local/share/glb` (or updates it in place if already there):

```bash
curl -fsSL https://raw.githubusercontent.com/ggregoro/GLB/main/install.sh | bash
```

It only sets up the checkout — it deliberately doesn't run `glb restore`
itself, since that's an opinionated, interactive step (package installs,
dotfile changes) that shouldn't happen as a side effect of "get GLB onto
my machine." Once it's done, run:

```bash
~/.local/share/glb/glb restore
```

**Keeping GLB itself up to date.** `glb update` updates the system's
packages, not GLB. When this copy of GLB is behind GitHub, `glb update`,
`glb restore` and `glb repair` say so and show the one command that
updates it:

```bash
git -C ~/.local/share/glb pull --ff-only
```

Running the one-line installer again does the same thing. Set
`GLB_NO_SELF_CHECK=1` to turn the notice off.

Alternatively, clone it yourself and run `glb` directly:

```bash
git clone https://github.com/ggregoro/GLB.git
cd GLB
./glb restore
```

Running `restore` with no profile name shows an interactive picker with a
description of each profile, a preview of what it would do, and a
confirmation prompt before anything changes.

## Usage

```
glb help                              Show all commands
glb info                              Show detected distro/package manager/shell
glb install <package>                 Install a single package
glb remove <package>                  Remove a package
glb update [profile]                  Update packages, Starship, zsh plugins
                                       (and a profile's extras, if given)
glb restore [profile]                 Apply a profile (packages + dotfiles)
glb restore --dry-run                 Preview a restore without changing anything
glb restore --undo                    Undo the last restore's dotfile changes
glb restore --from-snapshot <name>    Apply a snapshot captured by `glb export`
glb restore --from-manifest <path>    Apply a profile-shaped directory from anywhere on disk
glb profiles                          List available profiles
glb prompt                            Install/configure the Starship prompt
glb export                            Snapshot this machine's packages + dotfiles
glb diff <a> <b>                      Compare two profiles/snapshots for drift
glb repair <profile>                  Check this machine against a profile
```

## Profiles

| Profile | For |
|---|---|
| `default` | Greg's own daily-driver setup: shell/prompt, editor, personal dotfiles. |
| `developer` | Someone newer to development who wants solid defaults without researching every tool. |
| `server` | Someone newer to server administration: firewall, backup and intrusion-protection tools, installed but not switched on (see [After restoring `server`](#after-restoring-server)). |

All profiles share the same underlying shell setup (bash/zsh/fish with
per-shell distinct prompts) and differ in their package lists, extras, and
profile-specific dotfiles. Every profile installs `ripgrep` (`rg`); see
[`docs/ripgrep-cheatsheet.md`](docs/ripgrep-cheatsheet.md) for how to use it.

### After restoring `server`

GLB installs `ufw` (firewall), `fail2ban` (blocks repeated failed
logins) and `restic`/`rsync` (backups), but doesn't configure them or
switch them on: a firewall enabled without the right rule can lock you
out of a remote server. To turn the first two on, **allow SSH first**:

```bash
sudo ufw allow ssh        # port 22; for another port: sudo ufw allow 2222/tcp
sudo ufw enable
sudo systemctl enable --now ufw fail2ban
sudo ufw status           # check that SSH is listed
sudo fail2ban-client status    # check that an "sshd" jail is listed
```

Before closing your current session, check that you can log in from a
second one. If your distro already runs `firewalld` (Fedora does), use
that or `ufw`, not both. If no `sshd` jail is listed, enable it in
`/etc/fail2ban/jail.local`. Backups don't run until you set them up
with `restic`.

## Terminal Font

GLB installs the **JetBrains Mono Nerd Font** system-wide — it's needed
for `eza --icons`, Starship's prompt symbols, and Yazi's icons and
git-status signs. But a terminal emulator picks its *own* font, and GLB
deliberately doesn't touch that (see
[`docs/PHILOSOPHY.md`](docs/PHILOSOPHY.md)). After restoring, set your
terminal's font to **JetBrainsMono Nerd Font** or icons and glyphs will
render as empty boxes:

- **COSMIC Terminal** — menu (☰) → *Settings* → *Font*
- **GNOME Terminal / Console** — *Preferences* → your profile → *Text* →
  custom font
- **Konsole** — *Settings* → *Edit Current Profile* → *Appearance* → *Font*
- **Ghostty** (installed by `default`) — already configured, nothing to do
- **Kitty** (installed by `default`) — already configured, nothing to do
- **WSL (Windows Terminal)** — the terminal is a Windows app and can't
  see Linux fonts, so GLB skips its own font install there. Install
  JetBrainsMono Nerd Font on Windows (download it from
  [nerdfonts.com](https://www.nerdfonts.com/font-downloads), select the
  `.ttf` files, right-click → *Install*), then *Settings* → your distro's
  profile → *Appearance* → *Font face*

If glyphs still don't show right after setting the font, fully close and
reopen the terminal — GNOME Terminal in particular shares one background
process that caches its font map until restarted.

## Recommended Manual Add-ons

GLB deliberately keeps its curated package list minimal (see
[`docs/PHILOSOPHY.md`](docs/PHILOSOPHY.md)) — a few genuinely useful
terminal tools are worth adding by hand rather than being pulled into a
profile. One worth knowing about:

- **[`tldr`](https://tldr.sh)** — quick, example-based command help
  (`tldr tar` instead of wading through `man tar`). Not installed by any
  GLB profile. **Be careful which client you install**: the
  distro-packaged `tealdeer` (apt's package on Debian/Ubuntu/Pop!_OS, as
  well as the older Haskell `tldr` client) fails to update its page cache
  on `en_US`-locale systems — a real upstream bug where pre-1.8.0
  tealdeer tries to fetch a locale-specific pages archive that doesn't
  exist, then crashes trying to decompress the resulting 404 page. Fix:
  install a patched version directly —
  `cargo install --locked tealdeer` — instead of `apt install tealdeer`.

## Supported Distributions

GLB detects and supports four package managers, each verified end-to-end
with a real restore on real hardware or VMs:

- **apt** — Debian, Ubuntu and derivatives (Pop!_OS, Linux Mint, Zorin OS)
- **dnf** — Fedora
- **pacman** — Arch and Arch-based distros (CachyOS, EndeavourOS). For
  installing extra apps afterwards, see
  [`docs/arch-software-install.md`](docs/arch-software-install.md). For
  building COSMIC Viewer (not packaged for Arch) and fixing it after an
  update, see [`docs/cosmic-viewer-arch.md`](docs/cosmic-viewer-arch.md).
- **zypper** — openSUSE

See [`docs/ROADMAP.md`](docs/ROADMAP.md) for the full per-distro
verification history.

GLB also runs under **WSL** (Windows Subsystem for Linux) on any of the
distros above. It detects WSL and skips what has no use there — Ghostty
and Kitty (the Windows terminal you're in is already the terminal) and
the Linux-side Nerd Font install (see
[Terminal Font](#terminal-font)).

## Architecture

GLB is a Bash CLI — a single `glb` dispatcher script sourcing focused
library modules from `lib/`, driven by per-profile `packages.txt`/
`extras.txt`/`dotfiles/` under `profiles/`. See
[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for the full module
breakdown.

## Roadmap

GLB's direction and current progress are tracked in
[`docs/ROADMAP.md`](docs/ROADMAP.md).

## Contributing

GLB is a public but personal project — built and tested by its author
across several real machines and VMs, and documented in detail in
`CLAUDE.md`. See [`docs/PHILOSOPHY.md`](docs/PHILOSOPHY.md) for the
guiding principles behind its design decisions.

## How this was made

This project is AI-assisted. The idea, the testing and the decisions are
mine; the code and most of the documentation were written by Claude,
Anthropic's AI assistant, using Claude Code. I tested it on my own
machines before publishing, but I'm not a professional software
developer, so please read any script before you run it, and open an
issue if something is wrong.

My own work here is under the license in `LICENSE`. Third-party material
(wallpapers, fonts, code from other projects) keeps its own license and
is credited in this README where the source is known. If something isn't
credited correctly, open an issue and I'll fix or remove it.

## License

MIT — see [`LICENSE`](LICENSE).
