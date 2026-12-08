#!/usr/bin/env bash
# Downloads the NeuralRuby and RLearningRuby packages for one platform from their
# GitHub Releases and prints NAME=path lines for $GITHUB_ENV.
#   packaging/fetch-peers.sh <asset-suffix> <dir> [neuralruby-tag] [rlearningruby-tag]
# A missing package is reported as a warning. The launcher then reports
# MissingExecutable and the verification is recorded as blocked.
set -uo pipefail

suffix=$1
dir=$2
mkdir -p "$dir"
fetch() {
  local repo=$1 variable=$2 tag=$3 file
  if ! gh release download ${tag:+"$tag"} --repo "InzLukaszFuszara/$repo" --pattern "$repo-*-$suffix" \
    --dir "$dir/$repo" --clobber >&2; then
    echo "::warning::No $repo package matching *-$suffix in release ${tag:-latest}; verification is blocked" >&2
    return
  fi
  file=$(find "$dir/$repo" -type f -name "$repo-*-$suffix" | sort | tail -n 1)
  chmod +x "$file"
  echo "$variable=$file"
}
fetch NeuralRuby NEURALRUBY_EXECUTABLE "${3:-}"
fetch RLearningRuby RLEARNINGRUBY_EXECUTABLE "${4:-}"
