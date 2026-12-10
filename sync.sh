#!/usr/bin/env bash
set -e

cd ~/dotfiles

echo "Pulling latest dotfiles..."
git pull --rebase

echo "Linking configs with Stow..."
# Added 'scripts' so ~/.local/bin stays synced!
stow -v -R -t "$HOME" i3 i3blocks picom starship fontconfig konsole gtk bash scripts

# Only run pacman and fc-cache if you pass --full (e.g. ./sync.sh --full)
if [[ "$1" == "--full" ]]; then
    echo "Installing missing packages..."
    sudo pacman -S --needed $(grep -vE '^\s*#|^\s*$' packages.txt)

    # Optional: if you create packages-laptop.txt or packages-desktop.txt
    HOST_PKGS="packages-$(hostname).txt"
    if [[ -f "$HOST_PKGS" ]]; then
        echo "Installing $HOST_PKGS..."
        sudo pacman -S --needed $(grep -vE '^\s*#|^\s*$' "$HOST_PKGS")
    fi

    echo "Refreshing font cache..."
    fc-cache -f
fi

# Reload i3 automatically if running inside X11
if pgrep -x "i3" > /dev/null; then
    echo "Reloading i3..."
    i3-msg reload > /dev/null
fi

echo "Sync complete!"
