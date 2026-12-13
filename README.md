<h1 align="center">
  <img src="docs/assets/readme-banner.svg" alt="Vanilla HyprArch — a focused desktop layer for Arch Linux" width="960">
</h1>

<p align="center">
  <strong>Version 2, alpha</strong> · x86_64 · GPL-2.0-only
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#first-steps">First steps</a> ·
  <a href="#documentation">Documentation</a> ·
  <a href="https://github.com/vanhyprarch/vanilla-hyprarch/releases">Releases</a>
</p>

Vanilla HyprArch turns a plain Arch Linux into a finished desktop. Windows arrange themselves, the keyboard is the
fastest way to do anything, and everything also works with the mouse. **Keyboard first, not keyboard only.**

Below it there is nothing but Arch Linux: the official packages, updated whenever you want, straight from Arch. The
desktop itself is one small package on top of **Hyprland** and **Quickshell**.

> **This is an alpha.** It works every day for its author, but few computers have seen it so far. Keep a backup of
> what matters, and expect a rough edge here and there.

## In pictures

<table>
  <tr>
    <th align="center">Dark</th>
    <th align="center">Light</th>
  </tr>
  <tr>
    <td width="50%"><a href="docs/assets/desktop-dark.jpg"><img src="docs/assets/desktop-dark.jpg" alt="The dark desktop with the command center open over a mountain at night" width="100%"></a></td>
    <td width="50%"><a href="docs/assets/desktop-light.jpg"><img src="docs/assets/desktop-light.jpg" alt="The light desktop with the Power and Idle panel open beside the dock" width="100%"></a></td>
  </tr>
</table>

<p align="center">
  <a href="docs/assets/desktop-tiling.jpg"><img src="docs/assets/desktop-tiling.jpg" alt="A text editor, a terminal and Firefox sharing the screen" width="960"></a>
  <br>
  <sub>A text editor, a terminal and Firefox: Hyprland finds the room.</sub>
</p>

## At a glance

| | |
| :--- | :--- |
| **Desktop** | A dock on every display with your applications, workspaces, tray and clock. Light and dark mode, with eight 4K backgrounds. |
| **Panels** | Sound, networks, Bluetooth, brightness, battery, screensaver, automatic lock and suspend. |
| **Command center** | One window to start, install, remove and update everything, and to choose the default applications. |
| **Dictation** | Optional: hold F9 and speak. The text is recognized on your computer and goes nowhere else. |
| **A way back** | With the installer, the system takes a snapshot before every update. If something breaks, start the previous one from the boot menu. |

## Install

> The image of version 2 is not published yet. Until then there is
> [an existing Arch Linux](docs/installation.md#on-an-existing-arch-linux).

You need a 64-bit computer with UEFI, an Internet connection, a USB drive, and **a disk that can be erased**. Other
disks, and the systems on them, are not touched.

1. Download the image from the [releases](https://github.com/vanhyprarch/vanilla-hyprarch/releases) and write it to the
   USB drive, for example with [Ventoy](https://www.ventoy.net) or [balenaEtcher](https://etcher.balena.io).
2. Turn off *Secure Boot* in the settings of the computer, and start from the USB drive.
3. Choose the disk. In the menu that follows almost everything is filled in: add your keyboard, your name and password,
   and your time zone.
4. Choose *Install*, confirm, and come back in about ten minutes.

The [installation guide](docs/installation.md) has the details: next to Windows, on an Arch Linux you already have, on a
larger disk.

## First steps

| Keys | |
| :--- | :--- |
| **Super + Space** | The command center: type the name of an application, or what you want to do |
| **Super + K** | Every other shortcut |
| **Super + Enter** | Terminal |
| **Super + Shift + Enter** | Browser |
| **Super + Arrows** | Go to another window; with **Shift**, swap them |
| **Super + 1 … 5** | Go to another workspace; with **Shift**, take the window along |
| **Super + W** | Close the window |
| **Print Screen** | Picture of a window, an area or a screen |

*Super* is the key with the Windows logo. With the mouse: the logo at the top of the dock opens the command center, a
right click on an application shows what can be done with it.

## Documentation

| | |
| :--- | :--- |
| [Installation](docs/installation.md) | The image, other systems on the same computer, an existing Arch Linux, updating, removing |
| [Customization](docs/customization.md) | Backgrounds, keyboard, monitors, your own shortcuts and rules |
| [Troubleshooting](docs/troubleshooting.md) | Going back to a snapshot, and answers to what may go wrong |
| [Testing](docs/testing.md) · [Working on the code](AGENTS.md) | For who wants to change the desktop itself |

Version 1 is still there, under the tag [v1.0.5](https://github.com/vanhyprarch/vanilla-hyprarch/tree/v1.0.5). There is
no update from version 1 to version 2: the second one is installed from scratch.

## License

[GPL-2.0-only](LICENSE). Parts by others keep their own licenses: the clipboard shortcuts come from Omarchy
([MIT](licenses/omarchy.txt)) and the icons of the dock from Lucide ([ISC](shell/assets/icons/LICENSE)).
