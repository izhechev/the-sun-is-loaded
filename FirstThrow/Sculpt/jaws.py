# Mouths for the creatures: fat teeth with round points in a soft pink gum, a tongue like a cushion and a throat.
# Units are half a mouth width. X right, Y up, Z out toward the player. mouth.gdshader wraps this onto each face
# and drops everything marked "lower" when the jaw opens.
#
#   rose   two fat fangs with small round teeth between them
#   crab   a crooked row of thick triangles
#   squid  uneven pegs and two big tusks that stick out over the upper lip
#   moth   two long fangs and hardly anything else
#   toad   a long, crooked fence of small thorns, with two hooks among them
#   bat    two needles, and a few crumbs beside them
#   puffer big triangles that fit into each other like a bear trap, and two that stay outside
#   cinder thorns of all sizes, as if somebody had broken a plate, and two crooked tusks
import math, random
from math import sin, cos, pi, tau, exp, sqrt
from pathlib import Path
import bpy
import numpy as np

ART = Path(__file__).resolve().parents[1]/'Game'/'art'
ENAMEL, GUM, TONGUE, THROAT, FANG, TUSK = range(6)  # a fang hangs over the lower lip, a tusk over the upper one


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


def tooth(w, d, length, tip=.30, hook=1., lean=0., n=18):
    """One tooth pointing along +Y with its gum line at y=0: a fat cone with a round point. `tip` is how thick that point is."""
    ts = np.array([-.46, -.14, 0, .10, .22, .35, .48, .61, .73, .83, .905, .955, .985, 1.])
    u = np.maximum(ts, 0)
    k = np.maximum((1-tip)*(1-u**1.25)**.85+tip*np.sqrt(1-u**9), .0)*(1+.05*np.exp(-((u-.10)/.16)**2))
    axis = np.c_[length*lean*u, length*ts, length*(.12*u-.26*hook*u*u)]
    t = np.gradient(axis, axis=0); t /= np.linalg.norm(t, axis=1)[:, None]
    side = np.array([1., 0, 0])-t*t[:, :1]; side /= np.linalg.norm(side, axis=1)[:, None]
    out = np.cross(side, t)
    v, uv = [], []
    for j in range(len(ts)-1):
        for i in range(n):
            c, s = cos(tau*i/n), sin(tau*i/n)
            v.append(axis[j]+side[j]*w/2*k[j]*c+out[j]*d/2*k[j]*s); uv.append((.5+.5*c, (ts[j]+.46)/1.46))
    m = len(ts)-1
    f = [(j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i) for j in range(m-1) for i in range(n)]
    v.append(axis[-1]); uv.append((.5, 1.))
    f += [((m-1)*n+i, (m-1)*n+(i+1) % n, len(v)-1) for i in range(n)]
    return np.array(v), [tuple(reversed(q)) for q in f], np.array(uv)


class Mouth:
    def __init__(self, name, seed):
        self.name, self.rng = name, random.Random(seed)
        self.pieces, self.blobs = [], {0: [], 1: []}

    def add(self, v, f, uv, kind, lower, tint):
        self.pieces.append((np.asarray(v, float), f, np.asarray(uv, float), kind, np.broadcast_to(np.asarray(lower, float), (len(v),)), np.broadcast_to(tint, (len(v), 3))))

    def plant(self, arch, x, w, d, length, free=False, **k):
        """Set a tooth in the arch. It leans with the curve of the jaw, and no two are quite the same."""
        r = self.rng
        root = arch(x)
        length *= r.uniform(.93, 1.07)
        v, f, uv = tooth(w*r.uniform(.95, 1.05), d, length, **k)
        # Turn to follow the arch, then tip a little at random.
        yaw = math.atan(2*arch.bow*x)*.72+r.uniform(-.07, .07)
        roll = r.uniform(-.09, .09)
        c, s = cos(yaw), sin(yaw)
        v = v@np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]]).T
        c, s = cos(roll), sin(roll)
        v = v@np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]]).T
        if arch.up > 0:
            v = v*np.array([1, -1, 1]); f = [tuple(reversed(q)) for q in f]
        lower = 0. if arch.up > 0 else 1.
        self.add(v+root, f, uv, (FANG if arch.up > 0 else TUSK) if free else ENAMEL, lower, rgb('#ffffff'))
        # The gum hugs it: a cushion over the root and a collar around the neck.
        blob = self.blobs[int(lower)]
        up = arch.up
        out = np.array([sin(yaw), 0, cos(yaw)])
        blob.append((root+np.array([0, up*(.13+.06*length), 0])+out*d*.12, (w*.56, .15+.12*length, d*.66), yaw))

    def gums(self, arch, cuts, reach=.52, thick=.082, voxel=.0165):
        """Fuse a ridge and the cushions over the roots into one soft surface."""
        lower = arch.up < 0
        blob = self.blobs[int(lower)]
        xs = np.linspace(-1.12, 1.12, 57)
        for x in xs:
            p = arch(np.clip(x, -1.12, 1.12))
            yaw = math.atan(2*arch.bow*x)*.72
            blob.append((p+np.array([0, arch.up*.115, -.012]), (.062, .098, thick), yaw))
            blob.append((p+np.array([0, arch.up*(.10+reach*.5), -.030]), (.066, reach*.5, thick*.92), yaw))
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
        for kind, opts in (('REMESH', {'mode': 'VOXEL', 'voxel_size': voxel}), ('SMOOTH', {'iterations': 9, 'factor': .5}), ('DECIMATE', {'ratio': .22})):
            m = o.modifiers.new(kind, kind)
            for key, value in opts.items():
                setattr(m, key, value)
            bpy.ops.object.modifier_apply(modifier=m.name)
        me = o.data
        v = np.empty(len(me.vertices)*3); me.vertices.foreach_get('co', v); v = v.reshape(-1, 3)
        v = np.c_[v[:, 0], v[:, 2], -v[:, 1]]
        f = [tuple(p.vertices) for p in me.polygons]
        bpy.data.objects.remove(o, do_unlink=True)
        # Paler where the gum is stretched over a root, darker toward the lip.
        away = np.array([arch.up*(q[1]-arch(max(-1., min(1., q[0])))[1]) for q in v])
        near = np.min(np.abs(v[:, :1]-np.array(cuts)[None]), axis=1)
        edge = np.exp(-(away/.05)**2)
        root = np.exp(-(near/.05)**2)*ease(.02, .12, away)*(1-ease(.22, .42, away))
        c = rgb('#e8506e')[None]*(1-ease(.10, .50, away)*.45)[:, None]
        c = c+(rgb('#ff9aa8')-c)*(.45*edge+.45*root)[:, None]
        self.add(v, f, np.c_[near, np.clip(away, 0, 1)], GUM, float(lower), c)

    def tongue(self, wide=.46, tip=.07, floor=-.36, front=-.24):
        n, rows = 22, 24
        v, uv = [], []
        path = np.array([(-1.45, -.42), (-1.10, -.02), (-.78, .10), (-.50, .08), (front-.06, .03), (front, .0)])
        for j in range(rows+1):
            t = j/rows
            x = t*(len(path)-1); i = min(int(x), len(path)-2); g = x-i
            z, y = path[i]*(1-g)+path[i+1]*g
            half = wide*(1-.16*t)*max(.02, 1-max(0, (t-.70)/.30)**2.6)**.5+tip*.2
            fat = .180*(1-.30*t)*max(.03, 1-max(0, (t-.78)/.22)**2.4)**.5
            for k in range(n):
                p = tau*k/n
                c, s = cos(p), sin(p)
                cx = math.copysign(abs(c)**.72, c)
                dip = .060*exp(-(cx/.16)**2)*ease(.0, .3, t)*(1-ease(.86, 1., t)) if s > 0 else 0
                v.append((half*cx, floor+y+fat*(s if s > 0 else s*.8)-dip, z))
                uv.append((.5+.5*cx, t))
        f = [(j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i) for j in range(rows) for i in range(n)]
        v.append((0, floor, front+.004)); uv.append((.5, 1))
        f += [(rows*n+i, rows*n+(i+1) % n, len(v)-1) for i in range(n)]
        self.add(v, f, uv, TONGUE, 1., rgb('#ff6d86'))

    def throat(self):
        """A smooth bag behind the teeth, seen from inside."""
        n, rows = 36, 16
        v, uv, c = [], [], []
        for j in range(rows+1):
            t = sin(pi/2*j/rows)
            k = sqrt(max(0, 1-t**2.3))
            z = -.22-1.75*t
            for i in range(n):
                p = tau*i/n
                v.append((1.24*k*cos(p), -.46+1.16*k*sin(p), z))
                uv.append((i/n, t))
        f = [(j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i) for j in range(rows) for i in range(n)]
        self.add(v, f, uv, THROAT, 0., rgb('#6a1440'))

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
            if lower.max() > .5:
                o.location.z = -1.1
            objs.append((o, me, kind))
        scene = bpy.context.scene
        scene.render.engine = 'CYCLES'; scene.cycles.device = 'CPU'; scene.cycles.samples = 64; scene.cycles.use_denoising = False
        world = bpy.data.worlds.new('World'); scene.world = world; world.light_settings.distance = .26
        bpy.ops.object.select_all(action='DESELECT')
        for o, me, kind in objs:
            if kind == THROAT:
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
    """Plant mirrored pairs from (x, width, length, options) and return where they stand."""
    xs = []
    for x, w, length, opts in rows:
        for s in (-1, 1):
            o = dict(opts)
            if 'lean' in o:
                o['lean'] *= s
            m.plant(arch, s*x, w, w*.90, length, **o)
            xs.append(s*x)
    return sorted(xs)


def row(m, arch, rows):
    for x, w, length, opts in rows:
        m.plant(arch, x, w, w*.90, length, **opts)
    return [q[0] for q in rows]


UP, LOW = Arch(1, .17, 0), Arch(-1, .26, 0)


def finish(m, a, b, thick=.100, **k):
    m.gums(UP, a, thick=thick); m.gums(LOW, b, thick=thick)
    m.tongue(**k); m.throat(); m.write()


def rose():
    fresh()
    m = Mouth('rose', 4)
    a = both(m, UP, [(.135, .215, .165, {'tip': .55}), (.440, .300, .560, {'lean': .04, 'free': True, 'tip': .26}), (.710, .220, .220, {'tip': .42}), (.915, .150, .130, {'tip': .5})])
    b = both(m, LOW, [(.105, .180, .140, {'tip': .55}), (.330, .225, .330, {'lean': .08, 'tip': .28}), (.565, .205, .190, {'tip': .45}), (.785, .190, .170, {'tip': .45}), (.950, .120, .100, {'tip': .5})])
    finish(m, a, b)


def crab():
    fresh()
    m = Mouth('crab', 21)
    a = row(m, UP, [(-.88, .19, .17, {}), (-.66, .24, .30, {'lean': .10}), (-.405, .27, .40, {}), (-.135, .25, .30, {'lean': -.08}), (.130, .27, .43, {}), (.395, .25, .32, {'lean': .10}), (.645, .24, .36, {}), (.875, .19, .18, {})])
    b = row(m, LOW, [(-.80, .20, .20, {}), (-.55, .24, .32, {'lean': -.10}), (-.285, .24, .24, {}), (-.010, .26, .35, {'lean': .06}), (.265, .24, .26, {}), (.525, .25, .34, {'lean': -.08}), (.780, .20, .19, {})])
    finish(m, a, b, wide=.40, floor=-.40, front=-.36)


def squid():
    fresh()
    m = Mouth('squid', 8)
    a = row(m, UP, [(-.82, .18, .22, {}), (-.58, .21, .34, {'lean': -.08}), (-.30, .20, .24, {}), (-.03, .23, .40, {}), (.25, .20, .25, {'lean': .08}), (.53, .22, .37, {}), (.80, .18, .22, {})])
    b = row(m, LOW, [(-.72, .19, .22, {}), (-.42, .28, .48, {'lean': -.10, 'free': True, 'hook': .6, 'tip': .26}), (-.13, .20, .22, {}), (.13, .21, .27, {}), (.41, .27, .44, {'lean': .10, 'free': True, 'hook': .6, 'tip': .26}), (.71, .19, .24, {})])
    finish(m, a, b, wide=.36, floor=-.38, front=-.34)


def moth():
    fresh()
    m = Mouth('moth', 6)
    a = both(m, UP, [(.125, .200, .150, {'tip': .55}), (.405, .270, .640, {'lean': .02, 'hook': .8, 'free': True, 'tip': .20}), (.680, .210, .220, {'tip': .42}), (.890, .160, .140, {'tip': .5})])
    b = both(m, LOW, [(.095, .165, .120, {'tip': .55}), (.300, .205, .280, {'lean': .06, 'tip': .30}), (.530, .200, .180, {'tip': .45}), (.755, .190, .165, {'tip': .45}), (.935, .125, .110, {'tip': .5})])
    finish(m, a, b, wide=.36, floor=-.38, front=-.24)


def toad():
    fresh()
    m = Mouth('toad', 31)
    a = row(m, UP, [(-.93, .13, .13, {'tip': .4}), (-.78, .15, .20, {}), (-.61, .16, .17, {'lean': .10}), (-.42, .21, .44, {'lean': .05, 'free': True, 'tip': .24}), (-.23, .15, .19, {}), (-.07, .15, .24, {}), (.09, .14, .17, {'lean': -.08}), (.25, .16, .22, {}), (.44, .21, .40, {'lean': -.05, 'free': True, 'tip': .24}), (.62, .16, .21, {}), (.79, .15, .16, {}), (.93, .12, .12, {'tip': .4})])
    b = row(m, LOW, [(-.86, .14, .15, {}), (-.68, .16, .24, {'lean': -.08}), (-.50, .15, .18, {}), (-.31, .16, .26, {}), (-.13, .14, .17, {}), (.03, .16, .24, {'lean': .06}), (.20, .14, .16, {}), (.36, .16, .27, {}), (.55, .15, .18, {}), (.72, .16, .22, {'lean': .08}), (.88, .13, .14, {})])
    finish(m, a, b, wide=.50, floor=-.40, front=-.30)


def bat():
    fresh()
    m = Mouth('bat', 12)
    a = both(m, UP, [(.120, .170, .130, {'tip': .5}), (.360, .235, .700, {'lean': .02, 'hook': .7, 'free': True, 'tip': .16}), (.610, .190, .260, {'tip': .34}), (.840, .165, .160, {'tip': .45})])
    b = both(m, LOW, [(.090, .150, .120, {'tip': .5}), (.270, .190, .340, {'lean': .06, 'tip': .24}), (.500, .175, .190, {'tip': .4}), (.720, .170, .170, {'tip': .4}), (.910, .120, .110, {'tip': .5})])
    finish(m, a, b, wide=.36, floor=-.38, front=-.24)


def puffer():
    fresh()
    m = Mouth('puffer', 17)
    a = row(m, UP, [(-.80, .28, .24, {'tip': .22}), (-.47, .33, .40, {'tip': .18, 'lean': .05}), (-.13, .33, .36, {'tip': .18}), (.21, .33, .43, {'tip': .18}), (.54, .31, .34, {'tip': .20, 'lean': -.05}), (.83, .25, .22, {'tip': .24})])
    b = row(m, LOW, [(-.64, .29, .30, {'tip': .20}), (-.33, .36, .50, {'tip': .18, 'free': True, 'hook': .5}), (.03, .30, .30, {'tip': .18}), (.40, .35, .46, {'tip': .18, 'free': True, 'hook': .5}), (.72, .26, .25, {'tip': .22})])
    finish(m, a, b, wide=.40, floor=-.38, front=-.34)


def cinder():
    fresh()
    m = Mouth('cinder', 44)
    a = row(m, UP, [(-.86, .17, .20, {}), (-.66, .23, .42, {'lean': .12, 'tip': .20}), (-.42, .19, .24, {}), (-.20, .24, .50, {'tip': .18, 'lean': .06}), (.04, .19, .22, {'lean': -.10}), (.27, .23, .39, {'tip': .20}), (.50, .19, .27, {}), (.72, .22, .44, {'lean': -.12, 'tip': .20}), (.90, .15, .17, {})])
    b = row(m, LOW, [(-.76, .20, .26, {'lean': -.12}), (-.51, .27, .58, {'tip': .18, 'lean': -.06, 'free': True, 'hook': .5}), (-.27, .18, .22, {}), (-.07, .22, .33, {'lean': .10, 'tip': .20}), (.16, .19, .24, {}), (.40, .28, .50, {'tip': .18, 'lean': .08, 'free': True, 'hook': .5}), (.65, .18, .23, {}), (.82, .18, .27, {'lean': .12})])
    finish(m, a, b, wide=.42, floor=-.40, front=-.34)


if __name__ == '__main__':
    import sys
    for make in (rose, crab, squid, moth, toad, bat, puffer, cinder):
        if len(sys.argv) < 2 or make.__name__ in sys.argv[1:]:
            make()
