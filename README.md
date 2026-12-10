# Dotfiles

Personal Arch Linux settings managed with Git and GNU Stow. Each top-level app
folder is a Stow package. Its contents mirror paths under your home directory:
`kitty/.config/kitty/kitty.conf` links to `~/.config/kitty/kitty.conf`.

The sync script discovers packages automatically. A folder is treated as a
package when it contains a hidden file or directory at its root. `Images/` is
therefore kept as repository assets, not linked into your home directory.

## New Machine

Install Git, GitHub CLI, and Stow, then authenticate:

```bash
sudo pacman -S --needed git github-cli stow
gh auth login
```

Clone the repo:

```bash
gh repo clone Logananas/dotfiles ~/dotfiles
cd ~/dotfiles
```

Back up existing config paths before Stow links them. The backup keeps each
path under `~/dotfiles-backup/` and skips paths that do not exist:

```bash
for path in .bashrc .config/i3 .config/i3blocks .config/picom .config/starship.toml .config/fontconfig .config/konsolerc .config/gtk-3.0 .config/kdeglobals .local/share/konsole .local/bin/shot-monitor-clip; do
  if [[ -e "$HOME/$path" || -L "$HOME/$path" ]]; then
    mkdir -p "$HOME/dotfiles-backup/$(dirname "$path")"
    mv "$HOME/$path" "$HOME/dotfiles-backup/$path"
  fi
done

```

Install packages and link configs:

```bash
./sync.sh --full
```

Use `./sync.sh` on later runs to pull and link configs without installing
packages. Use `./sync.sh --help` to see the available options.

## Daily Sync

Edit the files in the repo, then commit and push them:

```bash
git add -A
git commit -m "Update dotfiles"
git push
```

On another machine, run `~/dotfiles/sync.sh`. The script pulls changes and
re-links all discovered Stow packages. It does not push local changes.

## Add An App Or Config

Create a top-level folder for the app and mirror the path it should have under
your home directory. For example:

```text
kitty/
└── .config/
    └── kitty/
        └── kitty.conf
```

Put the app's config files there, then run `./sync.sh`. No change to the sync
script is needed. To add just one more config to an existing app, place it at
the matching path inside that app's folder.

If the app needs an Arch package, add its package name to `packages.txt`.
Packages needed on only one computer can go in
`packages-<hostname>.txt`, where `<hostname>` is the output of `hostname`.
These lists are installed by `./sync.sh --full`.
