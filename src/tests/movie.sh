#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
echo "Video simulation in $work"
verilator --cc --exe --build -O3 -j 3 -Wno-fatal -Wno-WIDTH --top-module arcade_core --Mdir "$work/obj" -Irtl rtl/*.v "$PWD/tests/movie.cpp"
cp assets/*.mem "$work"
python3 tests/route.py > "$work/path.txt"
mkdir -p preview
(cd "$work"; obj/Varcade_core <path.txt) | "${FFMPEG:-ffmpeg}" -hide_banner -loglevel warning -f rawvideo -pixel_format rgb24 -video_size 320x240 -framerate 20 -i - -vf "scale=640:480:flags=neighbor,format=yuv420p" -an -c:v libx264 -preset fast -threads 2 -crf 15 -movflags +faststart -y preview/arcade_demo.mp4
