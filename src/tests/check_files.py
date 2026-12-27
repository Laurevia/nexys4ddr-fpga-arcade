"""Check ROM extents, game/graphics agreement and relocatable source paths."""
import sys,re
from pathlib import Path
import xml.etree.ElementTree as ET
base=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(base/'tools'))
from levels import levels,find
def load(name,count,bits):
    values=[int(x,16) for x in (base/'assets'/(name+'.mem')).read_text().split()]
    assert len(values)==count and max(values)<(1<<bits) and min(values)>=0,name
    return values
planes=sum([load('scene'+str(i),16384,36) for i in range(5)],[])
palette=load('scenepal',384,12)
assert not any(planes[76800:])
for n in range(6):
    picture=[palette[64*n+((p>>(6*n))&63)] for p in planes[:76800]]
    # Quantization can leave palette entries unused. Require populated, nonblank scenes.
    used={(p>>(6*n))&63 for p in planes[:76800]}
    assert used==set(range(64))-({27,49} if n==1 else set()),n
    assert len(set(picture))==[34,49,18,37,41,40][n],n
    print("Scene",n,"unique RGB444 background colors",len(set(picture)))
print('SCENES_PASS 6 x 320x240, 5 banks, RGB444')
atlas=sum([load('tiles'+str(i),16384,8) for i in range(4)],[])
load('spritepal',256,12)
end=0
for line in (base/'rtl/atlas.vh').read_text().splitlines():
    name,start,width,height=re.search(r"(\w+) = 16'd(\d+); // (\d+) x (\d+)",line).groups()
    assert int(start)==end
    end+=int(width)*int(height)
    assert any(atlas[int(start):end]) and end<=65536,name
assert not any(atlas[end:])
print('SPRITES_PASS',end,'active addresses')
walls=load('wall',48,19)
pits=load('pit',48,19)
locations=load('points',24,9)
for idx,g in enumerate(levels):
    for j,row in enumerate(g):
        for i,c in enumerate(row):
            assert ((walls[16*idx+j]>>i)&1)==(c=='#')
            assert ((pits[16*idx+j]>>i)&1)==(c=='o')
    assert [y*32+x for x,y in find(g,'B')+find(g,'G')]==locations[idx*8:idx*8+6]
load('digits',224,8)
load('paving',256,8)
lift=load('jump',64,6)
assert lift[0]==lift[44]==0 and lift[22]==45
depth=load('depth',256,7)
assert depth==sorted(depth,reverse=True)
print('MAPS_PASS 3 levels, all obstacle, spawn and item coordinates agree')
if len(sys.argv)>1:
    xpr=Path(sys.argv[1]).resolve()
    files=[Path(n.attrib['Path'].replace('$PPRDIR',str(xpr.parent))).resolve() for n in ET.parse(xpr).findall('.//File')]
    for name in list((base/'rtl').glob('*.v*'))+list((base/'assets').glob('*.mem'))+[base/'arcade.xdc',base/'synth_pre.tcl',base/'tests/smoke.v']:
        p=xpr.parent.parent/name.relative_to(base)
        assert p in files and p.read_bytes()==name.read_bytes(),name
    print('PROJECT_SOURCES_PASS',len(files),'source files referenced in XPR')
