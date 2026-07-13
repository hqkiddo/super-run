#!/bin/bash
# Push super-run monorepo to github.com/hqkiddo/super-run
set -euo pipefail
cd "$(dirname "$0")"
GH="${GH_BIN:-./.tools/gh_2.74.2_macOS_arm64/bin/gh}"

if ! "$GH" auth status >/dev/null 2>&1; then
  echo "Not logged into GitHub. Run:"
  echo "  $GH auth login --hostname github.com --git-protocol https --web"
  exit 1
fi

if git remote get-url origin >/dev/null 2>&1; then
  echo "Remote origin already set — pushing..."
  git push -u origin main
else
  echo "Creating github.com/hqkiddo/super-run and pushing..."
  "$GH" repo create hqkiddo/super-run \
    --public \
    --description "Godot 4 games: Super-Run, Corrupted Princess, and Thief" \
    --source=. \
    --remote=origin \
    --push
fi

echo "Done: https://github.com/hqkiddo/super-run"
