#!/usr/bin/env bash
set -e

cd ~/dotfiles

echo "Pulling latest dotfiles..."
git pull --rebase

echo "Installing missing packages..."
sudo pacman -S --needed $(grep -v '^#' packages.txt | grep -v '^$')

echo "Linking configs with Stow..."
stow -R i3 i3blocks picom starship fontconfig konsole gtk bash

echo "Refreshing font cache..."
fc-cache -f

echo "Sync complete!"
