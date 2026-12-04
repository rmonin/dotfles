# ~/.config/zsh/.zprofile: read by login shells, after /etc/zprofile.
# PATH goes here: /etc/zprofile runs path_helper, which reorders PATH.

# Homebrew (Apple silicon)
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv zsh)"

# Personal scripts (bin package) first. -U removes duplicates.
typeset -U path
path=("$HOME/.local/bin" $path)

# OrbStack: command-line tools and integration.
[[ -r "$HOME/.orbstack/shell/init.zsh" ]] && source "$HOME/.orbstack/shell/init.zsh"
