#!/bin/bash
# Run build.sh inside a Debian 12 container (no build tools needed on the host).
# Usage: scripts/docker-build.sh [tag]
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
TAG="${1:-v25.12.6}"
docker run --rm -v "$HERE":/repo -e TAG="$TAG" -e HOST_UID="$(id -u)" -e JOBS="${JOBS:-}" \
  debian:bookworm bash -c '
set -e
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq build-essential clang flex bison g++ gawk gcc-multilib g++-multilib \
  gettext git libncurses-dev libssl-dev python3-setuptools python3-dev python3-pyelftools \
  rsync swig unzip zlib1g-dev file wget xz-utils zstd libelf-dev ca-certificates bzip2 patch perl >/dev/null
useradd -m -u "$HOST_UID" b
su b -c "cd /repo && JOBS=${JOBS:-\$(nproc)} ./build.sh $TAG"
'
