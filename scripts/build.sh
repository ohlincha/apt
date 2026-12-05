#!/bin/bash
# Builds the signed repository in ./public from the releases listed in $1 (from releases.sh), with apt-ftparchive:
#   *_debian13.deb -> trixie, *_ubuntu24.04.deb -> noble, *_all.deb -> both. All listed versions are kept.
# Needs the signing key in the gpg keyring (KEY below).
set -euo pipefail
KEY=1C30AEA62BEC6A648A56BD91B297C790D13FCEC7
list=$1
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
rm -rf public
mkdir -p public/pool/trixie public/pool/noble
while read -r p tag; do
  d="$work/$p/$tag"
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
    for dist in $dists; do mkdir -p "public/pool/$dist/$p" && cp "$f" "public/pool/$dist/$p/"; done
  done
done < "$list"
cd public
for dist in trixie noble; do
  case $dist in trixie) desc="Debian 13";; noble) desc="Ubuntu 24.04";; esac
  b="dists/$dist/main/binary-amd64"
  mkdir -p "$b"
  apt-ftparchive packages "pool/$dist" > "$b/Packages"
  gzip -9 -k -n "$b/Packages"
  apt-ftparchive \
    -o APT::FTPArchive::Release::Origin=ohlincha \
    -o APT::FTPArchive::Release::Label=ohlincha \
    -o APT::FTPArchive::Release::Suite=$dist \
    -o APT::FTPArchive::Release::Codename=$dist \
    -o APT::FTPArchive::Release::Architectures=amd64 \
    -o APT::FTPArchive::Release::Components=main \
    -o "APT::FTPArchive::Release::Description=Open software for laboratory instruments ($desc)" \
    release "dists/$dist" > "dists/$dist/Release"
  gpg --batch --yes --default-key "$KEY" --clearsign -o "dists/$dist/InRelease" "dists/$dist/Release"
  gpg --batch --yes --default-key "$KEY" -abs -o "dists/$dist/Release.gpg" "dists/$dist/Release"
  awk '/^Package:/{p=$2} /^Version:/{print p, $2}' "$b/Packages" | sort -V > "packages-$dist.txt"
done
cp "$root/ohlincha.gpg" "$root/ohlincha.asc" "$root/index.html" .
cp "../$list" releases.txt 2>/dev/null || cp "$list" releases.txt
