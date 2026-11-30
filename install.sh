#!/usr/bin/env bash
# Install the widget for the current user, or upgrade it if already installed.
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    echo "Error: kpackagetool6 not found (it comes with Plasma 6 / KPackage)." >&2
    exit 1
fi

id=$(sed -n 's/.*"Id": *"\([^"]*\)".*/\1/p' package/metadata.json)
if [ -z "$id" ]; then
    echo "Error: couldn't read KPlugin.Id from package/metadata.json" >&2
    exit 1
fi

if kpackagetool6 -t Plasma/Applet --list 2>/dev/null | grep -qx "$id"; then
    kpackagetool6 -t Plasma/Applet --upgrade package
    echo "Upgraded $id."
else
    kpackagetool6 -t Plasma/Applet --install package
    echo "Installed $id. Add it from Add Widgets."
fi

echo "Restart Plasma to load the new version: systemctl --user restart plasma-plasmashell"
