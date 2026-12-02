#!/usr/bin/env zsh
set -eu

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

input=$(cat)
directory=$(printf '%s' "$input" | jq -er '.cwd // .workspacePaths[0] // empty' 2>/dev/null) || {
  printf '{}\n'
  exit 0
}

script_dir=${0:A:h}
message=$(jq -nc --arg cwd "$directory" '{cwd: $cwd}' | "$script_dir/jj-context.zsh") || {
  printf '{}\n'
  exit 0
}

if [[ -z "$message" ]]; then
  printf '{}\n'
  exit 0
fi

jq -nc --arg msg "$message" '{injectSteps: [{systemMessage: {systemMessage: $msg}}]}'
