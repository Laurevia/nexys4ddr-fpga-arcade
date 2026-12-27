#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
python3 tests/pins.py
python3 tests/check_files.py
cp assets/*.mem "$work"
python3 tests/route.py > "$work/path.txt"
function simulate_arcade() {
    local top=$1 file=$2 match=$3
    iverilog -g2005 -Irtl -s "$top" -o "$work/$top" rtl/*.v "tests/$file.v"
    (cd "$work" && vvp "$top") | tee "$work/$top.log"
    grep -q "$match" "$work/$top.log"
}
simulate_arcade smoke smoke ARCADE_SMOKE_PASS
simulate_arcade accel_sim sensor ADXL362_SPI_PASS
simulate_arcade spi_to_maze through_sensor SPI_TO_MAZE_PASS
simulate_arcade full full FULL_GAME_PASS
simulate_arcade actions actions CUE_DELAY_PASS
simulate_arcade tilt_run tilt TILT_PLAY_PASS
simulate_arcade alignment align ALIGN_PASS
simulate_arcade video_test video VGA_SYNC_PASS
echo ARCADE_ALL_PASS
