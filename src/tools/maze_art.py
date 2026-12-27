import paint as a
from paint import *
from collections import deque
from levels import grid
start(300)
def g(i,j):
 if 0<=i<19 and 0<=j<13:return grid[j][i]
 return ' '
def xy(i,j):return 8+i*16,29+j*16
def center(i,j):return 16+i*16,37+j*16
def find(s):return [(i,j) for j in range(13) for i in range(19) if g(i,j)==s]
r(0,0,320,240,'0a2935')
for i in range(550):
 x,y=rand(0,319),rand(0,239)
 r(x,y,rand(2,10),1,pick(['0e4b49','1b674f','113943','104251','358475']))
def cut(x,y,w,h,col,n=2):
 poly([(x+n,y),(x+w-1-n,y),(x+w-1,y+n),(x+w-1,y+h-1-n),(x+w-1-n,y+h-1),(x+n,y+h-1),(x,y+h-1-n),(x,y+n)],col)
for j in range(13):
 for i in range(19):
  x,y=xy(i,j)
  r(x,y,16,16,'a67a53')
  base=pick(['eac384','e5bb7c','efc984','e8c385','edc582','dfba7d'])
  if g(i,j)=='#':continue
  cut(x,y,16,16,'c69a68',1)
  cut(x,y,15,15,base,1)
  line([(x+1,y+12),(x+1,y+1),(x+13,y+1)],'f4d998')
  for k in range(4):
   sx,sy=rand(2,12),rand(2,12)
   r(x+sx,y+sy,rand(1,2),1,pick(['d9b177','ebc589','f7d98f']))
  if rand(0,6)==0:
   line([(x+7,y),(x+5,y+2),(x+6,y+4),(x+4,y+6)],'c39d6b')
  if g(i,j-1)=='#':
   r(x,y,16,3,'ac8053');r(x,y,16,1,'8c624b')
  if g(i-1,j)=='#':
   r(x,y,2,16,'bb925c')
  if g(i+1,j)=='#':r(x+15,y,1,16,'bc915e')
  if g(i,j-1)!='#' and g(i-1,j-1)=='#':r(x,y,2,3,'bf8d60')
  if g(i,j-1)=='#' and rand(0,4)==0:
   for k in range(3):
    sx=x+rand(1,13);line([(sx,y+3),(sx+rand(-2,2),y+rand(1,4))],'678239')
def leaves(x,y,n):
 for q in range(n):
  xx=x+rand(-4,4);yy=y+rand(-2,1)
  c=pick(['26764a','62b540','35813a','449b3f'])
  circ(xx,yy,rand(1,3),'175d38',rand(1,2))
  r(xx-1,yy-1,3,2,c);put(xx-1,yy-1,pick(['94d64a','bada5c','5ea949']))
def wall(x,y,i,j):
 cut(x,y-3,16,19,'0e343b',2)
 cut(x,y-2,15,17,'185052',2)
 r(x+3,y+11,2,4,'286956');r(x+11,y+9,3,6,'123f49')
 cut(x,y-4,16,16,'153e47',2)
 cut(x,y-4,15,15,'548471',2)
 cut(x+1,y-4,14,13,pick(['467e68','41776b','34736a','4e886c']),1)
 line([(x+1,y+7),(x+1,y-2),(x+2,y-3),(x+12,y-3)],'89ae75')
 r(x+4,y-3,5,1,'aec381')
 line([(x+12,y+9),(x+14,y+7),(x+14,y)],'28605d')
 for k in range(4):
  r(x+rand(2,12),y+rand(-2,7),rand(1,2),1,pick(['578e72','367765','629876','2c7062']))
 if rand(1,4)==1:
  line([(x+3,y-3),(x+6,y),(x+4,y+2),(x+4,y+4)],'295961')
 if (i in [0,18] or j in [0,12]) and (i+j)%4==0:
  cut(x+2,y-3,12,12,'193e48')
  cut(x+3,y-3,10,10,'6f9581')
  line([(x+7,y-2),(x+11,y+2),(x+7,y+6),(x+3,y+2),(x+7,y-2)],'275853')
  circ(x+7,y+2,1,'cee16c')
 elif rand(0,3)==0:
  k=rand(4,11)
  leaves(x+k,y-2,rand(4,8))
  if rand(0,1)==0:
   ly=rand(3,12)
   r(x+k,y,1,ly,'a1c64e')
   for b in range(0,ly,3):r(x+k+pick([-1,1]),y+b,2,2,'61a644')
for j in range(13):
 for i in range(19):
  if g(i,j)=='#':wall(*xy(i,j),i,j)
def frond(x,y,scale):
 for step in range(10):
  t=step*.628+u(-.21,.21);l=rand(6,13)*scale
  ex,ey=round(x+l*cos(t)),round(y+l*sin(t))
  mx=x+cos(t)*l*.55;my=y+sin(t)*l*.55
  poly([(x,y),(mx-3*sin(t),my+3*cos(t)),(ex,ey),(mx+3*sin(t),my-3*cos(t))],'115541')
  poly([(x,y),(mx-3*sin(t),my+3*cos(t)),(ex,ey)],pick(['248952','398949','4d9b3c']))
  line([(x,y),(mx,my),(ex,ey)],pick(['60ac4f','5cb753','358e53']))
for j in range(26,241,18):
 for x in [2,318]:frond(x,j,1)
for i in range(0,320,15):
 frond(i,237,u(.6,1.1))
 if i<28 or i>298:frond(i,31,.75)
def jewel(x,y,k=1):
 def p(points,c):poly([(x+dx*k,y+dy*k) for dx,dy in points],c)
 p([(-6,-2),(-3,-7),(3,-7),(6,-2),(0,7)],'063753')
 p([(-5,-2),(-2,-6),(2,-6),(5,-2),(0,5)],'009bcb')
 p([(-5,-2),(-2,-6),(1,-6),(-2,-2),(0,5)],'34fade')
 p([(5,-2),(2,-6),(-1,-6),(2,-2)],'81f8fa')
 p([(-2,-2),(0,-6),(2,-2),(0,5)],'bff')
 p([(0,5),(2,-2),(5,-2)],'0074c4')
 line([(x-4*k,y-2*k),(x+4*k,y-2*k)],'dff')
for i,j in find('o'):
 x,y=center(i,j)
 circ(x,y,7,'8d5f49',6);circ(x,y,6,'332538',5);circ(x,y-1,5,'110f24',4)
 line([(x-4,y+4),(x-2,y+5),(x+3,y+5)],'f8da96')
 for xx in [-3,0,3]:poly([(x+xx-1,y+3),(x+xx,y-1+abs(xx)//2),(x+xx+1,y+3)],'9592ac')
for i,j in [(2,4),(12,4),(16,8),(6,6),(12,10),(2,8),(8,2),(12,0),(7,12),(16,4)]:
 if g(i,j)!="#":continue
 x,y=center(i,j)
 cut(x-4,y-6,9,9,'1a4445',1);r(x-1,y-2,3,7,'683c2c');r(x-3,y-1,7,2,'ed9151')
 glow(x,y-6,21,'ffad35',.75)
 poly([(x-3,y-4),(x-3,y-7),(x-1,y-9),(x,y-13),(x+3,y-7),(x+3,y-4),(x+1,y-2),(x-1,y-2)],'fc4f1b')
 poly([(x-2,y-5),(x,y-9),(x+2,y-5),(x+1,y-3),(x-1,y-3)],'fff57c');put(x,y-5,'fff')
x,y=center(17,1)
glow(x,y-2,24,'ffc645',.86)
for dx in [-7,7]:
 r(x+dx-1,y-8,3,14,'67453a');r(x+dx-1,y-7,2,12,'d68529');r(x+dx-2,y+4,5,3,'ffda64')
circ(x,y-3,7,'532342',10);circ(x,y-3,6,'ffb32b',9);circ(x,y-3,5,'842788',8)
ring(x,y-3,4,'c765f3',6);circ(x,y-3,2,'fda8ff',4);spark(x,y-4,'fff',2)
line([(x-9,y-7),(x,y-15),(x+9,y-7)],'97562f',3);line([(x-9,y-8),(x,y-16),(x+9,y-8)],'ffdd5e',2)
r(x-6,y+5,13,2,'fcb339');r(x-4,y+5,8,1,'fff7af')
for i in range(8):put(x+rand(-10,10),y+rand(-14,3),'ff7')
r(0,0,320,24,'0c232a')
r(0,22,320,1,'bd843f');r(0,23,320,1,'f4d576')
for i in (7,101,168,233,312):poly([(i,22),(i+2,20),(i+4,22),(i+2,24)],'ffdc84')
jewel(125,11)
ring(183,11,5,'ffd461');r(182,4,3,2,'fd5');line([(183,8),(183,11),(185,12)],'fff')
def ball(x,y):
 circ(x+1,y+3,7,'916549',5)
 circ(x,y-1,7,'143a4e')
 for i in range(-6,7):
  for j in range(-6,7):
   if i*i+j*j>36:continue
   z=sqrt(36-i*i-j*j)
   s=(-.4*i-.74*j+.25*z)/6
   c=inp([(-1,'7cb6bb'),(-.53,'32557e'),(-.16,'447cb2'),(.05,'34547f'),(.22,'90c4dd'),(.53,'e1f3ef'),(.87,'fcffff')],s)
   if i*i+j*j>=29:c='b7ebee'
   put(x+i,y-1+j,c)
 glow(x-3,y-4,4,'fff',.94);spark(x-3,y-5,'fff',2)
