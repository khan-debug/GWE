#!/usr/bin/env bash
# GWE - GNOME Wallpaper Engine installer
set -euo pipefail

# Wrapped in main() so a partial download never runs
main() {

REPO="khan-debug/GWE"
BRANCH="main"
TMP=""
BIN="$HOME/.local/bin"
DEST="$HOME/Pictures/Wallpapers"
KEY="${1:-<Super>w}"

die() { echo "Error: $*" >&2; exit 1; }

[ "$EUID" -ne 0 ] || die "run as your normal user, not with sudo"

# Use local files if run from a clone, otherwise download the repo
ROOT=""
if [ -n "${BASH_SOURCE[0]:-}" ]; then
    ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
if [ ! -f "$ROOT/gwe" ]; then
    command -v curl >/dev/null || die "curl is required"
    command -v tar  >/dev/null || die "tar is required"
    echo "==> Downloading GWE"
    TMP="$(mktemp -d)"
    trap 'rm -rf "$TMP"' EXIT
    curl -fsSL "https://github.com/$REPO/archive/refs/heads/$BRANCH.tar.gz" |
        tar -xz -C "$TMP" --strip-components=1
    ROOT="$TMP"
    [ -f "$ROOT/gwe" ] || die "'gwe' not found in the repo"
fi

echo "==> Installing dependencies"
if   command -v dnf     >/dev/null; then sudo dnf install -y kitty fzf
elif command -v apt-get >/dev/null; then sudo apt-get update && sudo apt-get install -y kitty fzf
elif command -v pacman  >/dev/null; then sudo pacman -S --needed --noconfirm kitty fzf
elif command -v zypper  >/dev/null; then sudo zypper install -y kitty fzf
else die "unsupported package manager; install kitty and fzf manually"
fi

ver="$(fzf --version | awk '{print $1}')"
[ "$(printf '%s\n' 0.58.0 "$ver" | sort -V | head -n1)" = "0.58.0" ] ||
    die "fzf $ver is too old (need 0.58+): https://github.com/junegunn/fzf"

echo "==> Installing gwe"
mkdir -p "$BIN" "$DEST"
install -m 755 "$ROOT/gwe" "$BIN/gwe"

ans=n
if { : </dev/tty; } 2>/dev/null; then
    read -rp "Install the bundled wallpapers? [y/N] " ans </dev/tty || ans=n
fi
if [[ "$ans" =~ ^[Yy] ]]; then
    if [ -d "$ROOT/Wallpapers" ]; then
        cp -rn "$ROOT/Wallpapers/." "$DEST/" || echo "Warning: some files were not copied"
        echo "Wallpapers copied to $DEST"
    else
        echo "Warning: no Wallpapers folder in the repo"
    fi
else
    echo "Add your own images to $DEST"
fi

echo "==> Adding shortcut $KEY"
cmd="$(command -v kitty) --class gwe -o remember_window_size=no -o initial_window_width=930 -o initial_window_height=510 $BIN/gwe"

if command -v gsettings >/dev/null && [[ "${XDG_CURRENT_DESKTOP:-}" == *GNOME* ]]; then
    base=org.gnome.settings-daemon.plugins.media-keys
    path=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/gwe/
    list="$(gsettings get $base custom-keybindings)"
    if [[ "$list" != *"$path"* ]]; then
        if [[ "$list" == "@as []" ]]; then list="['$path']"
        else list="${list%]}, '$path']"
        fi
        gsettings set $base custom-keybindings "$list"
    fi
    gsettings set "$base.custom-keybinding:$path" name "GWE"
    gsettings set "$base.custom-keybinding:$path" command "$cmd"
    gsettings set "$base.custom-keybinding:$path" binding "$KEY"
else
    echo "Not in a GNOME session: add a shortcut manually with this command:"
    echo "  $cmd"
fi

echo "Done. Press $KEY to pick a wallpaper."
}

main "$@"
