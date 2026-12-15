# Wallpapers

SPDX-License-Identifier: GPL-2.0-only

The twelve `Wolkenstein` images are original work of the Vanilla HyprArch author:
pairs for the light and the dark mode, and in `Login/` the version of each dark
one for the login and lock screens.

`previews/` holds small copies for the picker, which would otherwise decode
several 4K images every time it opens. After changing an image:

    ffmpeg -i Dark/NAME.png -vf scale=1400:-1 -q:v 3 Dark/previews/NAME.jpg
