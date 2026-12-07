#!/usr/bin/env bash
# Tile the guide-subtitle strip of a video for reading: guide_tiles.sh SRC OUTPREFIX [y=1222] [h=58] [fps=3]
src=$1; out=$2; y=${3:-1222}; h=${4:-58}; fps=${5:-3}
D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$src"); per=40
n=$(python3 -c "import math;print(math.ceil($D/$per))")
for ((k=0;k<n;k++)); do
  ffmpeg -v error -y -ss $((k*per)) -t $per -i "$src" -vf "fps=$fps,crop=720:$h:0:$y,crop=480:$h:120:0,drawtext=text='%{pts\:hms}':x=2:y=2:fontsize=13:fontcolor=yellow:box=1:boxcolor=black@0.8:basetime=$((k*per*1000000)),tile=5x$(( (per*fps+4)/5 ))" -frames:v 1 "${out}_$k.png"
done
ls ${out}_*.png
