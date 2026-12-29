#!/usr/bin/env bash

REPO_ROOT="$(cd -- "${BASH_SOURCE[0]%/*}/.." && pwd -P)"
CONFIG_HOME="$HOME/.config"
MY_CONFIGS="$REPO_ROOT/configs/.config"

os_vers=$(sw_vers -productVersion) || {
    echo "Failed to get macOS version" >&2
    exit 1
}
os_major="${os_vers%%.*}"
skhdrc_variant="skhdrc-sonoma"
[[ "$os_major" == "12" ]] && skhdrc_variant="skhdrc-monterey"

skhd_dir="$MY_CONFIGS/skhd"
if [[ -d "$skhd_dir" ]]; then
    if [[ ! -L "$skhd_dir/skhdrc" || "$(readlink "$skhd_dir/skhdrc")" != "$skhdrc_variant" ]]; then
        echo "Linking $skhdrc_variant -> $skhd_dir/skhdrc"
        ln -sf "$skhdrc_variant" "$skhd_dir/skhdrc" || {
            echo "Failed to link $skhdrc_variant"
            exit 1
        }
    fi
fi

mkdir -p "$CONFIG_HOME" || {
    echo "Failed to create $CONFIG_HOME"
    exit 1
}
shopt -s dotglob

skip=("." ".." ".gitignore")

for filepath in "$MY_CONFIGS"/* "$MY_CONFIGS"/.*; do
    file="${filepath%/}"
    file="${file##*/}"

    [[ " ${skip[@]} " =~ " ${file} " ]] && continue

    target="$CONFIG_HOME/$file"

    if [[ -L "$target" && "$(readlink "$target")" == "$filepath" ]]; then
        continue
    fi

    if [[ -L "$target" ]]; then
        echo "Unlinking $target"
        unlink "$target" || {
            echo "Failed to unlink $target"
            exit 1
        }
    elif [[ -e "$target" ]]; then
        backup="$target.bak-$(date +%Y%m%d-%H%M%S)-$$"
        echo "Backing up $target -> $backup"
        mv "$target" "$backup" || {
            echo "Failed to back up $target"
            exit 1
        }
    fi

    echo "Linking $filepath $target"
    ln -sf "$filepath" "$target" || {
        echo "Failed to link $target"
        exit 1
    }
done
