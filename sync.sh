#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

usage() {
    cat <<'EOF'
Usage: ./sync.sh [--full] [--help]

Default: pull the repo, link all Stow packages, and reload i3 if it is running.
--full:  also install packages from packages.txt and the optional host list.
--help:  show this help.
EOF
}

FULL=0
for argument in "$@"; do
    case "$argument" in
        --full) FULL=1 ;;
        --help|-h) usage; exit 0 ;;
        *) printf 'Unknown option: %s\n\n' "$argument" >&2; usage >&2; exit 2 ;;
    esac
done

cd "$SCRIPT_DIR"

echo "Pulling latest dotfiles..."
git pull --rebase

STOW_PACKAGES=()
for package_dir in "$SCRIPT_DIR"/*/; do
    [[ -d "$package_dir" ]] || continue
    if find "$package_dir" -mindepth 1 -maxdepth 1 -name '.*' -print -quit | grep -q .; then
        package_name="${package_dir%/}"
        STOW_PACKAGES+=("${package_name##*/}")
    fi
done

if ((${#STOW_PACKAGES[@]} == 0)); then
    printf 'No Stow packages found in %s\n' "$SCRIPT_DIR" >&2
    exit 1
fi

echo "Linking Stow packages: ${STOW_PACKAGES[*]}"
stow --dir "$SCRIPT_DIR" --target "$HOME" --restow --verbose "${STOW_PACKAGES[@]}"

install_package_file() {
    local package_file="$1"
    local -a packages=()

    mapfile -t packages < <(sed 's/#.*//' "$package_file" | awk 'NF { print $1 }')
    if ((${#packages[@]})); then
        echo "Installing packages from ${package_file##*/}..."
        sudo pacman -S --needed "${packages[@]}"
    fi
}

if ((FULL)); then
    install_package_file "$SCRIPT_DIR/packages.txt"

    HOST_PACKAGE_FILE="$SCRIPT_DIR/packages-$(hostname).txt"
    if [[ -f "$HOST_PACKAGE_FILE" ]]; then
        install_package_file "$HOST_PACKAGE_FILE"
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
