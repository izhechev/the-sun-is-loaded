# The Ember Forge: where the suns are hammered. A round platform in a lake of lava, a stove with an angry face ahead,
# a vault door behind, and everything as fat as a balloon. forge_looks.py adds what its other looks need.
from toy import *

NIGHT, PLUM, VIOLET, LILA = '#2c1a62', '#4c2c8e', '#7c4cd4', '#b08cf6'
GOLD, CORAL, HOT, CREAM, RED, WOOD = '#ffc23c', '#ff6a3a', '#ffae3a', '#fff0d8', '#f0406a', '#c86a3c'
rng = random.Random(97)


def padded(W, H, hole, seed=0, size=(1.55, 1.10), low=-.6):
    """A wall of cushions with a round opening at (0, height), backed by a dark sheet."""
    R, cy = hole
    q = random.Random(seed)
    def at(u, v):
        c, s = cos(tau*u), sin(tau*u)
        k = min(W/max(1e-6, abs(c)), (H-cy)/s if s > 1e-6 else (cy-low)/max(1e-6, -s))
        t = v**1.3
        return (R*c*(1-t)+k*c*t, cy+R*s*(1-t)+k*s*t, 0)
    o = grid('Stone', at, 64, 5, NIGHT)
    rows = int((H-low)/size[1])
    for j in range(rows):
        y = low+size[1]*(j+.5)
        n = int(2*W/size[0])+2
        for i in range(n):
            x = (i-(n-1)/2)*size[0]+(size[0]/2 if j % 2 else 0)
            if abs(x) > W+.3 or math.hypot(x, y-cy) < R+.42:
                continue
            tone = (PLUM, VIOLET)[(i*7+j*3) % 5 == 0]
            o += bun('Stone', size[0]*.96, size[1]*.95, .42, lambda v, tone=tone, y=y: mix(tone, NIGHT, .30*ease(3., 9., y+v[:, 1]*0)), .9, 5, .12).move(x, y, .10)
    return o


def ray(length, wide, tone):
    """One fat ray of a sun, pointing up."""
    return turned_('Gilt' if tone == GOLD else 'Gloss', [(0, -.05), (wide, .02), (wide*.86, length*.45), (wide*.35, length*.88), (0, length)], tone, 14, 12)


def sun_ring(R, fat, n, long, wide, face=VIOLET):
    """A fat ring with rays all around it, facing +Z."""
    o = tube('Gloss', [(R*cos(tau*i/56), R*sin(tau*i/56), 0) for i in range(56)], fat, face, 16, True)
    o += tube('Gilt', [((R-fat*.80)*cos(tau*i/48), (R-fat*.80)*sin(tau*i/48), fat*.55) for i in range(48)], fat*.26, GOLD, 10, True)
    for i in range(n):
        o += ray(long*(1. if i % 2 == 0 else .72), wide*(1. if i % 2 == 0 else .82), GOLD if i % 2 == 0 else CORAL).move(0, R+fat*.75, 0).turn(z=tau*i/n)
        a = tau*(i+.5)/n
        o += ball('Gilt', fat*.24, fat*.24, fat*.20, GOLD, 12, 8).move(R*cos(a+pi/2), R*sin(a+pi/2), fat*.92)
    return o


def cookie(r, hot=True):
    """A finished sun, lying flat."""
    o = ball('Glow' if hot else 'Gilt', r, r*.34, r, (lambda v: mix('#ff8a2a', '#ffd86a', ease(r, .2*r, np.hypot(v[:, 0], v[:, 2])))) if hot else GOLD, 24, 10).move(0, r*.20, 0)
    for i in range(10):
        o += ball('Glow' if hot else 'Gilt', r*.17, r*.17, r*.30, '#ff7a24' if hot else CORAL, 10, 7).move(0, r*.18, r*1.18).turn(y=tau*i/10)
    return o


def furnace(r):
    z, R, cy = -7., 2.15, 2.55
    o = padded(7.6, 10.4, (R, cy), 1)+sun_ring(R*1.10, .40, 16, .95, .24).move(0, cy, .34)
    # Fat bars in the mouth.
    for x in (-1.32, -.44, .44, 1.32):
        h = sqrt(max(.1, (R*1.02)**2-x*x))
        o += pill('Gloss', .13, 2*h, PLUM, 14).move(x, cy-h, .22)
    # Two dials for eyes, and a frown over them.
    for s in (-1, 1):
        eye = ball('Gloss', .70, .70, .16, CREAM, 30, 8)+ring('Gilt', .74, .15, GOLD, 36, 12).turn(x=pi/2)
        for i in range(5):
            a = pi*(i+.5)/5
            eye += ball('Gloss', .055, .055, .04, NIGHT, 10, 6).move(.50*cos(a), .50*sin(a), .13)
        eye += sausage('Gloss', [(0, -.08, .20), (-s*.30, .20, .20)], .055, RED, 9)+ball('Gloss', .12, .12, .10, RED, 14, 8).move(0, -.08, .18)
        o += eye.size(.92).turn(z=-s*.10).move(s*2.78, 5.42, .55)
        o += sausage('Gloss', [(s*1.72, 5.72, .92), (s*2.55, 6.12, .98), (s*3.62, 6.62, .80)], [.17, .22, .15], CORAL, 14, 8)
    # Chimneys.
    for s in (-1, 1):
        for i, (tone, k) in enumerate(((VIOLET, .34), (CORAL, .24))):
            x = s*(4.1+.95*i)
            o += sausage('Gloss', smooth_path([(x, 10.6, .62), (x, 7.0-.5*i, .62), (s*(4.35+.95*i), 6.3-.5*i, .66), (s*(5.0+.9*i), 6.0-.5*i, .66), (s*7.8, 5.95-.5*i, .60)], 16), k, tone, 14)
            for y in (7.5, 9.2):
                o += ring('Gilt', k*1.02, .085, GOLD, 24, 8).move(x, y, .62)
    # The step in front of it.
    o += bun('Stone', 6.2, .62, 1.15, VIOLET, .9).move(0, .0, .55)+sausage('Gilt', [(-2.8, .30, 1.0), (2.8, .30, 1.0)], .09, GOLD, 10)
    r.put(o.move(0, 0, z))


def vault_door(r):
    """The way in, behind the player: a round door with a wheel, and finished suns on both sides of it."""
    z, R, cy = 14., 2.3, 2.6
    o = padded(11.2, 10.4, (R, cy), 2)
    d = ball('Gloss', R*1.0, R*1.0, .50, two(PLUM, LILA, -R, R), 48, 14)+ring('Gloss', R*1.13, .34, CORAL, 56, 14).turn(x=pi/2)+ring('Gilt', R*.70, .13, GOLD, 48, 10).turn(x=pi/2).move(0, 0, .40)
    for i in range(12):
        a = tau*i/12
        d += ball('Gilt', .17, .17, .14, GOLD, 14, 9).move(R*1.13*cos(a), R*1.13*sin(a), .33)
    for i in range(8):
        d += pill('Gloss', .17, .95, LILA, 14).move(0, R*.62, .52).turn(z=tau*(i+.5)/8)
    d += ring('Gilt', .82, .15, GOLD, 40, 12).turn(x=pi/2).move(0, 0, 1.0)+ball('Gilt', .34, .34, .24, GOLD, 22, 12).move(0, 0, 1.0)+pill('Gilt', .16, .7, GOLD, 14).turn(x=pi/2).move(0, 0, .35)
    for k in range(5):
        a = tau*k/5+pi/2
        d += sausage('Gilt', [(0, 0, 1.0), (.80*cos(a), .80*sin(a), 1.0)], .10, GOLD, 10)+ball('Gloss', .19, .19, .19, RED, 16, 10).move(.98*cos(a), .98*sin(a), 1.0)
    o += d.move(0, cy, .20)+bun('Stone', 6.4, .55, 1.7, VIOLET, .9).move(0, 0, .75)
    for s in (-1, 1):
        for i in range(2):
            for k in range(3):
                o += cookie(.40, (i+k) % 3 == 0).turn(x=pi/2).move(s*(4.75+1.75*i), 1.30+1.50*k, .36)
    r.put(o.turn(y=pi).move(0, 0, z))


def pillar(h):
    o = turned_('Stone', [(.95, -.4), (1.0, .10), (.84, .34), (.60, .48), (.50, .60)], VIOLET, 26)+ring('Gilt', .74, .13, GOLD, 32, 10).move(0, .42, 0)
    o += lathe('Stone', [(.48, .4), (.50, h*.5), (.48, h)], two(LILA, PLUM, 0, h*.9), 24, cap=False)
    for y in (2.2, 4.4, 6.6):
        o += ring('Gilt', .50, .10, GOLD, 28, 9).move(0, y, 0)
    for y in (1.35, 3.3, 5.5):
        for k in range(4):
            a = k*pi/2+pi/4
            o += (ball('Glow', .17, .26, .07, lambda v: mix('#ff6a1e', '#ffd05a', ease(.25, -.2, v[:, 1])), 14, 8)+ring('Gloss', .19, .055, PLUM, 20, 8).size(1, 1, 1.45).turn(x=pi/2)).move(0, y, .50).turn(y=a)
    return o


def chain(top, n, size=.24, tone=LILA):
    o = Shape()
    for k in range(n):
        o += ring('Gloss', size, size*.34, tone, 16, 8).size(1, 1, 1.35).turn(x=pi/2).turn(y=.25 if k % 2 else pi/2+.25).move(top[0], top[1]-k*size*1.95, top[2])
    return o


def gear(r, teeth, w, tone, dot):
    """A toy gear facing +Z."""
    prof = [(r*.26, -w*.42), (r*.80, -w*.50), (r*.90, -w*.32), (r*.92, 0), (r*.90, w*.32), (r*.80, w*.50), (r*.26, w*.42)]
    o = lathe('Gloss', prof, tone, 48).turn(x=pi/2)
    for i in range(teeth):
        o += bun('Gloss', tau*r/teeth*.52, r*.26, w*.92, tone, .9, 5).move(0, r*.96, 0).turn(z=tau*i/teeth)
    for i in range(5):
        a = tau*i/5+.3
        o += ball('Gloss', r*.15, r*.15, w*.22, dot, 18, 8).move(r*.56*cos(a), r*.56*sin(a), w*.46)
    return o+ball('Gilt', r*.24, r*.24, w*.62, GOLD, 22, 10).move(0, 0, w*.28)


def anvil():
    o = turned_('Wood', [(0, 0), (.52, .02), (.56, .30), (.50, .62), (0, .64)], WOOD, 26)+ball('Wood', .46, .05, .46, '#ffd9a0', 24, 6).move(0, .63, 0)
    o += ring('Gilt', .54, .06, GOLD, 30, 8).move(0, .16, 0)+ring('Gilt', .52, .06, GOLD, 30, 8).move(0, .48, 0)
    o += bun('Gloss', .80, .24, .56, PLUM, .9).move(0, .78, 0)+turned_('Gloss', [(.24, .8), (.17, .98), (.26, 1.16)], PLUM, 20)
    o += bun('Gloss', 1.10, .36, .56, VIOLET, .8).move(.10, 1.30, 0)+turned_('Gloss', [(.18, 0), (.16, .22), (.08, .50), (0, .62)], VIOLET, 18).turn(z=pi/2).move(-.36, 1.32, 0)
    return o


def hammer(k=1.):
    return (sausage('Wood', [(0, 0, 0), (0, .95, 0)], .065, WOOD, 12)+bun('Gloss', .52, .32, .32, CORAL, .85).move(0, 1.0, 0)+ring('Gilt', .165, .045, GOLD, 22, 8).turn(z=pi/2).move(-.13, 1.0, 0)+ring('Gilt', .165, .045, GOLD, 22, 8).turn(z=pi/2).move(.13, 1.0, 0)).size(k)


def barrel(r, h, body, band=GOLD):
    o = turned_('Wood', [(0, 0), (r*.80, .0), (r*.86, .03), (r*1.05, h*.5), (r*.86, h-.03), (r*.80, h), (0, h)], body, 26, 30)
    for y, k in ((h*.22, .98), (h*.78, .98)):
        o += ring('Gilt', r*k, r*.10, band, 30, 8).move(0, y, 0)
    return o


def workshop(r):
    """Ledges on both sides, above the lava."""
    for s in (-1, 1):
        r.put(bun('Stone', 4.3, 1.5, 7.8, lambda v: mix(NIGHT, VIOLET, ease(-.6, .5, v[:, 1])), .55, 8).move(s*8.05, -.52, 5.4))
        for i in range(6):
            z = 1.9+1.42*i
            r.put(pill('Gloss', .12, .72, CORAL, 16).move(s*6.12, .16, z)); r.put(ball('Gilt', .15, .15, .15, GOLD, 16, 10).move(s*6.12, .94, z))
        r.put(sausage('Gloss', [(s*6.12, .72, 1.9), (s*6.12, .72, 9.0)], .075, LILA, 12)); r.put(sausage('Gloss', [(s*6.12, .40, 1.9), (s*6.12, .40, 9.0)], .06, LILA, 10))
    # Left: the anvil with a sun half made, and big tools.
    r.put(anvil().size(1.10).turn(y=pi/2+.35).move(-7.5, .22, 4.6)); r.put(cookie(.26).move(-7.45, 1.82, 4.5))
    r.put(hammer(1.15).turn(x=.10, z=-.42).move(-7.0, .24, 6.2))
    rack = bun('Wood', .22, .26, 3.4, WOOD, .9).move(0, 2.55, 0)
    for z in (-1.55, 1.55):
        rack += pill('Wood', .13, 2.75, WOOD, 14).move(0, 0, z)
    for i, z in enumerate((-1.0, 0, 1.0)):
        if i == 1:
            rack += sausage('Gloss', [(.18, 2.4, z), (.18, 1.45, z)], .075, LILA, 12)+grid('Gloss', lambda u, v: (.18+.085*cos(tau*v), 1.20+(.22+.085*sin(tau*v))*cos(.7+4.9*u), z+(.22+.085*sin(tau*v))*sin(.7+4.9*u)), 18, 8, LILA, False, True)
        else:
            rack += hammer(1.).turn(z=pi).turn(y=pi/2).move(.18, 2.45, z)
    r.put(rack.move(-9.75, .2, 5.0))
    # Right: a bowl of coals, a tub of water, bellows and barrels.
    bowl = turned_('Gloss', [(0, .48), (.40, .50), (.70, .78), (.74, .98)], PLUM, 28)+ring('Gilt', .74, .10, GOLD, 34, 10).move(0, 1.0, 0)
    for k in range(3):
        a = tau*k/3
        bowl += sausage('Gloss', [(.42*cos(a), .62, .42*sin(a)), (.60*cos(a), .30, .60*sin(a)), (.56*cos(a), .04, .56*sin(a))], .085, VIOLET, 10, 6)
    for i in range(16):
        a, d = i*2.4, .56*sqrt((i+.3)/16)
        bowl += ball('Glow', .19, .17, .19, ('#ff5a1e', '#ff9a2e', '#ffc84a')[i % 3], 12, 8).move(d*cos(a), 1.0+.22*(1-d/.56), d*sin(a))
    r.put(bowl.size(1.12).move(7.3, .20, 3.4))
    tub = turned_('Wood', [(0, 0), (.56, .02), (.64, .36), (.60, .70)], WOOD, 28)+ring('Gilt', .61, .075, GOLD, 32, 9).move(0, .70, 0)+ring('Gilt', .63, .06, GOLD, 32, 8).move(0, .24, 0)+ball('Gloss', .56, .05, .56, '#7ab4ff', 26, 6).move(0, .66, 0)
    for x, z, k in ((.15, .1, .10), (-.18, .16, .07), (.02, -.22, .085)):
        tub += ball('Gloss', k, k*.8, k, '#c8e4ff', 12, 7).move(x, .71, z)
    r.put(tub.move(7.4, .22, 5.5))
    bel = Shape()
    for i in range(6):
        w = 1.25*(1-.05*i)
        bel += bun('Cloth', w, .20, .90*(1-.05*i), RED if i % 2 else CREAM, .9, 6).turn(z=.05*i).move(.02*i, .165*i, 0)
    bel += bun('Wood', 1.45, .16, 1.02, WOOD, .9).move(0, -.16, 0)+bun('Wood', 1.25, .15, .82, WOOD, .9).turn(z=.32).move(.12, 1.10, 0)+turned_('Gilt', [(.17, 0), (.12, .3), (.09, .55)], GOLD, 16).turn(z=pi/2).move(-.6, .0, 0)
    r.put(bel.turn(y=.5).move(8.4, .52, 7.6))
    for x, z, y, tone in ((9.0, 2.3, 0, CORAL), (9.7, 3.4, 0, LILA), (9.3, 2.9, .92, GOLD)):
        r.put(barrel(.46, .92, tone, GOLD if tone != GOLD else CORAL).move(x, .22+y, z))


def cliffs(r):
    """Fat columns of rock with fire between them."""
    q = random.Random(12)
    for s in (-1, 1):
        for k in range(2):
            for i in range(17):
                z = -13.5+1.95*i+.9*k
                x = s*(10.9+1.75*k+q.uniform(-.25, .25)); h = q.uniform(3.2, 7.2)+4.0*k; w = q.uniform(1.0, 1.32)
                r.put(pill('Stone', w, h+1.5, lambda v, h=h: mix(mix('#ff6a2a', '#8a3a9a', ease(.8, 2.8, v[:, 1])), PLUM if k else VIOLET, ease(1.8, h*.8, v[:, 1])), 16, 4).move(x, -1.2, z))
    for i in range(20):
        a = q.uniform(0, tau); d = q.uniform(6.3, 9.6)
        x, z = d*cos(a), 4.35+d*sin(a)
        if abs(x) > 5.2 and .6 < z < 10 or z < -5.6 or z > 12.8:
            continue
        w = q.uniform(.30, .72)
        r.put(pebble('Stone', w, w*.42, w*.9, NIGHT, VIOLET, i).move(x, -.06, z))


def forge():
    r = Room('EmberForge')
    furnace(r); workshop(r)
    with coarse(.78):
        vault_door(r); cliffs(r)
    # The rim of the platform.
    rim = ring('Gloss', 5.30, .19, VIOLET, 96, 12)+ring('Gloss', 5.42, .30, PLUM, 80, 12).move(0, -.30, 0)
    for i in range(40):
        a = tau*i/40
        rim += ball('Gilt', .10, .10, .10, GOLD, 12, 8).move(5.42*cos(a), .12, 5.42*sin(a))
    r.put(rim.move(0, 0, 4.35))
    for s in (-1, 1):
        for x, z in ((4.35, -2.6), (4.95, 1.2), (4.95, 7.6), (3.9, 11.6)):
            with coarse(.68):
                r.put(pillar(9.).move(s*x, -.05, z))
    for z in (-3.4, 1.2, 7.6, 11.6):
        r.put(sausage('Stone', [(-10.8, 8.6, z), (10.8, 8.6, z)], .36, PLUM, 14))
        for i in range(9):
            r.put(ring('Gilt', .36, .09, GOLD, 22, 8).turn(z=pi/2).move(-8.8+2.2*i, 8.6, z))
    # Lamps and hooks on fat chains.
    for i, (x, y, z, n) in enumerate(((-1.9, 8.1, -3.4, 5), (2.3, 8.1, -3.4, 4), (3.1, 8.1, 1.2, 4), (-3.3, 8.1, 7.6, 5), (2.9, 8.1, 7.6, 6), (-2.4, 8.1, 11.6, 4))):
        r.put(chain((x, y, z), n)); yy = y-n*.24*1.95+.10
        if i % 2 == 0:
            r.put((ball('Glow', .30, .32, .30, '#ffd884', 22, 14)+turned_('Gilt', [(0, .46), (.20, .42), (.34, .20), (.30, .10), (0, .14)][::-1], GOLD, 20)+ball('Gilt', .09, .10, .09, GOLD, 12, 8).move(0, -.33, 0)).move(x, yy-.46, z))
        else:
            r.put(sausage('Gloss', smooth_path([(x, yy, z), (x+.02, yy-.26, z), (x+.21, yy-.44, z), (x+.10, yy-.68, z), (x-.17, yy-.60, z), (x-.21, yy-.42, z)], 16), np.linspace(.085, .055, 17), GOLD, 10))
    # The crucible. It tips and pours, so it has its own joint.
    r.node('Crucible', (-5.7, 4.35, -4.4))
    pot = turned_('Gloss', [(0, -1.08), (.52, -1.04), (.98, -.52), (1.05, .05), (.90, .40)], two(PLUM, VIOLET, -1.1, .4), 36)+ring('Gilt', .94, .16, GOLD, 44, 12).move(0, .42, 0)+ring('Gloss', 1.03, .09, CORAL, 44, 9).move(0, -.22, 0)
    pot += ball('Glow', .88, .10, .88, '#ffc04a', 32, 6).move(0, .38, 0)+ball('Gilt', .34, .11, .26, GOLD, 20, 9).move(1.02, .40, 0)+ball('Glow', .34, .07, .16, '#ffa83a', 18, 7).move(.98, .47, 0)
    for s in (-1, 1):
        pot += pill('Gilt', .17, .42, GOLD, 16).turn(x=s*pi/2).move(0, 0, s*.92)
    for i in range(3):
        a = 2.2+i*.95
        pot += ball('Gloss', .16, .16, .06, LILA, 16, 8).move(0, .02, 1.04).turn(y=a)
    r.put(pot, 'Crucible')
    r.put(sausage('Gloss', smooth_path([(0, 0, -1.22), (0, .75, -1.26), (0, 1.40, -.8), (0, 1.60, 0), (0, 1.40, .8), (0, .75, 1.26), (0, 0, 1.22)], 20), .12, LILA, 12).move(-5.7, 4.35, -4.4)); r.put(chain((-5.7, 8.1, -4.4), 5, .25))
    r.put(sausage('Glow', [(-4.45, .50, -4.4), (-1.45, .22, -4.4)], .23, '#ff9a2e', 12))
    for s in (-1, 1):
        r.put(sausage('Gloss', [(-4.65, .60, -4.4+s*.30), (-1.25, .30, -4.4+s*.30)], .14, VIOLET, 12))
    r.put(ball('Gloss', .16, .26, .36, VIOLET, 18, 10).move(-4.72, .56, -4.4))
    for x in (-4.2, -2.6):
        r.put(bun('Stone', .34, .8, .9, PLUM, .9).move(x, -.05, -4.4))
    # Gears on the right, each on its own axle.
    for name, at, rad, teeth, tone, dot in (('GearA', (6.6, 4.6, -5.9), 1.75, 15, LILA, PLUM), ('GearB', (8.75, 3.05, -5.75), 1.05, 9, CORAL, CREAM), ('GearC', (4.75, 2.95, -5.7), .72, 6, GOLD, CORAL), ('GearD', (7.5, 7.2, -5.8), 1.10, 9, CORAL, CREAM)):
        r.node(name, at); r.put(gear(rad, teeth, .46, tone, dot), name)
        r.put(tube('Gloss', [(at[0], at[1], at[2]-.1), (at[0], at[1], -7.0)], .17, PLUM, 12))
    for name, at, rad, teeth, tone, dot in (('GearE', (-8.3, 3.2, 13.1), 1.5, 13, LILA, PLUM), ('GearF', (8.6, 3.6, 13.1), 1.3, 11, CORAL, CREAM)):
        r.node(name, at); r.put(gear(rad, teeth, .46, tone, dot).turn(y=pi), name)
    r.write('ember_forge.glb', reach=1.0, samples=32)


if __name__ == '__main__':
    forge()
