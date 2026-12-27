#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
dir=$(mktemp -d)
echo "RTL render directory $dir"
verilator --binary --timing -j 5 -Wno-fatal -Wno-WIDTH --top-module shots --Mdir "$dir/obj" -Irtl rtl/*.v tests/shots.v
cp assets/*.mem "$dir"
python3 tests/route.py > "$dir/path.txt"
(cd "$dir" && obj/Vshots)
mkdir -p preview
python3 - "$dir" <<'PY'
from PIL import Image
from pathlib import Path
import sys
for p in Path(sys.argv[1]).glob('*.rgb'):
    d=p.read_bytes()
    assert len(d)==320*240*3
    im=Image.frombytes('RGB',(320,240),d)
    assert len(im.getcolors(4096))>=30
    im.resize((640,480),Image.Resampling.NEAREST).save('preview/'+p.stem+'.png')
PY
