# dotfiles

## Setup

#### Run startup
`bash setup.sh`

Works on macOS and Linux. Command-line tools come from Homebrew on both. Linux also installs a short list of native packages with pacman or apt: `common` for every distro, plus extras per package manager. The lists are in `packages.yaml`.

Existing files that clash with the dotfiles are moved to `~/.dotfiles-backup/`.

#### Sign in to GitHub

`gh auth login`

Choose HTTPS. `.gitconfig` already uses `gh` for credentials. On a server that runs agents, use a fine-grained token limited to the repos they need.

On Linux, log out and back in once so the whole session picks up the new `PATH`.
