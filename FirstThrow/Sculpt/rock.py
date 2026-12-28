# The rock that stands behind you in every room you fight in, and the popcorn that opens it.
# One rock on every floor is hollow: it has a crack, and light comes out of it. The game turns the grey stone into the colour of each room.
from toy import *
from clay import CUT

LOW, HIGH = '#8d8d95', '#ececec'
FRONT = 1.   # it is modelled with its face toward +Z


def mass():
    """A few big round lumps that have grown together."""
    c = Clay((-1.45, -.30, -1.25), (1.45, 2.25, 1.25), .030)
    c.egg((.02, .92, .02), (.80, .88, .74))
    for at, r in (((-.70, .42, .20), (.54, .52, .52)), ((.74, .46, .10), (.52, .56, .56)), ((.30, 1.56, -.08), (.52, .44, .48)), ((-.44, 1.32, -.12), (.50, .46, .50)),
                  ((.12, .26, .58), (.46, .36, .34)), ((-.36, .24, -.44), (.54, .40, .46)), ((.52, .28, -.46), (.50, .42, .44)), ((.80, 1.06, -.10), (.34, .34, .36)), ((-.86, .94, -.06), (.32, .32, .34))):
        c.egg(at, r, k=.045)
    c.field(lambda x, y, z: y+.02, op=CUT)
    return c


def face(c, x, y):
    """How far toward you the stone reaches at this place."""
    i = int(round((x-c.low[0])/c.step)); j = int(round((y-c.low[1])/c.step))
    line = c.d[i, j]
    k = np.where(line < 0)[0]
    return c.low[2]+c.step*(k[-1] if len(k) else 0)


def grey(v):
    """Light on top, darker below, and a band where the ground is damp."""
    tone = mix(LOW, HIGH, ease(.0, 1.7, v[:, 1]+.10*np.sin(v[:, 0]*5+v[:, 2]*3)))
    return mix(tone, '#6c6c78', .75*(1-ease(.02, .30, v[:, 1])))


def surface(c, faces, colour=grey):
    h = lighten(c.hide(0).smooth(2), faces)
    return make('Stone', h.v, [tuple(q) for q in h.f.tolist()], colour)


# The crack: a zigzag from the top to the ground, with two short arms.
CRACK = [[(.16, 1.80), (.02, 1.55), (.20, 1.30), (-.06, 1.04), (.12, .80), (-.10, .56), (.02, .34)], [(-.06, 1.04), (-.30, .96), (-.40, .78)], [(.12, .80), (.34, .74), (.44, .56)]]
WIDE = [[.030, .052, .070, .088, .082, .070, .036], [.060, .044, .018], [.056, .040, .016]]


def rock():
    r = Room('Rock')
    c = mass()
    r.put(surface(c, 4600), r.node('Whole'))
    paths = []
    for line, wide in zip(CRACK, WIDE):
        # Many short steps, so that it follows every bump.
        line = np.array(line); t = np.linspace(0, len(line)-1, (len(line)-1)*7+1)
        x = np.interp(t, range(len(line)), line[:, 0]); y = np.interp(t, range(len(line)), line[:, 1])
        z = np.array([face(c, a, b) for a, b in zip(x, y)])
        for _ in range(2):
            z = np.convolve(np.pad(z, 1, 'edge'), [.25, .5, .25], 'valid')
        paths.append((list(zip(x, y, z)), np.interp(t, range(len(wide)), wide)))
    for p, wide in paths:
        c.rope([(x, y, z+.05) for x, y, z in p], [w*1.0 for w in wide], k=.02, op=CUT)
        c.rope([(x, y, z-.05) for x, y, z in p], [w*.90 for w in wide], k=.02, op=CUT)

    def cracked(v):
        tone = grey(v)
        # Dark in the depth of the crack.
        d = np.full(len(v), 9.)
        for p, wide in paths:
            for a, k in zip(p, wide):
                d = np.minimum(d, np.linalg.norm(v-(np.array(a)-np.array([0, 0, .06])), axis=1)/k)
        return mix(tone, '#2a2436', .92*(1-ease(1.0, 1.55, d)))
    r.put(surface(c, 8200, cracked), r.node('Hollow'))
    light = Shape()
    for p, wide in paths:
        light += sausage('Glow', [(x, y, z-.085) for x, y, z in p], [w*.62 for w in wide], '#ffffff', 8)
    r.put(light, r.node('Light'))
    # What is left of it: a low heap around the hole.
    q = random.Random(5)
    heap = Shape()
    for i in range(13):
        a = pi*(i/12)
        k = q.uniform(.22, .40)*(1.25 if i in (0, 1, 11, 12) else 1.)
        x, z = 1.02*cos(a)*q.uniform(.92, 1.12), -.52*sin(a)*q.uniform(.7, 1.1)+.20
        heap += pebble('Stone', k*1.1, k*.86, k, LOW, HIGH, i).move(x, k*.45, z)
    for i in range(9):
        k = q.uniform(.10, .19)
        heap += pebble('Stone', k*1.2, k*.8, k, LOW, HIGH, 40+i).move(q.uniform(-1.15, 1.15), k*.4, q.uniform(.40, .86))
    r.put(heap, r.node('Rubble'))
    r.put(pebble('Stone', .5, .42, .46, LOW, HIGH, 77), r.node('Chunk'))
    # What grows on it depends on the room.
    top = [(.26, 1.95, -.08), (-.42, 1.74, -.12), (.66, 1.08, .10), (-.72, .96, .16)]
    moss = Shape()
    for i, (x, y, z) in enumerate(top):
        k = (.36, .32, .26, .26)[i]
        moss += blob('Leaf', [(0, 0, 0, k, k*.36, k*.9), (k*.6, -.05, .08, k*.6, k*.34, k*.6), (-k*.6, -.05, .05, k*.62, k*.34, k*.6)], two('#2f9a58', '#8ee67a', -.12, .12), .10, .05, 320).move(x, y, z)
    for x, y, z, tone in ((.10, 2.08, .12, '#ff86b8'), (.46, 2.04, .06, '#ffffff'), (-.52, 1.86, .10, '#ffd23f'), (-.78, 1.08, .34, '#ff86b8')):
        moss += flower(.12, tone, '#ffc23c').turn(x=.45).move(x, y, z)
    r.put(moss, r.node('Garden'))
    sea = Shape()
    for x, y, z, k, tone, lean in ((.52, .98, .60, .26, '#ff5a5a', .5), (-.66, .66, .70, .20, '#ff9a3c', .3), (-.20, 1.76, .24, .22, '#ff6aa8', 1.0)):
        s = Shape()
        for i in range(5):
            s += sausage('Skin', [(0, 0, 0), (0, k*.55, .01), (0, k, -.01)], [k*.30, k*.22, k*.10], tone, 9, 6).turn(z=tau*i/5)
        for i in range(5):
            s += ball('Skin', k*.07, k*.07, k*.05, '#fff0d0', 7, 5).move(0, k*.5, k*.22).turn(z=tau*i/5)
        sea += s.turn(z=.4*k*10).turn(x=-lean).move(x, y, z)
    for i, (x, z, h, tone) in enumerate(((.44, -.20, .42, '#ff7ab8'), (.62, -.08, .30, '#ff9ac8'), (.30, -.34, .34, '#ff7ab8'), (-.60, -.24, .36, '#a06cf0'), (-.42, -.34, .28, '#b88cff'))):
        sea += turned_('Skin', [(.05, 0), (.075, h*.6), (.10, h*.92), (.075, h), (.05, h*.9), (0, h*.8)], two(mix(tone, '#4a2a8a', .4), tone, 0, h), 14, 12).turn(z=-x*.3).move(x, 1.78 if x > 0 else 1.60, z)
    r.put(sea, r.node('Sea'))
    coal = Shape()
    for i, (x, y, z) in enumerate(((.34, 1.86, .18), (-.46, 1.60, .22), (.92, .78, .34), (-.92, .62, .44), (.30, .30, .84))):
        k = (.11, .13, .10, .11, .10)[i]
        coal += ring('Stone', k, k*.52, '#9a9aa4', 16, 8).turn(x=pi/2-.7+.5*(y < 1)).move(x, y, z)+ball('Glow', k*.86, k*.86, k*.5, '#ffb04a', 12, 8).move(x, y, z)
    r.put(coal, r.node('Coal'))
    r.write('rock.glb', reach=.42, samples=220)


def corn():
    """A kernel, and what becomes of it."""
    r = Room('Popcorn')
    c = Clay((-.26, -.30, -.20), (.26, .30, .20), .010)
    c.egg((0, .045, 0), (.165, .165, .120))
    c.egg((-.070, .110, 0), (.100, .095, .105), k=.05)
    c.egg((.070, .110, 0), (.100, .095, .105), k=.05)
    c.rope([(0, -.02, 0), (0, -.14, 0), (0, -.205, 0)], [.110, .066, .034], k=.07)
    h = lighten(c.hide(0).smooth(2), 1500)
    gold = lambda v: mix(mix('#fff0c8', '#ffb01c', ease(-.20, -.06, v[:, 1])), '#ffd84a', ease(.04, .20, v[:, 1]))
    s = make('Gloss', h.v, [tuple(q) for q in h.f.tolist()], gold)
    r.put(s, r.node('Kernel'))
    q = random.Random(9)

    def puffed(seed, faces, step):
        q = random.Random(seed)
        lumps = [(0, 0, 0, .15)]
        for i in range(7):
            y = 1-2*(i+.5)/7; a = i*2.39996+seed; w = sqrt(max(0, 1-y*y))
            k = q.uniform(.105, .150)
            lumps.append((.165*w*cos(a), .150*y+.02, .165*w*sin(a), k))
        o = blob('Snow', lumps, lambda v: mix('#ffd88a', '#fffaf0', ease(.10, .22, np.linalg.norm(v, axis=1))), .045, step, faces)
        return o+pebble('Gloss', .075, .060, .070, '#c8761c', '#ffb83c', seed).move(.01, -.155, .03)
    r.put(puffed(3, 1500, .016), r.node('Popped'))
    r.put(puffed(8, 340, .030), r.node('Bit'))
    r.write('popcorn.glb', reach=.10, samples=32)


if __name__ == '__main__':
    rock(); corn()
