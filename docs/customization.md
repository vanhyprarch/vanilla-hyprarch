# Customization

Most choices are in the panels of the dock and in the command center. This page is about the rest.

Nothing has to be changed inside the package, and nothing should: every update replaces its files. These are yours, and
no update touches them:

| File | |
|---|---|
| `~/.config/vanhyprarch/settings.json` | What you choose in the panels. It exists once you have changed something |
| `~/.config/vanhyprarch/hyprland.lua` | Your own shortcuts and rules. Create it when you need it |
| `~/.config/hypr/monitors.lua` | The monitors, written by *Resolution and scale* in the Display panel |

## Backgrounds

Put your pictures in `Pictures/Wallpapers/Dark` and `Pictures/Wallpapers/Light`: each mode has its own. They show up
with the others, under **Super + Ctrl + Space**.

With more than one monitor, each can have its own: the choice is for the monitor in use, the one where the pictures
appear.

The login and lock screens share one background, chosen in **Super + Space > Style > Login and lock screen**. Your own
pictures for it go in `Pictures/Wallpapers/Login`; create the folder if it is not there. The background is the same for
every account of the computer, so only administrators can change it.

With a **Primary monitor**, see [Monitors](#monitors), the choice is made there. On another monitor it is for the lock
screen of that monitor alone.

## Keyboard

The layout is the one of the whole system, login screen included. To change it, at once and for good:

```bash
sudo localectl set-keymap it
```

`localectl list-keymaps` shows the names.

## Shortcuts and rules

`~/.config/vanhyprarch/hyprland.lua` is read after the defaults, so what it says wins. Hyprland notices when you save it.

```lua
-- A shortcut. With a description like "Category | Action" it also shows up under Super + K.
hl.bind("SUPER + E", hl.dsp.exec_cmd("thunderbird"), { description = "Apps | Mail" })

-- Take one away
hl.unbind("SUPER + P")

-- Less space between the windows
hl.config({ general = { gaps_in = 2, gaps_out = 4 } })

-- A program that should float
hl.window_rule({ name = "calculator", match = { class = "org.gnome.Calculator" }, float = true })

-- Scroll the other way on the touchpad
hl.config({ input = { touchpad = { natural_scroll = true } } })
```

The [Hyprland wiki](https://wiki.hypr.land) explains every option. If there is a mistake in the file, Hyprland says so at
the top of the screen and goes on with the rest.

## Monitors

**Display > Resolution and scale** in the dock: drag the monitors to where they are on your desk, and choose resolution,
scale, 10-bit colour and HDR. If you do not confirm, everything goes back to how it was.

With more than one monitor, **Primary monitor** in the same panel is the one for the login screen, the password field of the
lock screen and the pointer, which also returns there whenever that monitor comes back, for example after a suspend. If it
is not connected, they use the others.

The size of the text and of the dock are in the same panel, and do not depend on the scale.

## Default applications

**Super + Space > Default Apps** for browser, terminal and text editor. For other types of files, right click on one in the
file manager and choose *Open With*.

The applications that come with the desktop can be removed like any other, with **Super + Space > Remove**.

## Programs that start with the desktop

Anything with a `.desktop` file in `~/.config/autostart` starts after the login. Most applications that offer the option
*Start at login* put it there by themselves.

## Notifications, lock screen, idle times

If you write a configuration of your own for dunst, hyprlock or hypridle, in the place where each of them looks for it
under `~/.config`, it replaces the one of the desktop completely. For the colours of the notifications and for the times of
Power & Idle that also means that the panels no longer have an effect.
