#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
echo "Board simulation in $work"
verilator --binary --timing -j 3 -Wno-fatal -Wno-WIDTH --top-module panel_sim --Mdir "$work/obj" -Irtl rtl/*.v tests/panel.v
cp assets/*.mem "$work/"
(cd "$work" && obj/Vpanel_sim)
