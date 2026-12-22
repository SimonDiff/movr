#!/bin/bash
# Removes Movr and its Finder menu item.
set -euo pipefail

app="$HOME/Applications/Movr.app"

pkill -x Movr || true
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -u "$app" || true
rm -rf "$app"
/System/Library/CoreServices/pbs -update

echo "Movr removed."
