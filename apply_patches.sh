#!/bin/bash
# Applies patches/<submodule>-*.patch to the upstream submodules in src/. Idempotent: a patch that is
# already applied is skipped. Called by setup.sh and build.sh.
set -e
cd "$(dirname "$0")"

for patch in patches/*.patch; do
    [ -e "$patch" ] || continue
    repo="src/$(basename "$patch" | cut -d- -f1)"
    if git -C "$repo" apply --reverse --check "$PWD/$patch" 2>/dev/null; then
        echo "Patch already applied: $patch"
    else
        git -C "$repo" apply "$PWD/$patch"
        echo "Patch applied: $patch"
    fi
done
