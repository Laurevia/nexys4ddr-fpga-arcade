"""Pack six background planes, shared sprite ROM and runner lookup tables."""
from pathlib import Path
from PIL import Image
import paint as a
from paint import label,r,line,poly,sl,put,glow
root=Path(__file__).resolve().parents[1]
out=root/'assets'
out.mkdir(exist_ok=True)
def mem(name,data,n):
    (out/(name+'.mem')).write_text(''.join(f'{i:0{n}x}\n' for i in data))
def pack(c):
    u,v,w=c
    return round(u/17)*256+round(v/17)*16+round(w/17)
def index(im,n):
    pic=im.quantize(n,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE)
    p=pic.getpalette()+[0]*768
    return pic.tobytes(),[pack(p[i:i+3]) for i in range(0,n*3,3)]
def menu():
    a.start(91)
    for y in range(240):
        r(0,y,320,1,a.inp([(0,'090d25'),(86,'27325a'),(152,'101435'),(223,'171630'),(240,'090d24')],y))
    glow(72,15,104,'3f48ab',.72)
    glow(257,63,130,'983a78',.49)
    for _ in range(190):put(a.rand(0,319),a.rand(0,239),a.pick(['556','68b','e8b','99e']))
    for x in range(-400,800,62):
        line([(160,148),(x,240)],'303056')
    for y in [166,172,180,191,206,227]:r(0,y,320,1,'383358')
    for i,(txt,sub,col) in enumerate([('云桥疾行','跑酷  /  无尽','f86'),('星际防线','射击  /  3 关','5ef'),('重力秘境','体感  /  3 关','6fb')]):
        x=9+i*105
        r(x,51,92,138,'0a1027')
        card=Image.open(root/f'tools/cards/{i}.png')
        a.im.paste(card,(x+1,52))
        r(x+1,151,90,2,col)
        sl(x+1,52,23,13,col,4)
        label(x+10,58,'0'+str(i+1),9,'112','num','mm')
        label(x+46,164,txt,13,'fee','cn','mm')
        label(x+46,179,sub,9,col,'cn','mm')
    label(9,22,'像素街机厅',22,'fff','cn','lm',1,'112')
    for j in range(3):sl(126+j*8,14,9,17,['f76','fc7','6ff'][j],5)
    label(310,18,'NEXYS  /  04',13,'8ff','num','rm')
    label(310,34,'选择游戏',10,'def','cn','rm')
    r(0,217,320,23,'090f24')
    label(160,205,'左右选择      中键开始      复位返回',11,'fff','cn','mm')
    label(21,228,'体感',9,'cff')
    label(306,228,'SW0  仅按键      SW15  暂停',9,'acf','cn','rm')
    return a.im.copy()
import runner_art as run
run.card().save(root/'tools/cards/0.png')
frames=[menu()]
run.landscape();run.hud()
frames.append(a.im.copy())
planes=[];pals=[]
for im in frames:
    pix,pal=index(im,64);planes.append(pix);pals+=pal
def fixed(im):
    return [pack(c) for c in zip(*[iter(im.getpalette())]*3)]
# Keep the four other scene planes and their original RGB444 index order.
for i in range(2,6):
    im=Image.open(root/f'tools/scene{i}.png')
    planes.append(im.tobytes());pals+=fixed(im)[:64]
words=[sum(v<<(6*j) for j,v in enumerate(px)) for px in zip(*planes)]
words.extend([0]*(5*16384-len(words)))
for i in range(5): mem('scene'+str(i),words[16384*i:16384*(i+1)],9)
mem('scenepal',pals,3)
shared=Image.open(root/'tools/shared.png')
palette=fixed(shared)
from functools import lru_cache
@lru_cache(None)
def closest(c):
    if c==(0,0,0):return 0
    return min(range(1,256),key=lambda j:sum((v-17*((palette[j]>>b)&15))**2 for v,b in zip(c,[8,4,0])))
data=[];defs=[]
def add(n,im):
    w,h=im.size
    defs.append(f"localparam [15:0] {n} = 16'd{len(data)}; // {w} x {h}")
    data.extend(map(closest,im.get_flattened_data() if hasattr(im,'get_flattened_data') else im.getdata()))
def tag(n,t,c,w=48):
    a.start(54,(w,16))
    r(0,0,w,16,'123');r(0,14,w,2,c)
    label(w//2,7,t,10,c,'cn','mm')
    add(n,a.im)
for i in range(6):add('POSE'+str(i),run.player(i))
for n,t,c in [('H_JUMP','↑ 跳跃','fa4'),('H_DUCK','↓ 滑行','6ff'),('H_LEFT','← 左转','ffd'),('H_RIGHT','右转 →','ffd')]:tag(n,t,c)
assert len(data)==10752
for n,w,h in [('BOSS',160,48),('SHIP',64,64),('DRONE',32,24),('BOOM',48,48),('BALL',16,16),('GEM',16,16),('HEART',16,16),('PAUSE',192,54),('WIN',192,54),('LOSE',192,54)]:
    defs.append(f"localparam [15:0] {n} = 16'd{len(data)}; // {w} x {h}")
    j=len(data)-10752
    data.extend(shared.tobytes()[j:j+w*h])
tag('H_LANE','换道','ffb')
tag('H_GO','已转向','6ff')
tag('ALIGN_F','压低 VGA 端按中键','fd7',128)
tag('ALIGN_R','压低右边按中键','fd7',128)
tag('ALIGN_OK','校准成功  请放平','6ff',128)
print('atlas bytes used',len(data))
assert len(data)<=65536
data.extend([0]*(65536-len(data)))
(root/'rtl/atlas.vh').write_text('\n'.join(defs)+'\n')
for i in range(4):mem('tiles'+str(i),data[16384*i:16384*(i+1)],2)
mem('spritepal',palette,3)
mem('depth',[round(120*52/(52+i)) for i in range(256)],2)
mem('paving',[round(52*120*4/max(d,1))%256 for d in range(256)],2)
mem('jump',[round(max(0,4*45*j*(44-j)/(44**2))) for j in range(64)],2)
