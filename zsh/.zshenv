# ~/.zshenv: read by every zsh (login, interactive and scripts).
# Keep it small: environment variables only, no output.

# XDG base directories (https://specifications.freedesktop.org/basedir-spec/)
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# The other zsh files are in ~/.config/zsh.
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

# Turn off the session save of macOS Terminal (/etc/zshrc_Apple_Terminal).
export SHELL_SESSIONS_DISABLE=1

export LANG='en_US.UTF-8'
export EDITOR='vim'
export VISUAL='vim'

# Proton Pass SSH agent (the pass-cli package starts it at login).
export SSH_AUTH_SOCK="$HOME/.ssh/proton-pass-agent.sock"

# Tools that do not follow XDG by default. A variable that no tool reads is harmless.
export HOMEBREW_NO_ANALYTICS=1
export HOMEBREW_NO_ENV_HINTS=1
export LESSHISTFILE="$XDG_STATE_HOME/less/history"
export VIMINIT='let $MYVIMRC="$XDG_CONFIG_HOME/vim/vimrc" | source $MYVIMRC'
