# Maintainer: Vanilla HyprArch <vanhyprarch@proton.me>
#
# Installed by install.sh, together with the applications.

pkgname=vanhyprarch
pkgver=2.0.2beta1
pkgrel=1
pkgdesc='A curated Hyprland desktop on a vanilla Arch Linux'
arch=('x86_64')
url='https://github.com/vanhyprarch/vanilla-hyprarch'
license=('GPL-2.0-only' 'MIT')
install=vanhyprarch.install
# The only binary is the screensaver, which arrives already stripped.
options=('!strip' '!debug')
depends=(
    # Desktop
    'greetd' 'hyprland' 'hypridle' 'hyprlock' 'hyprpolkitagent' 'hyprshutdown'
    'quickshell' 'qt6-svg' 'qt6-imageformats' 'dunst' 'libnotify' 'foot' 'gnome-keyring' 'nwg-displays'
    'xdg-desktop-portal-gtk' 'xdg-desktop-portal-hyprland'
    'xdg-terminal-exec' 'xdg-user-dirs' 'xdg-utils'
    # Hardware
    'networkmanager' 'bluez' 'bluetui' 'upower' 'brightnessctl' 'ddcutil'
    'pipewire-audio' 'pipewire-alsa' 'pipewire-jack' 'pipewire-pulse' 'wireplumber' 'playerctl'
    # Screenshots
    'grim' 'slurp' 'wl-clipboard' 'jq'
    # Installing software and updating this package
    'fzf' 'git' 'base-devel'
    # Look
    'noto-fonts' 'noto-fonts-emoji' 'papirus-icon-theme'
)
# The screensaver effects have a repository of their own.
_player=vanhyprarch-zig-player-v0.1.1-linux-x86_64
source=("https://github.com/vanhyprarch/vanhyprarch-zig-player/releases/download/v0.1.1/$_player.tar.gz")
sha256sums=('9bd759283aa823aba124c94d64b9696df670551a1d6418ca1a32194ea0b1a887')

package() {
    install -Dm755 -t "$pkgdir/usr/bin/" "$srcdir/$_player/vanhyprarch-zig-player"
    install -Dm644 "$srcdir/$_player/THIRD_PARTY_NOTICES.md" \
        "$pkgdir/usr/share/licenses/$pkgname/vanhyprarch-zig-player.md"

    cd "$startdir" || return

    local share="$pkgdir/usr/share/vanhyprarch"
    install -d "$share" "$pkgdir/etc/xdg"
    cp -R --no-preserve=mode applications greeter hypr shell voxtype wallpapers "$share/"
    cp -R --no-preserve=mode xdg/* "$pkgdir/etc/xdg/"

    install -Dm644 -t "$pkgdir/usr/lib/systemd/user/" systemd/user/*
    install -Dm644 systemd/system/greetd-vanhyprarch.conf \
        "$pkgdir/usr/lib/systemd/system/greetd.service.d/vanhyprarch.conf"
    install -Dm644 -t "$pkgdir/usr/lib/pam.d/" pam/*
    install -Dm644 systemd/user-tmpfiles.conf "$pkgdir/usr/share/user-tmpfiles.d/vanhyprarch.conf"
    install -Dm644 systemd/tmpfiles.conf "$pkgdir/usr/lib/tmpfiles.d/vanhyprarch.conf"

    # Hyprland starts and stops hyprland-session.target by itself. These links
    # add our services to it, without enabling them under other desktops. The one
    # for tmpfiles is part of systemd, which leaves it disabled.
    local wants="$pkgdir/usr/lib/systemd/user/hyprland-session.target.wants" unit
    install -d "$wants"
    for unit in vanhyprarch-shell.service hypridle.service hyprpolkitagent.service \
            systemd-tmpfiles-setup.service xdg-desktop-autostart.target; do
        ln -s "../$unit" "$wants/"
    done

    install -Dm644 -t "$pkgdir/usr/share/licenses/$pkgname/" licenses/*
}
