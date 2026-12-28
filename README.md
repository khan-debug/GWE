# GWE: GNOME Wallpaper Engine

A keyboard-driven wallpaper gallery for GNOME with live image previews, built with `kitty` and `fzf`.

## Features

- Opens with `Super+W` or from your app grid
- Fuzzy search with image preview
- Applies to both light and dark mode
- Optional bundled wallpapers

## Requirements

- GNOME
- `kitty` and `fzf` 0.58+ (the installer handles these)

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/khan-debug/GWE/main/install.sh | bash
```

Custom shortcut:

```bash
curl -fsSL https://raw.githubusercontent.com/khan-debug/GWE/main/install.sh | bash -s -- '<Super>e'
```

Run it as your normal user, not with `sudo`.

## Usage

| Key | Action |
|---|---|
| `Super+W` | Open GWE |
| Type | Filter wallpapers |
| `Up` / `Down` | Browse |
| `Enter` | Apply and close |
| `Ctrl-L` | Reload the list |
| `Esc` | Close |

Add your own `.jpg`, `.jpeg`, `.png` or `.webp` files to `~/Pictures/Wallpapers`.

## Project layout

```
GWE/
├── gwe
├── install.sh
├── logo.png
├── README.md
└── Wallpapers/
```

Installed to `~/.local/bin/gwe/`, with a desktop entry in `~/.local/share/applications/`.

## Uninstall

```bash
rm -rf ~/.local/bin/gwe
rm ~/.local/share/applications/gwe.desktop
```

Then delete the `GWE` shortcut in Settings. Your wallpapers are kept.
