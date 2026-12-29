#!/usr/bin/env bash
REPO_ROOT="$(cd -- "${BASH_SOURCE[0]%/*}/.." && pwd -P)"

if ! command -v brew &>/dev/null; then
    echo "Homebrew is not installed. Installing Homebrew..."

    echo "==> The Homebrew installer requires administrator privileges."
    echo "==> Please enter your Mac password when prompted to authenticate sudo."

    sudo -v || {
        echo "Sudo authentication failed"
        exit 1
    }

    brew_install=$(mktemp) || exit 1
    trap 'rm -f "$brew_install"' EXIT

    curl -fsSL -o "$brew_install" https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh || {
        echo "Failed to download Homebrew installer"
        exit 1
    }

    if ! NONINTERACTIVE=1 bash "$brew_install"; then
        echo "Error: Failed to install Homebrew." >&2
        exit 1
    fi

    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
fi

if brew bundle check --file="$REPO_ROOT/configs/Brewfile" --no-upgrade &>/dev/null; then
    echo "==> Brewfile already satisfied."
else
    echo "==> Installing apps from Brewfile..."
    brew bundle install --file="$REPO_ROOT/configs/Brewfile" --no-upgrade || {
        echo "Failed to install apps from Brewfile"
        exit 1
    }
fi
