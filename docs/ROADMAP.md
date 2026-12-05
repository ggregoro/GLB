# GLB Roadmap

## Purpose

This roadmap outlines the planned evolution of Greg's Linux Bootstrap (GLB).

The roadmap is intended to communicate the long-term direction of the project rather than serve as a strict schedule. Priorities may change as the project evolves.

---

# Version 0.1 — Foundation ✅

Establish the core architecture.

### Completed

- Project structure
- Git repository
- Documentation framework
- Logging module
- Utility module
- System detection module
- Banner module
- Command dispatcher
- Coding standards

---

# Version 0.2 — Installation Engine

Develop the core installation framework.

### Planned

- Package installation engine
- Distribution abstraction
- Package manager interface
- Module execution framework
- Installation verification
- Error recovery
- ~~**Known issue: `pam_faillock` sudo lockout**~~ **Fixed (2026-08-09).**
  Every sudo-gated call site in `lib/package.sh` (install/remove/update)
  used plain `sudo <cmd>`, which on a sandboxed/no-TTY restore still
  counts as a real `pam_unix` auth failure — on Arch-based distros with
  `pam_faillock` enabled (`deny=3` by default), a restore with 3+
  sudo-gated packages/extras could lock the real user out of their own
  terminal, confirmed twice on real hardware (CachyOS, EndeavourOS VM).
  Fixed with a new `glb_sudo` helper (`lib/utils.sh`): uses plain
  `sudo` when a real TTY is available on stdin (`[[ -t 0 ]]`), so
  someone running `glb` directly in their own terminal still gets the
  normal interactive password prompt exactly as before — only falls
  back to `sudo -n` (non-interactive, fails immediately without a real
  auth attempt) when there's no TTY to prompt through, which is
  exactly the no-TTY/automated case that was tripping `pam_faillock`.
  The command shown in the manual-step fallback message is always the
  plain interactive `sudo ...` form (never `-n`), since a human
  copy-pasting it needs the real prompt. `lib/prompt.sh`'s Starship
  install doesn't call `sudo` directly (its own curl-installer script
  does, outside GLB's control), so it wasn't part of this fix.
- ~~Pause/resume for sudo-gated steps~~ **Done (2026-08-06)** —
  `glb_install_package` now pauses on a failed install, prints the exact
  command to run manually, and waits for confirmation (or a skip)
  instead of failing the whole restore outright. See CLAUDE.md for
  details.
- ~~Non-package-manager installs (flatpak, AppImage, curl-install
  scripts)~~ **Done for curl/Flatpak (2026-08-06)** — new
  `lib/extras.sh` + per-profile `extras.txt`, reusing the same
  pause/resume prompt above on failure. Not AppImage — no real
  candidate for it yet. Closes the Fresh (code editor) and WezTerm
  install gaps in `default`/`new-to-linux`. See CLAUDE.md for details.

---

# Version 0.3 — Profiles

Introduce workstation profiles.

### Planned

- **Greg's Recommended ⭐** — fulfilled by `profiles/default`, which
  has been Greg's real, working daily-driver setup (not a placeholder)
  since 2026-08-05. No separate "Recommended" profile needed.
- ~~New to Linux~~ **Retired entirely (2026-08-09).** Originally
  (2026-08-06) curated picks for people switching from Windows/macOS
  who don't yet know the Linux-native equivalents of the software
  they're used to: Firefox, LibreOffice, GIMP, VLC, plus the shared
  shell setup. Superseded the same day it was built out further
  (2026-08-09) when Firefox/LibreOffice/GIMP/VLC were removed per the
  "Terminal-First, Not Terminal-Only" principle in `docs/PHILOSOPHY.md`
  — they were padding rather than a deliberate pick that complemented
  the terminal-onboarding mission (the "no GUI applications" rule that
  originally produced this removal was later relaxed, 2026-08-30, but
  the padding judgment stands). Without the desktop-app picks, the
  profile had shrunk to a near-
  duplicate of `default`'s shared shell setup (same dotfiles minus
  `.gitconfig`/ranger, plus Fresh — which `default` already has too),
  so rather than maintain two profiles this similar, it was retired
  outright the same day. The terminal-onboarding mission it served
  isn't a profile-specific job — see `docs/PROJECT.md`'s Target
  Audience section: it's what GLB's shared shell/prompt setup is built
  to do for *any* profile, which is also why the project's messaging
  was resharpened around "the terminal is the barrier" the same day
  (see CLAUDE.md).
- **Developer ✅ (2026-08-07)** — the "who is this for" question from
  the 2026-08-06 brainstorm resolved as someone newer to development
  who wants a complete kit without researching every tool choice
  (same value prop as New to Linux), built as `profiles/developer`:
  Podman (containers, chosen over Docker), gcc+make (build toolchain),
  jq, GitHub CLI (`gh`), htop, mise (language version manager, chosen
  over per-language tools like nvm/pyenv/rustup), Fresh (code editor)
  — plus the same unified bash/zsh/fish + Starship shell setup as the
  other profiles, with a guarded `mise activate` block added to each
  shell's dotfile. See CLAUDE.md for the full reasoning and forks.
- **Server ✅ (2026-08-07)** — same audience resolution as Developer
  (someone newer to server admin), built as `profiles/server`: ufw
  (firewall, chosen over firewalld), rsync + restic (backup, restic
  chosen over borgbackup), fail2ban, htop — plus the same shell setup.
  Unattended security updates deliberately **not** included — no
  single package name resolves across all four package managers (see
  CLAUDE.md and the comment in `profiles/server/packages.txt`);
  needs a new mechanism before it can be added.

**Dropped (2026-08-09):** "Minimal" and "Custom" were both left as
bare, undefined placeholders since this version was first written.
Now that `new-to-linux` was retired (2026-08-09) rather than becoming
"Minimal," and `default`/`developer`/`server` cover every real use
case identified so far, both were dropped from the roadmap rather than
carried indefinitely as open-ended ideas with no real scope behind
them. Revisit only if a genuine, concrete need for either surfaces.

Profiles will define complete workstation experiences rather than individual package selections.

`ranger` (added to `profiles/default`'s `packages.txt` on 2026-08-05, see
CLAUDE.md) is default-on for Greg's own profile but shouldn't necessarily be
default-on for every future profile — e.g. `server` may not want a TUI
file manager. Once per-profile package selection exists, packages like
this should be opt-in per profile rather than baked into a shared list.

**Historical note (superseded by the retirement above):** the "New to
Linux" profile was originally framed as targeting a different value
proposition from the others — the rest of GLB solves *restoring your own
exact setup*, but someone installing their first Linux distro doesn't
have a setup to restore, their problem is not knowing what's good.
That framing is why the profile existed as a distinct thing at all; once
its distinguishing content (curated desktop apps) was removed, the
distinction collapsed and the profile was retired rather than kept as a
near-duplicate of `default`.

---

# Version 0.4 — Shell Frameworks

Expand shell support.

### Completed

- **Bash enhancements** — `default`'s `.bashrc` (aliases for
  `eza`/`bat`/`zoxide`, apt/dnf/pacman/zypper-aware package shortcuts).
  ~~A plain Linux Mint/Debian-style prompt by deliberate design
  choice~~ **superseded 2026-09-11** — see the tri-shell Starship prompt
  entry under Post-1.0 add-ons below.
- **Fish configuration** — `config.fish`, the same shared alias set as
  bash/zsh. ~~A hand-rolled Pure-style prompt (`fish_prompt`/
  `fish_right_prompt`, no plugin manager)~~ **superseded 2026-09-11** —
  see the tri-shell Starship prompt entry under Post-1.0 add-ons below.
- **Zsh configuration** — `.zshrc`, Starship with the Tokyo Night
  preset, plus framework-free vendored plugins (`zsh-autosuggestions`,
  `zsh-syntax-highlighting` via `lib/plugins.sh`).
- **Prompt selection and configuration** — `glb prompt` (Starship
  install + preset picker, `lib/prompt.sh`) for zsh, plus the
  per-shell distinct prompts each profile ships by default.

### Not pursued (contradicts a later design decision)

- ~~Oh My Zsh integration~~ / ~~Fisher integration~~ / ~~Bash-it
  evaluation~~ — GLB's actual direction went the opposite way:
  `default`'s own setup *removed* Oh My Zsh in favor of vendoring
  `zsh-autosuggestions`/`zsh-syntax-highlighting` directly (no
  framework dependency), and fish has no plugin manager at all (Fisher
  or otherwise) — its prompt is Starship-driven, not a vendored fish
  plugin. See `docs/PHILOSOPHY.md`'s "Curate, Don't Reinvent"
  section for why: bringing in a framework's extra weight for what a
  few vendored plugins already solve isn't worth it. These three
  bullets are left here, struck through, as a record that they were
  considered and explicitly not chosen — not an oversight.

---

# Version 0.5 — User Experience

Improve the installation experience.

### Completed

- **Rollback/undo (2026-08-06).** `glb restore --undo` walks `$HOME`
  for `*.glb-backup` files left by `glb_apply_profile_dotfiles` and
  swaps each one back into place, removing the GLB-created symlink.
  Skips (doesn't clobber) any destination that's no longer a symlink,
  since that means it was touched since the restore. See CLAUDE.md.
- **Installation preview (2026-08-06).** `glb restore <profile>
  --dry-run` (flag can go before or after the profile name) prints
  what packages/extras/starship/zsh plugins/dotfiles would
  install/symlink/back up, without doing any of it — verified with a
  fully-stubbed sudo/apt/flatpak/starship/curl/git sandbox to confirm
  zero real side effects. Threaded a `dry_run` parameter through
  `glb_apply_profile_packages`/`_extras`/`_dotfiles` (`lib/profile.sh`,
  `lib/extras.sh`) plus `glb_install_starship`/`glb_install_zsh_plugins`
  (`lib/prompt.sh`, `lib/plugins.sh`), exactly as planned — no new
  mechanism needed. See CLAUDE.md.
- **Interactive profile picker (2026-08-06).** `glb restore` with no
  profile name shows a numbered menu (`glb_restore_interactive`,
  `lib/profile.sh`) reusing the same UX pattern as
  `glb_configure_starship` (`lib/prompt.sh`), and applies whichever
  profile is chosen — `--dry-run` still works, picked before or after
  the (absent) profile name. `glb_apply_profile` itself is untouched
  (still defaults to `default` for direct/scripted callers); only the
  dispatcher routes a truly-empty profile argument to the picker. See
  CLAUDE.md.
- **Shell completions for `glb` itself (2026-08-06).** New
  `completions/` directory (`glb.bash`, `_glb` for zsh, `glb.fish`)
  plus `lib/completions.sh`, called from `glb_apply_profile` like the
  other install steps: symlinks `glb` itself into `~/.local/bin` (a
  prerequisite this didn't have before — nothing previously put `glb`
  on `PATH`) and each shell's completion file into its standard
  auto-loaded location. `.bashrc`/`.zshrc` (both profiles) gained a
  `~/.local/bin` `PATH` export; `.zshrc` also gained `fpath`+`compinit`
  since zsh had no completion system initialized at all before this.
  `bash-completion` added to both profiles' `packages.txt`. See
  CLAUDE.md — including a real `GLB_ROOT` symlink-resolution bug this
  surfaced and fixed.
- **Guided configuration wizard (2026-08-07)** — closes out the last
  four Version 0.5 bullets (express installation, guided wizard,
  configuration summary, progress reporting) as one small feature, not
  four separate ones: see `docs/design/guided-wizard.md`. Express
  installation and progress reporting needed no new code (they're the
  existing direct `glb restore <profile>` path and the existing
  step-by-step log lines, respectively). The guided wizard and
  configuration summary are the same thing: `glb restore` with no
  profile name now lists each profile with a one-line description
  (`profiles/<name>/description.txt`), automatically shows a
  `--dry-run` preview of whichever one is chosen, and asks for
  confirmation before actually applying it — the new default behavior
  for the no-argument path. Discovery-only, no per-package
  customization, per the doc's scope. See CLAUDE.md for the full build.

### Planned

(none — all Version 0.5 items are complete)

---

# Version 0.6 — Configuration Management

Improve reproducibility.

### Planned

- **Installation manifests — done (2026-08-09).** See
  `docs/design/installation-manifests.md`. Scoped as "bring your own
  external manifest" (of three candidate meanings considered):
  `glb restore --from-manifest <path>` applies a profile-shaped
  directory (`packages.txt` + optional `extras.txt`/`dotfiles/`) from
  *any* path on disk, not looked up by name under `profiles/` or
  `snapshots/` like every other restore mode — the point is running a
  one-off custom install without adding a profile to the repo. Built
  as `glb_apply_manifest` (`lib/profile.sh`), duplicating
  `glb_apply_profile`'s body rather than refactoring it, same
  reasoning `glb_apply_snapshot` already established. **Version 0.6 is
  now fully complete** — this was the last item with no plan written
  at all.
- **Configuration export/import — done (2026-08-07).** All three
  pieces of `docs/design/state-export-import.md`'s plan are now built:
  - `glb export` captures the current machine's explicitly-installed
    packages (reverse-mapped through `_GLB_PACKAGE_OVERRIDES` back to
    canonical names) plus every dotfile any local profile tracks that
    actually exists in `$HOME`, into a profile-shaped
    `snapshots/<hostname>-<date>/` directory — same
    `packages.txt`/`dotfiles/` shape `glb restore` already understands,
    plus `shell.txt` and `metadata.yaml`. Snapshots are committed
    in-repo (decided 2026-08-07), so cross-machine diffing rides the
    existing `git fetch` workflow for free.
  - `glb diff <a> <b>` compares two profile-shaped directories (either
    name is looked up in `profiles/` then `snapshots/`, so it can
    compare a snapshot against the profile it should match, two
    snapshots from different machines, or two profiles) for package and
    dotfile drift, exiting 0 if identical or 1 if any differences were
    found (matching `diff`'s own convention).
  - `glb restore --from-snapshot <name>` applies a snapshot the same
    way `glb restore <profile>` applies a profile (packages, extras,
    prompt/plugins, dotfiles) — since a snapshot is the exact same
    shape as a profile, this reuses the existing restore engine almost
    verbatim.
  - Verified end-to-end for real on the openSUSE VM, including a full
    export -> diff -> restore --from-snapshot --dry-run round-trip. See
    CLAUDE.md for the full build notes, including a real zypper
    limitation (no manual-vs-dependency package tracking) and a real
    scope gap (extras.txt-installed packages aren't reverse-mapped to
    their canonical name yet).
- **Repair existing installations (2026-08-07).** See
  `docs/design/repair.md`. Most "repair" scenarios turned out to
  already be solved by `glb restore <profile>`'s existing idempotency
  (a second restore already comes back clean, reinstalling anything
  missing) — the real gap was just a one-shot convenience command:
  `glb repair <profile>` does an ephemeral export + diff against the
  profile (no snapshot saved to disk), then offers to re-run `glb
  restore` if drift is found. Built entirely from existing pieces
  (`glb export`'s and `glb diff`'s own internals), no new detection
  mechanism. Deliberately deferred: deepening the installed-checks
  themselves to catch real corruption (concrete known gap:
  `glb_install_zsh_plugins` only checks that a directory exists, not
  that the clone inside it is complete) — worth doing once real
  corruption cases actually show up, not pre-emptively.
- **Update installed components — done (2026-08-07).**
  See `docs/design/update-components.md`. `glb update` already covered
  system packages; now also updates everything else GLB installs
  outside the package manager: Starship (`glb_update_starship`,
  `lib/prompt.sh` — re-runs the installer if already present, no-op
  otherwise) and vendored zsh plugins (`glb_update_zsh_plugins`,
  `lib/plugins.sh` — `git pull` on any plugin already cloned). `glb
  update` gained an optional profile argument (`glb update [profile]`)
  — with a profile given, also re-runs that profile's already-installed
  `extras.txt` entries via new `glb_update_profile_extras`/
  `_glb_update_extra` (`lib/extras.sh`): `curl` re-runs the install
  script, `flatpak` uses the native `update` verb (not `install`),
  `font` re-downloads and re-extracts. No confirmation prompt anywhere,
  matching `glb update`'s existing unprompted style — a deliberate
  difference from the guided wizard/`glb repair`'s confirm-first
  pattern, since this extends an existing command's established
  convention rather than inventing a new one. GLB updating its own code
  stayed explicitly out of scope, as planned.
  - Dispatcher validates an explicitly-given profile name exists
    (`Profile not found: <name>`, same wording as every other
    profile-taking command) before doing anything.
  - 17 new bats tests across `tests/prompt.bats`, `tests/plugins.bats`,
    `tests/extras.bats`, and `tests/dispatcher.bats`. **Real gotcha
    caught by the dispatcher-level tests, not the unit tests:** this
    laptop has a genuine `starship` binary on `PATH` outside the test
    sandbox (`STUB_BIN` is prepended to, not a replacement for, the
    real `PATH`) — the pre-existing "glb update runs the package
    manager's update commands" test started failing because
    `glb_update_starship` found that real binary and attempted a real
    network install via unstubbed `curl`/`sh`. Fixed by stubbing
    `curl`/`sh` to safe no-ops in `tests/dispatcher.bats`'s shared
    `setup()`, the same PATH-bleed class of issue already documented
    elsewhere in this file for `fresh`/`starship`. 201/202 bats tests
    pass overall — the one failure is a pre-existing, unrelated zypper
    test that also fails on unmodified `main` on this apt machine.
  - **Real, for-real verification on a real machine (2026-08-07):**
    bare `./glb update` run for real —
    `sudo apt upgrade`/Starship's reinstall both failed cleanly with
    zero side effects (no TTY for sudo), zsh plugins updated
    unprompted (`zsh-syntax-highlighting` fast-forwarded a real
    upstream commit). Greg then ran the two printed sudo-gated
    commands himself; confirmed afterward via `starship --version`
    (`1.26.0`, `/usr/local/bin/starship`) that the update genuinely
    took. `glb update`'s system/starship/plugins path is now confirmed
    on real hardware. Still only bats-verified: `glb update <profile>`'s
    `extras.txt` re-run path.

---

# Version 0.7 — Cross-Distribution Support

Expand platform support.

### Target Distributions

- **Debian ✅** — apt confirmed via a real `glb restore default` on an
  actual Debian 13 daily-driver machine (2026-08-06). Zero package
  overrides needed. **Debian 13 with KDE Plasma 6.3 confirmed
  2026-11-05** on a fresh test VM (Wayland): GLB installed with the
  `install.sh` one-liner, `glb restore default` ran clean end to end
  on `1.1.0` plus the fixes since, and the bats suite passed in full
  (Debian's own `bats` package). The only snag was not GLB's: the
  Ghostty snap stays out of `PATH` and the app menu until you log out
  and back in (see `docs/fresh-vm-verification.md`, Part 2).
- **Ubuntu ✅ (via derivatives)** — apt confirmed via real restores on
  Ubuntu-based distros: Pop!_OS (daily-driver laptop plus a dedicated
  test VM), Linux Mint 22.3, and Zorin OS. Stock Ubuntu itself hasn't
  been separately tested, but it's the same package manager, confirmed
  clean across every derivative tried.
- **Pop!_OS ✅** — the most extensively tested target: a real
  daily-driver laptop plus a dedicated test VM where every profile has
  been restored for real, including the rollback/undo and dry-run
  paths. Also the first genuine post-scope-narrowing, real-end-user
  verification (2026-08-09): a fresh Pop!_OS VM, GLB cloned from the
  now-public GitHub repo (not a dev-connected checkout), `default`
  chosen via the interactive picker, real sudo password entry at the
  prompt. Worked cleanly end-to-end except the already-documented
  `fastfetch`-not-in-apt's-index gap, which reproduced exactly as
  expected. See CLAUDE.md for the full writeup. *(That gap is closed as
  of 2026-09-07: `fastfetch` moved to the `github-release` extras
  method, so apt targets get the upstream tarball with no manual-step
  pause.)*
- **Fedora ✅** — dnf confirmed via a real `glb restore default` on a
  Fedora 44 Workstation test VM (2026-08-05). Zero package overrides
  needed. **Fedora 45 Workstation (GNOME 51) confirmed 2026-11-04**,
  the day after its release, on a fresh test VM (installed to disk,
  fully updated, RPM Fusion enabled): GLB cloned from the public repo
  into `~/.local/share/glb`, `glb restore default` ran clean end to
  end with no manual fixes. Kitty, Starship, fastfetch and the snap
  route for Ghostty (incl. the `/snap` symlink) all worked on GLB
  `1.1.0` plus the fixes since.
- **Arch Linux ✅** — pacman confirmed via a real `glb restore default`
  plus `new-to-linux`'s pacman-specific overrides (`libreoffice` →
  `libreoffice-fresh`, `gh` → `github-cli`) on a CachyOS (Arch-based)
  test VM (2026-08-05, 2026-08-07). Independently reconfirmed on a
  second, separate Arch-based machine — an EndeavourOS test VM
  (2026-08-08): zero `_GLB_PACKAGE_OVERRIDES` gaps, all four extras
  methods (curl/flatpak/font/starship-installer) working, and a clean
  idempotent second restore. Also where the `pam_faillock` lockout
  issue above was root-caused — see the Version 0.2 known-issue entry.
  **Vanilla Arch itself (not just Arch-based derivatives) confirmed
  2026-08-16** on a fresh Arch/Xfce VM — all three profiles
  (`default`/`developer`/`server`) restored for real, twice each,
  fully idempotent both times; zero `_GLB_PACKAGE_OVERRIDES` gaps. Also
  where the `yazi`/`snapd` pacman fix (routes `yazi` through its native
  package instead of snap, skips the AUR-only `snapd`) was found and
  fixed — see CLAUDE.md for the full writeup.
- **Manjaro ✅** — confirmed 2026-08-15 on a fresh Manjaro (Gnome) VM.
  `snapd` is genuinely in Manjaro's own `extra` repo (unlike CachyOS/
  EndeavourOS, where it's AUR-only), so this is a real gap of its own:
  the package installs but its systemd units aren't enabled by default,
  needing a one-time manual `systemctl enable --now snapd.socket`/
  `snapd.apparmor` before `yazi` installs via snap. See CLAUDE.md for
  the full writeup, including the `--from-manifest` custom-prompt
  variant tested on the same VM.

All four package managers GLB supports (apt, dnf, pacman, zypper) are
now confirmed clean end-to-end across real hardware and VMs — see
CLAUDE.md's Roadmap section for the full per-distro verification
history. Note: zypper/openSUSE isn't on this target-distro list at all,
despite being a fully supported package manager that's since received
the deepest real-world testing of any distro here (the original
cross-distro pass, per-distro package overrides, and the entire
state-export-import feature set were all verified on an openSUSE VM) —
worth adding explicitly if openSUSE becomes a stated target, rather
than left as an unlisted extra.

Additional distributions will be added as independent modules when practical.

---

# Version 1.0 — Stable Release ✅

Deliver the first stable version of GLB.

### Goals

- **Stable installation engine ✅** — pause/resume for sudo-gated
  installs, dry-run preview, rollback/undo, guided wizard, repair, and
  extensive real-hardware/VM verification across every shipped feature.
  See CLAUDE.md's Roadmap section for the full history.
- **Profile system ✅** — `default`/`developer`/`server`, the
  interactive picker, `--from-snapshot`, and `--from-manifest`.
- **Modular architecture ✅** — `lib/*.sh` modules sourced by the `glb`
  dispatcher. See `docs/ARCHITECTURE.md`.
- **Reliable cross-distribution support ✅** — apt, dnf, pacman, and
  zypper all confirmed clean end-to-end. See Version 0.7 above.
- **Comprehensive documentation ✅** — `README.md`, this roadmap,
  `ARCHITECTURE.md`, `PHILOSOPHY.md`, `PROJECT.md`,
  `CODING_STANDARDS.md`, design docs, and an extensively detailed
  `CLAUDE.md`.
- **Community-ready project ✅** — repository is now public
  (2026-08-18), MIT licensed. See `docs/PROJECT.md`'s Release Strategy
  and `CLAUDE.md`'s "Repository is now public" Working notes entry.

Marked complete 2026-08-18, per Greg: real-hardware verification (a
fresh Arch Linux Cosmic install on a real machine) ran end-to-end
exactly as designed. Small add-ons are still expected from time to
time, but the project itself is considered essentially done.

### Post-1.0 add-ons

- **Neovim + LazyVim config (2026-08-30) ✅** — every profile
  (`default`/`developer`/`server`) now vendors the real, public
  [LazyVim/starter](https://github.com/LazyVim/starter) template as a
  normal tracked dotfile, no external repo or credentials required.
  Revised the same day from an initial private-repo-clone design once
  it became clear a public project's built-in feature shouldn't depend
  on the maintainer's personal repo access. See `docs/design/nvim-lazyvim.md`.

- **Scope relaxed: GUI apps allowed when curated (2026-08-30) ✅** —
  GLB's "no GUI applications, terminal emulators included" rule was
  dropped. GUI apps are now in scope when they're a deliberate,
  opinionated pick that complements the terminal-first mission —
  installed and lightly configured, never vendor-managed, and never a
  general app menu. The WezTerm/`new-to-linux` history stands as the
  "install, don't vendor-manage" guidance the old rule produced. See
  `docs/PHILOSOPHY.md` ("Terminal-First, Not Terminal-Only").

- **Ghostty for Yazi image preview (2026-08-30) ✅** — the first GUI
  pick under the relaxed scope. `default` installs Ghostty as the
  graphics-capable terminal Yazi's image preview needs where a distro's
  default provides none (COSMIC Terminal has no inline image protocol,
  and its `chafa` is too old for Yazi's ASCII fallback). Installed via
  `snap`, routed to the native package on pacman/zypper; never set as
  the default terminal; launched on demand by a portable `yazi.desktop`
  entry. Binding a key to that launcher is a documented per-desktop
  manual step. See `docs/design/ghostty-yazi.md`.

- **Tri-shell Starship prompt for `default` (2026-09-11) ✅** —
  reverses the Version 0.4 "deliberate design choice" of a native,
  non-Starship bash prompt and hand-rolled fish prompt. All three of
  `default`'s shells (bash/zsh/fish) now run the same Starship
  (Tokyo Night-based, `$cmd_duration` added) layout, distinguished only
  by accent color — bash green, fish blue, zsh orange (new) — with
  solid black `$directory` text in all three. Each shell sets its own
  `STARSHIP_CONFIG` explicitly (`~/.config/starship-bash.toml`/
  `starship-fish.toml`/`starship.toml`) rather than relying on any one
  shell being the unset default — a deliberate defense against a real
  class of bug (one shell's `STARSHIP_CONFIG` leaking into another's
  environment and silently overriding its colors) seen on an unrelated
  personal setup outside this repo. Scoped to `default` only —
  `developer`/`server` keep their own separate, unrelated dotfiles.
  fish's old `fish_prompt`/`fish_right_prompt` functions were removed
  entirely in favor of Starship.

- **`neovim` fixed on apt for real (2026-09-11) ✅** — apt's `neovim`
  (0.9.5) is far below LazyVim's floor (>= 0.11.2), a known gap since
  the original Neovim + LazyVim add-on above, hit for real on Greg's
  E7450 twice (2026-09-06, again 2026-09-11). Moved `neovim` from
  `packages.txt` to `extras.txt` in all three profiles, via a new
  `github-release-tree` method that extracts a current upstream Neovim
  build's whole `bin`/`lib`/`share` tree into `~/.local` — a plain
  single-binary `github-release` grab was tried and confirmed broken
  (Neovim can't find its own runtime files without `lib`/`share`
  alongside the binary). dnf/pacman route to the native package
  instead (both confirmed current); zypper isn't verified either way
  yet. See `docs/design/nvim-lazyvim.md`.

**Cut as `1.1.0` on 2026-09-12, per Greg:** confirmed via real
`glb restore default` end-to-end runs on the E7450 (Pop!_OS/apt), an
openSUSE VM (zypper), and a CachyOS VM (pacman) — "ran perfectly end to
end" on all three, with the neovim fix above closing the last known
issue. Fedora (dnf) not yet re-verified against this release at the
time (since confirmed on Fedora 45, 2026-11-04). Everything
in this "Post-1.0 add-ons" section ships in `1.1.0`; see `CHANGELOG.md`'s
`[1.1.0]` entry for the itemized list.

- **`.bash_profile` added to all three profiles (2026-09-12) ✅** —
  found immediately on the Fedora `1.1.0` re-verification pass above:
  bash's login-shell startup file (`.bash_profile`) was never shipped,
  so on any environment where the OS's own default doesn't already
  source `.bashrc` for login shells, GLB's entire `.bashrc` — Starship
  prompt included — silently never loaded. `fish`/`zsh` were unaffected
  (always read their own rc file). Fixed with the standard portable
  `.bash_profile` one-liner in all three profiles.

- **Fedora classic-snap installs fixed (2026-09-12) ✅** — the same
  Fedora re-verification pass found `yazi`/`ghostty` both failing with
  `classic confinement requires snaps under /snap or symlink from
  /snap to /var/lib/snapd/snap`. Fedora's `snapd` package doesn't
  create that symlink itself, unlike apt-family distros. New
  `_glb_ensure_snap_dir` helper creates it on first snap install,
  no-op anywhere `/snap` already exists.

- **`yazi` moved off `snap` (2026-09-12) ✅** — Greg's design call after
  the pattern above: avoid `snap` wherever a real alternative exists,
  since every cross-distro bug this project has hit traces back to it.
  `yazi` publishes real GitHub release binaries, so it moves to
  `github-release` the same way atuin/fastfetch/neovim did. `server`
  no longer needs `snapd`/`snap` at all as a result. `ghostty` stays on
  `snap` — no generic Linux binary release exists for it, so
  snap/native-package remains the only real option there.

- **Arrow-style Starship prompt, purple zsh (2026-09-28) ✅** — Greg's
  call: keep the Tokyo Night look but swap its rounded segment
  separators for pointed Powerline arrows and the `❯` prompt character
  for `➜`, in all three of `default`'s shells. zsh's accent changes from
  orange to purple (`#b376f0`, fish's blue palette hue-shifted, same
  method as the orange). Tried on fish first, then rolled out to
  bash/zsh. `developer`/`server` unaffected.

- **One-line Starship prompt (2026-10-05) ✅** — Greg's call: drop the
  prompt's second line in all three of `default`'s shells. `format` now
  ends at the last arrow, with no line break and no `➜`, so the cursor
  sits right after it; the unused `[character]` block is removed.
  Colors, segments and arrow separators unchanged. `developer`/`server`
  unaffected.

- **Blue "pill" prompt in every profile (2026-12-05)** — Greg's call,
  after building it on his Windows machine with GWB's Starship: a
  one-line prompt of separate rounded pills (folder `#1F6FD1`, git
  `#86BBD8` only inside a repo, clock, then `took 5s` for commands over
  2 s), derived from the "Pastel Powerline" preset and trimmed. The
  tri-shell idea stays, but only the clock's background differs: bash
  dark blue `#33658A`, fish green `#2E8B57`, zsh purple `#7E57C2`.
  Applies to `default`, `developer` and `server`; the last two gain
  per-shell config files and Starship in bash and fish (guarded by
  `command -v starship`, with their old native prompts kept as the
  fallback). The previous prompt files are kept in git history.

---

# Long-Term Vision

GLB will evolve into the easiest way to make a Linux terminal feel like
home — a polished, reproducible, and customizable shell/prompt/CLI-tool
experience, built by integrating the best existing open-source software
rather than reinventing it.

Rather than replacing mature open-source projects (or the terminal
emulator someone already has), GLB focuses on providing a consistent
configuration experience *inside the terminal* across supported Linux
distributions.

---

# Guiding Philosophy

- User Experience First
- Curate, Don't Reinvent
- Modular by Design
- Profiles Over Package Lists
- Open Source First
- Consistent Across Distributions
- Opinionated but Customizable

---

> **Note:** This roadmap reflects the current vision of GLB. It is intentionally flexible and will continue to evolve as the project grows and new ideas emerge.
