#!/usr/bin/env bash
# ./reminder.sh               check the current branch
# ./reminder.sh <remote> <url> as a pre-push hook, main branch only

bold=$'\e[1m' reset=$'\e[0m'
remind() { printf '%s[reminder] %s%s\n' "$bold" "$1" "$reset" >&2; }

if (($# > 0)); then
  # only check for push to main branch
  target_sha=
  while read -r _ local_sha remote_ref _; do
    # an all-zero local sha means the remote branch is being deleted
    if [[ $remote_ref == "refs/heads/main" && $local_sha == *[!0]* ]]; then
      target_sha=$local_sha
    fi
  done
  [[ -n $target_sha ]] || exit 0
else
  target_sha=$(git rev-parse HEAD)
fi

make -q all >/dev/null 2>&1
case $? in
0) ;;
1)
  remind "make all has work left to do"
  ;;
*)
  remind "make -q all failed; check the Makefile"
  exit 1
  ;;
esac

last_sync=$(cat .last-sync 2>/dev/null || true)
if [[ $last_sync != "$target_sha" ]]; then
  if [[ -n $last_sync ]] && git cat-file -e "$last_sync^{commit}" 2>/dev/null &&
    [[ -n $(git rev-list -1 "$last_sync..$target_sha") ]]; then
    remind "Some commits haven't been deployed; run ./sync.sh."
    git --no-pager log --oneline --no-decorate "$last_sync..$target_sha" >&2
  else
    remind "Commit ${target_sha:0:7} hasn't been deployed; run ./sync.sh."
  fi
fi
exit 0
