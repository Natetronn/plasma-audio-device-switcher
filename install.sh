#!/usr/bin/env bash
# Install the widget for the current user, or upgrade it if already installed.
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    echo "Error: kpackagetool6 not found (it comes with Plasma 6 / KPackage)." >&2
    exit 1
fi

if kpackagetool6 -t Plasma/Applet -u package 2>/dev/null; then
    echo "Upgraded."
else
    kpackagetool6 -t Plasma/Applet -i package
    echo "Installed."
fi

echo "Restart Plasma to load the new version: systemctl --user restart plasma-plasmashell"
