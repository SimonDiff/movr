#!/bin/bash
# Removes Movr and its Finder menu item.
set -euo pipefail

lsregister="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

pkill -x Movr || true
# Earlier versions were installed in ~/Applications.
for app in /Applications/Movr.app "$HOME/Applications/Movr.app"; do
    if [ -d "$app" ]; then
        "$lsregister" -u "$app" || true
        rm -rf "$app"
    fi
done
/System/Library/CoreServices/pbs -update

echo "Movr removed."
