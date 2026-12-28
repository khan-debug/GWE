#!/usr/bin/env bash
# GWE - GNOME Wallpaper Engine installer
set -euo pipefail

# Wrapped in main() so a partial download never runs
main() {
    REPO="khan-debug/GWE"
    BIN="$HOME/.local/bin"
    APP="$BIN/gwe"
    DEST="$HOME/Pictures/Wallpapers"
    DESKTOP="${XDG_DATA_HOME:-$HOME/.local/share}/applications/gwe.desktop"
    KEY="${1:-<Super>w}"
    TMP=""

    die() { echo "Error: $*" >&2; exit 1; }
    [ "$EUID" -ne 0 ] || die "run as your normal user, not with sudo"

    echo "==> Installing dependencies"
    if   command -v dnf     >/dev/null; then sudo dnf install -y kitty fzf curl </dev/null
    elif command -v apt-get >/dev/null; then sudo apt-get update </dev/null; sudo apt-get install -y kitty fzf curl </dev/null
    elif command -v pacman  >/dev/null; then sudo pacman -S --needed --noconfirm kitty fzf curl </dev/null
    elif command -v zypper  >/dev/null; then sudo zypper install -y kitty fzf curl </dev/null
    else die "unsupported package manager; install kitty, fzf and curl manually"
    fi
    mkdir -p "$BIN" "$DEST"

    # distro fzf can be too old (common on Ubuntu)
    ver="$(PATH="$BIN:$PATH" fzf --version | awk '{print $1}')"
    if [ "$(printf '%s\n' 0.58.0 "$ver" | sort -V | head -n1)" != 0.58.0 ]; then
        echo "==> fzf $ver is old, getting the latest release"
        case "$(uname -m)" in
            x86_64) arch=amd64 ;;
            aarch64) arch=arm64 ;;
            *) die "install fzf 0.58+ manually" ;;
        esac
        tag="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/junegunn/fzf/releases/latest)"
        tag="${tag##*/}"
        curl -fsSL "https://github.com/junegunn/fzf/releases/download/$tag/fzf-${tag#v}-linux_$arch.tar.gz" |
            tar -xz -C "$BIN" fzf
    fi

    # use local files if run from a clone, otherwise download the repo
    root=""
    [ -n "${BASH_SOURCE[0]:-}" ] && root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    if [ ! -f "$root/gwe" ]; then
        echo "==> Downloading GWE"
        TMP="$(mktemp -d)"
        trap 'rm -rf "$TMP"' EXIT
        curl -fsSL "https://github.com/$REPO/archive/refs/heads/main.tar.gz" |
            tar -xz -C "$TMP" --strip-components=1
        root="$TMP"
    fi
    [ -f "$root/gwe" ]      || die "'gwe' not found in the repo"
    [ -f "$root/logo.png" ] || die "logo.png not found in the repo"

    echo "==> Installing GWE"
    [ -f "$APP" ] && rm -f "$APP"          # older single-file install
    mkdir -p "$APP" "$(dirname "$DESKTOP")"
    install -m 755 "$root/gwe" "$APP/gwe"
    install -m 644 "$root/logo.png" "$APP/logo.png"

    ans=n
    if { : </dev/tty; } 2>/dev/null; then
        read -rp "Install the bundled wallpapers? [y/N] " ans </dev/tty || ans=n
    fi
    if [[ "$ans" =~ ^[Yy] ]] && [ -d "$root/Wallpapers" ]; then
        cp -rn "$root/Wallpapers/." "$DEST/" || echo "Warning: some files were not copied"
        echo "Wallpapers copied to $DEST"
    else
        echo "Add your own images to $DEST"
    fi

    echo "==> Creating desktop entry"
    cat > "$DESKTOP" <<ENTRY
[Desktop Entry]
Type=Application
Name=GWE
GenericName=Wallpaper Engine
Comment=GNOME Wallpaper Engine
Exec="$APP/gwe"
Icon=$APP/logo.png
Terminal=false
Categories=Utility;
Keywords=wallpaper;background;gallery;
StartupWMClass=gwe
ENTRY
    command -v update-desktop-database >/dev/null &&
        update-desktop-database "$(dirname "$DESKTOP")" >/dev/null 2>&1 || true

    if command -v gsettings >/dev/null && [[ "${XDG_CURRENT_DESKTOP:-}" == *GNOME* ]]; then
        echo "==> Adding shortcut $KEY"
        base=org.gnome.settings-daemon.plugins.media-keys
        path=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/gwe/
        list="$(gsettings get $base custom-keybindings)"
        if [[ "$list" != *"$path"* ]]; then
            if [[ "$list" == "@as []" ]]; then list="['$path']"; else list="${list%]}, '$path']"; fi
            gsettings set $base custom-keybindings "$list"
        fi
        gsettings set "$base.custom-keybinding:$path" name "GWE"
        gsettings set "$base.custom-keybinding:$path" command "$APP/gwe"
        gsettings set "$base.custom-keybinding:$path" binding "$KEY"
        echo "Done. Press $KEY or open GWE from your apps."
    else
        echo "Done. Open GWE from your apps, or bind a key to $APP/gwe"
    fi
}

main "$@"
