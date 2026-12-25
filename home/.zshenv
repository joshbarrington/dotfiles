# Read by every zsh, including scripts; .zshrc sets the final order
typeset -U path PATH
for dir in /opt/homebrew/bin /home/linuxbrew/.linuxbrew/bin $HOME/.local/bin; do
  [[ -d $dir ]] && path+=($dir)
done
unset dir
