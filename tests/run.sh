#!/bin/bash
# bash tests/run.sh <Godot.exe> : all checks side by side (errors are shown once each). Extra words = only those.
cd "$(dirname "$0")/.."; L=$(mktemp -d); G="$1"; shift
A=(${@:-kampung1 kampung2 kampung3 pasar1 pasar2 pasar3 hutan1 hutan2 hutan3 pulau1 pulau2 pulau3 pulau4 gunung1 gunung2 gunung3 gunung4 treasure_check rules_check secret_check ui_check ads_check ride_check ride2_check maze_check maze2_check arena_check billing_check splash_check games_check survival1_check survival2_check survival3_check})
for w in ${A[@]}; do case $w in *_check) [ -f tests/$w.tscn ];; *) grep -q "\"$w\": {" scripts/level_data.gd;; esac || { echo "no such check: $w"; exit 1; }; done
timeout 25 "$G" --headless --path . --quit-after 3 -- --no-save > $L/start 2>&1; if grep -qE "Parse Error|Compile Error|Failed to load" $L/start; then grep -A1 -E "ERROR" $L/start | head -20; echo "scripts do not load: nothing tested"; exit 1; fi
for w in ${A[@]}; do
	case $w in *_check) (timeout 58 "$G" --headless --fixed-fps 60 --path . res://tests/$w.tscn -- --no-save --touch > $L/$w 2>&1) & ;;
	*) (timeout 58 "$G" --headless --fixed-fps 60 --path . res://tests/bot.tscn -- --no-save --world=$w > $L/$w 2>&1) & ;; esac
	while [ $(jobs -rp | wc -l) -ge 8 ]; do sleep 0.1; done
done; wait
for w in ${A[@]}; do echo "== $w"; grep -E "BOT|hit at|  ok  |FAIL|failures|RIDE" $L/$w; grep -A3 -E "ERROR|WARNING" $L/$w | grep -v "at: c" | sort | uniq -c | sort -rn | head -6; done
