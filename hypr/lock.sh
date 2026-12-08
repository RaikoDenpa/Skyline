#!/bin/sh
# flock keeps a second lock request from starting a second locker
exec flock -n -o "${XDG_RUNTIME_DIR:-/tmp}/skyline-lock" \
    "$HOME/.local/share/quickshell-lockscreen/lock.sh" skyline
