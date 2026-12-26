# dotfiles

## Setup

#### Run startup
`bash setup.sh`

Works on macOS and Linux. Command-line tools come from Homebrew on both. Linux also installs a short list of native packages with pacman or apt: `common` for every distro, plus extras per package manager. macOS also installs the apps in `homebrew_cask_apps`. The lists are in `packages.yaml`.

`hyprland/` holds the desktop setup (Hyprland, Noctalia, fonts and icons). It's only linked when Hyprland is installed, and expects CachyOS's Hyprland + Noctalia edition. The wallpaper isn't included. `scripts/hide-logos.sh` also removes the logos from the boot splash and login screen.

Existing files that clash with the dotfiles are moved to `~/.dotfiles-backup/`.

#### Sign in to GitHub

`gh auth login`

Choose HTTPS. `.gitconfig` already uses `gh` for credentials. On a server that runs agents, use a fine-grained token limited to the repos they need.

On Linux, log out and back in once so the whole session picks up the new `PATH`.
