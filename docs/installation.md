# Installation

- [With the image](#with-the-image)
- [Next to another system](#next-to-another-system)
- [On an existing Arch Linux](#on-an-existing-arch-linux)
- [What the image sets up](#what-the-image-sets-up)
- [Updating](#updating)
- [Moving to a larger disk](#moving-to-a-larger-disk)
- [Removing](#removing)

## With the image

**What you need:** a 64-bit computer with UEFI, 4 GB of memory, a disk of at least 20 GB that can be erased, a USB drive
of 2 GB, and an Internet connection. The packages are downloaded during the installation, so that the system is up to
date from the first minute.

**The USB drive.** The release has a file that ends in `.sha256`. To check the download, put both files in one folder and
run `sha256sum -c vanhyprarch-*.sha256`. Then copy the image to a Ventoy drive, or write it with balenaEtcher, Rufus or
`dd`.

**Starting from it.** Most computers show a list of drives when you press F12, F11, F8 or Esc right after switching on.
*Secure Boot* must be off, in the settings of the computer.

**The questions:**

1. *On which disk?* Every disk is listed with its size and what is on it. Everything on the one you choose will be erased.
2. The menu of archinstall, the installer of Arch Linux. Without a cable it first lets you choose a Wi-Fi network. Nearly
   everything is filled in; these three are up to you, in this order:
   - **Locales**, for the keyboard. Before the password, or you will type it on an American keyboard.
   - **Authentication**, *User account*, *Add a user*. Leave *superuser* on *Yes*.
   - **Timezone**.

   Two more are worth a look: **Mirrors**, where your region can make the download faster, and **Hostname**, the name of
   the computer. Leave **Profile** empty: that is where archinstall offers its own desktops, and this one is installed at
   the end. The rest can be changed too, like the language of the system.
3. **Install**, at the bottom of the menu. One last question names the disk again: type `yes`.

After about ten minutes, depending on the connection, remove the USB drive and press Enter. If the computer starts
something else, choose the new disk as at the beginning.

## Next to another system

**On another disk**, for example next to Windows, there is nothing special to do. The installer writes to the disk you
choose and nowhere else: it gets a boot partition of its own, even if there is one on another disk, and the settings of
the computer stay as they are. Each disk can be removed, and the other one still starts.

There are two ways to choose a system:

- The list of drives of the computer, with F12, F11, F8 or Esc. The new disk may be called *UEFI OS*.
- The menu of GRUB, where the others are marked *(EFI BootNext)*. The computer restarts into the one you choose, once.

To start the new system by default, put its disk first in the settings of the computer.

**On the same disk** it takes someone who knows how to partition one: use *Disk configuration* in the menu. The snapshots
described below are only set up for the default layout.

## On an existing Arch Linux

The desktop is an ordinary package and needs no image. Start from a fresh, minimal installation: no other desktop, no
other login screen, and a user who can use `sudo`. As that user:

```bash
sudo pacman -S --needed git
git clone https://github.com/vanhyprarch/vanilla-hyprarch
cd vanilla-hyprarch
./install.sh
```

Then restart. This installs the package and the applications that come with it, and turns on NetworkManager, Bluetooth
and the login screen. It does not touch the disk, the boot loader or the drivers: for the graphics card see the
[Arch Linux wiki](https://wiki.archlinux.org/title/Xorg#Driver_installation).

## What the image sets up

| | |
|---|---|
| **Disk** | A boot partition of 1 GB in `/efi`, and Btrfs on the rest, with the subvolumes `@`, `@home`, `@log` and `@pkg`. No encryption yet. |
| **Boot loader** | GRUB, on that disk only. It is written again every time its package is updated. |
| **Snapshots** | One before and one after every change of the packages, with the kernel inside. They can be started from the menu of GRUB, see [Troubleshooting](troubleshooting.md#going-back-to-a-snapshot). The oldest ones are deleted by themselves; *Fresh installation* stays. |
| **Graphics** | Mesa and Vulkan for AMD and Intel, the open driver of NVIDIA for the GTX 16 and RTX 20 and newer, Nouveau for older ones. |
| **Swap** | In memory, compressed. |

## Updating

Open the command center with **Super + Space** and choose **Update**:

- **System:** everything that comes from Arch Linux, Hyprland included. When you want, but not only a part of it: Arch
  does not support that.
- **Flatpak:** the applications from Flathub.
- **Vanilla HyprArch:** the desktop, when there is a new release. It shows what is new and asks before doing anything. The
  system is updated first.

Your settings stay as they are, and so do your applications: an update of the desktop can add one, but it does not bring
back those that you have removed. What a new release no longer needs, it offers to remove.

## Moving to a larger disk

Copy the old disk to the new one with Clonezilla or a similar program. **Then disconnect one of the two before starting
the computer:** they have the same identifier, and with both connected Btrfs can mix them up.

The system can grow into the free space while it is running. Look for the name of the disk with `lsblk`, and put it in
the first line:

```bash
disk=/dev/nvme0n1
sudo sfdisk --relocate gpt-bak-std $disk
echo ', +' | sudo sfdisk --no-reread --force -N 2 $disk
sudo partx --update $disk
sudo btrfs filesystem resize max /
```

## Removing

```bash
sudo systemctl disable greetd.service
sudo pacman -Rns vanhyprarch
```

If dictation is installed, remove it first in the command center. The applications stay, and so do your settings in
`~/.config/vanhyprarch`.
