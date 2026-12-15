#!/bin/bash
# Usage: install.sh [OPTIONS FOR PACMAN]
# Installs Vanilla HyprArch on a fresh Arch Linux, from a checkout of this
# repository. Run it as the user who is going to log in. It is needed only once:
# later versions come from the command center, under Update.

set -e
cd "$(dirname "$(realpath "$0")")"

# The desktop, with what PKGBUILD asks for. Before the applications, which are
# less particular: they would bring jack2, and that excludes pipewire-jack.
sudo pacman -Syu --needed "$@" base-devel git
makepkg --nodeps --force --clean
sudo pacman -U "$@" -- "$(makepkg --packagelist)"
mapfile -t applications < <(grep '^[^#]' applications)
sudo pacman -S --needed "$@" "${applications[@]}"

# The dock only notices applications in directories that exist when it starts.
sudo mkdir -p /var/lib/flatpak/exports/share/applications
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
sudo systemctl enable --now NetworkManager.service bluetooth.service
# Pictures here show up among the backgrounds.
xdg-user-dirs-update
mkdir -p "$(xdg-user-dir PICTURES)"/Wallpapers/{Light,Dark,Login}
# The login screen, from the next start on.
sudo systemctl enable greetd.service
