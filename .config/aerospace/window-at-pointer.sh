#!/bin/sh
set -eu
cli=/opt/homebrew/bin/aerospace
id=${AEROSPACE_WINDOW_ID:-}
case "$id" in ''|*[!0-9]*) exit 0 ;; esac
unset AEROSPACE_WINDOW_ID AEROSPACE_WORKSPACE
target=$("$cli" list-monitors --mouse --format '%{monitor-id}')
case "$target" in ''|*[!0-9]*) exit 0 ;; esac
# Include standalone floating windows managed by AeroSpace.
info=$("$cli" list-windows --all --format '%{window-id} %{monitor-id} %{window-layout}' | /usr/bin/awk -v id="$id" '$1==id {print $2,$3}')
case "$info" in ''|"$target "*) exit 0 ;; esac
if [ "$("$cli" list-windows --focused --format '%{window-id}')" = "$id" ]; then
    exec "$cli" move-node-to-monitor --window-id "$id" --focus-follows-window "$target"
fi
exec "$cli" move-node-to-monitor --window-id "$id" "$target"
