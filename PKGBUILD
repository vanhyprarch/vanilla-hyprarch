# Maintainer: Vanilla HyprArch <vanhyprarch@proton.me>
#
# Build and install from a checkout of this repository: makepkg -si

pkgname=vanhyprarch
pkgver=2.0.0alpha1
pkgrel=1
pkgdesc='A curated Hyprland desktop on a vanilla Arch Linux'
arch=('any')
url='https://github.com/vanhyprarch/vanilla-hyprarch'
license=('GPL-2.0-only' 'MIT')
install=vanhyprarch.install
depends=(
    # Desktop
    'hyprland' 'hypridle' 'hyprlock' 'hyprpaper' 'hyprpolkitagent' 'hyprshutdown'
    'quickshell' 'qt6-svg' 'dunst' 'foot' 'gnome-keyring' 'nwg-displays'
    'xdg-desktop-portal-gtk' 'xdg-desktop-portal-hyprland'
    'xdg-terminal-exec' 'xdg-user-dirs' 'xdg-utils'
    # Hardware
    'networkmanager' 'bluez' 'bluetui' 'upower' 'brightnessctl' 'ddcutil'
    'pipewire-audio' 'pipewire-alsa' 'pipewire-jack' 'pipewire-pulse' 'wireplumber'
    # Screenshots and the package picker
    'grim' 'slurp' 'wl-clipboard' 'jq' 'fzf'
    # Look
    'noto-fonts' 'noto-fonts-emoji' 'papirus-icon-theme'
)
optdepends=(
    'firefox: default browser'
    'thunar: default file manager'
    'flatpak: applications from Flathub'
)

package() {
    cd "$startdir" || return

    local share="$pkgdir/usr/share/vanhyprarch"
    install -d "$share" "$pkgdir/etc/xdg"
    cp -R --no-preserve=mode hypr shell wallpapers "$share/"
    cp -R --no-preserve=mode xdg/hypr "$pkgdir/etc/xdg/"

    install -Dm644 -t "$pkgdir/usr/lib/systemd/user/" systemd/user/*

    # Hyprland starts and stops hyprland-session.target by itself. These links
    # add our services to it, without enabling them under other desktops.
    local wants="$pkgdir/usr/lib/systemd/user/hyprland-session.target.wants" unit
    install -d "$wants"
    for unit in vanhyprarch-shell.service hypridle.service hyprpaper.service \
            hyprpolkitagent.service xdg-desktop-autostart.target; do
        ln -s "../$unit" "$wants/"
    done

    install -Dm644 -t "$pkgdir/usr/share/licenses/$pkgname/" licenses/*
}
