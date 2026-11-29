#!/bin/bash
/usr/bin/kitty --class fly-kitty-info --title fly-kitty-info bash -lc '
  sleep 0.05
  COLS=$(tput cols)
  LINES=$(tput lines)

  CONTENT_W=58
  CONTENT_H=15

  PAD_LEFT=$(( (COLS - CONTENT_W) / 2 ))
  (( PAD_LEFT < 2 )) && PAD_LEFT=2

  PAD_TOP=$(( (LINES - CONTENT_H) / 2 ))
  (( PAD_TOP < 1 )) && PAD_TOP=1

  clear
  for ((i = 0; i < PAD_TOP; i++)); do echo ""; done

  fastfetch --logo-padding-left "$PAD_LEFT"

  MSG="Premi qualsiasi tasto per chiudere..."
  MSG_PAD=$(( (COLS - ${#MSG}) / 2 ))
  (( MSG_PAD < 2 )) && MSG_PAD=2
  echo ""
  printf "%*s%s\n" "$MSG_PAD" "" "$MSG"
  read -n 1 -s
'

