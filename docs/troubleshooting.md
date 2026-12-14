# Troubleshooting

- [Going back to a snapshot](#going-back-to-a-snapshot)
- [The desktop does not start](#the-desktop-does-not-start)
- [Other questions](#other-questions)

## Going back to a snapshot

For a system installed with the image. Before and after every change of the packages there is a snapshot of the system,
without your documents: `/home` never goes back.

**Trying one**

1. Restart, and choose *Arch Linux snapshots* in the menu of GRUB.
2. Every line has a date, a type and what was done. Choose a `pre`: the system as it was just before that.
3. Choose the line with `vmlinuz-linux`, and log in as usual.

You can look around without risk: whatever changes in the system is forgotten at the next restart. One message about
*Remount Root and Kernel File Systems* is normal here.

**Making it permanent**

While the snapshot is running, open a terminal, become administrator with `sudo -i`, and paste this:

```bash
number=$(grep -oP 'subvol=\S*snapshots/\K[0-9]+' /proc/cmdline)
top=$(mktemp -d) && mount -o subvolid=5 "$(findmnt -no SOURCE /home | cut -d'[' -f1)" $top && cd $top
btrfs subvolume snapshot @/.snapshots/$number/snapshot @new \
    && rmdir @new/.snapshots && rm -f @new/var/lib/pacman/db.lck \
    && mv @ @old && mv @old/.snapshots @new/ && mv @new @ \
    && cd / && umount $top && systemctl reboot
```

Choose the first line of the menu again. The system is now the one of that snapshot, and the other snapshots are still
there. What you had before is in a subvolume called `@old`. Once you are sure that you do not need it, as administrator:

```bash
top=$(mktemp -d) && mount -o subvolid=5 "$(findmnt -no SOURCE / | cut -d'[' -f1)" $top
btrfs subvolume delete --recursive $top/@old
umount $top
```

## The desktop does not start

- **There is always a text terminal:** Ctrl + Alt + F2. Log in there, and come back with Ctrl + Alt + F1.
- **The login screen does not appear.** After a few attempts a login in text mode takes its place. After it, `start-hyprland`
  starts the desktop.
- **It happened right after an update.** Go back to the snapshot before it, as described above, and wait a few days before
  updating again.
- **What went wrong** is in the journal:

  ```bash
  journalctl -b -t greeter                     # the login screen
  journalctl -b -t hyprland                    # the desktop
  journalctl --user -b -u vanhyprarch-shell    # the dock and its panels
  ```

- **The dock is missing, or a new application has no icon in it.** Press **Super + Ctrl + R**, or run
  `systemctl --user restart vanhyprarch-shell`. Windows stay open; Caffeine is switched off.

## Other questions

**The computer starts Windows instead.** Choose the other disk when switching on, or put it first in the settings of the
computer. See [Next to another system](installation.md#next-to-another-system).

**The menu of GRUB has entries that lead nowhere,** like the name of the USB drive. They come from the list that the
computer keeps by itself, and they are harmless. `sudo grub-mkconfig -o /boot/grub/grub.cfg` writes the menu again.

**"Account is locked" at the login.** After three wrong passwords Arch Linux waits ten minutes. Right after that the lock
screen may refuse even the right password once: type it again.

**The brightness of a monitor says "Unavailable".** Monitors take orders through the cable only if *DDC/CI* is on in their
own menu. Some adapters and televisions never do.

**A Wi-Fi network is hidden, or needs a user name.** The panel does not cover those two cases. Run `nmtui` in a terminal;
from then on the network is in the panel like the others.

**Dictation is slow on a laptop with two graphics cards.** It may be using the slower one. Tell it to use NVIDIA:

```bash
systemctl --user edit vanhyprarch-voxtype.service
```

```ini
[Service]
Environment=VK_LOADER_DRIVERS_SELECT=*nvidia*
```

**The journal says that Quickshell was built against another version of Qt.** Arch Linux has updated Qt by a small step. It
has been harmless so far.
