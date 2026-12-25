# dotfiles

## Setup

#### Generate GitHub SSH key

- https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent

#### Reset git remote to use SSH

`git remote set-url origin git@github.com:USERNAME/REPOSITORY.git`

#### Run startup
`bash setup.sh`

Works on macOS and Linux. Command-line tools come from Homebrew on both. Linux also installs a short list of native packages with pacman or apt: `common` for every distro, plus extras per package manager. The lists are in `packages.yaml`.

Existing files that clash with the dotfiles are moved to `~/.dotfiles-backup/`.
