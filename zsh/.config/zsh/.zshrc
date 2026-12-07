# ----------------------------------------------------------------------
# Zsh Configuration File:
# ----------------------------------------------------------------------
# Read by interactive shells, after /etc/zshrc.
# Shell state that is not inherited: options, aliases, prompt, hooks.
# A line that needs a tool checks first that the tool exists.
# One action: "&&" or "||" on one line. Several lines: "if".
# ----------------------------------------------------------------------

# tmux: each window of the Terminal of Apple joins the session "main" (-A:
# created if missing). Not in VSCodium. First in this file: the rest is for
# the shell inside tmux, or for this one after a detach (PREFIX + d).
[[ -z ${TMUX} && ${TERM_PROGRAM} == Apple_Terminal ]] &&
  (( $+commands[tmux] )) && tmux new -A -s main

# Editor: for git commit, crontab -e and fc. Here: only a person at a
# terminal needs it. Programs that read VISUAL fall back to EDITOR.
export EDITOR='vim'

# Line editing: emacs keys (Ctrl-A, Ctrl-E, Ctrl-R).
# Without it, zsh picks vi keys because EDITOR contains "vi".
bindkey -e

# History: 10000 lines in XDG_STATE_HOME, private to the user.
HISTFILE="${XDG_STATE_HOME}/zsh/history"
HISTSIZE=10000
SAVEHIST=10000
# Folder mode 700: the history can contain hosts, paths and arguments.
[[ -d ${XDG_STATE_HOME}/zsh ]] || mkdir -m 700 -p "${XDG_STATE_HOME}/zsh"
setopt hist_ignore_all_dups hist_ignore_space share_history
# Show the result of "!!" or "!$" on the command line before it runs.
setopt hist_verify

# Directories: cd without "cd", and a stack for "cd -N".
setopt auto_cd auto_pushd pushd_ignore_dups pushd_minus

# Spelling: offer a fix for a mistyped command (gti -> git).
setopt correct

# Completion: cache in XDG_CACHE_HOME.
[[ -d ${XDG_CACHE_HOME}/zsh ]] || mkdir -p "${XDG_CACHE_HOME}/zsh"
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME}/zsh/zcompcache"
# Exact case first. If nothing matches, ignore the case: doc -> Documents.
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'
autoload -Uz compinit
compinit -d "${XDG_CACHE_HOME}/zsh/zcompdump-${ZSH_VERSION}"

# Prompt: "╭ [exit code] [jobs&] [(venv)] user@host dir ‹git branch›"
# then "$" on a new line. Each [part] shows only when it applies.
# dir: the full path up to 4 parts ("~" is one part), else "…/" and the
# last 3 folders.
# venv: shown here, not by the activate script (works with mise too).
VIRTUAL_ENV_DISABLE_PROMPT=1
# Prompt, git part: the branch is colored like a traffic light:
# red = modified or new file, orange = staged only, green = clean.
# "⇡2": 2 commits to push. "⇣1": 1 commit to pull. During a merge or
# a rebase, the action follows the branch (‹main|merge›).
# Detached HEAD: "@" and the short hash.
if (( $+commands[git] )); then
  autoload -Uz vcs_info
  zstyle ':vcs_info:git:*' check-for-changes true
  zstyle ':vcs_info:git:*' stagedstr '%F{208}'
  zstyle ':vcs_info:git:*' unstagedstr '%F{red}'
  zstyle ':vcs_info:git:*' formats ' %F{green}%c%u‹%b%m›%f'
  zstyle ':vcs_info:git:*' actionformats ' %F{green}%c%u‹%b|%a›%f'
  zstyle ':vcs_info:git*+set-message:*' hooks git-ahead git-untracked git-detached
  # Hooks use "if", not "&&": a hook must return 0, or the next hooks
  # do not run.
  +vi-git-ahead() {
    local ahead behind
    git rev-list --left-right --count HEAD...@{upstream} 2>/dev/null |
      read ahead behind
    local arrows=
    if (( ahead )); then arrows+="⇡${ahead}"; fi
    if (( behind )); then arrows+="⇣${behind}"; fi
    if [[ -n ${arrows} ]]; then hook_com[misc]=" ${arrows}"; fi
  }
  # A new file (not yet added) counts as modified.
  +vi-git-untracked() {
    local new=$(git ls-files --others --exclude-standard \
      --directory --no-empty-directory 2>/dev/null | head -1)
    if [[ -n ${new} ]]; then hook_com[unstaged]='%F{red}'; fi
  }
  # Detached HEAD: "@" is git's name for HEAD (‹@7c3ac91›).
  +vi-git-detached() {
    if ! git symbolic-ref -q HEAD >/dev/null; then
      hook_com[branch]="@$(git rev-parse --short HEAD)"
    fi
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd vcs_info
fi
setopt prompt_subst
PROMPT='╭ '
PROMPT+='%(?..%B%F{red}%?%f%b )'                         # exit code, if not 0
PROMPT+='%(1j.%F{magenta}%j&%f .)'                       # jobs, if any
PROMPT+='%F{cyan}${VIRTUAL_ENV:+(${VIRTUAL_ENV:t}) }%f'  # venv, if active
PROMPT+='%F{green}%n@%m%f '                              # user@host
PROMPT+='%F{blue}%(5~|…/%3~|%~)%f'                       # dir
PROMPT+='${vcs_info_msg_0_}'                             # git branch
PROMPT+=$'\n%B%(!.#.$)%b '                               # line 2: # for root, else $

# Colors: ls colors its output, only in a terminal (macOS ls).
export CLICOLOR=1

# Aliases: cp, mv and rm ask and list; ls shortcuts.
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -iv'
alias ll='ls -lh'
alias la='ls -lAh'
alias lr='ls -lrh'
alias lra='ls -lrAh'
alias lt='ls -lrth'    # by date, newest last
alias lta='ls -lrtAh'  # same, with hidden files
alias wtf='sudo dmesg | less'  # kernel messages

# Global aliases (-g): replaced anywhere on the line (cd ..., ls ....).
alias -g ...='../..'
alias -g ....='../../..'
alias -g .....='../../../..'

# ldot: hidden files of a folder (default: here), names only.
# A function, not an alias: the folder goes before ".*".
ldot() {
  ( cd ${1:-.} || return
    files=( .*(N) )
    (( ${#files} == 0 )) || ls -ldh ${files} )
}

# ssh: in tmux, the window name shows the server: "ssh(web1)".
# "ssh -G" reads the arguments and prints "host web1" first. No connection.
if [[ -n ${TMUX} ]]; then
  ssh() {
    tmux set -p @server "${$(command ssh -G "$@" 2>/dev/null)[(w)2]}"
    { command ssh "$@" } always { tmux set -pu @server }
  }
fi

# bat: colored cat, less and man pages.
if (( $+commands[bat] )); then
  alias cat='bat --style=plain --paging=never'
  alias less='bat --style=plain'
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
fi

# Ansible: XDG folders, not ~/.ansible and ~/.ansible_async.
export ANSIBLE_HOME="${XDG_DATA_HOME}/ansible"  # collections, roles, token
export ANSIBLE_GALAXY_CACHE_DIR="${XDG_CACHE_HOME}/ansible/galaxy_cache"
export ANSIBLE_LOCAL_TEMP="${XDG_CACHE_HOME}/ansible/tmp"
export ANSIBLE_SSH_CONTROL_PATH_DIR="${XDG_CACHE_HOME}/ansible/cp"
# Paths on the target: quoted, so that "~" is the home of the target. They win
# over the ansible.cfg of a project (remote_tmp).
export ANSIBLE_REMOTE_TEMP='~/.cache/ansible/tmp'
export ANSIBLE_ASYNC_DIR='~/.cache/ansible/async'

# mise: tool versions per project (mise.toml).
(( $+commands[mise] )) && eval "$(mise activate zsh)"
