#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
cache=artifacts/host/cache
mkdir -p "$cache"
tmp=$(mktemp -d "$cache/setup.XXXXXX")
trap 'rm -f "$tmp/manifest" "$tmp/download" && rmdir "$tmp"' EXIT

python3 - <<'PY' > "$tmp/manifest"
import json
with open("tests/host/dependencies.json") as source:
    for dep in json.load(source):
        print(dep["name"], dep["repo"], dep["revision"], dep["sha256"])
PY

while read -r name repo revision sha256; do
    zip="$cache/$name-$revision.zip"
    echo "取得中 $repo $revision"
    curl -fsSL --retry 2 "https://codeload.github.com/$repo/zip/$revision" -o "$tmp/download"
    echo "$sha256  $tmp/download" | shasum -a 256 -c -
    mv "$tmp/download" "$zip"
done < "$tmp/manifest"
