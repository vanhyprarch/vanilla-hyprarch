# Testing

There are three levels, from the quickest to the slowest. They exist because of what went wrong while this desktop was
being written: almost every real problem came from the way it meets other programs, and tests with stand-ins for those
programs would not have seen any of them.

| Level | When | How long |
|---|---|---|
| [Quick check](#quick-check) | Before every commit | 15 seconds |
| [By hand](#by-hand) | After touching one of those parts, and before a release | Minutes |
| [Clean installation](#clean-installation) | Before a release, and after touching the installation | About an hour |

## Quick check

    tests/check

Run it inside the desktop, on a computer where the package is installed; it also needs `shellcheck`. It checks the files
of the checkout, not the installed ones, and changes nothing. It must end with five times `ok`:

- **scripts:** syntax and common mistakes of the Bash and Python scripts and of the packages.
- **Hyprland, desktop** and **Hyprland, login:** the configuration has no errors.
- **no personal paths:** nobody's home is mentioned in the repository.
- **shell, every panel:** `tests/panels` opens a window with a second, isolated desktop and goes through every panel of the
  dock, every page of the command center and the other overlays. QML reports most mistakes only when something is opened.
  The output lists what was opened: if a panel is missing there, it could not be opened. A new panel of the dock or page of
  the command center is found by itself; a new overlay has to be added to the list in `tests/panels`.

Warnings that are not about our own `.qml` files are ignored, like the one about the Qt version, see below.

A check that fails for a good reason is worth nothing if nobody knows that it can fail. After changing one, break
something on purpose and see whether it notices.

## By hand

What no program can judge. Only the parts that were touched, or all of it before a release.

- **Login:** a wrong password, the right one, logout, F1 and F2, and Ctrl+Alt+F2 and back: the keyboard must still work.
  The border is orange while typing, grey while checking and red after a wrong password. After the right one the screen
  fades to black, and the desktop appears without a fade.
- **Lock screen:** Super+Ctrl+L, a wrong password, the right one. It must look like the login screen, logo and field
  of the same size on every monitor, and fade out when unlocked. With a *Primary monitor* they are only there, and the
  others show the background.
- **Login and lock background:** choose another one in Style, lock, log out: both show it. On a fresh installation both
  show the first one of `wallpapers/Login`. Chosen beside the *Primary monitor*, it changes the lock screen there only.
- **Suspend:** from the menu, by closing the lid, and by waiting with the display already off, with two monitors too. On
  waking up the screen must come back without touching anything, locked if Power & Idle says so. Log in once with an SSH
  login already open: the main session in `loginctl show-user $USER -p Display` must still be the one at the screen.
  Otherwise the desktop needs a password to suspend or to look for networks, and that window turns the display back on.
- **Screensaver:** it starts, hides the pointer and goes away; not during a video in the browser.
- **Caffeine:** switched on, the screensaver does not start even long after its time, and `systemd-inhibit --list` shows
  Caffeine. Switched off, it is gone from that list.
- **Dock:** start, switch, pin, move and remove applications; every panel; dock size and text size at both ends.
- **Networks:** a known Wi-Fi network, a new one, a wrong password. **Bluetooth:** switch, connect, pair.
- **Sound:** change output and input, volume and media keys, a headset plugged in and out.
- **Command center:** search, install and remove a package, update, Default Apps. **Dictation:** F9, if installed.
- **Screenshot:** a window, an area, a screen. **Clipboard:** Super+C and Super+V in a terminal and elsewhere.
- **Light and dark:** shell, GTK applications, notifications.
- **More than one monitor,** if there is one: a dock on each, the right workspace number, brightness, unplugging, a
  background of its own. After a restart the login screen and the pointer are on the *Primary monitor* of the Display
  panel, and with that one unplugged on another. After a suspend the pointer is there again.

## Clean installation

In a virtual machine, never on a computer in use. A mistake here can leave someone with a computer that does not start, or
without their data, so this is the one not to skip. Make the image with `iso/build`, which can run in a virtual machine too:
every build brings the archinstall of that day, and the installer depends on details of it.

Give the machine two disks and UEFI. The first disk is the one that must survive: with the partitions of Windows on it, also
an entry in the firmware (`efibootmgr`), and its checksum written down.

1. The installer recognizes Windows on the first disk, and does not offer the drive it runs from. Choose the second disk, add
   a user, restart, log in.
   - The checksum of the first disk is the same, and Windows starts from the menu of GRUB.
   - The second disk has an EFI partition of its own, with nothing but `EFI/BOOT/BOOTX64.EFI`.
   - A keyboard other than the American one, chosen in the menu, is the one at the login and on the desktop.
2. `systemctl --failed` and `systemctl --user --failed` are empty; `pacman -Qkk vanhyprarch` finds no altered file.
3. The dock is complete, with its applications, and `tests/check` passes.
4. Snapshots: the boot menu shows *Fresh installation* from the first start. Installing a package creates one before and one
   after, and both contain `/boot/vmlinuz-linux`.
5. Updating the `grub` package also updates the boot loader on the disk, and the machine still starts.
6. Restore a snapshot with the commands of [Troubleshooting](troubleshooting.md), copied and pasted. Restart properly: after
   a reset the disk may miss the last half minute.
7. Update from the previous release with the command center: the settings stay, and the session goes on. Before publishing,
   a clone with the tag can stand in for GitHub: `git config --global url.CLONE.insteadOf ADDRESS`. If the lists of packages
   have changed, also remove one of the applications first: it must not come back. Try it with an old list of packages too,
   from the [archive](https://archive.archlinux.org/repos/): `curl -R` a `.db` of some weeks ago into `/var/lib/pacman/sync`.

## What to look at when something else is updated

Arch Linux moves all the time. These are the places where the desktop leans on details of other programs.

| Program | What it could break | Where |
|---|---|---|
| Qt | Quickshell uses internal parts of Qt. Arch rebuilds it for a new series, like 6.11 to 6.12, but not for small updates: then it logs "Quickshell was built against Qt …", which has been harmless so far. If the dock does not start after an update, look here first | All of `shell/` and `greeter/` |
| Qt | The login screen restarts itself after a visit to another terminal, because Qt 6.12 ignores the keyboard from then on | `greeter/run` |
| Hyprland | Names of options and dispatchers in Lua, `hyprland-session.target`, `HYPRLAND_NO_SD_VARS` | `hypr/`, `greeter/`, `PKGBUILD` |
| hypridle | It waits for the lock screen before sleeping only if it reads "hyprlock" in the command | `xdg/hypr/hypridle.conf` |
| hyprlock | Sizes in pixels and the formats of the background; options of widgets and animations | `xdg/hypr/hyprlock.conf`, `shell/services/Appearance.qml` |
| hyprlock | Nothing: once it leaves by itself when Hyprland closes the connection, `LimitCPU` can go | `systemd/user/vanhyprarch-hyprlock.service` |
| archinstall | Its file of choices, that it saves the answers without installing, and that it ignores snapshots when the choices come from a file | `iso/installer`, `iso/finish` |
| greetd | The options of its service, which ours replaces in part | `systemd/system/` |
| Voxtype | Its version is fixed in our package: update it on purpose, and try F9 | `voxtype/PKGBUILD` |
