#!/usr/bin/env bash
# bash tools/b3_build.sh jN SRC  -> cut (segs.txt), face track, parts.py from spec.py, HyperFrames comp + lint
set -e
cd /home/user/-
bash tools/cut_edit2.sh "$2" jobs/$1/build/edit.mov "$(tr '\n' ' ' < jobs/$1/build/segs.txt)"
python3 tools/face_track.py jobs/$1/build/edit.mov jobs/$1/build/face.json
python3 tools/b3_parts.py jobs/$1
python3 tools/make_comp.py jobs/$1 | tail -2
