# Keep PATH entries unique
typeset -U path PATH

plugins=(
  git
  docker
)

export ZSH=$HOME/.oh-my-zsh

# Speed up zsh start up
DISABLE_UNTRACKED_FILES_DIRTY="true"
SKIP_GLOBAL_COMPINIT=1
export ZSH_COMPDUMP=$ZSH/cache/.zcompdump-$HOST

source $ZSH/oh-my-zsh.sh

# Homebrew (macOS or Linux)
for brew in /opt/homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  if [[ -x $brew ]]; then
    eval "$($brew shellenv)"
    # On Arch, system tools come first so AUR builds don't pick up brew's
    if (( $+commands[pacman] )); then
      path=(${path:#$HOMEBREW_PREFIX/(bin|sbin)} $HOMEBREW_PREFIX/{bin,sbin})
    fi
    # rustup is keg-only, so cargo and rustc aren't linked into bin
    [[ -d $HOMEBREW_PREFIX/opt/rustup/bin ]] && path+=($HOMEBREW_PREFIX/opt/rustup/bin)
    break
  fi
done
unset brew

# Starship prompt
(( $+commands[starship] )) && eval "$(starship init zsh)"
# Zoxide - intelligent cd
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# zsh plugins: Homebrew, Arch, then Debian/Ubuntu locations
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  for dir in ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/share} /usr/share/zsh/plugins /usr/share; do
    if [[ -r $dir/$plugin/$plugin.zsh ]]; then
      source $dir/$plugin/$plugin.zsh
      break
    fi
  done
done
unset plugin dir

# Set up fzf key bindings and fuzzy completion
(( $+commands[fzf] )) && source <(fzf --zsh)

# aliases
alias lg='lazygit'
(( $+commands[zoxide] )) && alias cd='z' # cd to (z)oxide
alias nv='nvim .'
alias T='eza -T'

# mise for version management
(( $+commands[mise] )) && eval "$(mise activate zsh)"

# openrouter llm
alias deepseek='llm -m deepseek'
alias gemini-flash='llm -m gemini-flash'
alias gemini-or='llm -m gemini'

# llm
[ -f ~/.llm-keys ] && source ~/.llm-keys

DISABLE_MAGIC_FUNCTIONS="true"

# Add Neovim Mason tools to PATH
export PATH="$PATH:$HOME/.local/share/nvim/mason/bin"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.codeaf/bin:$PATH" # codeaf installer
