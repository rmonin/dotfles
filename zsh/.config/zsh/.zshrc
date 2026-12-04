# ~/.config/zsh/.zshrc: read by interactive shells.
# A line that needs a tool checks first that the tool exists.

# History
HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=10000
SAVEHIST=10000
[[ -d ${HISTFILE:h} ]] || mkdir -p "${HISTFILE:h}"
setopt hist_ignore_all_dups hist_ignore_space share_history

# Directories
setopt auto_cd auto_pushd pushd_ignore_dups pushd_minus

# Completion (cache in XDG_CACHE_HOME)
[[ -d $XDG_CACHE_HOME/zsh ]] || mkdir -p "$XDG_CACHE_HOME/zsh"
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/zcompcache"
autoload -Uz compinit
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"

# Prompt: "╭ [exit code] user@host dir ‹git branch›" then "$" on a new line.
autoload -Uz vcs_info
zstyle ':vcs_info:git:*' formats ' %F{yellow}‹%b›%f'
precmd() { vcs_info }
setopt prompt_subst
PROMPT=$'╭ %(?..%B%F{red}%?%f%b )%F{green}%n@%m%f %F{blue}%~%f${vcs_info_msg_0_}\n%B%(!.#.$)%b '

# Aliases
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -iv'
alias ll='ls -lh'
alias la='ls -lAh'
alias lr='ls -lrh'
alias lra='ls -lrAh'
alias ldot='ls -ldh .*'
alias -- -='cd -'

# bat: colored cat, less and man pages.
if (( $+commands[bat] )); then
  alias cat='bat --style=plain --paging=never'
  alias less='bat --style=plain'
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
fi

# thefuck: correct the last command.
(( $+commands[thefuck] )) && eval "$(thefuck --alias)"
