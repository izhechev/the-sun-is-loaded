# One of Babuger's snowballs: rolled in a hurry, with twigs, pebbles and a mitten stuck in it. Its middle is the origin, and it is one unit big.
from toy import *

rng = random.Random(12)
r = Room('Snowball')
lumps = [(0, 0, 0, .86)]
for i in range(15):
    y = 1-2*(i+.5)/15
    a = i*2.39996
    w = sqrt(max(0, 1-y*y))
    lumps.append((.52*w*cos(a), .52*y, .52*w*sin(a), rng.uniform(.38, .50)))
r.put(blob('Snow', lumps, two('#c4d2ff', '#ffffff', -.6, .6), k=.16, step=.055, faces=1500))
for y, a, n in ((.35, .3, 2), (-.42, 2.2, 1), (.10, 4.0, 2)):
    o = sausage('Bark', [(0, -.1, 0), (.03, .18, 0), (-.02, .36, .02)], [.050, .044, .028], '#8a4a34', 8)
    o += sausage('Bark', [(.02, .16, 0), (.13, .27, .02)], [.030, .020], '#8a4a34', 7)
    way = np.array([sqrt(1-y*y)*cos(a), y, sqrt(1-y*y)*sin(a)])
    turn_y, turn_z = math.atan2(-way[2], way[0]), -math.acos(way[1])
    r.put(o.turn(z=turn_z).turn(y=turn_y).move(*(way*.84)))
for y, a in ((.70, 1.6), (-.15, 1.1), (.05, 5.3), (-.72, 4.4), (-.30, 3.1)):
    way = np.array([sqrt(1-y*y)*cos(a), y, sqrt(1-y*y)*sin(a)])
    r.put(ball('Stone', .13, .11, .13, mix('#6a5cc0', '#a89cf0', rng.random()), 12, 8).move(*(way*.92)))
# A mitten that somebody will miss.
way = np.array([.55, .52, .66]); way = way/np.linalg.norm(way)
m = blob('Cloth', [(0, .16, 0, .15), (0, .30, 0, .14), (.13, .16, 0, .065), (.16, .22, 0, .055)], '#ff4a5e', k=.07, step=.028, faces=380)
m += ring('Cloth', .125, .045, '#fff0d8', 18, 7).move(0, .03, 0)
r.put(m.turn(z=-math.acos(way[1])).turn(y=math.atan2(-way[2], way[0])).move(*(way*.86)))
r.write('snowball.glb', reach=.5, samples=32)
