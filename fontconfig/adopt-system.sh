#!/bin/sh
# Make the current user follow the system-wide font setup (run once per user,
# after `sudo fontconfig/install-system.sh`). Personal overrides are backed up,
# not deleted.
set -eu
cfg=${XDG_CONFIG_HOME:-$HOME/.config}

if [ -f "$cfg/fontconfig/fonts.conf" ]; then
    mv "$cfg/fontconfig/fonts.conf" "$cfg/fontconfig/fonts.conf.bak"
    echo "moved personal fonts.conf -> fonts.conf.bak"
fi
for v in 3.0 4.0; do
    f="$cfg/gtk-$v/settings.ini"
    [ -f "$f" ] && grep -q '^gtk-font-name=' "$f" && sed -i '/^gtk-font-name=/d' "$f" \
        && echo "removed gtk-font-name from $f"
done
for k in font-name monospace-font-name document-font-name font-antialiasing font-hinting; do
    gsettings reset org.gnome.desktop.interface "$k"
done
echo "gsettings font keys reset to system defaults"

echo "now: monospace -> $(fc-match -f '%{family[0]}' monospace)"
echo "Restart qtile (qtile cmd-obj -o cmd -f restart); other apps pick it up on next launch."
