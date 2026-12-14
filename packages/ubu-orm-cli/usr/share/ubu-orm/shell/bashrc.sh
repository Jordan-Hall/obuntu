# Ubu-Orm Omarchy Shell Environment (sourced from ~/.bashrc)
export EDITOR="nvim"
export VISUAL="nvim"
export PAGER="less -FRX"

# Ubuntu executable name compatibility shims
command -v batcat >/dev/null 2>&1 && alias bat="batcat"
command -v fdfind >/dev/null 2>&1 && alias fd="fdfind"

# Omarchy ergonomic aliases
if command -v eza >/dev/null 2>&1; then
  alias ls="eza --group-directories-first --icons=auto"
  alias ll="eza -lah --group-directories-first --icons=auto"
  alias lt="eza --tree --level=2 --icons=auto"
fi
alias grep="rg"
alias g="git"
alias lg="lazygit"
alias ld="lazydocker"
alias diag="ubu-orm-diag"
alias ceplus="ubu-orm-diag --ai"

# Intelligent directory navigation, prompt & env hooks
command -v starship >/dev/null 2>&1 && eval "$(starship init bash)"
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init bash)"
command -v direnv >/dev/null 2>&1 && eval "$(direnv hook bash)"
if [[ -f /usr/share/doc/fzf/examples/key-bindings.bash ]]; then
  source /usr/share/doc/fzf/examples/key-bindings.bash
fi
