# GLB Project Changelog

All notable changes to the GLB project will be documented in this file.

This project follows a simple versioning approach:

- Major releases introduce significant new functionality.
- Minor releases add features or enhancements.
- Patch releases fix bugs or documentation.

---

## [Unreleased]

### Added
- **Arch news headlines in `update` (all profiles, Arch only)** — with
  paru or yay installed, `update` first prints the 3 newest
  archlinux.org news headlines, since Arch sometimes announces updates
  that need a manual step. Display only: it never stops the update, and
  prints nothing when offline (10-second limit).
- **"This copy of GLB is behind" notice** — `glb update` updates the
  system's packages, never GLB itself, so an old copy keeps running
  old code and keeps hitting problems that are already fixed.
  `glb update`, `glb restore` and `glb repair` now check first and say
  so when the copy is behind its remote, with the one command that
  updates it (`git -C <glb folder> pull --ff-only`); if the command
  then fails, the notice is repeated as the last thing on screen. A
  notice only: GLB never updates itself and never stops because of
  it. Silent when the copy is up to date, isn't a git checkout, or
  the remote can't be reached (10-second limit, never asks for a
  password). `GLB_NO_SELF_CHECK=1` turns it off. New module
  `lib/selfcheck.sh`.
- **`spell` (`default` profile)** — a spell checker for the terminal.
  `default` now installs `aspell` and `aspell-en` (native packages
  under those names on apt, dnf, pacman and zypper) and ships a small
  script, `.local/bin/spell`, so there is no `aspell check` to
  remember: `spell notes.md` steps through a document one misspelled
  word at a time, `spell list notes.md` only lists the words, and
  `spell help` shows the commands and keys. Markdown files have their
  code and link addresses skipped; corrections go into the file and
  aspell keeps the earlier version as `.bak`. `developer`/`server`
  unaffected.
- **Kitty (`default` profile)** — `default` now installs the Kitty
  terminal emulator, the second GUI pick after Ghostty. A plain `kitty`
  line in `packages.txt`: it is a native package under that name on
  apt, dnf, pacman and zypper, so no snap and no per-distro override.
  Ships a small config (`dotfiles/.config/kitty/kitty.conf`):
  JetBrainsMono Nerd Font at 9, padding 14, a dark palette
  ([Hackerboy](https://github.com/ggregoro/hackerboy)), a brighter
  selection highlight, a background at 90% opacity (text stays solid),
  a powerline tab bar, an animated cursor trail (`cursor_trail 1`,
  Kitty 0.37 or newer; it also shows at a glance that the window is
  Kitty), and Shift+Enter / Alt+Shift+Enter sent as CSI-u
  for TUIs and tmux. GLB installs Kitty but does not make it the
  default terminal. Skipped under WSL (new
  `_GLB_PACKAGE_WSL_SKIP` table in `lib/package.sh`, the package-side
  twin of `_GLB_EXTRA_WSL_SKIP`). `developer`/`server` unaffected.
- **`repo-status` (`default` profile)** — a small script that prints a
  colored, boxed table of every git repo under `~/Projects`: branch,
  clean or has changes, and whether it is in sync with its remote
  (`↑`ahead `↓`behind, or "no upstream" for a branch never pushed),
  with a one-line count underneath. Each column is as wide as its
  longest entry, so the table stays narrow (about 60 columns for
  typical repos) and doesn't wrap in a half-width terminal. It fetches all repos at
  once (under a second for about 20 repos) but never pulls, so
  running it changes nothing. Ships as a dotfile
  (`.local/bin/repo-status`, already on `PATH` in all three shells);
  plain Bash and git, no Nerd Font needed. `developer`/`server`
  unaffected.
- **`editstarship` in bash and fish (`default` profile)** — previously
  zsh-only. Each shell's alias opens its own Starship config
  (`starship-bash.toml` / `starship-fish.toml`), in the existing
  `# Editors` block next to `editbash`/`editfish`.
- **WSL support** — `glb restore` now detects Windows Subsystem for
  Linux (`glb_is_wsl` in `lib/detect.sh`, "microsoft" in
  `/proc/version`) and skips the two extras that have no use there,
  logging why instead of installing them: `ghostty` (the Windows
  terminal already hosts the shell) and `jetbrains-mono-nerd-font` (a
  Windows terminal can't see Linux fonts — install it on Windows
  instead, see README "Terminal Font"). New `_GLB_EXTRA_WSL_SKIP` table
  in `lib/extras.sh`, same log-and-continue shape as
  `_GLB_PACKAGE_SKIP`. Everything else — packages, the other extras,
  Starship, dotfiles — applies unchanged; first run on Ubuntu 26.04
  under WSL2.
- **Git aliases in all three profiles** (`default`/`developer`/`server`)
  — `gs` (status), `ga` (add), `gc` (commit -m), `gp` (push), `gpl`
  (pull), `gst` (stash), `gsp` (stash then pull), `gfo` (fetch origin),
  `gcheck` (checkout), `gcredential` (credential.helper store), in a new
  `# Git` block after `# System` in each profile's
  `.bashrc`/`.zshrc`/`config.fish`. Same short names as the ML4W
  Hyprland dotfiles, so muscle memory carries over between a GLB shell
  and an ML4W desktop. `gcredential` saves credentials in plain text
  (`~/.git-credentials`); prefer SSH or a credential manager where one
  exists. `gs` shadows Ghostscript's `gs` in interactive shells (call
  it as `command gs` if needed).
- **`.tmux.conf` in the `default` profile** — moved from the separate
  COSMIC desktop repo, where it didn't belong (tmux is terminal setup,
  not desktop theming), so `glb restore default` now links it like any
  other dotfile. Prefix `C-f` (secondary `C-j`), `v`/`h` splits, mouse
  on, 1-based windows/panes, `r` to reload, mouse-drag copy to the
  Wayland clipboard via `wl-copy`. `tmux` and `wl-clipboard` were
  already in `default`'s `packages.txt`; `developer`/`server` unaffected.
- **Update notifier for Arch (`default` profile)** — a systemd user
  timer that checks for pacman (`checkupdates`) and AUR (`paru -Qua`)
  updates 5 minutes after boot and every 6 hours, and sends a desktop
  notification when the set of pending updates changes (not on every
  run). Ships as dotfiles (`.local/bin/update-check-notify`,
  `.config/systemd/user/update-check.{service,timer}`) plus
  `pacman-contrib`, which is skipped on apt/dnf/zypper. Arch-only by
  design — see `docs/design/update-notifier.md`.
- **`timers.txt` and `lib/timers.sh`** — new optional per-profile file
  listing user systemd timers to enable after the dotfiles are linked,
  each optionally restricted to one package manager. Failing to enable
  one (no user session, e.g. a restore over ssh) warns with the exact
  command to run later and never fails the restore. Wired into both
  `glb restore <profile>` and `--from-manifest`.
- **`lt`/`lta` aliases in all three profiles** (`default`/`developer`/
  `server`) — `alias lt='eza --tree --level=2 --long --icons --git'`
  and `lta='lt -a'`, matching the same aliases already used on the
  maintainer's Omarchy machine (`ggregoro/omarchy-setup` entry #34) so
  muscle memory carries over between boxes. Added to the existing
  eza-gated block in each profile's `.bashrc`/`.zshrc`/`config.fish`
  alongside `ls`/`ll`/`la`/`l`, rather than a real `tree` binary — an
  earlier version of this feature used `tree -C -I '...'` with its own
  `tree` package and a standalone Fish function file, both now removed
  in favor of this eza-based version.
- **`ripgrep` in the `developer` and `server` profiles** — previously
  `default`-only, now in all three (matching GWB). Same package name on
  apt/dnf/pacman/zypper; no alias, it stays `rg`.
- **Fresh is the default editor everywhere (`default` profile)** —
  `EDITOR`/`VISUAL` in bash, zsh and fish now point at Fresh, and
  yazi's edit opener runs `fresh`. Ranger gets its own `rifle.conf`
  (a copy of ranger 1.9.4's built-in one, since a user `rifle.conf`
  replaces it entirely) with Fresh rules for text files and the
  editor action (e.g. the `E` key) ahead of the stock
  `${VISUAL:-$EDITOR}` rules, which stay as the fallback.
- **Ranger opens images in COSMIC Viewer (`default` profile)** — a
  `cosmic-viewer` rule ahead of the stock image-viewer list in
  `rifle.conf`, gated on `has cosmic-viewer` so other machines are
  unaffected. Without it, a box with none of the stock viewers fell
  through to `xdg-open`, which runs unforked in ranger's terminal and
  can hand images to a browser. Stock viewers such as `imv` stay as
  the fallback.

### Changed
- **New Starship prompt, in every profile and every shell** — one line
  of rounded "pills": the folder (blue), the git branch and status
  (light blue, only inside a repo), the clock, then how long the last
  command took (only when it ran over 2 seconds). bash, fish and zsh
  share the exact same layout and colors; only the clock's background
  tells them apart: bash dark blue, fish green, zsh purple. Replaces
  `default`'s Tokyo Night-style bars (per-shell green/blue/purple
  accents). `developer` and `server` now get it in all three shells
  too: each profile ships `starship-bash.toml`, `starship-fish.toml`
  and `starship.toml` (zsh), and every shell sets its own
  `STARSHIP_CONFIG`. In those two profiles bash and fish only switch to
  Starship when it's installed; their old prompts (Mint-style bash,
  Pure-style fish) stay as the fallback.
- **`default`'s Kitty text is now 11 pt** (was 10) — `font_size` in
  `.config/kitty/kitty.conf`; 12 read too large, 10 a little small.
- **`default`'s Ghostty text is now 11 pt** (was 12) — `font-size` in
  `.config/ghostty/config`, to match Kitty.

### Docs
- **"How this was made" in the README** — says plainly that the code
  and most of the docs were written by Claude (Anthropic's AI
  assistant) with Claude Code, tested by me on real machines, and how
  third-party material is credited.
- **README and the fresh-VM checklist now call out `git` as a
  prerequisite** for the `install.sh` one-liner (it clones GLB, so
  `git` has to already be there). `install.sh` itself already checked
  for this and exited with a clear message — this just documents it up
  front instead of only surfacing it if a genuinely minimal install
  hits the error.

### Fixed
- **The update notification now includes AUR updates on machines with
  `yay`.** It only asked `paru`, so with `yay` it counted repo updates
  alone, and stayed silent when only AUR packages had updates.
- **An existing `.glb-backup` is never overwritten** by `glb prompt`, or
  when `glb` and its completions are relinked from another GLB folder.
  Both moved the current file over the backup, losing the original
  from before GLB. A link is now just replaced, and a real file is
  saved as `.glb-backup.1`, `.2`, and so on.
- **A failed Starship download is reported as a failure.** With no
  network, `glb restore` and `glb update` said Starship was installed
  or updated.
- **`snapshots/` is git-ignored**, so `glb export`'s copies of your
  dotfiles can't be committed to a public repo by accident.
- **`server`'s description no longer calls it a safe baseline**: the
  firewall and fail2ban are installed but not switched on. README.md
  now has the steps to do that.
- **Starship prompt shows the Arch logo on CachyOS** — Starship
  detects CachyOS as its own OS, and the prompt configs had no symbol
  for it, so Starship fell back to its built-in color emoji (a yellow
  🎗️ ribbon) instead of a Nerd Font icon. Every profile's Starship
  config now maps `CachyOS` to the Arch logo `󰣇`.
- **The "Yazi" app-menu entry now opens on a VirtualBox VM, and
  without Ghostty** — the entry started Ghostty directly. On a
  VirtualBox guest with 3D acceleration on, Ghostty closes at once
  (it needs OpenGL 4.3, the guest's driver offers 4.1), so choosing
  Yazi from a launcher did nothing; and on a machine without Ghostty
  the entry had nothing to run. It now runs a small script,
  `.local/bin/yazi-launch`: Ghostty first, Kitty when Ghostty isn't
  installed, and on a VirtualBox guest (`systemd-detect-virt` says
  `oracle`) that one window is started with
  `LIBGL_ALWAYS_SOFTWARE=1`. Nothing else in the session changes and
  real hardware is untouched. With no terminal or no `yazi` it says so
  in a desktop notification instead of failing silently. `yazi-launch`
  also works from a shell and from a custom keyboard shortcut.
- **`snapd` no longer stops a restore on openSUSE** — `default` lists
  `snapd` for the Ghostty snap, but openSUSE's default repos have no
  `snapd` package, so the install failed and waited for a manual step
  every time. Nothing needs it there: Ghostty installs as a native
  package on zypper. It is now skipped on zypper with a one-line
  reason, the same way it already was on pacman. apt and dnf still
  install it.
- **The Arch `update` shortcut no longer assumes `yay` is installed** —
  all three profiles defined `alias update='yay -Syu'` on pacman, but
  nothing installs `yay`, so on an Arch machine using `paru` (or no AUR
  helper) typing `update` failed with "command not found". It's now a
  small function in bash, zsh and fish that uses whichever AUR helper
  is present (`paru`, then `yay`), else plain `sudo pacman -Syu`, stops
  at the first step that fails or is declined, and passes extra
  arguments through. On the `default` profile it then also runs
  `flatpak update` when Flatpak is installed, so one `update` brings the
  repos, the AUR and Flatpak apps current; `developer`/`server` don't
  touch Flatpak. Covered by `tests/update_alias.bats`, which runs the
  real function extracted from each shell's dotfile.
- **`glb restore` no longer refuses to re-link a dotfile that has gone
  missing but has an old `.glb-backup`** — if `~/<file>` was removed
  after a first restore, the link step hit its "backup already exists
  and the file is not a symlink" guard and failed, even though there was
  nothing at the destination to protect. It now keeps the existing backup
  untouched and links fresh (the dry-run says "Would link", not "Would
  refuse"). Found for real when `systemctl --user disable` deleted a
  linked systemd unit's symlink; a real-object at the destination still
  refuses, as before.
- **The bats suite no longer depends on what's already installed on the
  machine running it** — 7 tests failed on any machine GLB had already
  been applied to, because the sandbox `PATH` let `command -v` see the
  host's real `fresh`/`nvim`/`yazi`. Worse, the default-profile restore
  and `glb repair` end-to-end tests never stubbed the `nvim` tarball or
  `yazi` zip at all, so they only ever passed *because* those tools were
  already present. The sandbox `PATH` now hides the host's copies
  (`GLB_HIDDEN_COMMANDS` in `tests/test_helper.bash`), a shared
  `stub_release_download_tools` helper fakes those downloads, and
  `tests/sandbox.bats` covers the isolation itself. Suite: 244/251 →
  all passing on an already-applied Arch machine.
- **`glb export`/`glb repair` no longer break on distros without a
  `hostname` binary** — Arch doesn't include one in its base install
  (it's in `inetutils`), so `lib/export.sh`'s three `$(hostname)` calls
  printed `hostname: command not found` and, in `glb export`, would have
  named the snapshot directory `-<date>` with no hostname. Now goes
  through a `glb_get_hostname` helper that falls back to `uname -n`
  (coreutils, always present). Found on a fresh Arch + COSMIC install.
- **`.bash_profile` added to all three profiles** (`default`/
  `developer`/`server`) — bash only sources `~/.bashrc` for interactive
  *non-login* shells; a login shell (a raw console/tty, some VM
  consoles, `bash -l`, many SSH sessions) reads `~/.bash_profile`
  instead, and none of GLB's profiles shipped one. Most desktops mask
  this because their own `/etc/skel/.bash_profile` already sources
  `.bashrc`, but on environments that don't (confirmed on a minimal
  Fedora VM during `1.1.0` verification, 2026-09-12), bash's entire
  `.bashrc` payload — Starship prompt included — silently never loaded,
  while `fish`/`zsh` worked fine since they always read their own rc
  file regardless of login/non-login. The new `.bash_profile` is the
  standard portable one-liner: `[ -f ~/.bashrc ] && . ~/.bashrc`.
- **Classic-confinement snap installs (`yazi`, `ghostty`) now work on
  Fedora.** Confirmed on a real Fedora VM (2026-09-12): both failed
  with `error: cannot install "yazi": classic confinement requires
  snaps under /snap or symlink from /snap to /var/lib/snapd/snap`.
  Fedora's `snapd` package installs fine but — unlike apt-family
  distros, whose `snapd` package sets this up via its own postinst —
  never creates that symlink itself. New `_glb_ensure_snap_dir` helper
  in `lib/extras.sh` creates it (`ln -s /var/lib/snapd/snap /snap`) the
  first time any `snap` extra install runs, and is a no-op wherever
  `/snap` already exists in any form, so it never touches a distro that
  already has one.

### Changed
- **`default`'s Kitty text is now 10 pt** (was 9) — `font_size` in
  `.config/kitty/kitty.conf`; 9 read small at 125% scaling.
- **`default`'s Starship prompt is now one line** — in all three
  shells' configs (`starship-bash.toml`/`starship-fish.toml`/
  `starship.toml`), the `format` string no longer ends with a line
  break and the `➜` prompt character, so the cursor sits on the same
  line, right after the last arrow. The `[character]` block added with
  the arrow separators (next entry) is removed again as unused. This
  also drops the green/red success/error cue the `➜` carried. Colors,
  segments and separators are unchanged. `developer`/`server` are
  unaffected.
- **`default`'s Starship prompt: pointed separators, `➜` prompt
  character, purple zsh** — in all three shells' configs
  (`starship-bash.toml`/`starship-fish.toml`/`starship.toml`), the
  Tokyo Night preset's rounded segment separators are replaced with
  Powerline arrows, and the `❯` prompt character with `➜` (still green
  on success/red on error, via a new `[character]` block). zsh's accent
  moves from orange to purple (`#b376f0`), derived the same way the
  orange was: fish's blue palette hue-shifted, keeping each shade's
  lightness. Colors, segments and layout are otherwise unchanged.
  `developer`/`server` are unaffected.
- **Arch `remove` shortcut is now `sudo pacman -Rns`** (was `-R`), in
  bash/zsh/fish across all three profiles, so removing a package also
  removes its no-longer-needed dependencies and its `.pacsave` config
  backups. apt/dnf/zypper unchanged. `glb remove` itself is unaffected.
- **`yazi` moved off `snap` onto `github-release`** in `default` and
  `server` (Greg's call: avoid `snap` wherever a real alternative
  exists — every cross-distro bug this project has hit traces back to
  it: atuin's broken sandbox, fastfetch missing from apt's index, the
  `/snap/bin` PATH-shadowing bug, and Fedora's missing `/snap` symlink
  above). yazi publishes real GitHub release binaries, so it moves the
  same way atuin/fastfetch/neovim already did — plain `github-release`,
  not `github-release-tree`, since its archive is flat (no bin/lib/share
  tree to preserve). `_GLB_EXTRA_NATIVE_OVERRIDES` routing on pacman is
  unchanged; zypper, which previously had no path for `yazi` at all
  (no snapd, no native package), now gets the same upstream binary apt
  does. **`server` no longer needs `snapd`/`snap` at all** — `yazi` was
  its only consumer, so both are removed from `server`'s `packages.txt`/
  `extras.txt`. `ghostty` stays on `snap` in `default`: it has no
  generic Linux binary release to move to (links dynamically against
  system GTK4), so `snap`/native-package remains the only real option.

---

## [1.1.0] - 2026-09-12

Confirmed via real `glb restore default` end-to-end runs on the E7450
(Pop!_OS/apt), an openSUSE VM (zypper), and a CachyOS VM (pacman) —
"ran perfectly end to end" on all three, per Greg, with the `neovim`
fix below closing the last known issue. Fedora (dnf) has not yet been
re-verified against this release. Everything previously tracked under
`[Unreleased]` since the `1.0.0` cut ships here: the tri-color Starship
prompt, the `github-release` extras method (and atuin/fastfetch moving
to it), Neovim + LazyVim in every profile (and now fixed for real on
apt), the relaxed GUI-app scope (Ghostty), Yazi git-status signs,
`wl-clipboard`/`git-delta`/`atuin`, and the `/snap/bin` PATH-order fix.
See `docs/ROADMAP.md`'s "Post-1.0 add-ons" section for the complete
history behind each item below.

### Fixed
- **`neovim` moved from `packages.txt` to `extras.txt` in all three
  profiles** (`default`/`developer`/`server`) — apt's `neovim` (0.9.5
  on Debian/Ubuntu/Pop!_OS/Mint) is far below LazyVim's floor of
  0.11.2, so `nvim` refused to load with "requires 0.11.2" on every
  apt-based restore. Hit for real on Greg's E7450 twice (2026-09-06,
  again 2026-09-11 after a reinstall). New `github-release-tree`
  extras method (see Added below) installs a current upstream build
  instead on apt; dnf/pacman route to the native `neovim` package
  (both confirmed current) via `_GLB_EXTRA_NATIVE_OVERRIDES`; zypper
  isn't verified either way yet, so it also gets the upstream build for
  now rather than risk the same bug silently.

### Added
- New `extras.txt` method **`github-release-tree <name> <owner/repo>
  <asset>`**: same download/checksum-verify as `github-release`, but
  extracts the archive's contents WHOLE into `~/.local` (stripping its
  one top-level directory) instead of pulling out a single named
  binary. For tools whose binary looks up sibling files (runtime data,
  libraries) at a path relative to itself — confirmed necessary for
  Neovim specifically: extracting just `bin/nvim` on its own breaks
  syntax highlighting and colorschemes ("E484: Can't open file
  .../syntax/syntax.vim") because it can't find its own `lib/nvim` and
  `share/nvim/runtime` alongside it. Tar archives only (Neovim's Linux
  releases are the only current user; zip support can be added if
  something else needs it). Routes to a real package via
  `_GLB_EXTRA_NATIVE_OVERRIDES` the same way `github-release` does.
  The shared download+checksum-verify logic between the two methods
  was factored out into `_glb_download_release_asset`.
- `default`/`developer`/`server` all gained **`github-release-tree nvim
  neovim/neovim nvim-linux-x86_64.tar.gz`** in `extras.txt`, replacing
  the `neovim` line removed from each profile's `packages.txt` (see
  Fixed above).

### Changed
- **`default`'s bash and fish prompts now use Starship**, matching
  zsh's, instead of a native bash PS1 and a hand-rolled fish prompt
  (a prior deliberate design choice, see `docs/ROADMAP.md` Version 0.4).
  All three shells now run the same Tokyo Night-based layout, colored
  bash=green/fish=blue/zsh=orange (new), with solid black `$directory`
  text. Each shell sets `STARSHIP_CONFIG` explicitly to its own file
  (`starship-bash.toml`/`starship-fish.toml`/`starship.toml`) rather
  than relying on any one shell being the unset default. `developer`/
  `server` are unaffected.

### Added
- New `extras.txt` method **`github-release <name> <owner/repo>
  <asset>`**: downloads a project's latest GitHub release asset from
  `releases/latest/download/<asset>`, verifies a sibling `<asset>.sha256`
  when the release publishes one, unpacks any `.tar.*`/`.zip` (or takes
  a raw binary), and installs the `<name>` binary into `~/.local/bin`.
  Like `snap`, a `_GLB_EXTRA_NATIVE_OVERRIDES` entry (the renamed
  `_GLB_SNAP_NATIVE_OVERRIDES`) routes it to a real package on managers
  that have one.
- **`fastfetch`** moved from `default`'s `packages.txt` to
  `extras.txt` as `github-release fastfetch fastfetch-cli/fastfetch`.
  It isn't in apt's index on the fresh-VM targets (Pop!_OS 24.04, Mint
  22.x — "no installation candidate"), so a bare `packages.txt` line
  forced a manual-step pause on every apt restore; the upstream tarball
  goes into `~/.local/bin` instead. dnf/pacman/zypper keep the native
  `fastfetch` package via `_GLB_EXTRA_NATIVE_OVERRIDES`.
- `default` gained three shell/CLI tools: **`wl-clipboard`** (Wayland
  `wl-copy`/`wl-paste` — makes yank-to-clipboard work in yazi, Neovim,
  tmux, and pipelines), **`git-delta`** (syntax-highlighting `git diff`
  pager, wired into `.gitconfig` as `delta || less` so an un-restored
  machine still pages), and **`atuin`** (searchable SQLite shell
  history replacing Ctrl-R, init added to all three shell dotfiles
  guarded on `command -v atuin`, `--disable-up-arrow`). `wl-clipboard`
  and `git-delta` are plain `packages.txt` entries (same name on all
  four managers); `atuin` is `github-release atuin atuinsh/atuin` in
  `extras.txt` (upstream static binary into `~/.local/bin`), routed to
  the native package on pacman/dnf/zypper via
  `_GLB_EXTRA_NATIVE_OVERRIDES`. The atuin **snap** is deliberately not
  used: strict confinement can't create `~/.config/atuin` or
  `~/.local/share/atuin`, `snap run` strips the `ATUIN_*_DIR` overrides
  that would redirect them, and `scripts` / `atuin import auto` don't
  work through the sandbox.
- Neovim + LazyVim, built into every profile (`default`/`developer`/
  `server`): each now vendors the real, public [LazyVim/starter](
  https://github.com/LazyVim/starter) template as a normal tracked
  dotfile (`dotfiles/.config/nvim/`), fetched byte-for-byte from
  upstream and applied the same way as every other dotfile — symlinked
  per file, backed up on first touch, no external repo, no
  credentials. `server` also gained `neovim` in its `packages.txt`
  (previously only `default`/`developer` had it). Replaces an
  earlier same-day design that cloned a private personal repo on
  restore — reverted once it became clear a public project's built-in
  feature shouldn't depend on the maintainer's own repo access. See
  `docs/design/nvim-lazyvim.md`.
- Scope relaxed: GLB's "no GUI applications, terminal emulators
  included" rule is dropped. A GUI app is now in scope when it's a
  deliberate, opinionated pick that complements the terminal-first
  mission — installed and lightly configured, never vendor-managed,
  never a general app menu. `docs/PHILOSOPHY.md` ("Terminal-First, Not
  Terminal-Only"), `docs/PROJECT.md` Non-Goals, and `README.md` updated
  to match.
- `default` now ships `~/.config/yazi/theme.toml` with a `[git]`
  override for the vendored `yazi-rs/plugins:git` plugin: plain-text
  signs (green `✓` for clean/tracked files, `M`/`A`/`?`/`D`/`U` for
  changes) instead of the plugin's default Nerd Font glyphs, and clean
  files get a mark too — so a project's file list reads like ranger's
  `vcs_aware` column. Matches the letter-indicator choice GLB's ranger
  `rc.conf` already made (icon glyphs failed to render on a test VM).
- Ghostty installed in `default` — the first GUI pick under the relaxed
  scope. It's the graphics-capable host Yazi's image preview needs
  where a distro's default terminal provides none (COSMIC Terminal has
  no inline image protocol, and its `chafa` is too old for Yazi's ASCII
  fallback). `snap ghostty classic` in `extras.txt`, routed to the
  native `ghostty` package on pacman (Arch `extra`) and zypper
  (openSUSE `repo-oss`) via `_GLB_EXTRA_NATIVE_OVERRIDES`. Ghostty is
  never set as the default terminal; a portable `yazi.desktop` launcher
  (`dotfiles/.local/share/applications/`) runs Yazi inside it on
  demand. Binding a key to that launcher is a documented per-desktop
  manual step, not automated. Ships a small, opinionated appearance
  config (`dotfiles/.config/ghostty/config`): Tokyo Night palette
  matching the Starship prompt, `background = 0d0e12`,
  `background-opacity = 0.85`, blur on, JetBrainsMono Nerd Font, and
  `term = xterm-256color` for SSH compatibility with hosts that lack
  Ghostty's own terminfo. See `docs/design/ghostty-yazi.md`.

### Fixed
- **`/snap/bin` no longer shadows `~/.local/bin`** in every profile's
  bash/zsh/fish dotfiles. The `/snap/bin` entry was *prepended* after
  the `~/.local/bin` entry, so it landed first on `$PATH` and a snap
  could win over a same-named binary GLB installed into `~/.local/bin`
  via the `github-release` method (e.g. `atuin`, `fastfetch` on apt).
  It's now *appended* — `export PATH="$PATH:/snap/bin"` for bash/zsh,
  `fish_add_path --append /snap/bin` for fish — so `~/.local/bin` keeps
  priority. Existing fish installs persist `fish_user_paths` as a
  universal variable and need `set -U -e fish_user_paths` once (or a
  fresh restore) to pick up the new order.

---

## [1.0.0] - 2026-08-18

GLB's first stable release. Everything previously tracked under
`[Unreleased]` (2026-08-02 through 2026-08-18) ships here — the
installation engine, the `default`/`developer`/`server` profile system,
cross-distribution support for apt/dnf/pacman/zypper (all confirmed via
real restores on real hardware and VMs, not just the automated test
suite), and the full guided-restore/dry-run/rollback/export/diff/repair
feature set. See `docs/ROADMAP.md`'s "Version 1.0 — Stable Release"
section and `CLAUDE.md` for the complete history behind each item below.

### Added
- Added package management abstraction layer.
- Added support for detecting package managers through GLB.
- Added initial `glb install <package>` command support.
- Added package installation support for apt, dnf, pacman, and zypper.
- Added `glb remove` and `glb update` commands.
- Added profile system: `glb restore [profile]` installs a profile's
  `packages.txt` and symlinks its `dotfiles/` into `$HOME`, backing up
  any existing files first.
- Added `glb profiles` command to list available profiles.
- Added the `default` profile with a starter package list.
- Added `glb prompt` command: installs the Starship binary and lets you
  pick a prompt preset (Default, Pure Prompt, Pastel Powerline, Nerd Font
  Symbols, Plain Text Symbols, No Runtime Versions), writing
  `~/.config/starship.toml` and wiring it into `~/.zshrc`.
- Added a bats test suite (`tests/`) covering package manager detection,
  the profile system (packages.txt parsing, dotfiles symlinking and
  backup), and the `glb` dispatcher's remove/update/restore/profiles
  commands.
- Added per-distro package name overrides (`_GLB_PACKAGE_OVERRIDES` /
  `glb_resolve_package_name` in `lib/package.sh`), so a profile's
  `packages.txt` can use one generic name (e.g. `fd`) and GLB will
  install the right package on each distro (e.g. `fd-find` on apt).
  `glb install`, `glb remove`, and the installed-check all resolve
  through this table.
- Added `lib/plugins.sh`: `glb restore` now vendors a small, curated set
  of zsh plugins (`zsh-autosuggestions`, `zsh-syntax-highlighting`) by
  git-cloning them into `~/.local/share/glb/plugins`, framework-free (no
  Oh My Zsh dependency).
- Populated the `default` profile with real dotfiles (`.zshrc`,
  `.gitconfig`, `.config/starship.toml`) and wired Starship installation
  and zsh plugin vendoring into `glb restore`, so restoring the `default`
  profile now sets up a complete, working shell in one pass.
- Unified aliases and tooling (`eza`, `bat`, `zoxide`, `fastfetch`,
  navigation shortcuts, apt shortcuts, guarded Homebrew shellenv) across
  bash, zsh, and fish, using Greg's existing fish config as the source of
  truth. Added `.bashrc` and `.config/fish/config.fish` to the `default`
  profile's dotfiles, and `eza`/`bat`/`zoxide`/`fastfetch`/`fish` to
  `packages.txt`. Bash and fish now use Starship too (previously
  zsh-only).
- Added a `GLB_SHELL` indicator to the prompt: each shell exports its own
  name with a unique circled-letter symbol (`Ⓑ bash`, `Ⓩ zsh`, `Ⓕ fish`)
  and the shared `starship.toml` displays it at the start of the prompt,
  so it's always visible which shell you're in when they get layered.
- Added `.config/wezterm/wezterm.lua` to the `default` profile's
  dotfiles: JetBrainsMono Nerd Font, Tokyo Night color scheme, minimal
  tab bar — written from scratch since Greg's WezTerm (Flatpak-installed)
  had no prior config. `glb restore` doesn't install WezTerm itself yet
  (Flatpak, no install mechanism for that in GLB — see Planned).
- Added `ranger` to the `default` profile's `packages.txt` plus a new
  `.config/ranger/rc.conf`: explicit `draw_borders`, and `vcs_aware`/
  `vcs_backend_git` so git status shows via ranger's built-in
  colored-letter indicators (avoids depending on an icon font).
- Added `docs/screenshots/` for test-confirmation screenshots and future
  tutorial images.
- Added a `font` method to `lib/extras.sh`/`extras.txt`: downloads a Nerd
  Fonts release zip, extracts it into `~/.local/share/fonts/<name>`, and
  refreshes the font cache. `default` and `new-to-linux` now both install
  JetBrainsMono Nerd Font this way (needed for `eza --icons`, and for
  `default`'s WezTerm config) — previously `glb restore` assumed the font
  was already present, which every prior test machine happened to have
  pre-installed by hand.
- Extended `glb update` to also cover what it previously missed:
  Starship (re-runs its installer if already present) and vendored zsh
  plugins (`git pull` on any plugin already cloned). `glb update
  [profile]` now takes an optional profile argument to also re-run
  that profile's `extras.txt` entries that are currently installed
  (`curl` re-runs the install script, `flatpak` runs the native
  `update` verb, `font` re-downloads and re-extracts). No confirmation
  prompt, matching `glb update`'s existing unprompted style.
- Added a gradient background, 90% window opacity, and a tmux-style
  `Ctrl+a` leader keybinding set (tabs, splits, vim-style pane
  navigation, zoom, a resize key-table, copy mode) to `default`'s
  `.config/wezterm/wezterm.lua`.
- Added `glb restore --from-manifest <path>`: applies a profile-shaped
  directory (`packages.txt` + optional `extras.txt`/`dotfiles/`) from
  anywhere on disk, not just `profiles/` or `snapshots/`, for a one-off
  custom install without adding a profile to the repo.
- Added `install.sh`, a curl-install bootstrap script
  (`curl -fsSL <url>/install.sh | bash`) that clones GLB itself into
  `~/.local/share/glb` (or updates it in place if already there) and
  prints the next command to run. Doesn't run `glb restore` itself -
  that's a separate, opinionated, interactive step. Requires the
  source repo to be publicly reachable.
- Added `ncdu`, `lazygit`, and `glow` to `developer`'s `packages.txt`,
  and `lazydocker` (via `extras.txt`, curl method - no native package
  on any of the four managers) - a disk usage analyzer, a TUI git
  client, a terminal markdown renderer, and a TUI for container
  management pairing with the existing Podman pick. `lazygit`/`glow`
  aren't as long-established as the rest of `developer`'s picks;
  package availability across all four managers isn't empirically
  verified yet, same caveat as the existing `gh` note.
- Added a `snap` extras method (`lib/extras.sh`): detects via `snap
  list <name>`, installs via `sudo snap install <name>
  [--<confinement>]`, updates via `snap refresh`, same
  pause/manual-step/skip UX as the existing curl/flatpak/font methods.
- Added `yazi` to the `default` profile, alongside `ranger` (not
  replacing it) - installed via the new `snap` method (`classic`
  confinement; not in apt's index on any Debian/Ubuntu-family distro)
  plus `snapd` in `packages.txt`. Ships with the git-status plugin
  (`yazi-rs/plugins:git`) pre-configured, vendored as a static dotfile
  under `dotfiles/.config/yazi/` rather than fetched via `ya pkg add`
  at restore time.
- Added `cpufetch` (James Tigert / kz6fittycent) to the `default`
  profile's `packages.txt` - a real native package on apt, dnf, pacman,
  and zypper, no per-distro override needed. Pairs with `fastfetch`'s
  general system-info banner as a dedicated CPU-architecture one.
  Debian/older-Ubuntu's apt package lags one point release behind
  upstream (1.06 vs 1.07) - a minor, tolerated gap, not chased further.

### Changed
- Switched the live resource monitor pick from `htop` to `btop` across
  `default`/`developer`/`server` - supersedes the original
  htop-over-btop call from 2026-08-06 (`btop` is judged the better
  tool now, not a case for carrying both).
- Fixed the `curl` extras method (`lib/extras.sh`) piping installer
  scripts to `sh` instead of `bash`. `sh` is `dash` on Debian/Ubuntu,
  which doesn't support bash-only syntax (e.g. `${VAR//pattern/repl}`)
  that's common in real-world curl-install scripts - found while
  adding `lazydocker`, whose official installer requires bash and
  would have silently failed under the old behavior. GLB itself
  already requires bash 5.x, so there's no reason extras shouldn't too.
- Changed `default`'s `.gitconfig` dotfile to stop hardcoding a
  personal git identity: it now only contains an `[include] path =
  ~/.gitconfig.local` directive, so anyone restoring `default` gets
  their own commits attributed correctly instead of someone else's
  name/email. Was broken for anyone but the original author; also
  part of getting the repo ready to go public.
- Replaced `default`'s `.config/wezterm/wezterm.lua` (the gradient/
  opacity/keybindings version above) with the simpler config that was
  actually already running on the maintainer's machine via an untracked
  `~/.wezterm.lua` - discovered during a `$HOME` cleanup that WezTerm
  had been silently preferring that stray file over the real
  GLB-managed one the whole time. See CLAUDE.md for the full writeup.

### Removed
- Removed WezTerm entirely from GLB's scope: the `flatpak wezterm
  org.wezfurlong.wezterm` entry in `default`'s `extras.txt`, the now-
  unneeded `flatpak` package dependency, and the
  `.config/wezterm/wezterm.lua` dotfile. Real time spent chasing
  Flatpak-sandbox and COSMIC-compositor interactions unrelated to
  GLB's actual job (shell/prompt configuration) made clear that
  managing a terminal emulator was scope creep. GLB now only
  configures whatever terminal a distro already ships.
- Removed the curated desktop-app picks (Firefox, LibreOffice, GIMP,
  VLC) from `new-to-linux`. Same reasoning as WezTerm's removal, one
  level up: these are easy for anyone to install themselves, and
  GLB choosing them on someone's behalf is a bigger commitment than a
  shell-bootstrapping tool should make.
- Removed the `new-to-linux` profile entirely. Without its desktop-app
  picks it had shrunk to a near-duplicate of `default`'s shared shell
  setup, so rather than maintain two profiles this similar, it was
  retired the same day its distinguishing content was removed. The
  terminal-onboarding mission it served isn't profile-specific - it's
  what GLB's shared shell/prompt setup is built to do regardless of
  which profile someone picks.
- Removed `docs/reference/debian-server-cheat-sheet.md`: personal
  SSH/SCP/Samba reference material for the author's own home server,
  including its real LAN IP and username - unrelated to GLB itself,
  and not appropriate to carry into a public repo.
- New project-wide principle (see `docs/PHILOSOPHY.md`, "Enhance the
  Terminal You Have, Don't Replace It" and `docs/PROJECT.md`'s
  Non-Goals): GLB does not install GUI applications of any kind -
  terminal emulators included. Everything GLB manages must run inside
  whatever terminal the user already has.

### Fixed
- Fixed `developer`: `neovim` was never in `profiles/developer/
  packages.txt` (only in `default`'s), so `nvim` didn't run on this
  profile at all - Fresh was the only editor installed. Added
  `neovim` alongside Fresh, matching how `default` pairs the two.
  Found testing `developer` for real on CachyOS.
- Fixed `default`'s zsh `starship.toml`: roughly half its Nerd Font
  glyphs (the git-branch symbol, all five language-module icons, half
  the OS icons, and the powerline separator arrows between prompt
  segments) were silently empty strings in the tracked file, present
  since the very first commit that added it. Root cause: every glyph
  in the Basic Multilingual Plane's Private Use Area (`U+E000`-
  `U+F8FF`) was missing, while every glyph in the Supplementary
  Private Use Area-A (`U+F0000`+, which requires UTF-16 surrogate
  pairs) survived intact - confirmed by diffing codepoint-by-codepoint
  against a freshly `curl`-fetched copy of the real, current, official
  Tokyo Night preset. Rebuilt the file from those verified bytes, kept
  the existing `$cmd_duration` customization, and reused `$time`'s
  clock icon for `$cmd_duration` (its own icon had been empty since
  the commit that added it, so there was no correct original to
  recover). No `glb restore` re-run needed to pick this up on an
  existing machine - `~/.config/starship.toml` is a live symlink, so a
  plain `git pull` in the GLB checkout is enough.
- Fixed `install.sh`'s documented one-liner using `curl | sh` when the
  script itself requires bash (`set -o pipefail`, a bash-only option -
  `sh` is `dash` on Debian/Ubuntu, which rejects it at runtime with
  `set: Illegal option -o pipefail`). Found via a real end-user test
  on a fresh machine, not caught by the test suite, since the bats
  tests invoke the script via `bash install.sh` directly rather than
  through the documented `curl | sh` pipe. Changed every reference
  (`README.md`, `install.sh`'s own header comment,
  `docs/ARCHITECTURE.md`) to `curl | bash`.
- Fixed a real `pam_faillock` lockout bug: sudo-gated package
  install/remove/update calls used plain `sudo`, which on a no-TTY
  invocation still triggers a real `pam_unix` auth-failure attempt -
  on Arch-based distros with `pam_faillock` enabled, this could lock a
  user out of their own terminal after a few sudo-gated steps. New
  `glb_sudo` helper (`lib/utils.sh`) uses plain `sudo` when a real TTY
  is available (normal interactive password prompt still works
  exactly as before) and only falls back to non-interactive `sudo -n`
  when there isn't one, avoiding the auth attempt `pam_faillock`
  counts. The manual-step fallback message always shows the plain
  interactive `sudo ...` form for copy-pasting.
- Fixed the `ls`/`ll`/`la`/`l` eza aliases (all profiles, all three
  shells) never showing per-file git status indicators in file
  listings, even inside a git repo. The aliases passed `--icons` but
  never `--git` - eza only queries/displays Git status when explicitly
  told to. Confirmed via full git history that this flag was never
  present in any commit, so it wasn't a regression, just never wired
  up. Ranger showing this correctly the whole time is unrelated - its
  `rc.conf` enables its own separate `vcs_aware`/`vcs_backend_git`.
- Fixed zypper not being detected as an available package manager.
- Fixed `glb restore` silently reporting success when a package failed
  to install or a dotfile couldn't be symlinked/backed up. Failures
  are now logged individually and `glb_apply_profile` returns non-zero
  when any occur.
- Fixed zsh history being effectively disabled (`HISTSIZE=30`,
  `SAVEHIST=0`, no `HISTFILE`) since dropping Oh My Zsh, which used to
  configure this automatically. `.zshrc` now sets it explicitly, which
  broke Ctrl-R (fzf history search) in zsh specifically — bash and fish
  were unaffected.
- Fixed the sudo-gated manual-step pause (`glb_prompt_manual_step`)
  never actually waiting for the user when triggered from
  `glb_apply_profile_packages`/`glb_apply_profile_extras`. Both loops
  read `packages.txt`/`extras.txt` via `done < "$file"`, which binds
  stdin for the whole loop body to that file — so the manual step's
  interactive `read -p` silently consumed the *next line of the
  manifest* instead of waiting on the real terminal, and anything
  listed after a failed package/extra vanished without being
  processed. Fixed by reading each manifest on fd 3 instead of stdin.
- Fixed two `tests/export.bats` tests silently relying on the real
  host's package manager instead of their stubs, which only passed by
  accident on non-pacman/non-dnf hosts; they now override
  `glb_detect_package_manager` directly so the apt/zypper-specific
  branches they exercise actually run regardless of the real host.
- Fixed `developer` and `server`'s `starship.toml` still shipping the
  original 2026-08-06 glyph-corruption bug (git-branch symbol, all five
  language-module icons, half the OS icons, powerline separators all
  silently empty) — the 2026-08-10 byte-level fix only ever touched
  `default`'s copy. Confirmed via the same codepoint-level technique
  that found the original bug: `developer`/`server` had 0 glyphs in the
  BMP Private Use Area range (`U+E000`-`U+F8FF`) versus `default`'s 25,
  with the unaffected astral-PUA range (14 glyphs, surrogate pairs)
  matching on all three — the exact signature of the original bug.
  Fixed by raw byte-copying `default`'s already-verified-correct file
  over both (never hand-typing/regenerating the glyphs through any text
  pipeline, per this file's own hard-won lesson), then reapplying each
  file's own small pre-existing wording difference (an em-dash vs a
  hyphen, "doesn't" vs "does not" in the header comment). Verified: all
  three files now show identical BMP-PUA/astral-PUA counts (25/14), and
  `starship prompt --path .` renders cleanly against all three with no
  parse warnings.
- Added `scan_timeout = 1000` to all three profiles' `starship.toml`
  (previously unset, so every restore ran on Starship's own tight 30ms
  default) — ported from the same fix on GWB, GLB's Windows sibling,
  after it hit a real `Scanning current directory timed out` warning
  there (measured ~305ms scanning a real slow directory before landing
  on 1000ms as a safe margin). Not yet hit as a live symptom on GLB
  itself, but the same latent gap existed here too - preemptive, not
  reactive.
- Fixed `default`/`server`'s `yazi` extras.txt entry pausing every
  restore on pacman: it only ever checked/installed via `snap`, but
  `snapd` is confirmed AUR-only on Arch, so every restore tried (and
  failed) to install `snapd`, then tried (and failed) to install
  `yazi` via snap - two manual-step pauses for a tool that actually has
  a real native pacman package. New `_GLB_SNAP_NATIVE_OVERRIDES`
  (`lib/extras.sh`) routes `yazi` through the package manager instead
  of snap on pacman specifically; new `_GLB_PACKAGE_SKIP`
  (`lib/package.sh`) skips `snapd` there outright since nothing needs
  it anymore. Verified via dry-run, the bats suite, and real
  `default`/`developer`/`server` restores (twice each, confirming
  idempotency) on a fresh vanilla Arch/Xfce VM - zero pauses, zero
  sudo calls needed on the re-run.

---

## [0.1.0] - 2026-08-02

### Added

- Initial GitHub repository
- Initialized the Git repository
- Documentation structure
- Debian Server Cheat Sheet
