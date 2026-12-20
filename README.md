# dots

My Fedora 43 desktop uses **Hyprland 0.51.1** with the dwindle layout, ten workspaces per monitor, a laptop scratchpad and Waybar on both screens. Press **Super + Space** to launch an app or **Super + Enter** to open Kitty.

[Before installing](#before-installing) · [Install](#install) · [Keybindings](#keybindings) · [Waybar](#waybar) · [Terminal and editor](#terminal-and-editor)

## Before installing

Start with a working Hyprland session. These files use the Hyprland 0.51 configuration syntax. Check your version with `hyprctl version` before replacing an existing config.

| Feature | What to install |
| --- | --- |
| Desktop | Hyprland, Waybar, a Wayland build of Rofi, Kitty, Thunar, Dunst, swaybg, Bash, jq, Git and a systemd user session |
| Portals and startup | xdg-desktop-portal, xdg-desktop-portal-hyprland, dbus-update-activation-environment, GNOME Keyring, Fcitx5 and Blueman. Comment out unused startup commands in [hyprland.conf](hypr/hyprland.conf). |
| Fonts | JetBrains Mono Nerd Font, Font Awesome 6 Free, Work Sans and Product Sans or a substitute in [dunstrc](dunst/dunstrc) |
| Lock and logout | swaylock-effects for the clock and blur settings, plus wlogout |
| Clipboard and emoji | wl-clipboard, cliphist, wl-clip-persist, wtype, rofimoji and notify-send |
| Screenshots and OCR | grimblast, grim, slurp, hyprpicker, Swappy, ImageMagick 7 (`magick`), `cwebp`, Tesseract with English data |
| Audio and backlight | pamixer, pactl, pavucontrol, canberra-gtk-play, dunstify and brightnessctl with backlight access |
| Bar controls | NetworkManager (`nmcli`), BlueZ (`bluetoothctl`), rfkill, bc, playerctl and system Python 3 with PyGObject and the Playerctl bindings |
| App shortcuts | Zen at `~/Applications/zen/zen` and `warp-terminal`, or edit the launch commands to use your preferred apps |

### Workspaces

For per-monitor numbers, install [split-monitor-workspaces](https://github.com/Duckonaut/split-monitor-workspaces) from a running Hyprland session. This setup uses plugin version 1.2.0. Check compatibility with your compositor before enabling it.

```sh
hyprpm update
hyprpm add https://github.com/Duckonaut/split-monitor-workspaces
hyprpm enable split-monitor-workspaces
hyprpm reload
hyprctl plugin list
```

For standard workspaces, skip the plugin and use the fallback below. The number keys and Waybar scrolling will use Hyprland's built-in workspace commands.

## Install

Clone into a separate directory. The top-level app folders correspond to folders under `~/.config`. Keep your existing configuration and copy only the apps you want.

```sh
git clone https://github.com/archclx/dots.git
cd dots
```

1. Check `hyprctl monitors` and `hyprctl devices`. Adjust the monitor, input and scratchpad rules in [hyprland.conf](hypr/hyprland.conf). The defaults assume a laptop on `eDP-1` and a 1080p 75 Hz display on `HDMI-A-1` to its right.
2. Match both `output` fields in [waybar/config](waybar/config) to your displays. On a single display, keep one bar object in the array and remove its `output` field. Check the battery and adapter names against `/sys/class/power_supply`.
3. Review [keybindings.conf](hypr/keybindings.conf) and startup commands. **Clipboard history is enabled.** To avoid retaining copied text or images, remove the `wl-paste --watch cliphist store` startup line before logging in.

Run this from the clone, preferably while signed out of Hyprland. It moves existing app directories, including any local Waybar tasks, into a private backup before copying the desktop files.

```sh
(
  set -eu
  mkdir -p "$HOME/.config" "$HOME/Pictures/Screenshots"
  backup=$(mktemp -d "$HOME/dots-backup.XXXXXXXX")
  printf 'Backup directory: %s\n' "$backup"
  for app in kitty rofi dunst swappy swaylock waybar hypr; do
    dest="$HOME/.config/$app"
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      mv -- "$dest" "$backup/"
    fi
    cp -a -- "$app" "$dest"
  done
)
```

**Fallback without the plugin** — run this on the installed copies only if you skipped the plugin.

```sh
sed -i 's/split-workspace/workspace/g; s/split-movetoworkspacesilent/movetoworkspacesilent/g' \
  ~/.config/hypr/keybindings.conf ~/.config/waybar/config
sed -i '/^exec-once = hyprpm reload -n$/d' ~/.config/hypr/hyprland.conf
```

Log into Hyprland and run `hyprctl configerrors`. If the number keys fail, check `hyprctl plugin list` or apply the fallback and restart the session. For later edits, `hyprctl reload` reloads bindings. Log out and back in to rerun startup commands.

To restore an app, move its new directory aside and move the matching directory from the printed backup path back into `~/.config`.

## Keybindings

**Super** is the Windows or logo key. The active bindings live in [keybindings.conf](hypr/keybindings.conf) and [hyprland.conf](hypr/hyprland.conf).

### Apps and session

| Shortcut | Action |
| --- | --- |
| Super + Space | Open Rofi. Switch to the directory mode for `dl`, `ds`, `~/path` or an absolute directory. |
| Super + Enter / Ctrl + Alt + Enter | Open Kitty / Warp |
| Super + E / Super + Shift + E | Open Thunar / try the active terminal's directory, falling back to home |
| Super + F | Open a new Zen tab |
| Super + N | Lock the screen |
| Super + Shift + W | Open wlogout |
| Super + M | Exit Hyprland immediately |

### Windows and workspaces

| Shortcut | Action |
| --- | --- |
| Super + H / J / K / L | Focus left / down / up / right |
| Super + Shift + H / J / K / L | Move window left / down / up / right |
| Super + arrow | Shrink or grow the window by 40 pixels along that axis |
| Super + left / right mouse drag | Move / resize |
| Super + T or Super + Shift + Space | Toggle floating |
| Super + Shift + F | Toggle fullscreen |
| Super + Q / Super + Shift + Q | Close window / force-kill its process, losing unsaved work |
| Super + Shift + D / Super + D | Send to scratchpad / toggle scratchpad |
| Super + 1–9 or 0 | Switch to workspace 1–10 on the focused monitor |
| Super + Shift + 1–9 or 0 | Send the window there without following |
| Ctrl + Super + Left / Right | Go to the previous / next occupied workspace |
| Ctrl + Super + Shift + Left / Right | Send the window to that workspace without following |

### Capture, clipboard and hardware

| Shortcut | Action |
| --- | --- |
| Super + S | Freeze, select a region, edit in Swappy, then choose PNG, WebP or JPG. Save under `~/Pictures/Screenshots` and copy the result. |
| Alt + Print Screen | Save the active window as a PNG in `~/Pictures` |
| Super + Shift + S | Select a region and copy the recognized English text |
| Super + Shift + C | Pick and copy a hex color |
| Super + semicolon | Pick and copy an emoji |
| Super + V | Pick a clipboard history entry in Rofi |
| Super + Shift + V | Type clipboard text into the focused app. Press again to stop. Newlines send Enter. |
| Super + Shift + X | Clear the clipboard and wipe cliphist history |
| Volume up / down, speaker mute, mic mute | Change volume by 2%, toggle speakers or toggle the default microphone |
| Brightness up / down | Adjust backlight by 5% |

## Waybar

- **Tasks** — right-click to edit in Kitty. Double-click to complete the first pending task.
- **Countdown** — right-click to manage dates. Scroll to cycle through them.
- **Spotify** — click to play or pause, double right-click for next, scroll down for previous.
- **Night light** — click to toggle the Hyprland shader. The script can also use hyprsunset, wlsunset, gammastep or redshift.
- **Network, Bluetooth and audio** — click for the Wi-Fi picker, Bluetooth menu or pavucontrol. Click the clock to switch between date and time.

The task and countdown modules are adapted from [Harsh-bin/waybar-todo-lists](https://github.com/Harsh-bin/waybar-todo-lists) and [Harsh-bin/waybar-countdown](https://github.com/Harsh-bin/waybar-countdown). The [wallpaper](hypr/wallpapers/wallhaven-3q7o6y.png) comes from [Wallhaven](https://wallhaven.cc/w/3q7o6y).

## Terminal and editor

Kitty is part of the desktop install. The other folders are optional. Back up any existing folder before copying its counterpart into `~/.config`.

| App | Shortcuts and setup |
| --- | --- |
| [Kitty](kitty/kitty.conf) | Ctrl+C copies and clears a selection or interrupts. Ctrl+V pastes. Ctrl+Shift+T opens a tab in the same directory. |
| [Ghostty](ghostty/config) | Ctrl+T opens a tab, Ctrl+W closes the surface and Ctrl+Shift+E splits. Copy the included Blue Matrix theme with the config. |
| [tmux](tmux/tmux.conf) | Prefix Ctrl+A, then `\|` or `_` to split, `m` to zoom and `r` to reload. Ctrl+H/J/K/L selects panes directly. Alt+V/D splits using Fish. Optional TPM path is `~/.tmux/plugins/tpm`. |
| [Neovim](nvim/lua/core/mappings.lua) | Git and network access let lazy.nvim bootstrap on first launch. Install ripgrep for text search. Space then `ff` finds files, `ft` searches text and `fb` lists buffers. Type `jk` to leave insert mode. |
| [Zsh](zsh/zshrc.example) | Install Oh My Zsh, zsh-syntax-highlighting and zsh-autosuggestions. Merge the example into `~/.zshrc` and keep private settings in `~/.zshrc.local`. |

The remaining themes and app configs are optional references. Keep the paths and backup metadata generated by your own Spicetify installation when adapting [the example](spicetify/config-xpui.example.ini). Leave credentials, shell history, task data and machine-specific overrides outside the repository.
