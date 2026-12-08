#!/usr/bin/env bash
# Downloads the official MuJoCo 3.17.0 build for Linux x86_64, checks its SHA-256 and
# prints the MUJOCO_DYNAMIC_LINK_DIR line to export (or to append to $GITHUB_ENV).
#   scripts/install-mujoco.sh [install-dir]
set -euo pipefail

version=3.17.0
sha256=b3246fc698ca27e05ce36047fe2b6866fe23c9e95a26b3a84dd48f011b85e3e4
dir=$(mkdir -p "${1:-$HOME/.mujoco}" && cd "${1:-$HOME/.mujoco}" && pwd)
archive="$dir/mujoco-$version-linux-x86_64.tar.gz"

if [ ! -f "$dir/mujoco-$version/lib/libmujoco.so.$version" ]; then
  curl -fsSL --retry 3 \
    "https://github.com/google-deepmind/mujoco/releases/download/$version/mujoco-$version-linux-x86_64.tar.gz" \
    -o "$archive"
  printf '%s  %s\n' "$sha256" "$archive" | sha256sum -c - >&2
  tar -xzf "$archive" -C "$dir"
  rm -f "$archive"
fi
echo "MUJOCO_DYNAMIC_LINK_DIR=$dir/mujoco-$version/lib"
