#!/bin/bash
# Upload every file listed in archives.txt that the "archives" release
# does not hold yet.  Assets already there are never replaced, so a
# file Bazel has pinned by sha256 cannot change under it.
#
# Each line of archives.txt is "<asset name> <upstream URL>".  The
# list comes from utils/mirror/list_downloads.sh in tenax-firmware.

set -euo pipefail

TAG=archives
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

if ! gh release view "$TAG" > /dev/null 2>&1; then
    gh release create "$TAG" --title "Build archives" \
        --notes "Copies of every file the Tenax Motion firmware build downloads. Assets are added, never replaced. SHA256SUMS lists each one." \
        --target "$(git rev-parse HEAD)"
fi

gh release view "$TAG" --json assets -q '.assets[].name' | sort > "$WORK/have"
if grep -qx SHA256SUMS "$WORK/have"; then
    gh release download "$TAG" -p SHA256SUMS -D "$WORK"
else
    : > "$WORK/SHA256SUMS"
fi

added=0
while read -r name url; do
    case "$name" in ''|'#'*) continue ;; esac
    if grep -qxF "$name" "$WORK/have"; then
        continue
    fi
    echo "Mirroring $url as $name"
    curl -fsSL --retry 5 --retry-delay 10 -o "$WORK/$name" "$url"
    (cd "$WORK" && sha256sum "$name") >> "$WORK/SHA256SUMS"
    gh release upload "$TAG" "$WORK/$name"
    rm -f "$WORK/$name"
    added=$((added + 1))
done < archives.txt

if [ "$added" -gt 0 ]; then
    sort -k2 -u "$WORK/SHA256SUMS" -o "$WORK/SHA256SUMS"
    gh release upload "$TAG" "$WORK/SHA256SUMS" --clobber
fi
echo "Added $added files"
