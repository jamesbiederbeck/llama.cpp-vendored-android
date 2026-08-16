#!/usr/bin/env bash
#
# Checks out the upstream llama.cpp tree pinned in version.json and
# overlays this repo's android/ project on top of it, so the Gradle
# build in android/ (which expects to live at examples/llama.android
# inside a full llama.cpp checkout) has real C/C++ sources to build.
#
# Usage: scripts/prepare.sh [output_dir]
#   output_dir defaults to build/upstream

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${1:-$REPO_ROOT/build/upstream}"

UPSTREAM_REPO="$(python3 -c "import json; print(json.load(open('$REPO_ROOT/version.json'))['upstream_repo'])")"
UPSTREAM_REF="$(python3 -c "import json; print(json.load(open('$REPO_ROOT/version.json'))['upstream_ref'])")"

echo "Upstream repo: $UPSTREAM_REPO"
echo "Upstream ref:  $UPSTREAM_REF"
echo "Output dir:    $OUT_DIR"

rm -rf "$OUT_DIR"
git clone --depth 1 --branch "$UPSTREAM_REF" "$UPSTREAM_REPO" "$OUT_DIR"

rm -rf "$OUT_DIR/examples/llama.android"
cp -r "$REPO_ROOT/android" "$OUT_DIR/examples/llama.android"

echo "Prepared upstream tree with android overlay at: $OUT_DIR/examples/llama.android"
