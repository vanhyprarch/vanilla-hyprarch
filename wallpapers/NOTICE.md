# Wallpapers

SPDX-License-Identifier: GPL-2.0-only

The eight `Wolkenstein` images are original work of the Vanilla HyprArch author,
in pairs for the light and the dark mode.

`previews/` holds small copies for the picker, which would otherwise decode
several 4K images every time it opens. After changing an image:

    magick Dark/NAME.png -resize 1400 -quality 90 Dark/previews/NAME.jpg
