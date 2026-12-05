#!/bin/bash
# Prints "project tag" for the newest three published releases of each project (newest first), the input of build.sh.
set -euo pipefail
cd "$(dirname "$0")"
grep -v '^#' projects.txt | while read -r p; do
  [ -n "$p" ] || continue
  gh release list -R "ohlincha/$p" -L 3 --exclude-drafts --exclude-pre-releases --json tagName -q '.[].tagName' |
    sed "s/^/$p /"
done
