#!/bin/sh
set -eu
cd "$(dirname "$0")"
research=${1:-../networkmanager-research}
src=$(realpath "$research/network-manager-1.58.1")
base=e9b0f2a74b82925ca914820e85d65ca0e601abb2
tip=0add6d489b9d6479ce302809bbdfe19744576010
v=1.58.1-1ubuntu3.1
deb=network-manager-p2p_${v}_amd64.deb
mkdir release
git -C "$src" diff --no-ext-diff --no-textconv "$base" "$tip" -- src/core/supplicant > release/fix.patch
git -C "$src" show "$tip:COPYING" > release/LICENSE
cp "$research/nm-package-C4S3Vn/network-manager_${v}_amd64.deb" "release/$deb"
cp "$research/network-manager_$v.dsc" "$research/network-manager_$v.debian.tar.xz" \
   "$research/network-manager_1.58.1.orig.tar.bz2" release/
(
  cd release
  echo "b892c3d11b01cb7e98d18050983ed0431465b68c7e616424ec04b979b41506e0  $deb" | sha256sum -c -
  dpkg-source -x "network-manager_$v.dsc" source
  patch -d source -p1 --batch --fuzz=0 < fix.patch
  for file in nm-supplicant-interface.c tests/meson.build tests/test-supplicant-p2p.c; do
    path=src/core/supplicant/$file
    git -C "$src" show "$tip:$path" > expected
    cmp expected "source/$path"
  done
  sha256sum "$deb" *.dsc *.tar.* fix.patch > SHA256SUMS
)
cp -n release/fix.patch release/LICENSE .
cmp release/fix.patch fix.patch
cmp release/LICENSE LICENSE
git --no-pager status --short
