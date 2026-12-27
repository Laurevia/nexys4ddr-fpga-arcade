from PIL import Image,ImageDraw,ImageFont,ImageFilter
import random,math,os
from math import cos,sin,pi,sqrt
from functools import lru_cache
from pathlib import Path
F=Path('/mnt/c/Windows/Fonts')
def rgb(s):
 if isinstance(s,str):
  s=s.lstrip('#')
  if len(s)==3:s=''.join(i*2 for i in s)
  return tuple(bytes.fromhex(s))
 return s
def mix(a,b,t):
 t=max(0,min(1,t))
 return tuple(round(i+(j-i)*t) for i,j in zip(rgb(a),rgb(b)))
def inp(stops,t):
 if t<=stops[0][0]:return rgb(stops[0][1])
 for (s,a),(e,b) in zip(stops,stops[1:]):
  if t<=e:return mix(a,b,(t-s)/(e-s))
 return rgb(stops[-1][1])
def pts(args):return [(round(x),round(y)) for x,y in args]
def surface(v):
 global im,d
 im=v;d=ImageDraw.Draw(v)
def start(seed,sz=(320,240)):
 random.seed(seed);surface(Image.new('RGB',sz))
def put(x,y,c):d.point((round(x),round(y)),fill=rgb(c))
def r(x,y,w,h,c):
 if w<=0 or h<=0:return
 d.rectangle((round(x),round(y),round(x+w-1),round(y+h-1)),fill=rgb(c))
def line(p,c,w=1): d.line(pts(p),fill=rgb(c),width=w)
def poly(p,c):d.polygon(pts(p),fill=rgb(c))
def circ(x,y,a,c,b=None):
 if b is None:b=a
 d.ellipse((round(x-a),round(y-b),round(x+a),round(y+b)),fill=rgb(c))
def ring(x,y,a,c,b=None,t=1):
 if b is None:b=a
 d.ellipse((round(x-a),round(y-b),round(x+a),round(y+b)),outline=rgb(c),width=t)
def glow(x,y,radius,col,k=1):
 px=im.load()
 for j in range(max(0,int(y-radius)),min(int(y+radius)+1,im.height)):
  for i in range(max(0,int(x-radius)),min(int(x+radius)+1,im.width)):
   t=1-math.hypot(i-x,j-y)/radius
   if t>0:px[i,j]=mix(px[i,j],col,k*t*t)
def scale():surface(im.resize((640,480),Image.Resampling.NEAREST))
@lru_cache(None)
def font(ft,n):
 return ImageFont.truetype(str(F/{'cn':'msyhbd.ttc','num':'verdanaz.ttf','dig':'verdanab.ttf','tall':'impact.ttf','mono':'consolab.ttf','reg':'msyh.ttc','ital':'arialbi.ttf'}[ft]),n)
def label(x,y,st,n=16,c='fff',ft='cn',anchor='lm',stroke=0,edge='112'):
 f=font(ft,n)
 l,t,rr,b=d.textbbox((0,0),st,font=f)
 x=x-(l if anchor[0]=='l' else rr if anchor[0]=='r' else (l+rr)/2)
 y=y-(t if anchor[1]=='t' else b if anchor[1]=='b' else (t+b)/2)
 d.text((round(x),round(y)),st,font=f,fill=rgb(c),stroke_width=stroke,stroke_fill=rgb(edge))
def export(name):
 assert im.size==(640,480)
 quant=im.point([round(v/17)*17 for v in range(256)]*3)
 quant.save(name+'.png',optimize=True)
 print(name,len(quant.getcolors(1<<14)))
def spark(x,y,c,s=2):
 line([(x,y-s),(x,y+s)],c);line([(x-s,y),(x+s,y)],c);put(x,y,'fff')
def sl(x,y,w,h,col,b=6):
 poly([(x+b,y),(x+w,y),(x+w-b,y+h),(x,y+h)],col)
rand=random.randint
pick=random.choice
u=random.uniform
