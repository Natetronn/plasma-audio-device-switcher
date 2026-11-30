#!/usr/bin/env bash
# Build a .plasmoid archive (for the KDE Store or "Install from File...").
set -euo pipefail

cd "$(dirname "$0")"

for cmd in jq zip; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: '$cmd' is not installed. Please install it and try again." >&2
        exit 1
    fi
done

version=$(jq -r '.KPlugin.Version // empty' package/metadata.json)
if [ -z "$version" ]; then
    echo "Error: failed to read KPlugin.Version from package/metadata.json" >&2
    exit 1
fi

out="$PWD/audio-device-switcher-v$version.plasmoid"
rm -f "$out"  # zip would otherwise add to an existing archive

# Everything in package/ except files only used for building
(cd package && zip -qr "$out" . -x CMakeLists.txt Messages.sh)

echo "Created $out"
