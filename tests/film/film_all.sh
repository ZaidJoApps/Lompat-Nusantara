#!/bin/bash
# bash tests/film/film_all.sh what:secs what:secs ... : films three at a time in full HD
cd "$(dirname "$0")/../.."; [ -e override.cfg ] && { echo "override.cfg is already there"; exit 1; }
printf '[display]\nwindow/size/window_width_override=1920\nwindow/size/window_height_override=1080\n' > override.cfg; trap 'rm -f override.cfg' EXIT
printf '%s\n' "$@" | xargs -P 3 -I{} bash -c 'w={}; bash tests/film/film.sh ${w%:*} ${w#*:}'
