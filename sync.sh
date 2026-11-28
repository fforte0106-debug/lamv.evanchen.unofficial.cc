#!/usr/bin/env bash
set -euxo pipefail

make all

[[ -f lamv.pdf ]] || {
  echo "ERROR: lamv.pdf not found in top directory"
  exit 1
}
[[ -e published/lamv.pdf ]] || ln -s ../lamv.pdf published/lamv.pdf

# Symlink farm for the outputs/ directory
TARGETS=(
  recitations/welcome-slides.pdf
  recitations/tsafe-1802.pdf
  recitations/r{02..24}.pdf
  answerkeys/r{02..23}s.pdf
  extras/bonus1.pdf
  extras/mockmt2.pdf
  extras/mockmt3.pdf
  extras/mockfin.pdf
  extras/dotpf.pdf
)
for target in "${TARGETS[@]}"; do
  [[ -f $target ]] || {
    echo "ERROR: $target not found"
    exit 1
  }
  link=outputs/$(basename "$target")
  [[ -L $link || -e $link ]] || ln -s "../$target" "$link"
done

rclone sync --verbose --copy-links outputs/ web:upload/1802
rclone copy --verbose --copy-links published/ web:textbooks

wrangler pages deploy html/_site --project-name lamv-evanchen-cc

# Records the commit that was last deployed
git rev-parse HEAD >.last-sync
