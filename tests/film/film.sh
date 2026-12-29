#!/bin/bash
# bash tests/film/film.sh <what> [secs] : films it (builds/film/<what>.mp4 + .json). Needs a free screen. Use film_all.sh: it makes the picture full HD (override.cfg).
cd "$(dirname "$0")/../.."; T=/g/Godot-Proj/JkacClaudeVersion/Jkacau/.build-tools; O=builds/film
timeout ${3:-560} $T/godot/Godot.exe --path . --write-movie $O/$1.avi --fixed-fps 60 res://tests/film/film.tscn -- --no-save --what=$1 --secs=${2:-200} 2>&1 | grep -E "FILM|BOT|ERROR|WARN" | cut -c1-200
$T/ffmpeg/ffmpeg.exe -y -v error -i $O/$1.avi -c:v libx264 -preset veryfast -crf 14 -g 30 -pix_fmt yuv420p -c:a aac -b:a 256k $O/$1.mp4 && rm $O/$1.avi; ls -la $O/$1.mp4
