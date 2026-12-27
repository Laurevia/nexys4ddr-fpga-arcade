import paint as a
from paint import *
start(92)
@lru_cache(None)
def lattice(x,y):return u(-1,1)
def noise(x,y,k):
 x/=k;y/=k;i=math.floor(x);j=math.floor(y);p=x-i;q=y-j;p=p*p*(3-2*p);q=q*q*(3-2*q)
 return (lattice(i,j)*(1-p)+lattice(i+1,j)*p)*(1-q)+(lattice(i,j+1)*(1-p)+lattice(i+1,j+1)*p)*q
def cloud(x,y):return noise(x,y,35)*.42+noise(x,y,16)*.28+noise(x,y,7)*.21+noise(x,y,3)*.12+noise(x,y,1.5)*.05
px=a.im.load()
for y in range(240):
 for x in range(320):
  dd=abs(x*.53+y-170+18*sin(y*.056))
  f=cloud(x,y)*.8+.76*math.exp(-dd*.021)
  col=inp([(-.5,'050a1c'),(.14,'0b1230'),(.42,'151b43'),(.59,'18325a'),(.83,'423072'),(1,'843d9f'),(1.25,'b3489b')],f)
  px[x,y]=mix(col,'080d27',max(0,1-abs(x-160)*.011)*.39)
for i in range(930):
 x,y=rand(0,319),rand(0,239)
 c=pick(['bdcfee','8666a9','2494ae','6b629f','7c88b2','a1a7ee'])
 if i%73==0:glow(x,y,5,c,.65);spark(x,y,'dff',rand(1,2))
 else:put(x,y,c)
def planet(cx,cy,rad):
 glow(cx,cy,rad*1.56,'2a86cf',.58)
 def rings(front):
  for j,thick,c in [(0,1,'776aa7'),(3,3,'9181bc'),(7,1,'564e95'),(10,2,'484378'),(16,1,'897fcc')]:
   path=[]
   for deg in range(181):
    t=pi*(deg/180+front)
    dx=(rad*1.6+j)*cos(t);dy=(rad*.285+j*.14)*sin(t)
    path.append((cx+.93*dx+.37*dy,cy-.37*dx+.93*dy))
   line(path,c,thick)
 rings(1)
 for i in range(-rad,rad+1):
  for j in range(-rad,rad+1):
   l=math.hypot(i,j)
   if l>rad:continue
   z=sqrt(max(0,rad**2-l**2));s=(-i*.91-j*.74+z*.06)/rad
   stripe=math.sin((j+i*.38+z*.14+cloud(i*3,j*4)*2)*.4)*.09+noise(i*.5,j,3)*.065
   c=inp([(-.6,'17133e'),(-.1,'22265b'),(.23,'364780'),(.58,'3969b1'),(.84,'539bd9'),(1.1,'99e5ea')],s+stripe)
   if l>rad-2 and s>.2:c='72d9ee'
   if l>=rad-1 and s>.7:c='cdfaff'
   put(cx+i,cy+j,c)
 rings(0)
planet(294,114,49)
def rock(x,y,w):
 ps=[(x+cos(j*pi/5)*w*u(.8,1.15),y+sin(j*pi/5)*w*u(.64,.93)) for j in range(10)]
 poly(ps,'342550');poly(ps[2:9]+[(x+w*.1,y)],'624678')
 poly(ps[0:4]+[(x-w*.5,y+1),(x+w*.55,y-w*.4),(x+w,y-w*.34)],'201934')
 line(ps[5:9],'bb79a3')
 for j in range(5):
  a=x+w*u(-.64,.55);b=y+w*u(-.48,.45);k=round(w*.18)
  circ(a,b,k,'493261',k*.6)
for p in [(4,63,11),(42,94,6),(25,204,13),(283,210,7),(315,186,16),(305,59,7),(63,155,4),(223,191,4)]:rock(*p)
def hull(x,y,scale=1,flip=1):
 def point(i,j):return x+i*scale,y+j*scale*flip
 def two(seq,col):
  for side in [-1,1]:
   poly([point(side*i,j) for i,j in seq],col)
 def one(seq,col):poly([point(i,j) for i,j in seq],col)
 return point,two,one
def boss(x,y):
 point,both,one=hull(x,y)
 for j in (-1,1):
  glow(x+j*27,y-7,40,'a82ea9',.5)
  for i in range(3):
   xx=x+j*(39+i*5);r(xx-1,y-20+i*3,3,21,'4c206d')
   r(xx,y-14+3*i,1,15,'ef3aed')
 both([(0,-16),(11,-16),(17,-10),(30,-12),(40,-16),(54,-13),(75,4),(77,14),(65,8),(63,22),(49,17),(42,12),(39,22),(32,18),(31,11),(23,8),(14,13),(9,22),(0,26)],'08091c')
 both([(10,-7),(38,-14),(52,-12),(74,4),(75,11),(62,1),(52,13),(31,6),(15,9)],'523796')
 both([(16,-7),(41,-15),(52,-12),(73,3),(60,-3),(36,-6),(21,-1)],'c090f2')
 both([(28,-9),(40,-14),(51,-11),(58,-6),(42,-10)],'f5d3fe')
 both([(47,-8),(58,-4),(67,3),(61,18),(49,14),(38,5),(42,2),(52,6)],'2f2161')
 both([(42,-5),(52,-6),(62,0),(57,6),(54,6),(56,1)],'9663d3')
 both([(43,6),(57,10),(61,17),(49,12)],'9052bd')
 both([(28,-3),(34,-4),(39,6),(38,19),(33,16),(30,4)],'8458b9')
 both([(16,-2),(29,-5),(30,-3),(18,4),(15,6)],'ef4f98')
 both([(17,0),(27,-4),(25,-1),(18,2)],'ffce6e')
 both([(15,4),(26,0),(30,6),(25,5),(16,7)],'1a1544')
 for side in [-1,1]:
  for j in range(3):
   xx=x+side*(45+4*j);line([(xx,y+3+j),(xx+3*side,y+4+j)],'fa569d',2)
  for i in [34,59]:
   xx=x+i*side;yy=y+12
   r(xx-3,yy-5,7,9,'171433');r(xx-2,yy-4,5,6,'5949a3')
   r(xx-1,yy-4,2,6,'b684f8');r(xx-2,yy+3,5,2,'ff475f');r(xx-1,yy+3,3,1,'ffe7ac')
 both([(0,-18),(9,-18),(20,-10),(19,6),(11,17),(8,22),(0,24)],'251844')
 both([(0,-17),(9,-17),(19,-10),(15,-3),(10,-8),(0,-9)],'8556d2')
 both([(0,-17),(8,-17),(17,-10),(9,-13),(0,-13)],'e6beff')
 both([(5,-9),(15,-5),(18,2),(11,15),(6,21),(2,20),(10,7),(13,-1)],'b776dc')
 both([(15,6),(8,19),(5,21),(9,12)],'f7c4fc')
 circ(x,y+2,12,'0a0d26')
 ring(x,y+2,10,'933457')
 ring(x,y+2,8,'ff415b',t=2)
 glow(x,y+2,17,'fb214c',.82)
 circ(x,y+2,5,'ff913e');circ(x,y+2,3,'fff9bc');spark(x,y+2,'fffacf',6)
 for side in (-1,1):r(x+side*13-1,y+4,2,4,'ff726a')
def drone(x,y,k):
 point,both,one=hull(x,y,k)
 both([(0,-6),(7,-9),(14,-3),(16,7),(12,5),(7,3),(0,11)],'120f29')
 both([(0,-4),(7,-8),(13,-3),(14,4),(6,0),(0,8)],'be325e')
 both([(3,-5),(7,-8),(13,-3),(9,-3),(5,0)],'ff9864')
 both([(7,1),(11,1),(14,5),(10,4)],'ff4059')
 both([(0,-5),(4,-2),(3,3),(0,8)],'672555')
 one([(-3,-2),(0,-4),(3,-2),(0,3)],'ff9b4e');circ(x,y-1,k,'ffb')
def blast(x,y):
 glow(x,y,32,'ff5020',.6)
 for i in range(37):
  t=u(0,6.28);h=rand(7,21)
  line([(x+cos(t)*h,y+sin(t)*h),(x+cos(t)*(h+rand(2,5)),y+sin(t)*(h+rand(1,5)))],pick(['ff9631','ffeb69','ff7449']),rand(1,2))
 for j,c in enumerate(['ea3045','f65','ffae37','fe7','fffce0']):
  k=10-2*j
  for i in range(10):circ(x+u(-k,k),y+u(-k,k),rand(2,5),c)
def ship(x,y):
 point,both,one=hull(x,y)
 glow(x,y+15,22,'0af',.74)
 for side in [-1,1]:
  xx=x+side*7
  for i,col in enumerate(['14b','09e','0ff','eff']):
   poly([(xx-5+i,y+12),(xx+5-i,y+12),(xx,y+34-i*5)],col)
 both([(0,-23),(4,-16),(6,-5),(10,-1),(14,-8),(17,-4),(17,2),(22,9),(22,15),(15,12),(11,13),(9,17),(4,17),(0,13)],'07102c')
 both([(0,-20),(4,-10),(5,-4),(20,9),(21,13),(9,9),(0,11)],'27a5eb')
 both([(0,-20),(3,-12),(3,-2),(16,9),(6,6),(0,10)],'e8fdff')
 both([(10,2),(14,-6),(16,-4),(16,4),(20,10),(13,7)],'edfaff')
 both([(3,0),(8,3),(10,8),(9,14),(5,14),(4,6)],'3057a4')
 both([(5,2),(8,5),(9,11),(6,10)],'76e9ff')
 both([(12,0),(15,-5),(15,2),(13,4)],'ff8e45')
 both([(0,-11),(3,-5),(3,4),(0,9)],'103267')
 both([(0,-9),(2,-5),(2,2),(0,4)],'0ef')
 for s in [-1,1]:r(x+7*s-2,y+13,5,2,'fdf')
