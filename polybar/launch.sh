#!/usr/bin/env bash
# Launch Polybar on all connected monitors (single clean instance per monitor)

command -v polybar >/dev/null 2>&1 || exit 0

killall -q polybar
while pgrep -u "$UID" -x polybar >/dev/null; do
    sleep 0.2
done

CONFIG="${HOME}/.config/polybar/config.ini"

if command -v xrandr >/dev/null 2>&1; then
    for m in $(xrandr --query | awk '/ connected/{print $1}'); do
        MONITOR="$m" polybar --reload -c "$CONFIG" main >/tmp/polybar-"$m".log 2>&1 &
    done
else
    polybar --reload -c "$CONFIG" main >/tmp/polybar.log 2>&1 &
fi
