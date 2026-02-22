# vim:ft=zsh ts=2 sw=2 sts=2
#
# Catnoster Theme - Catppuccin Mocha Edition
# A Powerline-inspired theme for ZSH modernized with Catppuccin Hex Colors.

### Catppuccin Mocha Palette
C_BASE="#1e1e2e"
C_SURFACE0="#313244"
C_SURFACE1="#45475a"
C_TEXT="#cdd6f4"
C_BLUE="#89b4fa"
C_GREEN="#a6e3a1"
C_PEACH="#fab387"
C_RED="#f38ba8"
C_MAUVE="#cba6f7"
C_YELLOW="#f9e2af"
C_TEAL="#94e2d5"

### Theme Configuration Initialization
CURRENT_BG='NONE'

# Current working directory
: ${CATNOSTER_DIR_FG:=$C_BASE}
: ${CATNOSTER_DIR_BG:=$C_BLUE}

# user@host context
: ${CATNOSTER_CONTEXT_FG:=$C_TEXT}
: ${CATNOSTER_CONTEXT_BG:=$C_SURFACE1}

# Git related
: ${CATNOSTER_GIT_CLEAN_FG:=$C_BASE}
: ${CATNOSTER_GIT_CLEAN_BG:=$C_GREEN}
: ${CATNOSTER_GIT_DIRTY_FG:=$C_BASE}
: ${CATNOSTER_GIT_DIRTY_BG:=$C_PEACH}

# Bazaar related
: ${CATNOSTER_BZR_CLEAN_FG:=$C_BASE}
: ${CATNOSTER_BZR_CLEAN_BG:=$C_GREEN}
: ${CATNOSTER_BZR_DIRTY_FG:=$C_BASE}
: ${CATNOSTER_BZR_DIRTY_BG:=$C_PEACH}

# Mercurial related
: ${CATNOSTER_HG_NEWFILE_FG:=$C_BASE}
: ${CATNOSTER_HG_NEWFILE_BG:=$C_BLUE}
: ${CATNOSTER_HG_CHANGED_FG:=$C_BASE}
: ${CATNOSTER_HG_CHANGED_BG:=$C_PEACH}
: ${CATNOSTER_HG_CLEAN_FG:=$C_BASE}
: ${CATNOSTER_HG_CLEAN_BG:=$C_GREEN}

# VirtualEnv colors
: ${CATNOSTER_VENV_FG:=$C_BASE}
: ${CATNOSTER_VENV_BG:=$C_MAUVE}

# AWS Profile colors
: ${CATNOSTER_AWS_PROD_FG:=$C_BASE}
: ${CATNOSTER_AWS_PROD_BG:=$C_RED}
: ${CATNOSTER_AWS_FG:=$C_BASE}
: ${CATNOSTER_AWS_BG:=$C_GREEN}

# Status symbols
: ${CATNOSTER_STATUS_RETVAL_FG:=$C_RED}
: ${CATNOSTER_STATUS_ROOT_FG:=$C_YELLOW}
: ${CATNOSTER_STATUS_JOB_FG:=$C_TEAL}
: ${CATNOSTER_STATUS_FG:=$C_TEXT}
: ${CATNOSTER_STATUS_BG:=$C_SURFACE0}

## Non-Color settings - set to 'true' to enable
: ${CATNOSTER_STATUS_RETVAL_NUMERIC:=false}
: ${CATNOSTER_GIT_INLINE:=false}
: ${CATNOSTER_GIT_BRANCH_STATUS:=true}

# Special Powerline characters
() {
  local LC_ALL="" LC_CTYPE="en_US.UTF-8"
  SEGMENT_SEPARATOR=$'\ue0b0'
}

# Begin a segment
prompt_segment() {
  local bg fg
  [[ -n $1 ]] && bg="%K{$1}" || bg="%k"
  [[ -n $2 ]] && fg="%F{$2}" || fg="%f"
  if [[ $CURRENT_BG != 'NONE' && $1 != $CURRENT_BG ]]; then
    echo -n " %{$bg%F{$CURRENT_BG}%}$SEGMENT_SEPARATOR%{$fg%} "
  else
    echo -n "%{$bg%}%{$fg%} "
  fi
  CURRENT_BG=$1
  [[ -n $3 ]] && echo -n $3
}

# End the prompt, closing any open segments
prompt_end() {
  if [[ -n $CURRENT_BG ]]; then
    echo -n " %{%k%F{$CURRENT_BG}%}$SEGMENT_SEPARATOR"
  else
    echo -n "%{%k%}"
  fi
  echo -n "%{%f%}"
  CURRENT_BG=''
}

git_toplevel() {
  local repo_root=$(git rev-parse --show-toplevel)
  if [[ $repo_root = '' ]]; then
    repo_root=$(git rev-parse --git-dir)
    if [[ $repo_root = '.' ]]; then
      repo_root=$PWD
    fi
  fi
  echo -n $repo_root
}

### Prompt components

prompt_context() {
  if [[ "$USERNAME" != "$DEFAULT_USER" || -n "$SSH_CLIENT" ]]; then
    prompt_segment "$CATNOSTER_CONTEXT_BG" "$CATNOSTER_CONTEXT_FG" "%(!.%{%F{$CATNOSTER_STATUS_ROOT_FG}%}.)%n@%m"
  fi
}

prompt_git_relative() {
  local repo_root=$(git_toplevel)
  local path_in_repo=$(pwd | sed "s/^$(echo "$repo_root" | sed 's:/:\\/:g;s/\$/\\$/g')//;s:^/::;s:/$::;")
  if [[ $path_in_repo != '' ]]; then
    prompt_segment "$CATNOSTER_DIR_BG" "$CATNOSTER_DIR_FG" "$path_in_repo"
  fi;
}

prompt_git() {
  (( $+commands[git] )) || return
  if [[ "$(command git config --get oh-my-zsh.hide-status 2>/dev/null)" = 1 ]]; then
    return
  fi
  local PL_BRANCH_CHAR
  () {
    local LC_ALL="" LC_CTYPE="en_US.UTF-8"
    PL_BRANCH_CHAR=$'\ue0a0'
  }
  local ref dirty mode repo_path

   if [[ "$(command git rev-parse --is-inside-work-tree 2>/dev/null)" = "true" ]]; then
    repo_path=$(command git rev-parse --git-dir 2>/dev/null)
    dirty=$(parse_git_dirty)
    ref=$(command git symbolic-ref HEAD 2> /dev/null) || \
    ref="◈ $(command git describe --exact-match --tags HEAD 2> /dev/null)" || \
    ref="➦ $(command git rev-parse --short HEAD 2> /dev/null)"
    if [[ -n $dirty ]]; then
      prompt_segment "$CATNOSTER_GIT_DIRTY_BG" "$CATNOSTER_GIT_DIRTY_FG"
    else
      prompt_segment "$CATNOSTER_GIT_CLEAN_BG" "$CATNOSTER_GIT_CLEAN_FG"
    fi

    if [[ $CATNOSTER_GIT_BRANCH_STATUS == 'true' ]]; then
      local ahead behind
      ahead=$(command git log --oneline @{upstream}.. 2>/dev/null)
      behind=$(command git log --oneline ..@{upstream} 2>/dev/null)
      if [[ -n "$ahead" ]] && [[ -n "$behind" ]]; then
        PL_BRANCH_CHAR=$'\u21c5'
      elif [[ -n "$ahead" ]]; then
        PL_BRANCH_CHAR=$'\u21b1'
      elif [[ -n "$behind" ]]; then
        PL_BRANCH_CHAR=$'\u21b0'
      fi
    fi

    if [[ -e "${repo_path}/BISECT_LOG" ]]; then
      mode=" <B>"
    elif [[ -e "${repo_path}/MERGE_HEAD" ]]; then
      mode=" >M<"
    elif [[ -e "${repo_path}/rebase" || -e "${repo_path}/rebase-apply" || -e "${repo_path}/rebase-merge" || -e "${repo_path}/../.dotest" ]]; then
      mode=" >R>"
    fi

    setopt promptsubst
    autoload -Uz vcs_info

    zstyle ':vcs_info:*' enable git
    zstyle ':vcs_info:*' get-revision true
    zstyle ':vcs_info:*' check-for-changes true
    zstyle ':vcs_info:*' stagedstr '✚'
    zstyle ':vcs_info:*' unstagedstr '±'
    zstyle ':vcs_info:*' formats ' %u%c'
    zstyle ':vcs_info:*' actionformats ' %u%c'
    vcs_info
    echo -n "${${ref:gs/%/%%}/refs\/heads\//$PL_BRANCH_CHAR }${vcs_info_msg_0_%% }${mode}"
    [[ $CATNOSTER_GIT_INLINE == 'true' ]] && prompt_git_relative
  fi
}

prompt_bzr() {
  (( $+commands[bzr] )) || return
  local dir="$PWD"
  while [[ ! -d "$dir/.bzr" ]]; do
    [[ "$dir" = "/" ]] && return
    dir="${dir:h}"
  done

  local bzr_status status_mod status_all revision
  if bzr_status=$(command bzr status 2>&1); then
    status_mod=$(echo -n "$bzr_status" | head -n1 | grep "modified" | wc -m)
    status_all=$(echo -n "$bzr_status" | head -n1 | wc -m)
    revision=${$(command bzr log -r-1 --log-format line | cut -d: -f1):gs/%/%%}
    if [[ $status_mod -gt 0 ]] ; then
      prompt_segment "$CATNOSTER_BZR_DIRTY_BG" "$CATNOSTER_BZR_DIRTY_FG" "bzr@$revision ✚"
    else
      if [[ $status_all -gt 0 ]] ; then
        prompt_segment "$CATNOSTER_BZR_DIRTY_BG" "$CATNOSTER_BZR_DIRTY_FG" "bzr@$revision"
      else
        prompt_segment "$CATNOSTER_BZR_CLEAN_BG" "$CATNOSTER_BZR_CLEAN_FG" "bzr@$revision"
      fi
    fi
  fi
}

prompt_hg() {
  (( $+commands[hg] )) || return
  local rev st branch
  if $(command hg id >/dev/null 2>&1); then
    if $(command hg prompt >/dev/null 2>&1); then
      if [[ $(command hg prompt "{status|unknown}") = "?" ]]; then
        prompt_segment "$CATNOSTER_HG_NEWFILE_BG" "$CATNOSTER_HG_NEWFILE_FG"
        st='±'
      elif [[ -n $(command hg prompt "{status|modified}") ]]; then
        prompt_segment "$CATNOSTER_HG_CHANGED_BG" "$CATNOSTER_HG_CHANGED_FG"
        st='±'
      else
        prompt_segment "$CATNOSTER_HG_CLEAN_BG" "$CATNOSTER_HG_CLEAN_FG"
      fi
      echo -n ${$(command hg prompt "☿ {rev}@{branch}"):gs/%/%%} $st
    else
      st=""
      rev=$(command hg id -n 2>/dev/null | sed 's/[^-0-9]//g')
      branch=$(command hg id -b 2>/dev/null)
      if command hg st | command grep -q "^\?"; then
        prompt_segment "$CATNOSTER_HG_NEWFILE_BG" "$CATNOSTER_HG_NEWFILE_FG"
        st='±'
      elif command hg st | command grep -q "^[MA]"; then
        prompt_segment "$CATNOSTER_HG_CHANGED_BG" "$CATNOSTER_HG_CHANGED_FG"
        st='±'
      else
        prompt_segment "$CATNOSTER_HG_CLEAN_BG" "$CATNOSTER_HG_CLEAN_FG"
      fi
      echo -n "☿ ${rev:gs/%/%%}@${branch:gs/%/%%}" $st
    fi
  fi
}

prompt_dir() {
  if [[ $CATNOSTER_GIT_INLINE == 'true' ]] && $(git rev-parse --is-inside-work-tree >/dev/null 2>&1); then
    prompt_segment "$CATNOSTER_DIR_BG" "$CATNOSTER_DIR_FG" "$(git_toplevel | sed "s:^$HOME:~:")"
  else
    prompt_segment "$CATNOSTER_DIR_BG" "$CATNOSTER_DIR_FG" '%~'
  fi
}

prompt_virtualenv() {
  # 1. Handle Conda: Show only if it is NOT the default 'base'
  if [[ -n "$CONDA_DEFAULT_ENV" ]]; then
    if [[ "$CONDA_DEFAULT_ENV" != "base" ]]; then
      prompt_segment "$CATNOSTER_VENV_BG" "$CATNOSTER_VENV_FG" "🐍 conda: $CONDA_DEFAULT_ENV"
    fi
  # 2. Handle standard Python venv: Show only if Conda isn't already taking priority
  elif [[ -n "$VIRTUAL_ENV" && -n "$VIRTUAL_ENV_DISABLE_PROMPT" ]]; then
    prompt_segment "$CATNOSTER_VENV_BG" "$CATNOSTER_VENV_FG" "🐍 venv: ${VIRTUAL_ENV:t:gs/%/%%}"
  fi
}

prompt_status() {
  local -a symbols

  if [[ $CATNOSTER_STATUS_RETVAL_NUMERIC == 'true' ]]; then
    [[ $RETVAL -ne 0 ]] && symbols+="%{%F{$CATNOSTER_STATUS_RETVAL_FG}%}$RETVAL"
  else
    [[ $RETVAL -ne 0 ]] && symbols+="%{%F{$CATNOSTER_STATUS_RETVAL_FG}%}✘"
  fi
  [[ $UID -eq 0 ]] && symbols+="%{%F{$CATNOSTER_STATUS_ROOT_FG}%}⚡"
  [[ $(jobs -l | wc -l) -gt 0 ]] && symbols+="%{%F{$CATNOSTER_STATUS_JOB_FG}%}⚙"

  [[ -n "$symbols" ]] && prompt_segment "$CATNOSTER_STATUS_BG" "$CATNOSTER_STATUS_FG" "$symbols"
}

prompt_aws() {
  [[ -z "$AWS_PROFILE" || "$SHOW_AWS_PROMPT" = false ]] && return
  case "$AWS_PROFILE" in
    *-prod|*production*) prompt_segment "$CATNOSTER_AWS_PROD_BG" "$CATNOSTER_AWS_PROD_FG"  "AWS: ${AWS_PROFILE:gs/%/%%}" ;;
    *) prompt_segment "$CATNOSTER_AWS_BG" "$CATNOSTER_AWS_FG" "AWS: ${AWS_PROFILE:gs/%/%%}" ;;
  esac
}

prompt_terraform() {
  local terraform_info=$(tf_prompt_info)
  [[ -z "$terraform_info" ]] && return
  prompt_segment "$C_MAUVE" "$C_BASE" "TF: $terraform_info"
}

## Main prompt
build_prompt() {
  RETVAL=$?
  prompt_status
  prompt_virtualenv
  prompt_aws
  prompt_terraform
  prompt_context
  prompt_dir
  prompt_git
  prompt_bzr
  prompt_hg
  prompt_end
}

# Added \n to create the gap before the prompt
PROMPT=$'\n%{%f%b%k%}$(build_prompt) '
