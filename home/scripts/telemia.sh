#!/usr/bin/env bash
# Avvia la diretta streaming di Telemia su mpv PIP
# Se lanciato da terminale floating (es. fly-kitty), lo parcheggia su special:swallow per evitare sfarfallio
WIN_JSON=$(hyprctl activewindow -j 2>/dev/null)
WIN=$(jq -r '.address // empty' <<< "$WIN_JSON")
WS=$(jq -r '.workspace.id // empty' <<< "$WIN_JSON")
IS_FLOAT=$(jq -r '.floating // false' <<< "$WIN_JSON")

if [[ -n "$WIN" && "$IS_FLOAT" == "true" ]]; then
  hyprctl dispatch "hl.dsp.window.move({ workspace = 'special:swallow', follow = false, window = 'address:$WIN' })" >/dev/null 2>&1
  trap 'hyprctl dispatch "hl.dsp.window.move({ workspace = '"${WS:-1}"', follow = true, window = '\''address:'"$WIN"''\'' })" >/dev/null 2>&1' EXIT
fi

mpv \
  --wayland-app-id=mpv-pip \
  --title="Telemia — Diretta" \
  --no-terminal \
  --no-resume-playback \
  "https://playerssl.telemia.tv/fileadmin/hls/TelemiaHD/telemia85_mediachunks.m3u8"
