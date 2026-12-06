# ----------------------------------------------------------------------
# Zsh Environment Configuration:
# ----------------------------------------------------------------------
# Executed every time Zsh starts to initialize environment variables and
# basic settings.
# No need to export zsh-only variables (ZDOTDIR) here, as .zshenv is
# sourced for _every_ zsh (unless invoked with `zsh -f`). Export only
# the variables that other programs read (LANG, SSH_AUTH_SOCK).
# ----------------------------------------------------------------------

# XDG base directories (https://specifications.freedesktop.org/basedir-spec/)
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-${HOME}/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-${HOME}/.local/state}"

# The other zsh files are in ~/.config/zsh. Not exported: each zsh,
# a child zsh too, reads this file again and finds ZDOTDIR here.
ZDOTDIR="${XDG_CONFIG_HOME}/zsh"

# Turn off the session save of macOS Terminal (/etc/zshrc_Apple_Terminal).
# zsh only: bash uses the file ~/.bash_sessions_disable instead.
SHELL_SESSIONS_DISABLE=1

export LANG='en_US.UTF-8'
# Dates in English, day before month (07/12/2026).
export LC_TIME='en_GB.UTF-8'

# Proton Pass SSH agent (the pass-cli package starts it at login).
export SSH_AUTH_SOCK="${HOME}/.ssh/proton-pass-agent.sock"
