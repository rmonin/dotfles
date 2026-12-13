# ----------------------------------------------------------------------
# Zsh Profile Configuration:
# ----------------------------------------------------------------------
# Read by login shells (each new tab on macOS), after /etc/zprofile.
# PATH goes here: /etc/zprofile runs path_helper, which reorders PATH.
# ----------------------------------------------------------------------

# Homebrew (Apple silicon)
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv zsh)"

# OrbStack: adds ~/.orbstack/bin to PATH and its completions to fpath.
# The script is OrbStack's own. No error if OrbStack is not installed.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

# Personal scripts (bin package) last: they cannot hide a system command.
# -U removes duplicates.
typeset -U path
path=(${path} "${HOME}/.local/bin")
