"""Build key sequences for reachable full runs using inertia, without moving state."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'tools'))
from levels import levels,path,find
key={(0,1):2,(0,-1):4,(1,0):8,(-1,0):16}
def play(g,goal):
    here=find(g,'B')[0]
    for end in goal:
        for dest in path(g,here,end):
            x,y=dest[0]-here[0],dest[1]-here[1]
            # accelerate, coast, countersteer to a stop in exactly 16 pixels
            for c in '+++++++++-0+0-++---':
                print({'0':0,'+':key[x,y],'-':key[-x,-y]}[c])
            here=dest
    print(99)
for g in levels:
    play(g,find(g,'G')+find(g,'E'))
play(levels[0],[(9,5)])
