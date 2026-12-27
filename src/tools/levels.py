"""19 by 13 levels. One source for art, collision and tests."""
from collections import deque
levels = [
[
"###################",
"#....G...#.......E#",
"#..####..#..####..#",
"#...........G..#..#",
"#.###.##....#..#..#",
"#...#..G....#.....#",
"#...#..##o###..##.#",
"#......#....#..G..#",
"###....#....#..##.#",
"#...#..#..G.......#",
"#...#..####..####.#",
"#B..#.............#",
"###################"],
[
"###################",
"#..G#.......#....E#",
"#.#.#.#####.#.###.#",
"#.#...#..G#...#...#",
"#.#####..###..#.###",
"#...o...#...G.#...#",
"###.###.#.###.#.#.#",
"#...#.....#...#.#.#",
"#.#.#.###.#.###.#.#",
"#G#.#...#.#.o...#G#",
"#.#.###.#.#####.#.#",
"#.#.....#B......#.#",
"###################"],
[
"###################",
"#...#....o..#...#E#",
"#.#.#.##.##.#.#.#.#",
"#.#.G..#..#...#...#",
"#.###..##.#.#####.#",
"#..o#.....#...G.#.#",
"##..#.###.###.#.#.#",
"#...#..B....#.#...#",
"#.####.##.#.#.###.#",
"#.#..G..#.o...#...#",
"#.#.###.#####.#.###",
"#G....#....o..#..G#",
"###################"]]
def find(g, char):
    return [(i,j) for j,row in enumerate(g) for i,c in enumerate(row) if c==char]
def path(g,start,end):
    q=deque([(start,[])])
    seen={start}
    while q:
        (x,y),p=q.popleft()
        if (x,y)==end: return p
        for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)):
            a,b=x+dx,y+dy
            if g[b][a] not in '#o' and (a,b) not in seen:
                q.append(((a,b),p+[(a,b)]))
                seen.add((a,b))
    raise ValueError(('unreachable',start,end))
for grid in levels:
    assert all(len(row)==19 for row in grid) and len(grid)==13
    assert len(find(grid,'G'))==5 and len(find(grid,'B'))==1 and find(grid,'E')==[(17,1)]
    for endpoint in find(grid,'G')+find(grid,'E'):
        path(grid,find(grid,'B')[0],endpoint)
grid=levels[0]
