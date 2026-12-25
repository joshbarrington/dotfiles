# Homebrew (macOS or Linux)
for brew in /opt/homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew
    if test -x $brew
        $brew shellenv | source
        # On Arch, system tools come first so AUR builds don't pick up brew's
        if command -q pacman
            fish_add_path --global --path --move --append $HOMEBREW_PREFIX/bin $HOMEBREW_PREFIX/sbin
        end
        # rustup is keg-only, so cargo and rustc aren't linked into bin
        fish_add_path --global --path --append $HOMEBREW_PREFIX/opt/rustup/bin
        break
    end
end

# Add Neovim Mason tools to PATH
fish_add_path -a ~/.local/share/nvim/mason/bin

# codeaf
fish_add_path ~/.codeaf/bin

# ~/.local/bin (herdr-core: hc, herdr-core; uv, agy, ...)
fish_add_path ~/.local/bin

if status is-interactive
    set -g fish_greeting

    # Starship prompt
    command -q starship; and starship init fish | source
    # Zoxide - intelligent cd, replaces cd directly
    command -q zoxide; and zoxide init fish --cmd cd | source
    # fzf key bindings and fuzzy completion
    command -q fzf; and fzf --fish | source
    # mise for version management
    command -q mise; and mise activate fish | source

    # abbreviations (expand inline on space)
    abbr -a lg lazygit
    abbr -a nv 'nvim .'
    abbr -a T 'eza -T'

    # openrouter llm
    abbr -a deepseek 'llm -m deepseek'
    abbr -a gemini-flash 'llm -m gemini-flash'
    abbr -a gemini-or 'llm -m gemini'

    # kubernetes (CKAD exam shortcuts) - lists, so $do/$now expand to separate args
    alias k=kubectl
    command -q kubectl; and kubectl completion fish | source
    set -g do --dry-run=client -o yaml
    set -g now --force --grace-period=0

end

# llm - plain `export X=y` lines, which fish understands
test -f ~/.llm-keys; and source ~/.llm-keys

# jumar - cd into the chosen worktree on Enter
command -q jumar; and jumar init fish | source
