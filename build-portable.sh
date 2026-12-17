#!/bin/bash
set -e
cd "$(dirname "$0")"
NAME=shocker-build

distrobox list | grep -qw "$NAME" || distrobox create --yes -n "$NAME" -i ubuntu:24.04

distrobox enter -n "$NAME" -- bash -c '
  set -e
  command -v cmake >/dev/null || {
    sudo apt-get update
    sudo apt-get install -y cmake g++ git pkg-config libcurl4-openssl-dev libpng-dev \
      libgl-dev libx11-dev libxrandr-dev libxinerama-dev libxcursor-dev libxi-dev \
      libwayland-dev libxkbcommon-dev
  }
  cmake -B build-portable -DCMAKE_BUILD_TYPE=Release
  cmake --build build-portable -j"$(nproc)"
'

mkdir -p dist
cp build-portable/Shocker_Link dist/
echo "glibc floor: $(objdump -T dist/Shocker_Link | grep -oE 'GLIBC_[0-9.]+' | sort -uV | tail -1)"