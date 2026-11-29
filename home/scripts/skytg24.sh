#!/usr/bin/env bash
# Avvia la diretta streaming di Sky TG24 su mpv (il terminale viene nascosto da Hyprland swallow)
exec mpv \
  --title="Sky TG24 — Diretta" \
  --no-resume-playback \
  --cache=yes \
  --ytdl-format="bestvideo[height<=1080]+bestaudio/best" \
  "https://www.youtube.com/@SkyTG24/live"
