#!/usr/bin/env bash
# ./push-reminder.sh

yellow=$'\e[1;33m' reset=$'\e[0m'
remind() { printf '%s[reminder] %s%s\n' "$yellow" "$1" "$reset" >&2; }

# make -q: 0 = up to date, 1 = work to do, 2 = error
make -q all >/dev/null 2>&1
case $? in
0) ;;
1)
  remind "make all has work left to do; run ./sync.sh to build and deploy."
  exit 0
  ;;
*)
  remind "make -q all failed; check the Makefile, then run ./sync.sh."
  exit 1
  ;;
esac

last_sync=$(cat .last-sync 2>/dev/null || true)
head_sha=$(git rev-parse HEAD)
if [[ $last_sync != "$head_sha" ]]; then
  undeployed=""
  if [[ -n $last_sync ]] && git cat-file -e "$last_sync^{commit}" 2>/dev/null; then
    undeployed=$(git --no-pager log --oneline --no-decorate "$last_sync..HEAD")
  fi
  if [[ -n $undeployed ]]; then
    remind "make up-to-date, but some commits haven't been deployed; run ./sync.sh."
    printf '%s\n' "$undeployed" >&2
  else
    remind "make up-to-date, but ${head_sha:0:7} hasn't been deployed; run ./sync.sh."
  fi
fi
exit 0
