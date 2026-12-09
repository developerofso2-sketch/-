#!/usr/bin/env bash
# Low-memory cut for big (1080p HEVC) sources: one ffmpeg per segment, then concat (no re-encode).
#   bash tools/cut_edit2.sh SRC.MOV OUT.mov "s1 e1 s2 e2 ..." [CROP]
# Same look and audio handling as cut_edit.sh: fps=30, 8 ms fades at every cut, 1080x1920, light grade, PCM 48 kHz.
set -euo pipefail
src=$1; out=$2; segs=($3); crop=${4:-1080:1920:0:0}
# iPhone HDR (HLG / PQ) -> SDR BT.709 with a soft tone map; SDR sources keep the light grade
trc=$(ffprobe -v error -select_streams v:0 -show_entries stream=color_transfer -of csv=p=0 "$src")
if [ "$trc" = "arib-std-b67" ] || [ "$trc" = "smpte2084" ]; then
  look="zscale=tin=$trc:min=bt2020nc:pin=bt2020:rin=tv:t=linear:npl=100,format=gbrpf32le,zscale=p=bt709,tonemap=tonemap=mobius:param=0.4:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p"
  grade="eq=saturation=1.03"
else
  look="format=yuv420p"; grade="eq=contrast=1.05:saturation=1.07:gamma=0.98"
fi
tmp=$(mktemp -d "${TMPDIR:-/tmp}/cut.XXXX"); list="$tmp/list.txt"; : > "$list"; n=0
for ((k=0; k<${#segs[@]}; k+=2)); do
  s=$(python3 -c "print(round(round(${segs[k]}*30)/30,4))"); e=$(python3 -c "print(round(round(${segs[k+1]}*30)/30,4))")
  d=$(python3 -c "print(round($e-$s,4))"); fo=$(python3 -c "print(round($e-$s-0.008,4))")
  f="$tmp/p$(printf %03d $n).mov"
  ffmpeg -v error -y -ss "$s" -i "$src" -t "$d" -threads 2 \
    -vf "fps=30,$look,crop=$crop,scale=1080:1920:flags=lanczos,unsharp=5:5:0.45:5:5:0,$grade,format=yuv420p" \
    -af "aresample=48000,afade=t=in:d=0.008,afade=t=out:st=$fo:d=0.008" \
    -c:v libx264 -preset slow -crf 14 -colorspace bt709 -color_trc bt709 -color_primaries bt709 -c:a pcm_s16le "$f"
  echo "file '$f'" >> "$list"; n=$((n+1))
done
ffmpeg -v error -y -f concat -safe 0 -i "$list" -c copy "$out"
rm -rf "$tmp"
ffprobe -v error -show_entries stream=codec_type,duration -of csv=p=0 "$out" | tr "\n" " "; echo
