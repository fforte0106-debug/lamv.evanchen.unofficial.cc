#!/usr/bin/env bash
#
# Add to .git/hooks/pre-push
#   ./push-reminder-push-hook.sh "$@"

set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 0
[[ -t 0 ]] && exit 0 # run by hand from a terminal: no push info to read

# git feeds us "<local ref> <local sha> <remote ref> <remote sha>" on stdin,
# one line per ref being pushed. Only pushes to main (not deletions) matter.
main_sha=""
while read -r _ local_sha remote_ref _; do
  if [[ $remote_ref == "refs/heads/main" && ! $local_sha =~ ^0+$ ]]; then
    main_sha=$local_sha
  fi
done
[[ -n $main_sha ]] || exit 1

yellow=$'\e[1;33m' reset=$'\e[0m'
remind() { printf '%s[pre-push] %s%s\n' "$yellow" "$1" "$reset" >&2; }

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
if [[ $last_sync != "$main_sha" ]]; then
  remind "builds are up to date, but ${main_sha:0:7} hasn't been deployed; run ./sync.sh."
fi
exit 0
