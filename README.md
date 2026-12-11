# Dotfiles

Personal Arch Linux configuration files, managed with Git and GNU Stow.

## How It Is Organized

Each app folder is a Stow package. Files inside it use the same relative paths
they should have in your home directory. For example,
`i3/.config/i3/config` becomes `~/.config/i3/config`.

The sync script automatically treats a top-level folder as a package when it
contains a hidden file or directory. `Images/` contains wallpaper files tracked
by Git, so they are downloaded with repository updates. It is not a Stow
package, so the images remain in the checkout instead of being linked elsewhere
in your home directory.

## Set Up A Machine

Install Git, GitHub CLI, and Stow, then authenticate with GitHub:

```bash
sudo pacman -S --needed git github-cli stow
gh auth login
```

Clone the repository:

```bash
gh repo clone Logananas/dotfiles ~/dotfiles
cd ~/dotfiles
```

Before syncing, back up any existing files that conflict with these configs.
The package paths currently map to `.bashrc`, `.config/`, and `.local/` paths
under your home directory. Stow will report a conflict rather than replace an
existing file.

Link the configs and install the listed Arch packages:

```bash
./sync.sh --full
```

## Keep Configs In Sync

Run the regular sync command to pull repository updates and re-link the Stow
packages:

```bash
./sync.sh
```

The script uses `git pull --rebase`, so commit or stash local repository changes
before running it. It does not push changes. To share an edit, commit and push
it yourself:

```bash
git add -A
git commit -m "Update dotfiles"
git push
```

`./sync.sh --full` also installs packages from `packages.txt` and, when present,
`packages-<hostname>.txt`. It refreshes the font cache in full mode. Both sync
modes reload i3 when it is running. Run `./sync.sh --help` for the command
options.

## Add A Config

Create a file inside an app package using its intended path under your home
directory. For example, to add an i3 config:

```text
i3/
└── .config/
    └── i3/
        └── config
```

To add another app, create a top-level folder and mirror the desired home path
inside it. The sync script will discover the package automatically; no script
change is needed. Back up any existing destination file before syncing.

Add required Arch package names, one per line, to `packages.txt`. For packages
needed only on one machine, use `packages-<hostname>.txt`, where the hostname
matches the output of `hostname`. These package lists are used by `--full`.
