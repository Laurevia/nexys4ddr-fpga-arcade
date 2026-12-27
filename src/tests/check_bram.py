"""Verify 16K x 2 background and sprite slices against the Vivado 2019.2 checkpoint."""
from pathlib import Path
from zipfile import ZipFile
import re,sys
base=Path(__file__).resolve().parents[1]
with ZipFile(sys.argv[1]) as z:
    netlist=z.read('arcade_top.edf')
blocks={}
for m in re.finditer(rb'\(instance (bank|tile)(\d)_reg_(\d+) .*?cellref RAMB36E1 ',netlist):
    kind=m[1].decode()
    group,part=map(int,(m[2],m[3]))
    block=netlist[m.start():m.start()+22000].split(b'(instance ',2)[1]
    init={int(name,16):int(blob,16) for name,blob in re.findall(rb'INIT_([0-9A-F]{2}) \(string "256.h([0-9A-F]{64})"',block)}
    assert len(init)==128,(kind,group,part,len(init))
    blocks[kind,group,part]=b''.join(init[i].to_bytes(32,'little') for i in range(128))
assert len(blocks)==106,len(blocks)
for kind,file,groups,parts in [('bank','scene',5,18),('tile','tiles',4,4)]:
    for group in range(groups):
        words=[int(line,16) for line in (base/'assets'/f'{file}{group}.mem').read_text().splitlines()]
        assert len(words)==16384
        for part in range(parts):
            bits=bytearray(4096)
            for i,word in enumerate(words):
                bits[i//4]|=((word>>(2*part))&3)<<(2*(i%4))
            assert bits==blocks[kind,group,part],(kind,group,part)
        print('BRAM_BANK_PASS',kind,group,parts,'RAMB36E1 blocks verified')
print('GRAPHICS_INIT_PASS 106 RAMB36E1, 3473408 bits compared')
