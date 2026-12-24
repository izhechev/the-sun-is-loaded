# Real mouths for the creatures: separate teeth with roots, gums that grow around them, a tongue and a throat.
# Units are half a mouth width. X right, Y up, Z out toward the player. mouth.gdshader wraps this onto each face
# and drops everything marked "lower" when the jaw opens.
#
# What each mouth is modelled on:
#   rose   big cat     flat incisors, long canines, cutting premolars
#   crab   sand tiger  ragged, slender shark teeth in two rows
#   squid  viperfish   uneven needles and two long tusks outside the lip
#   moth   vampire bat small cutting incisors between two thin fangs
import math, random
from math import sin, cos, pi, tau, exp, sqrt
from pathlib import Path
import bpy
import numpy as np

ART = Path(__file__).resolve().parents[1]/'Game'/'art'
ENAMEL, GUM, TONGUE, THROAT, DROOL, FANG, TUSK = range(7)  # a fang hangs over the lower lip, a tusk over the upper one


def rgb(code):
    v = [int(code[i:i+2], 16)/255 for i in (1, 3, 5)]
    return np.array([c/12.92 if c <= .04045 else ((c+.055)/1.055)**2.4 for c in v])


def ease(a, b, x):
    t = np.clip((x-a)/(b-a), 0, 1)
    return t*t*(3-2*t)


def lens(x):
    """The shape of the opening: 1 in the middle, 0 at the corners."""
    return max(0., 1-x*x)**.8


class Arch:
    """Where the gum line runs. `up` is +1 for the upper jaw and -1 for the lower."""

    def __init__(self, up, lift, bite, deep=.13, bow=.40):
        self.up, self.lift, self.bite, self.deep, self.bow = up, lift, bite, deep, bow

    def __call__(self, x):
        y = self.lift*lens(x)-.045
        return np.array([x, self.up*y, -self.deep-self.bow*x*x])


def tooth(style, w, d, length, hook=1., lean=0., seed=0, n=14):
    """One tooth pointing along +Y with its gum line at y=0 and its outer face toward +Z."""
    r = random.Random(seed)
    ts = np.array([-.46, -.10, 0, .06, .13, .22, .33, .45, .57, .69, .80, .885, .945, .982, 1.])
    u = np.maximum(ts, 0)
    wob = r.uniform(-.03, .03)
    if style == 'canine':
        k = np.maximum((1-u**1.9)**.86, .035)*(1+.09*np.exp(-((ts-.06)/.10)**2))
        a, b = w/2*k, d/2*k
        z = length*(.20*u-.42*hook*u*u)
    elif style == 'incisor':
        a = w/2*(.80+.21*ease(0, .7, u))*(1-.50*np.maximum(0, (u-.80)/.20)**2.4)
        b = d/2*(1-.80*u**.9)*(1+.10*np.exp(-((ts-.06)/.10)**2))+.008
        z = length*(.16*u-.30*hook*u*u)
    elif style == 'blade':
        a = w/2*np.maximum((1.02-u**1.25), 0)**.88
        a = np.maximum(a, .006)
        b = d/2*np.maximum(1-.92*u**.9, .03)
        z = length*(.10*u-.26*hook*u*u)
    elif style == 'shark':
        a = w/2*(.46*np.maximum(1-u**1.8, 0)**.80+.56*np.exp(-(u/.15)**2))
        a = np.maximum(a, .004)
        b = np.minimum(d/2*(1-.45*u), a*.86+.004)*np.where(u > .97, .5, 1)
        z = length*(.42*u-.62*hook*u*u+.16*hook*u**3)
    else:
        k = np.maximum((1-u)**.62, .02)*(1+.35*np.exp(-(u/.07)**2))
        a, b = w/2*k, d/2*k
        z = length*(.34*u-.52*hook*u*u)
    x = length*(lean*u+wob*np.sin(u*3.))
    y = length*ts
    axis = np.c_[x, y, z]
    t = np.gradient(axis, axis=0); t /= np.linalg.norm(t, axis=1)[:, None]
    side = np.array([1., 0, 0])-t*t[:, :1]; side /= np.linalg.norm(side, axis=1)[:, None]
    out = np.cross(side, t)
    v, uv = [], []
    grooves = r.uniform(0, tau)
    for j in range(len(ts)):
        for i in range(n):
            p = tau*i/n
            c, s = cos(p), sin(p)
            g = 1.
            if style in ('canine', 'needle'):
                # A cutting ridge front and back, and shallow flutes down the crown.
                g += .07*abs(c)**9*ease(.05, .4, u[j])-.030*(.5+.5*cos(5*p+grooves))*ease(.0, .3, u[j])*(1-u[j])
            if style == 'incisor':
                g += .05*abs(c)**6
                if s < 0:
                    s *= 1-.30*ease(.2, .8, u[j])*(1-abs(c))
            if style == 'blade':
                g += .06*abs(c)**7
            q = axis[j]+side[j]*a[j]*c*g+out[j]*b[j]*s*g
            if style == 'incisor' and j >= len(ts)-3:
                q[1] += length*.018*sin(c*4.2+grooves)
            v.append(q)
            uv.append((.5+.5*c, (ts[j]+.46)/1.46))
    f = [(j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i) for j in range(len(ts)-1) for i in range(n)]
    v.append(axis[-1]+t[-1]*length*.006); uv.append((.5, 1.))
    k = (len(ts)-1)*n
    f += [(k+i, k+(i+1) % n, len(v)-1) for i in range(n)]
    f = [tuple(reversed(q)) for q in f]
    return np.array(v), f, np.array(uv)


class Mouth:
    def __init__(self, name, seed):
        self.name, self.rng = name, random.Random(seed)
        self.pieces, self.blobs = [], {0: [], 1: []}

    def add(self, v, f, uv, kind, lower, tint):
        self.pieces.append((np.asarray(v, float), f, np.asarray(uv, float), kind, np.broadcast_to(np.asarray(lower, float), (len(v),)), np.broadcast_to(tint, (len(v), 3))))

    def plant(self, arch, style, x, w, d, length, back=0., free=False, **k):
        """Set a tooth in the arch. It leans with the curve of the jaw and gets its own slight flaws."""
        r = self.rng
        root = arch(x)
        root[2] -= back
        length *= r.uniform(.94, 1.06)
        v, f, uv = tooth(style, w*r.uniform(.96, 1.04), d, length, seed=r.randrange(9999), **k)
        # Turn to follow the arch, then tip a little at random.
        yaw = math.atan(2*arch.bow*x)*.72+r.uniform(-.07, .07)
        roll = r.uniform(-.045, .045)
        c, s = cos(yaw), sin(yaw)
        v = v@np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]]).T
        c, s = cos(roll), sin(roll)
        v = v@np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]]).T
        if arch.up > 0:
            v = v*np.array([1, -1, 1]); f = [tuple(reversed(q)) for q in f]
        lower = 0. if arch.up > 0 else 1.
        old = r.random()
        self.add(v+root, f, uv, (FANG if arch.up > 0 else TUSK) if free else ENAMEL, lower, rgb('#f3ead6')*(1-old)+rgb('#e6d2a6')*old)
        # The gum hugs it: a swelling over the root and a collar around the neck.
        blob = self.blobs[int(lower)]
        up = arch.up
        out = np.array([sin(yaw), 0, cos(yaw)])
        blob.append((root+np.array([0, up*(.12+.10*length), 0])+out*d*.10, (w*.45, .16+.20*length, d*.62), yaw))
        blob.append((root+np.array([0, up*.040, 0]), (w*.53+.008, .044, d*.55+.012), yaw))

    def gums(self, arch, cuts, reach=.52, thick=.082, voxel=.0165):
        """Fuse a ridge, the root swellings and the points between the teeth into one soft surface."""
        lower = arch.up < 0
        blob = self.blobs[int(lower)]
        xs = np.linspace(-1.12, 1.12, 57)
        for x in xs:
            p = arch(np.clip(x, -1.12, 1.12))
            yaw = math.atan(2*arch.bow*x)*.72
            blob.append((p+np.array([0, arch.up*.115, -.012]), (.062, .098, thick), yaw))
            blob.append((p+np.array([0, arch.up*(.10+reach*.5), -.030]), (.066, reach*.5, thick*.92), yaw))
        for a, b in zip(cuts, cuts[1:]):
            # A little peak of gum fills the gap between two teeth.
            x = (a+b)/2
            p = arch(x)
            blob.append((p+np.array([0, arch.up*.012, .012]), (min(.040, (b-a)*.20), .062, thick*.72), math.atan(2*arch.bow*x)*.72))
        parts = []
        for at, (rx, ry, rz), yaw in blob:
            bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=9, radius=1)
            o = bpy.context.object
            o.scale = (rx, rz, ry); o.rotation_euler = (0, 0, yaw); o.location = (at[0], -at[2], at[1])
            parts.append(o)
        bpy.ops.object.select_all(action='DESELECT')
        for o in parts:
            o.select_set(True)
        bpy.context.view_layer.objects.active = parts[0]
        bpy.ops.object.join()
        o = bpy.context.object
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        for kind, opts in (('REMESH', {'mode': 'VOXEL', 'voxel_size': voxel}), ('SMOOTH', {'iterations': 5, 'factor': .5}), ('DECIMATE', {'ratio': .26})):
            m = o.modifiers.new(kind, kind)
            for key, value in opts.items():
                setattr(m, key, value)
            bpy.ops.object.modifier_apply(modifier=m.name)
        me = o.data
        v = np.empty(len(me.vertices)*3); me.vertices.foreach_get('co', v); v = v.reshape(-1, 3)
        v = np.c_[v[:, 0], v[:, 2], -v[:, 1]]
        f = [tuple(p.vertices) for p in me.polygons]
        bpy.data.objects.remove(o, do_unlink=True)
        # Paler where the gum is stretched over a root or into a point, darker toward the lip.
        away = np.array([arch.up*(q[1]-arch(max(-1., min(1., q[0])))[1]) for q in v])
        near = np.min(np.abs(v[:, :1]-np.array(cuts)[None]), axis=1)
        edge = np.exp(-(away/.05)**2)
        root = np.exp(-(near/.05)**2)*ease(.02, .12, away)*(1-ease(.22, .42, away))
        c = rgb('#a8343f')[None]*(1-ease(.10, .50, away)*.55)[:, None]
        c = c+(rgb('#d9807c')-c)*(.42*edge+.34*root)[:, None]
        self.add(v, f, np.c_[near, np.clip(away, 0, 1)], GUM, float(lower), c)

    def tongue(self, wide=.40, tip=.05, floor=-.36, front=-.27, fork=0.):
        n, rows = 22, 24
        v, uv = [], []
        path = np.array([(-1.45, -.42), (-1.10, -.02), (-.78, .10), (-.50, .08), (front-.06, .03), (front, .0)])
        for j in range(rows+1):
            t = j/rows
            x = t*(len(path)-1); i = min(int(x), len(path)-2); g = x-i
            g = g*g*(3-2*g) if False else g
            z, y = path[i]*(1-g)+path[i+1]*g
            half = wide*(1-.16*t)*max(.02, 1-max(0, (t-.70)/.30)**2.6)**.5+tip*.2
            fat = .135*(1-.42*t)*max(.03, 1-max(0, (t-.78)/.22)**2.4)**.5
            for k in range(n):
                p = tau*k/n
                c, s = cos(p), sin(p)
                cx = math.copysign(abs(c)**.72, c)
                dip = .050*exp(-(cx/.13)**2)*ease(.0, .3, t)*(1-ease(.86, 1., t)) if s > 0 else 0
                rim = .055*cx*cx*(1-t*.4)
                v.append((half*cx, floor+y+fat*(s if s > 0 else s*.8)-dip+rim, z))
                uv.append((.5+.5*cx, t))
        f = [(j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i) for j in range(rows) for i in range(n)]
        v.append((0, floor, front+.004)); uv.append((.5, 1))
        f += [(rows*n+i, rows*n+(i+1) % n, len(v)-1) for i in range(n)]
        self.add(v, f, uv, TONGUE, 1., rgb('#b04450'))

    def throat(self):
        """A ribbed bag behind the teeth, seen from inside."""
        n, rows = 36, 16
        v, uv, c = [], [], []
        for j in range(rows+1):
            t = sin(pi/2*j/rows)
            k = sqrt(max(0, 1-t**2.3))
            z = -.22-1.75*t
            for i in range(n):
                p = tau*i/n
                rib = 1+.030*sin(t*46)*(1 if sin(p) > 0 else .4)*(1-t)
                v.append((1.24*k*cos(p)*rib, -.46+1.16*k*sin(p)*rib, z))
                uv.append((i/n, t))
        f = [(j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i) for j in range(rows) for i in range(n)]
        self.add(v, f, uv, THROAT, 0., rgb('#7a1d28'))

    def drool(self, top, foot, r=.0085):
        """A thread of spit. Its foot moves with the jaw, so it stretches as the mouth opens."""
        n, rows = 5, 14
        v, uv, low = [], [], []
        for j in range(rows+1):
            t = j/rows
            at = np.array(top)*(1-t)+np.array(foot)*t+np.array([0, 0, .02*sin(pi*t)])
            k = r*(1.9*(1-t)**6+1.9*t**6+.55+.9*exp(-((t-.56)/.07)**2))
            for i in range(n):
                p = tau*i/n
                v.append(at+np.array([k*cos(p), 0, k*sin(p)])); uv.append((i/n, t)); low.append(t)
        f = [tuple(reversed((j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i))) for j in range(rows) for i in range(n)]
        self.add(v, f, uv, DROOL, low, rgb('#fff6e8'))

    def write(self):
        objs, base = [], 0
        for v, f, uv, kind, lower, tint in self.pieces:
            me = bpy.data.meshes.new('piece')
            me.from_pydata(np.c_[v[:, 0], -v[:, 2], v[:, 1]], [], f)
            me.polygons.foreach_set('use_smooth', [True]*len(me.polygons))
            loops = np.empty(len(me.loops), int); me.loops.foreach_get('vertex_index', loops)
            a = me.uv_layers.new(name='UVMap'); a.data.foreach_set('uv', np.c_[uv[:, 0], uv[:, 1]][loops].ravel())
            b = me.uv_layers.new(name='UV2'); b.data.foreach_set('uv', np.c_[np.full(len(v), (kind+.5)/8), lower][loops].ravel())
            tone = me.color_attributes.new('Tone', 'FLOAT_COLOR', 'POINT')
            tone.data.foreach_set('color', np.c_[tint, np.ones(len(v))].ravel())
            o = bpy.data.objects.new('piece', me); bpy.context.scene.collection.objects.link(o)
            # Bake contact shadows with the jaw wide open, so the two rows do not darken each other.
            if lower.max() > .5 and kind != DROOL:
                o.location.z = -1.1
            objs.append((o, me, kind))
        scene = bpy.context.scene
        scene.render.engine = 'CYCLES'; scene.cycles.device = 'CPU'; scene.cycles.samples = 64; scene.cycles.use_denoising = False
        world = bpy.data.worlds.new('World'); scene.world = world; world.light_settings.distance = .26
        bpy.ops.object.select_all(action='DESELECT')
        for o, me, kind in objs:
            if kind in (THROAT, DROOL):
                o.hide_render = True
                continue
            ao = me.color_attributes.new('AO', 'FLOAT_COLOR', 'POINT')
            me.color_attributes.active_color = ao
            me.color_attributes.render_color_index = me.color_attributes.find('AO')
            o.select_set(True); bpy.context.view_layer.objects.active = o
        bpy.ops.object.bake(type='AO', target='VERTEX_COLORS')
        tris = 0
        for o, me, kind in objs:
            n = len(me.vertices)
            c = np.empty(n*4); me.color_attributes['Tone'].data.foreach_get('color', c); c = c.reshape(-1, 4)
            if me.color_attributes.get('AO'):
                a = np.empty(n*4); me.color_attributes['AO'].data.foreach_get('color', a); a = a.reshape(-1, 4)[:, 0]
                # Points buried inside a neighbour come out black. Let their surroundings decide instead.
                ends = np.empty(len(me.edges)*2, int); me.edges.foreach_get('vertices', ends); ends = ends.reshape(-1, 2)
                a = np.maximum(a, .42 if kind == GUM else .30)
                for _ in range(3 if kind == GUM else 1):
                    total, count = a.copy(), np.ones(n)
                    for i, j in ((0, 1), (1, 0)):
                        np.add.at(total, ends[:, i], a[ends[:, j]]); np.add.at(count, ends[:, i], 1)
                    a = total/count
                c[:, 3] = np.clip(a, .02, 1)
                me.color_attributes.remove(me.color_attributes['AO'])
            c[:, :3] = np.sqrt(np.clip(c[:, :3], 0, 1))
            me.color_attributes['Tone'].data.foreach_set('color', c.ravel())
            me.color_attributes.active_color = me.color_attributes['Tone']
            o.location.z = 0; o.hide_render = False
            tris += sum(len(p.vertices)-2 for p in me.polygons)
        bpy.ops.object.select_all(action='SELECT')
        bpy.context.view_layer.objects.active = objs[0][0]
        bpy.ops.object.join()
        o = bpy.context.object; o.name = 'Jaws'; o.data.name = 'Jaws'
        o.data.materials.append(bpy.data.materials.new('Mouth'))
        out = ART/('jaws_%s.glb' % self.name)
        bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', use_selection=True, export_yup=True, export_animations=False,
                                  export_vertex_color='NAME', export_vertex_color_name='Tone', export_all_vertex_colors=False, export_texcoords=True)
        print('%s: %dk triangles, %d KB' % (out.name, tris//1000, out.stat().st_size//1024))


def fresh():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def both(m, arch, rows):
    """Plant mirrored pairs from (style, x, width, depth, length, options) and return where they stand."""
    xs = []
    for style, x, w, d, length, opts in rows:
        for s in (-1, 1):
            o = dict(opts)
            if 'lean' in o:
                o['lean'] *= s
            m.plant(arch, style, s*x, w, d, length, **o)
            if not o.get('back'):
                xs.append(s*x)
    return sorted(xs)


def rose():
    fresh()
    m = Mouth('rose', 4)
    up, low = Arch(1, .17, 0), Arch(-1, .26, 0)
    a = both(m, up, [('incisor', .078, .150, .115, .175, {}), ('incisor', .228, .145, .115, .195, {'lean': .03}),
                     ('canine', .415, .190, .180, .47, {'lean': .05, 'free': True}), ('blade', .600, .175, .115, .235, {}), ('blade', .765, .160, .115, .205, {}), ('blade', .905, .125, .095, .14, {})])
    b = both(m, low, [('incisor', .062, .120, .100, .135, {}), ('incisor', .183, .122, .100, .150, {'lean': .04}),
                      ('canine', .322, .165, .160, .36, {'lean': .10}), ('blade', .490, .165, .110, .205, {}), ('blade', .655, .165, .110, .205, {}), ('blade', .815, .150, .100, .165, {}), ('blade', .945, .105, .085, .11, {})])
    m.gums(up, a); m.gums(low, b)
    m.tongue(); m.throat()
    for x, y, z, X, Y in ((-.40, -.30, -.15, -.35, -.10), (.41, -.30, -.15, .30, -.10), (.60, -.08, -.26, .62, -.10), (-.17, .0, -.12, -.12, -.10)):
        m.drool((x, y, z), (X, Y, z+.02), .0075)
    m.write()


def crab():
    fresh()
    m = Mouth('crab', 21)
    up, low = Arch(1, .17, 0), Arch(-1, .26, 0)
    r = random.Random(3)
    a, b = [], []
    for arch, size, at in ((up, 1., a), (low, .86, b)):
        x = -.93 if arch is up else -.86
        while x < .95:
            k = .55+.55*lens(x)
            w = .135*(.8+.3*k)*r.uniform(.92, 1.1)
            length = .36*k*size*r.uniform(.74, 1.18)
            m.plant(arch, 'shark', x, w*1.25, .115, length, lean=r.uniform(-.10, .10)+.06*x, hook=r.uniform(.7, 1.1))
            at.append(x)
            # The next row waits behind, lying back.
            m.plant(arch, 'shark', x+w*.55, w, .09, length*.72, back=.13, hook=1.5, lean=r.uniform(-.1, .1))
            x += w*1.12+r.uniform(.01, .045)
    m.gums(up, a); m.gums(low, b)
    m.tongue(.34, .05, -.40, -.42); m.throat()
    for x, X in ((-.33, -.30), (.38, .44), (.02, .05)):
        m.drool((x, -.12, -.15), (X, -.12, -.14), .0075)
    m.write()


def squid():
    fresh()
    m = Mouth('squid', 8)
    up, low = Arch(1, .17, 0, .10, .34), Arch(-1, .26, 0, .10, .34)
    r = random.Random(12)
    a, b = [], []
    # Two long tusks rise from the lower jaw outside the upper lip. Everything else stays behind the lips.
    for arch, spots, at in ((up, [(-.86, .22), (-.68, .34), (-.50, .27), (-.31, .46), (-.12, .28), (.07, .37), (.25, .25), (.43, .48), (.62, .30), (.80, .25)], a),
                            (low, [(-.80, .24), (-.60, .31), (-.375, .66), (-.19, .24), (.0, .32), (.19, .23), (.365, .62), (.58, .33), (.78, .24)], b)):
        for x, length in spots:
            tusk = length > .55
            w = .150 if tusk else .078+.10*length
            m.plant(arch, 'needle', x+r.uniform(-.012, .012), w, w, length, lean=(.10 if x > 0 else -.10) if tusk else r.uniform(-.10, .10), hook=.75 if tusk else r.uniform(.5, 1.0), free=tusk)
            at.append(x)
    m.gums(up, a, thick=.074); m.gums(low, b, thick=.074)
    m.tongue(.26, .03, -.36, -.40); m.throat()
    m.drool((-.31, -.30, -.12), (-.20, -.10, -.12), .0075); m.drool((.43, -.30, -.14), (.52, -.10, -.14), .0075)
    m.write()


def moth():
    fresh()
    m = Mouth('moth', 6)
    up, low = Arch(1, .17, 0), Arch(-1, .26, 0)
    a = both(m, up, [('blade', .085, .150, .095, .200, {'lean': -.05}), ('blade', .225, .105, .085, .135, {}),
                     ('canine', .400, .150, .150, .62, {'lean': .02, 'hook': .9, 'free': True}), ('blade', .575, .150, .105, .24, {}), ('blade', .735, .150, .105, .21, {}), ('blade', .880, .120, .09, .14, {})])
    b = both(m, low, [('incisor', .055, .100, .090, .100, {}), ('incisor', .160, .100, .090, .110, {}),
                      ('canine', .290, .130, .130, .34, {'lean': .08}), ('blade', .440, .140, .105, .19, {}), ('blade', .600, .150, .105, .20, {}), ('blade', .760, .145, .100, .17, {}), ('blade', .900, .115, .085, .12, {})])
    m.gums(up, a); m.gums(low, b)
    m.tongue(.25, .02, -.38, -.22); m.throat()
    m.drool((-.39, -.40, -.14), (-.31, -.12, -.12), .0070); m.drool((.39, -.40, -.14), (.32, -.12, -.12), .0070)
    m.write()


if __name__ == '__main__':
    for make in (rose, crab, squid, moth):
        make()
