#!/bin/bash
# Sets up macOS and Linux. Command-line tools come from Homebrew everywhere;
# Linux also gets a few native packages (pacman or apt, plus snap if present).
# Safe to re-run.

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

set -e
export HOMEBREW_NO_ASK=1 # don't stop to confirm installs
cd "$(dirname "${BASH_SOURCE[0]}")"

printf "${YELLOW}
███████╗████████╗ █████╗ ██████╗ ████████╗    ██╗   ██╗██████╗
██╔════╝╚══██╔══╝██╔══██╗██╔══██╗╚══██╔══╝    ██║   ██║██╔══██╗
███████╗   ██║   ███████║██████╔╝   ██║       ██║   ██║██████╔╝
╚════██║   ██║   ██╔══██║██╔══██╗   ██║       ██║   ██║██╔═══╝
███████║   ██║   ██║  ██║██║  ██║   ██║       ╚██████╔╝██║
╚══════╝   ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝        ╚═════╝ ╚═╝
${NC}"

info() { printf "${YELLOW}%s${NC}\n" "$1"; }
warn() { printf "${RED}%s${NC}\n" "$1" >&2; }
has() { command -v "$1" &>/dev/null; }
# list the entries under a key in packages.yaml
packages() { yq -er ".$1.[]" packages.yaml; }

case "$(uname -s)" in
    Darwin) PLATFORM=macos ;;
    Linux) if has pacman; then PLATFORM=arch; else PLATFORM=linux; fi ;;
    *) warn "Unsupported system: $(uname -s)"; exit 1 ;;
esac
info "Setting up for: $PLATFORM"
# directories to stow; the desktop configs only make sense under Hyprland
STOW_DIRS=(home)
if has Hyprland; then STOW_DIRS+=(hyprland); fi
sudo -v

load_brew() {
    local brew
    for brew in /opt/homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
        if [ -x "$brew" ]; then
            eval "$("$brew" shellenv)"
            # as in the shell configs: system tools come first on Arch
            if [ "$PLATFORM" = arch ]; then
                PATH="${PATH//"$HOMEBREW_PREFIX/bin:$HOMEBREW_PREFIX/sbin:"/}"
                export PATH="$PATH:$HOMEBREW_PREFIX/bin:$HOMEBREW_PREFIX/sbin"
            fi
            return 0
        fi
    done
    return 1
}

install_prerequisites() {
    if [ "$PLATFORM" = arch ]; then
        # full upgrade: Arch doesn't support partial ones
        sudo pacman -Syu --needed --noconfirm base-devel procps-ng curl file git
    elif [ "$PLATFORM" = linux ] && has apt; then
        sudo apt update
        sudo apt install -y build-essential procps curl file git
    fi
}

install_homebrew() {
    if ! load_brew; then
        info "Installing Homebrew"
        sudo -v # the installer can't prompt when non-interactive
        NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        load_brew || { warn "Homebrew didn't install, stopping"; exit 1; }
    fi
    brew update
    # needed to read packages.yaml
    has yq || brew install yq
}

# One bad package makes brew reject the whole list, so fall back to one by one.
# Pass --cask first to install casks
brew_install() {
    local pkg flags=()
    if [ "$1" = --cask ]; then flags=(--cask); shift; fi
    brew install "${flags[@]}" "$@" && return 0
    warn "Some packages failed, retrying one at a time"
    for pkg in "$@"; do
        brew install "${flags[@]}" "$pkg" || warn "Failed: brew install ${flags[*]} $pkg"
    done
}

install_packages() {
    local pkgs args
    if [ "$PLATFORM" != macos ]; then
        info "Installing native packages"
        pkgs=$(packages linux_installed_packages.common)
        if has pacman; then
            sudo pacman -S --needed --noconfirm $pkgs $(packages linux_installed_packages.pacman)
            if has Hyprland; then
                sudo pacman -S --needed --noconfirm $(packages linux_installed_packages.hyprland)
            fi
        elif has apt; then
            sudo apt install -y $pkgs $(packages linux_installed_packages.apt)
        else
            warn "No pacman or apt, install these yourself: ${pkgs//$'\n'/ }"
        fi
        if has snap; then
            sudo snap install $(packages linux_installed_packages.snap) || warn "Some snaps failed"
        fi
    fi

    info "Installing Homebrew packages"
    pkgs=$(packages homebrew_installed_packages)
    brew_install $pkgs
    if [ "$PLATFORM" = macos ]; then
        pkgs=$(packages homebrew_macos_packages)
        brew_install $pkgs
        info "Installing Homebrew casks"
        pkgs=$(packages homebrew_cask_apps)
        brew_install --cask $pkgs
    fi

    info "Installing uv tools"
    while read -ra args <&3; do
        uv tool install "${args[@]}" || warn "Failed: uv tool install ${args[*]}"
    done 3< <(packages uv_tools)
}

# Essentials to be installed by hand on Ubuntu
# - wezterm - https://wezterm.org/install/linux.html
# - chrome
# - fira-code-nerd-font - can be installed with brew install ... --cask
install_prerequisites
install_homebrew
install_packages

# Move files that stow would collide with out of the way
backup_conflicts() {
    local backup src target
    backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
    while IFS= read -r src; do
        target="$HOME/${src#*/}"
        # skip missing targets and ones already linked to this repo
        { [ -e "$target" ] || [ -L "$target" ]; } || continue
        [ "$target" -ef "$src" ] && continue
        mkdir -p "$backup/$(dirname "${src#*/}")"
        mv "$target" "$backup/${src#*/}"
        info "Backed up $target to $backup"
    done < <(git ls-files "${STOW_DIRS[@]}" | grep -v '/\.gitignore$')
}

info "Applying GNU Stow"
has stow || { warn "stow is missing, nothing was linked"; exit 1; }
# real dirs so stow links files, not the dir (fisher writes plugins into fish,
# Claude Code keeps credentials and state in .claude)
mkdir -p ~/.config/fish ~/.claude
if has Hyprland; then
    # Noctalia writes generated colours next to these
    mkdir -p ~/.config/{hypr,noctalia,gtk-3.0,qt6ct,xsettingsd}
fi
backup_conflicts
stow -v -t "$HOME" "${STOW_DIRS[@]}"

if has Hyprland; then
    info "Applying desktop theme"
    scripts/papirus-graphite.sh || warn "Failed: icon theme"
    sudo scripts/hide-logos.sh || warn "Failed: hiding the boot and login logos"
    if has gsettings; then
        for setting in "font-name Inter 10" "document-font-name Inter 11" \
            "icon-theme Papirus-Graphite" "cursor-theme Bibata-Original-Classic" "cursor-size 20" "color-scheme prefer-dark" "accent-color slate"; do
            gsettings set org.gnome.desktop.interface "${setting%% *}" "${setting#* }" || warn "Failed: gsettings $setting"
        done
    fi
    # not stowed: Noctalia rewrites the colours in kdeglobals
    if has kwriteconfig6; then
        kwriteconfig6 --file kdeglobals --group General --key TerminalApplication wezterm
    fi
    # not stowed: apps rewrite mimeapps.list
    if has google-chrome-stable; then
        { xdg-settings set default-web-browser google-chrome.desktop &&
            xdg-mime default google-chrome.desktop text/html; } ||
            warn "Failed: default browser"
    fi
fi

info "Installing fish plugins"
# bootstrap fisher; fish_plugins lists it, so update installs it for real
fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update' ||
    warn "Failed: fish plugins"

# Rex can't set its shell from init.lua: it's an app setting, so write it here
if [ "$PLATFORM" = macos ]; then
    defaults write com.superlogical.rex Workspace.terminalStartupCommand -string "$(brew --prefix)/bin/fish -l"
fi

info "Installing opencode integrations"
while IFS= read -r cmd <&3; do
    bash -c "$cmd" || warn "Failed: $cmd"
done 3< <(packages opencode_integrations)

if [ ! -d ~/.oh-my-zsh ]; then
    info "Installing oh-my-zsh"
    # set ZSH: some distros export it pointing at a system-wide copy
    ZSH="$HOME/.oh-my-zsh" sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc || true
    [ -d ~/.oh-my-zsh ] || warn "Failed: oh-my-zsh (zsh will show an error until it is installed)"
fi

# Leave the login shell alone if it's already zsh or fish
case "$SHELL" in
    */zsh | */fish) ;;
    *)
        info "Setting zsh as default shell"
        zsh_path=$(command -v zsh)
        grep -qxF "$zsh_path" /etc/shells || echo "$zsh_path" | sudo tee -a /etc/shells
        sudo chsh -s "$zsh_path" "$(whoami)"
        ;;
esac

printf "${GREEN}Setup complete - open a new terminal${NC}\n"
