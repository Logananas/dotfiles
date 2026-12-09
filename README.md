# Arch + i3 Dracula Dotfiles

Personal configuration files for Arch Linux, i3wm, i3blocks, Picom, Konsole, and Starship using **Monaspace Neon NF** and the **Dracula** color palette.

## First-Time Machine Setup

### 1. Install GitHub CLI, Git, and Stow, then sign in via browser
```bash
sudo pacman -S --needed github-cli git stow
gh auth login
```

### 2. Clone this repository
```bash
gh repo clone Logananas/dotfiles ~/dotfiles
```

### 3. Back up existing default configs so Stow links cleanly
```bash
mkdir -p ~/dotfiles-backup
mv ~/.bashrc ~/.config/i3 ~/.config/i3blocks ~/.config/picom ~/.config/starship.toml ~/.config/fontconfig ~/.config/konsolerc ~/.config/gtk-3.0 ~/.config/kdeglobals ~/.local/share/konsole ~/dotfiles-backup/ 2>/dev/null || true
```

### 4. Install missing packages and symlink everything
```bash
~/dotfiles/sync.sh
```
*(Reload i3 with `$mod+Shift+r` or log out and back in once complete.)*

## Daily Syncing

* **Push changes from current machine:**
  ```bash
  cd ~/dotfiles && git add -A && git commit -m "Update dotfiles" && git push
  ```
* **Pull changes & install new packages on another machine:**
  ```bash
  ~/dotfiles/sync.sh
  ```
