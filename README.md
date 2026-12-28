# GWE: GNOME Wallpaper Engine

A keyboard-driven wallpaper picker for GNOME, with live image previews. Built with `kitty` and `fzf`.

## Features

- Opens with `Super+W`
- Fuzzy search through your wallpapers
- Image preview in the terminal
- Applies to both light and dark mode
- Optional bundled wallpapers

## Requirements

- GNOME
- `kitty` and `fzf` 0.58+ (the installer handles these)
- Package manager: `dnf`, `apt`, `pacman` or `zypper`

## Install

One command:

```bash
curl -fsSL https://raw.githubusercontent.com/khan-debug/GWE/main/install.sh | bash
```

Custom shortcut (default is `Super+W`):

```bash
curl -fsSL https://raw.githubusercontent.com/khan-debug/GWE/main/install.sh | bash -s -- '<Super>e'
```

Or from a clone:

```bash
git clone https://github.com/khan-debug/GWE.git
bash GWE/install.sh
```

Run it as your normal user, not with `sudo`. The installer asks whether to copy the bundled wallpapers. If you say no, it creates an empty `~/Pictures/Wallpapers`.

## Usage

| Key | Action |
|---|---|
| `Super+W` | Open the picker |
| Type | Filter wallpapers |
| `Up` / `Down` | Browse |
| `Enter` | Apply |
| `Esc` | Close |

Add your own `.jpg`, `.jpeg`, `.png` or `.webp` files to `~/Pictures/Wallpapers`.

## Configuration

- **Wallpaper folder:** edit `DIR` in `~/.local/bin/gwe`
- **Window size:** edit the shortcut command in Settings → Keyboard → Custom Shortcuts

## Uninstall

```bash
rm ~/.local/bin/gwe
```

Then delete the `GWE` shortcut in Settings. Your wallpapers are kept.
