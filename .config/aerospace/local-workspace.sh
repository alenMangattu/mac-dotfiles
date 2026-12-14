#!/bin/sh
set -eu
cli=/opt/homebrew/bin/aerospace
case "$1" in workspace|move-node-to-workspace) ;; *) exit 2 ;; esac
case "$2" in [0-9]) ;; *) exit 2 ;; esac
monitor=$("$cli" list-monitors --focused --format '%{monitor-id}')
case "$monitor" in 1|2) ;; *) exit 1 ;; esac
target=$(( (monitor - 1) * 10 + $2 ))
# Keep the original Option-0 alias on the built-in display.
if [ "$target" -eq 0 ]; then target=1; fi
exec "$cli" "$1" "$target"
