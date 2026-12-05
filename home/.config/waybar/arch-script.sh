#!/bin/bash
/usr/bin/kitty --class fly-kitty-info --title fly-kitty-info bash -lc '
  RESIZED=0
  trap "RESIZED=1" WINCH

  draw() {
    local COLS LINES CONTENT_W=58 CONTENT_H=15 PAD_LEFT PAD_TOP MSG MSG_PAD
    COLS=$(tput cols)
    LINES=$(tput lines)

    PAD_LEFT=$(( (COLS - CONTENT_W) / 2 ))
    (( PAD_LEFT < 2 )) && PAD_LEFT=2

    PAD_TOP=$(( (LINES - CONTENT_H) / 2 ))
    (( PAD_TOP < 1 )) && PAD_TOP=1

    printf "\033[?25l\033[2J\033[%d;1H" "$((PAD_TOP + 1))"
    fastfetch --logo-padding-left "$PAD_LEFT"

    MSG="Premi qualsiasi tasto per chiudere..."
    MSG_PAD=$(( (COLS - ${#MSG}) / 2 ))
    (( MSG_PAD < 2 )) && MSG_PAD=2
    echo ""
    printf "%*s%s" "$MSG_PAD" "" "$MSG"
  }

  trap "printf \"\033[?25h\"" EXIT
  sleep 0.08
  draw

  while true; do
    if read -r -n 1 -s -t 0.1; then
      break
    fi
    if (( RESIZED )); then
      RESIZED=0
      draw
    fi
  done
'
