#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

# System dependencies
if command -v apt-get >/dev/null; then
    sudo apt-get update
    sudo apt-get install -y git curl unzip build-essential ripgrep nodejs npm fontconfig
elif command -v dnf >/dev/null; then
    sudo dnf install -y git curl unzip gcc gcc-c++ make ripgrep nodejs npm fontconfig
elif command -v pacman >/dev/null; then
    sudo pacman -Syu --needed git curl unzip base-devel ripgrep nodejs npm fontconfig
else
    echo "Unsupported package manager"
    exit 1
fi

mkdir -p "$HOME/.local/bin" "$HOME/.local/opt"

# Install current Neovim
case "$(uname -m)" in
    x86_64) NVIM_ARCH="x86_64" ;;
    aarch64|arm64) NVIM_ARCH="arm64" ;;
    *) echo "Unsupported CPU architecture"; exit 1 ;;
esac

rm -rf "$HOME/.local/opt/neovim"
mkdir -p "$HOME/.local/opt/neovim"

curl -fL \
    "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${NVIM_ARCH}.tar.gz" |
    tar -xz --strip-components=1 -C "$HOME/.local/opt/neovim"

ln -sfn "$HOME/.local/opt/neovim/bin/nvim" "$HOME/.local/bin/nvim"

# Install tree-sitter CLI without sudo
npm config set prefix "$HOME/.local"
npm install -g tree-sitter-cli

# Install Kitty
curl -fsSL https://sw.kovidgoyal.net/kitty/installer.sh |
    sh /dev/stdin launch=n

ln -sfn "$HOME/.local/kitty.app/bin/kitty" "$HOME/.local/bin/kitty"
ln -sfn "$HOME/.local/kitty.app/bin/kitten" "$HOME/.local/bin/kitten"

# Install JetBrainsMono Nerd Font
FONT_DIR="$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
rm -rf "$FONT_DIR"
mkdir -p "$FONT_DIR"

curl -fLo /tmp/JetBrainsMono.zip \
    https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
unzip -qo /tmp/JetBrainsMono.zip -d "$FONT_DIR"
fc-cache -f

# Remove old configs and Neovim-generated data
rm -rf \
    "$HOME/.config/nvim" \
    "$HOME/.config/kitty" \
    "$HOME/.local/share/nvim" \
    "$HOME/.local/state/nvim" \
    "$HOME/.cache/nvim"

mkdir -p "$HOME/.config"

ln -s "$DOTFILES/.config/nvim" "$HOME/.config/nvim"
ln -s "$DOTFILES/.config/kitty" "$HOME/.config/kitty"

echo "Installation complete. Log out and back in, then run: nvim"
