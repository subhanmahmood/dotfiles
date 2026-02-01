#!/bin/bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing dotfiles from $DOTFILES_DIR"

# 1. Install Oh My Zsh if not present
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    echo "Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# 2. Install Powerlevel10k theme if not present
P10K_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
if [[ ! -d "$P10K_DIR" ]]; then
    echo "Installing Powerlevel10k..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
fi

# 3. Install zsh plugins
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]]; then
    echo "Installing zsh-autosuggestions..."
    git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi

if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
    echo "Installing zsh-syntax-highlighting..."
    git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi

# 4. Backup existing files (if not symlinks)
backup_if_exists() {
    if [[ -e "$1" && ! -L "$1" ]]; then
        echo "Backing up $1 to $1.backup"
        mv "$1" "$1.backup"
    fi
}

backup_if_exists ~/.zshrc
backup_if_exists ~/.p10k.zsh
backup_if_exists ~/.gitconfig

# 5. Create symlinks
ln -sf "$DOTFILES_DIR/.zshrc" ~/.zshrc
ln -sf "$DOTFILES_DIR/.p10k.zsh" ~/.p10k.zsh
ln -sf "$DOTFILES_DIR/.gitconfig" ~/.gitconfig

# 6. Symlink nvim config
mkdir -p ~/.config
rm -rf ~/.config/nvim  # Remove existing to avoid nested symlink
ln -sf "$DOTFILES_DIR/.config/nvim" ~/.config/nvim

# 7. Create local config files if they don't exist
if [[ ! -f ~/.zshrc.local ]]; then
    echo "Creating ~/.zshrc.local with device-specific settings..."
    cat > ~/.zshrc.local << 'EOF'
# Machine-specific zsh configuration
# This file is not tracked by git

# PATH additions
export PATH="/usr/local/opt/node@18/bin:$PATH"
export PATH="/usr/local/opt/libpq/bin:$PATH"
export PATH="/Applications/Cursor.app/Contents/MacOS:$PATH"
export PATH="$PATH:/Users/subhan/Library/Python/3.9/bin"

# pnpm
export PNPM_HOME="/Users/subhan/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# Pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"

# rbenv
eval "$(rbenv init - zsh)"

# Windsurf
export PATH="/Users/subhan/.codeium/windsurf/bin:$PATH"

# opencode
export PATH=/Users/subhan/.opencode/bin:$PATH

# Local environment
[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"

# Aliases
alias shadcn="pnpm dlx shadcn@latest"
alias ytmp3="yt-dlp -x --audio-format mp3"
alias gcm="git add . && git commit -m "

# Add any API keys or secrets below (consider using a secrets manager instead)
# export MY_API_KEY="..."
EOF
fi

if [[ ! -f ~/.gitconfig.local ]]; then
    echo "Creating ~/.gitconfig.local with device-specific settings..."
    cat > ~/.gitconfig.local << 'EOF'
# Machine-specific git configuration
# This file is not tracked by git

[core]
    excludesfile = /Users/subhan/.gitignore_global
EOF
fi

echo ""
echo "Done! Dotfiles installed."
echo ""
echo "Next steps:"
echo "  1. Edit ~/.zshrc.local to add machine-specific PATH and settings"
echo "  2. Edit ~/.gitconfig.local for machine-specific git settings"
echo "  3. Run 'source ~/.zshrc' or restart your terminal"
echo "  4. Run 'p10k configure' if you want to customize the prompt"
