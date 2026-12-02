#!/usr/bin/env zsh
set -eu

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

input=$(cat)
directory=$(printf '%s' "$input" | jq -er '.cwd // .workspacePaths[0] // empty' 2>/dev/null) || {
  printf '{}\n'
  exit 0
}

script_dir=${0:A:h}
if [[ -d "$directory" ]]; then
  (cd -- "$directory" && "$script_dir/jj-snapshot-after-edit.zsh" >/dev/null 2>&1) || true
fi

printf '{}\n'
