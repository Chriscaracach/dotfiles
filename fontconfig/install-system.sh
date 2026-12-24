#!/bin/sh
# Install the font setup for every user on this machine.
#   sudo fontconfig/install-system.sh
# Then each user runs fontconfig/adopt-system.sh once (drops personal overrides).
set -eu
[ "$(id -u)" -eq 0 ] || { echo "run with sudo" >&2; exit 1; }
here=$(dirname "$(readlink -f "$0")")

install -Dm644 "$here/fonts.conf"       /etc/fonts/local.conf
install -Dm644 "$here/gtk-settings.ini" /etc/gtk-3.0/settings.ini
install -Dm644 "$here/gtk-settings.ini" /etc/gtk-4.0/settings.ini
install -Dm644 "$here/90-dotfiles-fonts.gschema.override" \
    /usr/share/glib-2.0/schemas/90-dotfiles-fonts.gschema.override
glib-compile-schemas /usr/share/glib-2.0/schemas
fc-cache -f
echo "Installed. Each user: run fontconfig/adopt-system.sh, then restart qtile."
