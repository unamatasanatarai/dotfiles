#!/usr/bin/env bash
REPO_ROOT="$(cd -- "${BASH_SOURCE[0]%/*}/.." && pwd -P)"

ensure_source_stub() {
    local target="$1"
    local source_file="$2"
    local source_line="[[ -f \"$source_file\" ]] && source \"$source_file\""

    if [[ -L "$target" ]]; then
        echo "Unlinking $target"
        unlink "$target" || {
            echo "Failed to unlink $target"
            exit 1
        }
    fi

    if [[ ! -f "$target" ]]; then
        echo "Creating local stub $target"
        cat >"$target" <<EOF
# Local machine entry point (untracked by dotfiles).
# Third-party installers may append below.
$source_line
EOF
        return 0
    fi

    if ! grep -qF "$source_file" "$target"; then
        echo "Prepending dotfiles source line to $target"
        local tmp_file
        tmp_file="$(mktemp)" || exit 1
        {
            printf '%s\n\n' "$source_line"
            cat "$target"
        } >"$tmp_file" && mv "$tmp_file" "$target"
    fi
}

ensure_source_stub "$HOME/.bashrc" '$HOME/.config/bash/bashrc'
ensure_source_stub "$HOME/.bash_profile" '$HOME/.bashrc'
ensure_source_stub "$HOME/.profile" '$HOME/.bashrc'

while read -r from to; do
    [[ -z "$from" ]] && continue
    if [[ -L "$to" && "$(readlink "$to")" == "$from" ]]; then
        continue
    fi
    if [[ -L "$to" ]]; then
        echo "Unlinking $to"
        unlink "$to" || {
            echo "Failed to unlink $to"
            exit 1
        }
    fi
    if [[ -e "$to" ]]; then
        backup="$to.bak-$(date +%Y%m%d-%H%M%S)-$$"
        echo "Backing up $to -> $backup"
        mv "$to" "$backup" || {
            echo "Failed to back up $to"
            exit 1
        }
    fi
    mkdir -p "${to%/*}"
    echo "linking $from $to"
    ln -sf "$from" "$to" || {
        echo "Failed to link $from to $to"
        exit 1
    }
done <<EOF
$HOME/.config/bash/inputrc $HOME/.inputrc
$HOME/.config/bash/bash_logout $HOME/.bash_logout
$REPO_ROOT/configs/bin $HOME/bin
$HOME/.config/vim/vimrc $HOME/.vimrc
$REPO_ROOT/configs/claude/CLAUDE.md $HOME/.claude/CLAUDE.md
EOF
