# Custom jj-vcs segment for p10k
# In order to make it I took inspiration from these posts:
# - https://zerowidth.com/2025/async-zsh-jujutsu-prompt-with-p10k/
# - https://andre.arko.net/2025/06/20/a-jj-prompt-for-powerlevel10k/

typeset -g _jj_vcs_display=""
typeset -g _jj_vcs_workspace=""
typeset -g _jj_vcs_cached_pwd=""
typeset -g _jj_vcs_cached_workspace=""
typeset -gi _jj_vcs_cached_status=1

# Cache `jj workspace root` across redraws at the same `$PWD`.
# A command can create or remove a `jj` workspace without changing `$PWD`.
autoload -Uz add-zsh-hook
_jj_vcs_invalidate_workspace_cache() { _jj_vcs_cached_pwd=""; }
add-zsh-hook preexec _jj_vcs_invalidate_workspace_cache
add-zsh-hook chpwd _jj_vcs_invalidate_workspace_cache

prompt_jj_vcs() {
  local workspace

  # Here we verify that jj is installed and that we are in a jj workspace
  command -v jj >/dev/null 2>&1 || return
  if [[ $_jj_vcs_cached_pwd != "$PWD" ]]; then
    _jj_vcs_cached_pwd=$PWD
    _jj_vcs_cached_workspace=$(jj workspace root 2>/dev/null)
    _jj_vcs_cached_status=$?
  fi
  workspace=$_jj_vcs_cached_workspace
  if (( _jj_vcs_cached_status == 0 )); then
    p10k display "*/jj-vcs=show"
    p10k display "*/vcs=hide"
  else
    p10k display "*/jj-vcs=hide"
    p10k display "*/vcs=show"
    return
  fi

  # Here we track the workspace to prevent stale cache, as we are using async jobs
  if [[ $_jj_vcs_workspace != "$workspace" ]]; then
    _jj_vcs_display=""
    _jj_vcs_workspace="$workspace"
  fi

  # Here we start the async job
  async_job _jj_vcs_worker _jj_vcs_async "$workspace"

  # Here we render the segment
  p10k segment -t '$_jj_vcs_display' -e
}

# Async job function
# Its function is to extract the necessary information from the jj workspace and build the segment display string
_jj_vcs_async() {
  local workspace=$1

  # The nearest commit with a local bookmark along the first-parent chain of `@`.
  local nearest='heads(first_ancestors(@) & bookmarks())'
  local jj_template='
    join("|",
      self.change_id().shortest(4),
      revset("'$nearest'").map(|c| c.local_bookmarks().first().name()).join(""),
      revset("'$nearest'").map(|c| !c.local_bookmarks().first().synced()).join(""),
      if(revset("'$nearest'").len() > 0, revset("('$nearest')..@ & first_ancestors(@)").len(), ""),
      self.empty(),
      (self.description().len() > 0),
      self.conflict(),
      self.diff().files().filter(|f| f.status()=="added").len(),
      self.diff().files().filter(|f| f.status()=="modified").len(),
      self.diff().files().filter(|f| f.status()=="removed").len(),
      self.diff().files().filter(|f| (f.status()=="renamed") || (f.status()=="copied")).len()
    )
  '

  local raw_data=$(jj log --repository "$workspace" \
    --no-integrate-operation \
    --no-graph --color never \
    -r @ \
    -T "$jj_template" 2>/dev/null) || return 1

  local -a fields=("${(@s:|:)raw_data}")
  (( ${#fields[@]} == 11 )) || return 1

  local change_id="${fields[1]}"
  local nearest_bookmark="${fields[2]}" # nearest bookmark, if found
  local is_nearest_bookmark_unsynced="${fields[3]}" # "true" if nearest bookmark is unsynced
  local distance="${fields[4]}" # distance to the nearest bookmark, empty without one
  local is_empty="${fields[5]}"
  local has_desc="${fields[6]}"
  local is_conflict="${fields[7]}"
  local -i added=${fields[8]:-0}
  local -i modified=${fields[9]:-0}
  local -i deleted=${fields[10]:-0}
  local -i renamed=${fields[11]:-0}

  local anchor="${nearest_bookmark:-$change_id}" # display anchor (nearest bookmark or change id)

  # When inside the home-directory (dotfiles) repo, hide the segment unless
  # there is something worth acting on: uncommitted changes, conflicts,
  # a missing description on a non-empty commit, a growing stack (distance > 1),
  # or an unsynced nearest bookmark.
  if [[ "$workspace" == "$HOME" ]]; then
    if [[ "$is_empty" == "true" && "$is_conflict" != "true" \
       && ( -z "$distance" || "$distance" -le 1 ) \
       && "$is_nearest_bookmark_unsynced" != "true" ]]; then
      echo ""
      return 0
    fi
  fi

  # This logic here is for the display state, we already have all the data we need
  local color=""
  local state_icon=""

  local c_red="%F{1}"
  local c_green="%F{2}"
  local c_yellow="%F{3}"
  local c_magenta="%F{5}"
  local c_teal="%F{6}"
  local c_reset="%f"

  if [[ "$is_conflict" == "true" ]]; then
    color="$c_red"
    state_icon="!"
  elif [[ "$is_empty" == "false" ]]; then
    color="$c_yellow"
  elif [[ "$has_desc" == "true" ]]; then
    color="$c_teal"
  else
    color="$c_green"
  fi

  local display="${color}${anchor}"

  if [[ -n "$nearest_bookmark" && "$is_nearest_bookmark_unsynced" == "true" ]]; then
    display+="*"
  fi

  if [[ -n "$distance" && "$distance" -gt 0 ]]; then
    display+=" ›${distance}"
  fi

  if [[ -n "$state_icon" ]]; then
    display+=" ${state_icon}"
  fi

  if [[ "$is_empty" == "false" ]]; then
    local stats_parts=()
    (( added > 0 ))    && stats_parts+=("${c_green}+${added}${color}")
    (( modified > 0 )) && stats_parts+=("${c_yellow}~${modified}${color}")
    (( renamed > 0 ))  && stats_parts+=("${c_magenta}↻${renamed}${color}")
    (( deleted > 0 ))  && stats_parts+=("${c_red}-${deleted}${color}")

    if (( ${#stats_parts[@]} )); then
      display+=" ${stats_parts[*]}"
    fi
  fi

  display+="${c_reset}"
  echo "$display"
}

# Async callback function
# This function is called when the async job is done
# It updates the display variable and redraws when the text changes
_jj_vcs_callback() {
  local job_name=$1 exit_code=$2 output=$3 execution_time=$4 stderr=$5 next_pending=$6
  local display
  if [[ $exit_code == 0 ]]; then
    display=$output
  else
    # Fallback on error
    display="%F{red}err%f"
  fi
  [[ $_jj_vcs_display == "$display" ]] && return
  _jj_vcs_display=$display
  p10k display -r
}

async_init
async_stop_worker _jj_vcs_worker 2>/dev/null
async_start_worker _jj_vcs_worker
async_unregister_callback _jj_vcs_worker 2>/dev/null
async_register_callback _jj_vcs_worker _jj_vcs_callback
