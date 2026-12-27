"""Verify package pins against the Nexys 4 DDR reference and optionally Vivado."""
from pathlib import Path
import re,sys
root=Path(__file__).resolve().parents[1]
master=(root/'tests/board/Nexys-4-DDR-Master.xdc').read_text()
reference={name:(pin,std) for pin,std,name in re.findall(
    r'PACKAGE_PIN\s+(\w+)\s+IOSTANDARD\s+(\w+).*?get_ports \{ (\S+) \}',master)}
ports={}
for line in (root/'arcade.xdc').read_text().splitlines():
    m=re.fullmatch(r'set_property PACKAGE_PIN (\w+) \[get_ports (.+)\]',line)
    if not m: continue
    pin,name=m.groups()
    name=name.strip('{}')
    assert name not in ports and pin not in ports.values(),(name,pin)
    ports[name]=pin
    orig=re.sub(r'^(SW|LED)(\d+)$',r'\1[\2]',name)
    assert reference.get(orig)==(pin,'LVCMOS33'), (orig,reference.get(orig),pin)
assert len(ports)==43
print('BOARD_PINS_PASS',len(ports))
if len(sys.argv)>1:
    pads={}
    for line in Path(sys.argv[1]).read_text(errors='replace').splitlines():
        row=[field.strip() for field in line.split('|')]
        if len(row)>6 and row[2] in ports:
            assert row[6]=='LVCMOS33' and 'FIXED' in row,row
            pads[row[2]]=row[1]
    assert ports==pads,ports.items()^pads.items()
    print('PLACED_PINS_PASS',len(pads))
