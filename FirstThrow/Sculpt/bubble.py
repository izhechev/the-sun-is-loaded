# The look of every monster: blown up like a balloon. Few, big shapes with round ends, one soft colour that runs
# into the next, and nothing scratched, cracked or veined. The shine comes from bubble.gdshaderinc.
from kit import *
from clay import *


def soft(a, b, x):
    k = np.clip((x-a)/(b-a), 0, 1)
    return k*k*(3-2*k)


def fat(c, points, radii, k=.05, n=28, op=ADD):
    """A sausage: thick, bent and round at both ends."""
    return c.rope(points, radii, k=k, n=n, op=op)


def tear(c, at, way, length, r, tip=.36, bend=(0, 0, 0), k=.05, n=20, belly=.30, op=ADD):
    """A fat drop that ends in a round point: horns, thorns, crowns and claws. `tip` is how thick that point still is."""
    at, way, bend = np.array(at, float), np.array(way, float), np.array(bend, float)
    way = way/np.linalg.norm(way)
    t = np.linspace(0, 1, n)
    p = at+np.outer(t*length, way)+np.outer(t*t*length, bend)
    w = np.where(t < belly, 1-.10*(1-t/belly)**2, tip+(1-tip)*np.cos(np.clip((t-belly)/(1-belly), 0, 1)*pi/2)**.9)
    return c.rope(p, r*w, k=k, op=op)


def pearls(c, spots, k=.02):
    """Bubbles that sit on the skin: (place, radius)."""
    for p, r in spots:
        c.egg(p, r, k=k)
    return c


def near(v, p, r):
    """1 in the middle of a spot, 0 at its edge."""
    return np.linalg.norm(v-np.asarray(p, float), axis=1)/r


def run(v, stops, axis=1):
    """A colour that runs through a list of (height, colour)."""
    y = v[:, axis] if isinstance(axis, int) else np.asarray(axis)
    c = np.tile(rgb(stops[0][1]), (len(v), 1))
    for (a, _), (b, q) in zip(stops, stops[1:]):
        c = c+(rgb(q)-c)*soft(a, b, y)[:, None]
    return c


def rope_ink(v, points, radii, n=24):
    """1 on a rope that was laid through these points, 0 beside it."""
    r = np.interp(np.linspace(0, 1, n+1), np.linspace(0, 1, len(radii)), radii)
    d, _ = lines(v, [smooth_path(np.array(points, float), n)], [r])
    return soft(1.25, 1.04, d)


def dab(c, colour, k):
    """Put a colour on where k is 1."""
    return c+(rgb(colour)-c)*np.clip(np.asarray(k, float), 0, 1)[:, None]


def skin(clay, faces, colour, glow=None, mask=None, keep=1):
    """Skin the clay, paint it with colour(vertices, normals), and make the light copy that goes into the game."""
    h = clay.hide(keep); h.smooth(3)
    light = lighten(h, faces)
    n, wide = h.normal(), h.height(60)
    c = colour(h.v, n)*(1+.10*n[:, 1:2])*(1-.30*np.clip(-wide/.05, 0, 1))[:, None]
    h.tone = np.clip(c, 0, 1)
    h.extra = {'glow': np.zeros(len(h.v)) if glow is None else np.clip(glow(h.v), 0, 1), 'mask': np.zeros(len(h.v)) if mask is None else np.clip(mask(h.v), 0, 1)}
    return h, light


def shade(groups):
    """How open every surface is to the sky. Each group shades itself: (hides, how far to look)."""
    for hides, reach in groups:
        for h, value in zip(hides, shaded(hides, reach, 20, 4)):
            h.extra['open'] = value


def mirror(v):
    return v*np.array([-1., 1., 1.])


def done(fig, file, more=(), size=4, polish=6):
    fig.unwrap(size); fig.bake(('open', 'glow', 'mask'), False); fig.save_skin(); fig.polish(polish); fig.write(file, more)
