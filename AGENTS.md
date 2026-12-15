# Working on Vanilla HyprArch

A small layer that turns a vanilla Arch Linux into a finished Hyprland desktop. One person maintains it, so the code must
stay small enough to be understood in an afternoon.

## Principles
- **Use what is already there.** Before writing code, check what pacman, systemd, Hyprland and Quickshell offer. A new
  package from the official repositories beats a new script; nothing comes from the AUR.
- **Describe, don't supervise.** Prefer a QML binding, a systemd unit or a Lua option to a script that applies,
  verifies and rolls back.
- **Handle problems that happen.** A check needs a failure that occurred or is likely. Bad user input must degrade to the
  defaults, never to a missing dock.
- **One owner per fact.** Settings live in `settings.json`, colours in `Theme`, package files in pacman.
- Comments explain why, not what. If a workaround goes, its comment goes too.

## Layout
| Path | Installed as |
|---|---|
| `applications` | `/usr/share/vanhyprarch/applications`, the applications that come with the desktop, so that each can be removed. What it needs to work is in `PKGBUILD` instead. `shell/scripts/software` compares the two lists of two releases to update |
| `install.sh` | Not installed: run once on a fresh Arch Linux |
| `docs/` | Not installed. The guides for users, and `testing.md`: what to try, when and how. Run every command of a guide before publishing it |
| `greeter/` | `/usr/share/vanhyprarch/greeter`, the login screen that greetd runs |
| `hypr/` | `/usr/share/vanhyprarch/hypr`, the Hyprland configuration in Lua |
| `iso/` | Not installed. `iso/build` makes the installer image: the official one of Arch Linux, plus a question about the disk and the last steps. Fixes for the boot loader and the snapshots belong here, the desktop must not touch them |
| `pam/` | `/usr/lib/pam.d` |
| `shell/` | `/usr/share/vanhyprarch/shell`, the Quickshell dock and panels |
| `systemd/system/` | `/usr/lib/systemd/system/greetd.service.d`, which points greetd to our configuration |
| `systemd/user/` | `/usr/lib/systemd/user` |
| `systemd/tmpfiles.conf` | `/usr/lib/tmpfiles.d/vanhyprarch.conf`, the background of the login and lock screens in `/var/lib/vanhyprarch/login` |
| `systemd/user-tmpfiles.conf` | `/usr/share/user-tmpfiles.d/vanhyprarch.conf`, the few files other programs need in the home |
| `tests/` | Not installed. `tests/check` is the quick check |
| `voxtype/` | `/usr/share/vanhyprarch/voxtype`, the optional package for dictation, built by `shell/scripts/software` |
| `wallpapers/` | `/usr/share/vanhyprarch/wallpapers` |
| `website/` | Not installed. The page of https://vanhyprarch.it, uploaded by hand as it is. No version numbers in it, so that a release does not need a new page |
| `xdg/` | `/etc/xdg`, the entry points Hyprland's tools read when the home has none |

Nothing of the project is installed in the home. `~/.config/vanhyprarch` belongs to the user, and so do the files above:
they are created once, when missing, and never replaced.

## Shell
- `common/` holds the singletons everything uses: `Settings`, `Theme`, `Style`, `Popups`, `Session`.
- `services/` holds state and actions without a window, `widgets/` the shared building blocks, `dock/` the dock and its
  panels, `overlays/` the centred windows, `scripts/` what is easier outside QML.
- A component of the dock takes one property, `dock`, and sizes itself with `dock.px()`. Panels use `Style`.
- Qt's JavaScript is not a browser's: no `??=`, no `flatMap`, and `sort()` does not keep the order of equal elements.
- Try changes without installing: `systemctl --user stop vanhyprarch-shell; qs -p shell`.

## Rules
- The look and the behaviour are settled. Ask before changing anything visible.
- Nothing specific to one computer. Workarounds for a model, a graphics card or a firmware belong to the machine that
  needs them, in `/etc` or in the user's own configuration: the project runs on standard Arch and stays standard.
- No personal names and no `/home/USER` paths in tracked files.
- Push, tag and release only when asked, and rarely.
- `main` is the latest release, because the guides tell people to clone it. Work goes to `dev`, with a version like
  `2.0.1beta1`, which comes before `2.0.1`: then the release is offered to the computers that tried it.
- No attribution in commit messages: no co-authors, no links to conversations.
- Before a commit: `tests/check`. Before a release: everything in [docs/testing.md](docs/testing.md), which also says where
  to look when an update of another program breaks something.
- A test is for something that went wrong, or that would leave someone with a computer that does not start. No tests that
  replace the other programs with stand-ins: v1 had 44,000 lines of them and they missed what mattered.
- Releases are tags like `v2.0.1`. The updater ignores names with anything but numbers, so `v2.1.0rc1` reaches nobody.
