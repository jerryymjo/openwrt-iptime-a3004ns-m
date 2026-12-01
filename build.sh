#!/bin/bash
# Build OpenWrt for ipTIME A3004NS-M on top of an official OpenWrt release tag.
# Usage: ./build.sh [tag]        e.g. ./build.sh v25.12.6   (default: v25.12.6)
# Needs the usual OpenWrt build prerequisites (see scripts/docker-build.sh for a container build).
set -euo pipefail

TAG="${1:-v25.12.6}"
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="${WORK:-$HERE/work}"
SRC="$WORK/openwrt-$TAG"
OUT="$HERE/out/$TAG"
JOBS="${JOBS:-$(nproc)}"

mkdir -p "$WORK" "$OUT"
if [ ! -d "$SRC/.git" ]; then
  git clone --depth 1 -b "$TAG" https://github.com/openwrt/openwrt.git "$SRC"
fi
cd "$SRC"

# device support + mt7615 DBDC override (openwrt/openwrt#24707)
if ! git diff --quiet || [ -n "$(git ls-files --others --exclude-standard target package)" ]; then
  echo "source tree already patched, skipping patch step"
else
  git apply -v "$HERE"/patches/*.patch
fi

# optional shared download cache
[ -n "${DL_DIR_CACHE:-}" ] && [ -d "$DL_DIR_CACHE" ] && { rm -rf dl; ln -s "$DL_DIR_CACHE" dl; }

./scripts/feeds update packages luci
./scripts/feeds install -a -p luci >/dev/null

cp "$HERE/config/a3004ns-m.seed" .config
make defconfig
make -j8 download
make -j"$JOBS"

B=bin/targets/ramips/mt7621
V="${TAG#v}"
cp "$B"/openwrt-ramips-mt7621-iptime_a3004ns-m-initramfs-kernel.bin \
   "$OUT/openwrt-$V-iptime_a3004ns-m-initramfs-kernel.bin"
cp "$B"/openwrt-ramips-mt7621-iptime_a3004ns-m-squashfs-sysupgrade.bin \
   "$OUT/openwrt-$V-iptime_a3004ns-m-squashfs-sysupgrade.bin"
cp "$B"/openwrt-ramips-mt7621-iptime_a3004ns-m.manifest "$OUT/openwrt-$V-iptime_a3004ns-m.manifest"
# The stock web UI reads a version from the file name (_NN_NNN) and refuses names
# without one, so ship a copy of the initramfs image with a high fake version in it.
cp "$OUT/openwrt-$V-iptime_a3004ns-m-initramfs-kernel.bin" \
   "$OUT/a3004nm_openwrt-${V}-initramfs_99_999.bin"
( cd "$OUT" && sha256sum -- *.bin *.manifest > sha256sums )
echo "done: $OUT"
ls -l "$OUT"
