# ----------------------------------------------------------------------
# Zsh Profile Configuration:
# ----------------------------------------------------------------------
# Read by login shells (each new tab on macOS), after /etc/zprofile.
# PATH goes here: /etc/zprofile runs path_helper, which reorders PATH.
# ----------------------------------------------------------------------

# Homebrew (Apple silicon)
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv zsh)"

# Personal scripts (bin package) last: they cannot hide a system command.
# -U removes duplicates.
typeset -U path
path=(${path} "${HOME}/.local/bin")
