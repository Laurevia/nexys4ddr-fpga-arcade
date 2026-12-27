"""Cloud ridge artwork and courier poses, native 320x240 pixel art."""
import paint as a
from paint import r,line,poly,circ,label,spark,put
from PIL import Image
def shrine(x,y,s):
 def pt(u,v):return (x+u*s,y+v*s)
 def shape(p,c):poly([pt(*v) for v in p],c)
 for t in range(3):
  j=t*12
  w=20-3*t
  shape([(-w+6,-j),(w-6,-j),(w-7,-j-12),(-w+7,-j-12)],'713344')
  for u in range(5-w,w-4,5):
   line([pt(u,-j-2),pt(u,-j-8)],'ffb759',max(1,int(2*s)))
  shape([(-w,-j-14),(-w+4,-j-12),(0,-j-21),(w-4,-j-12),(w,-j-14),(w-3,-j-8),(-w+3,-j-8)],'273249')
  line([pt(-w,-j-14),pt(-w+5,-j-12),pt(0,-j-21),pt(w-5,-j-12),pt(w,-j-14)],'fd9')
  line([pt(3-w,-j-8),pt(w-3,-j-8)],'c35342')
 line([pt(0,-45),pt(0,-52)],'31354f',max(1,int(s)))
def landscape():
 a.start(214)
 for y in range(240):
  r(0,y,320,1,a.inp([(0,'6f5ba8'),(36,'eb7376'),(80,'ffcb80'),(121,'fce5bb'),(166,'f4a887'),(239,'6d567f')],y))
 a.glow(159,65,80,'ffeb9e',.8)
 circ(160,64,31,'ffedac');circ(160,64,26,'fffae0')
 for i in range(30):
  x=a.rand(0,318);y=a.rand(24,90)
  r(x,y,a.rand(4,45),1,'ffd696' if y>45 else 'fa9')
 for x,y in [(126,47),(115,43),(122,39),(198,56),(203,49),(217,48)]:
  line([(x-3,y-1),(x,y+1),(x+2,y-1)],'934354')
 for n in range(2):
  col=['d87c77','985875'][n]
  for x in range(-10,345,17):
   y=a.rand(51,87)+n*18+(14 if 120<x<199 else 0)
   poly([(x-15,109+n*24),(x-6,y+8),(x,y),(x+6,y+3),(x+9,y+21),(x+21,110+n*24)],col)
   line([(x+1,y+1),(x+6,y+4),(x+10,y+21)],'f9a' if not n else 'ec9576')
 for x,y,s in [(99,85,.43),(213,87,.58),(37,108,1.35),(286,98,1.05)]:
  w=int(s*29)
  poly([(x-w,y),(x+w,y),(x+w-5,y+19),(x+w//2,y+27),(x+w//2,y+44),(x-3,y+78),(x-w+6,y+21)],'413456')
  for i in range(w//2):
   u=a.rand(x-w+3,x+w-3)
   r(u,y+3,2,a.rand(6,33),a.pick(['684469','864659','4c3a63']))
  shrine(x,y,s)
  for i in range(35):
   u=a.rand(-w,w)
   circ(x+u,y+a.rand(-2,4),a.rand(1,4),a.pick(['2d4054','136367','157c74','419f78']))
  line([(x-w,y+6),(x+w,y+6)],'1c4d59',2)
 for i in range(105):
  x=a.rand(-15,335);y=a.rand(120,250)
  w=a.rand(6,32)
  circ(x,y,w,a.inp([(120,'ffedc3'),(191,'ffbb94'),(250,'bb7492')],y),w//3)
  circ(x,y+3,w,a.inp([(120,'ffd19a'),(191,'ed9399'),(250,'885881')],y),w//3)
 for side in [0,1]:
  for i in range(40):
   x=a.rand(0,27);y=73-x//2+a.rand(-15,13);x=319-x if side else x
   circ(x,y,a.rand(3,10),a.pick(['592743','813047','c74242','ef6541','ff954c']))
 # Horizon and sandstone bridge base. Tile joints and rails move in hardware.
 poly([(148,88),(172,88),(303,239),(17,239)],'623343')
 poly([(148,88),(172,88),(281,239),(39,239)],'b86753')
 for y in range(90,240):
  half=(y-80)*3//4
  r(160-half,y,2*half+1,1,a.inp([(90,'ffca81'),(132,'e9a371'),(240,'a35147')],y))
  for n in range(3):put(a.rand(160-half,160+half),y,'e49768')
 for n in [-1,1]:
  for k,c in [(40,'ffe5a2'),(41,'b5684e'),(119,'ffe7a8'),(121,'bb4542'),(129,'fd7')]:
   line([(160+n*k*10//160,90),(160+n*k,239)],c,1 if k<100 else 3)
 return a.im.copy()
def hud():
 r(0,0,320,22,'141934');r(0,21,320,1,'ec915e')
 label(6,10,'路程',10,'fca')
 label(74,11,'米',9,'fff')
 label(160,10,'云 桥 疾 行',13,'fff0b8','cn','mm')
 for x in (101,218):
  poly([(x-4,11),(x,7),(x+4,11),(x,15)],'f85')
 label(235,10,'金印',10,'fd7')
 r(0,219,320,21,'1d1c36');r(0,219,320,1,'ec915e')
 label(6,229,'左右换道',9,'ffe7b0');label(314,229,'上跳  下滑',9,'bff','cn','rm')
def player(k):
 # Rear view, ponytail, travel pack, two-part running legs and streaming sash.
 a.start(7,(32,40));s=k==5;j=k==4
 bob=1 if k in (1,3) else 0
 if s: bob=13
 x=17;y=10+bob
 def leg(u,v,b,w):
  p=[(x+u,y+16),(x+b,y+v),(x+w[0],y+w[1])]
  line(p,'212039',6);line(p,'245475',4)
  a1,a2=p[-1]; r(a1-3,a2-2,7,5,'222039');r(a1-2,a2-1,5,2,'ffb248')
  r(a1-2,a2+1,5,1,'ffd')
 if s:
  leg(-4,12,-7,(-11,13));leg(4,11,8,(10,14))
 elif j:
  leg(-3,16,-9,(-8,20));leg(3,22,6,(7,24))
 else:
  poses=[(22,-5,-6,26),(20,-2,-2,24),(20,-4,-6,20),(21,-7,-7,22)]
  for n in (-1,1):
   h,b,e,l=poses[(k+(2 if n==1 else 0))%4]
   leg(n*3,h,-n*b,(-n*e,l))
 for n in (-1,1):
  v=0 if j else 12+(n*2 if k<2 else -n*2)
  if s:v=13
  p=[(x+n*4,y+5),(x+n*9,y+8),(x+n*(12 if j else 10),y+v)]
  line(p,'211c38',6);line(p,'089ca0',4)
  u,v0=p[-1];circ(u,v0,2,'ffb554');r(u-1,v0,3,2,'f85')
 poly([(x-6,y+3),(x+6,y+3),(x+8,y+17),(x,y+20),(x-8,y+17)],'12203b')
 r(x-5,y+4,11,12,'0ba');r(x-6,y+12,13,3,'057')
 r(x-6,y+15,13,2,'fc5');r(x-4,y+6,9,8,'123');r(x-3,y+7,7,6,'358')
 spark(x,y+10,'ffd75d',2)
 circ(x,y-3,7,'211936',7);circ(x-1,y-4,6,'323152',5)
 r(x-4,y-9,6,2,'556');r(x+4,y-6,2,5,'735')
 r(x-8,y-4,16,2,'ffac3b');r(x-9,y-5,4,4,'fb4')
 r(x-7,y+2,14,4,'e34');r(x-6,y+2,12,2,'f74')
 flap=(k%3)*2
 poly([(x-4,y+2),(x-11,y+4),(0,y+flap+1),(3,y+flap+5),(0,y+flap+8),(x-11,y+9),(x-4,y+6)],'e34')
 line([(x-5,y+3),(x-11,y+5),(2,y+flap+2)],'fa3',2)
 return a.im.copy()
def card():
 bg=landscape().crop((86,30,234,194)).resize((90,99),Image.Resampling.NEAREST)
 a.surface(bg)
 for y in [45,52,66,91]:
  w=(y-30)*3//4
  line([(45-w,y),(45+w,y)],'764')
 for x,y in [(38,48),(33,57),(28,69),(22,85)]:
  circ(x,y,4,'e93');circ(x,y,3,'fd4');r(x-1,y-1,3,3,'a52');put(x-1,y-2,'fff')
 man=player(2).resize((34,43),Image.Resampling.NEAREST)
 bg.paste(man,(36,52),man.convert('L').point(lambda v:255 if v else 0))
 return bg
