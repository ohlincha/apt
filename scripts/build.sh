#!/bin/bash
# Builds the signed repository in ./public from the releases listed in $1 (from releases.sh).
#   *_debian13.deb -> trixie, *_ubuntu24.04.deb -> noble, *_all.deb -> both. Oldest first, so Limit keeps the newest.
set -euo pipefail
list=$1
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
mkdir -p "$work/conf" public
cp "$root/conf/distributions" "$work/conf/"
tac "$list" | while read -r p tag; do
  d="$work/dl/$p/$tag"
  mkdir -p "$d"
  gh release download "$tag" -R "ohlincha/$p" -p '*.deb' -D "$d" || continue
  for f in "$d"/*.deb; do
    [ -e "$f" ] || continue
    case "$f" in
      *_debian13.deb)    dists=trixie ;;
      *_ubuntu24.04.deb) dists=noble ;;
      *_all.deb)         dists="trixie noble" ;;
      *) echo "skipped $f"; continue ;;
    esac
    for dist in $dists; do reprepro -b "$work" -V includedeb "$dist" "$f"; done
  done
done
cp -r "$work/dists" "$work/pool" public/
cp "$root/ohlincha.gpg" "$root/ohlincha.asc" "$list" public/
cp "$root/index.html" public/
reprepro -b "$work" list trixie > public/packages-trixie.txt
reprepro -b "$work" list noble > public/packages-noble.txt
