#!/bin/bash

# Dotfiles installation script
# Creates symlinks from home directory to dotfiles

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing dotfiles from $DOTFILES_DIR"

# Symlink files in home directory
ln -sf "$DOTFILES_DIR/.zshrc" ~/.zshrc
ln -sf "$DOTFILES_DIR/.p10k.zsh" ~/.p10k.zsh
ln -sf "$DOTFILES_DIR/.gitconfig" ~/.gitconfig

# Symlink nvim config
mkdir -p ~/.config
ln -sf "$DOTFILES_DIR/.config/nvim" ~/.config/nvim

echo "Done! Dotfiles installed."
