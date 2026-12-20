#!/bin/bash
# ~/.local/bin/volume-wob.sh
# Controllo volume PipeWire/WirePlumber nativo (--limit 1.0 anti-clipping) + OSD Wob

WOB_FIFO="${XDG_RUNTIME_DIR}/wob.wob"

case "$1" in
    up)   wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+ --limit 1.0 ;;
    down) wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%- ;;
    mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
esac

[[ -p "$WOB_FIFO" ]] || exit 0

out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
if [[ "$out" == *"[MUTED]"* ]]; then
    printf '0\n' > "$WOB_FIFO"
else
    awk '{ printf "%d\n", ($2 * 100) + 0.5 }' <<< "$out" > "$WOB_FIFO"
fi
