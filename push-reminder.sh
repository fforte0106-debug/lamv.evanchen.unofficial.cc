#!/usr/bin/env bash
# ./push-reminder.sh

bold=$'\e[1m' reset=$'\e[0m'
remind() { printf '%s[reminder] %s%s\n' "$bold" "$1" "$reset" >&2; }

last_sync=$(cat .last-sync 2>/dev/null || true)
head_sha=$(git rev-parse HEAD)
if [[ $last_sync != "$head_sha" ]]; then
  if [[ -n $last_sync ]] && git cat-file -e "$last_sync^{commit}" 2>/dev/null &&
    [[ -n $(git rev-list -1 "$last_sync..HEAD") ]]; then
    remind "Some commits haven't been deployed; run ./sync.sh."
    git --no-pager log --oneline --no-decorate "$last_sync..HEAD" >&2
  else
    remind "Commit ${head_sha:0:7} hasn't been deployed; run ./sync.sh."
  fi
fi
exit 0
