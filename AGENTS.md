# AGENTS.md

Guidance for coding agents working in this repo.

## Overview

The Linux desktop (today Omarchy on Hyprland, moving to CachyOS) as code: Hyprland config,
Omarchy shell settings, gaming, and the machine-level OS config that matters. Split out of
`kyeotic/dotfiles` on 2026-12-06 because dotfiles also lands on work machines; this repo is only
cloned on personal Linux desktops, at `~/dev/linux-desktop` (override: `LINUX_DESKTOP_ROOT`).

Dotfiles loads it when that directory exists: its `scripts/stow-packages` lists this repo's
stow packages, its `.zshrc` sources `zsh/*.zsh`, its `scripts/install_apps` runs `./install`,
and its `scripts/init` offers to clone it.

**Before any OS or desktop task, read `omarchy.md`**: how each piece is set up, monitors, HDR,
gaming, dictation, suspend, Hyprdrive, and what to check after `omarchy update`.

The migration plan (fork-free port of the Omarchy desktop to CachyOS) is in dotfiles:
`~/dotfiles/thoughts/cachyos-migration.md`.

When working, start with a markdown plan in dotfiles' `thoughts/` (gitignored) unless told to
skip it, and keep it updated. Update this file and `omarchy.md` when the layout changes.

## Layout

| Path | What | How it gets applied |
|---|---|---|
| `config/` | `~/.config` files: `hypr/`, `omarchy/` (shell.json, bar scripts, hooks, plugins, theme), `MangoHud/`, `steam-ptt/`, `wayscrollshot/`, `systemd/user/` | linked by dotfiles' `scripts/stow` |
| `home/` | `~` files (`.local/share/applications/discord.desktop`) | linked by `scripts/stow` |
| `omarchy/` | frozen copy of Omarchy 4.5.0-3 (`bin/` scripts, `shell/` QML, `default/` assets, trimmed menu in `default/omarchy/omarchy-menu.jsonc`); never synced with upstream | used as `OMARCHY_PATH` via `/etc/omarchy.conf` (`hosts/omanir/etc/omarchy.conf`, Omarchy's dev-link mechanism), so its `bin/` comes first on PATH |
| `hosts/<hostname>/config/` | this machine's `~/.config` files (omanir: `hypr/monitors.lua`, `hypr/autostart.lua`, loaded with `o.require_optional`) | linked by `scripts/stow` on that host only (`uname -n`) |
| `zsh/*.zsh` | shell functions | sourced by dotfiles' `.zshrc` |
| `system/etc/`, `hosts/<hostname>/etc/` | files copied to the same path under `/etc` (udev rules, SDDM autologin; omanir: NVIDIA suspend override) | `system/apply` |
| `system/boot/limine-header.conf` | colors/branding above the first entry in `/boot/limine.conf` | `system/apply` |
| `hosts/<hostname>/ufw-rules` | firewall rules, tab-separated | `system/apply` (adds, never removes) |
| `hosts/<hostname>/install` | per-host user setup (omanir: Hyprdrive at a pinned tag) | `./install` |
| `install` | `sudo system/apply`, then the host install (`SUDO=pkexec ./install` to use pkexec) | dotfiles' `install_apps`, or by hand |

`system/apply` runs as root and is idempotent. It also sets up hibernation (btrfs swapfile =
RAM, fstab, initramfs resume hook, `resume=` kernel args with the computed offset) and mounts the
ext4 partition labelled `ark` (the Steam library, kept across reinstalls) at `/ark`.
**`system/apply --check` changes nothing and reports what would change; run it first** (it
reports 0 pending on omanir). It deliberately leaves alone what each install generates: the
root/LUKS kernel cmdline, `/etc/default/limine`, Omarchy's own `/etc` files.

## Rules

- **Never make a file a running Hyprland reads disappear, even briefly.** Hyprland reloads
  on every config change; on 2026-12-06 a reload with files missing unloaded Hyprdrive and
  segfaulted the session. Replace a file or link atomically (`ln -s target .tmp && mv -T .tmp
  file`), and check `hyprctl configerrors` after. **Any edit to a loaded file is a reload too**,
  and a Lua error crashes the session the same way (second crash, same day: a bulk `sed` over
  `config/hypr/*.lua`). Build changes in a scratch tree, check with
  `HOME=<fake home> Hyprland --verify-config -c <entry>` (stub `startup-cursor.lua`, which
  crashes verify mode), and switch with `misc.disable_autoreload` on, then one `hyprctl reload`.
- **`omarchy/` is frozen.** Edit it like any code here; never copy newer Omarchy files over it.
  Its scripts call each other by name, so before deleting one, grep `omarchy/` and `config/`
  for it. `omarchy-update` there skips Omarchy's dev-checkout pull on purpose: it would
  `git pull` this repo.
- **Hyprdrive's fragments (`~/.config/hypr/hyprdrive/`) are never stowed**: its loader uses
  `find -type f`, which skips symlinks. `hosts/omanir/install` regenerates them.
- Tools that save with `mv` (Omarchy's bar and display panel, migrations) replace links with
  real files. Dotfiles' drift tools (`stow-drift`, the drift toast) cover this repo too; never
  "fix" drift by running `scripts/stow`, which backs the live copy up and reverts it.
- Linux only; nothing here needs to work on macOS or WSL. Secrets never go in the repo.
