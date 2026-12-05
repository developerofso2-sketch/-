#!/usr/bin/env bash
# Cut a talking-head source into the kept segments, crop the guide-subtitle band, 1080x1920, light grade.
#   bash tools/cut_edit.sh SRC.mp4 OUT.mov "s1 e1 s2 e2 ..." [CROP]
# Times in seconds (frame-rounded). 8 ms audio fades at every cut (no clicks).
# CROP default "684:1216:18:0" = 9:16 window above the guide band of a 720x1280 phone video.
set -euo pipefail
src=$1; out=$2; segs=($3); crop=${4:-684:1216:18:0}
F=""; A=""; n=0; L=""
for ((k=0; k<${#segs[@]}; k+=2)); do
  s=${segs[k]}; e=${segs[k+1]}; d=$(python3 -c "print(round($e-$s-0.008,4))")
  F+="[0:v]fps=30,trim=start=$s:end=$e,setpts=PTS-STARTPTS[v$n];"
  A+="[0:a]atrim=start=$s:end=$e,asetpts=PTS-STARTPTS,afade=t=in:d=0.008,afade=t=out:st=$d:d=0.008[a$n];"
  L+="[v$n][a$n]"; n=$((n+1))
done
ffmpeg -v error -y -i "$src" -filter_complex "$F$A${L}concat=n=$n:v=1:a=1[vc][ac];[vc]crop=$crop,scale=1080:1920:flags=lanczos,unsharp=5:5:0.45:5:5:0,eq=contrast=1.05:saturation=1.07:gamma=0.98,format=yuv420p[vo];[ac]aresample=48000[ao]" \
  -map "[vo]" -map "[ao]" -c:v libx264 -preset slow -crf 14 -c:a pcm_s16le "$out"
ffprobe -v error -show_entries stream=codec_type,duration -of csv=p=0 "$out" | tr "\n" " "; echo
