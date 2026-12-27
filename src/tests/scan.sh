#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
dir=$(mktemp -d)
verilator --binary --timing -j 3 -Wno-fatal -Wno-WIDTH --top-module scan_capture --Mdir "$dir/obj" -Irtl rtl/*.v tests/scan.v
cp assets/*.mem "$dir"
(cd "$dir" && obj/Vscan_capture)
python3 - "$dir" <<'PY'
from PIL import Image
from pathlib import Path
import sys
for n in ('00','01','02','03','16'):
    expected=Image.open(f'preview/{n}.png').convert('RGB')
    actual=(Path(sys.argv[1])/f'{n}.rgb').read_bytes()
    assert len(actual)==640*480*3
    assert expected.tobytes()==actual,n
    print('SCAN_RGB_PASS',n,640*480,'pixels, blanking, HSync, VSync')
PY
