# Your hand: a fat glove with a doughnut for a cuff, and the sun it holds. The skeleton and the throw stay as they are in
# Game/art/glove.glb; only what is wrapped around the bones is made here. Axes are Blender's: X right, Z up, -Y toward you.
from toy import *
from clay import Clay, lighten
import bpy

FILE = str(ART/'glove.glb')
TEAL, AQUA, MINT, CREAM, GOLD, VIOLET, CORAL = '#0f9ca8', '#2cd0c4', '#9af6d8', '#fff0d4', '#ffc23c', '#6a48dc', '#ff7a4a'
FAT = {'index': .0170, 'middle': .0176, 'ring': .0168, 'little': .0154, 'thumb': .0186}


def skeleton():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=FILE)
    arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
    for o in list(bpy.data.objects):
        if o.type == 'MESH':
            bpy.data.objects.remove(o)
    m = arm.matrix_world
    return arm, {b.name: (np.array(m@b.head_local), np.array(m@b.tail_local)) for b in arm.data.bones}


def hand(bones):
    c = Clay((-.035, -.075, -.115), (.185, .110, .100), .0021)
    wrist, grip = bones['R_hand']
    for name, r in FAT.items():
        joints = [bones['R_%s_%d' % (name, i)][0] for i in (1, 2, 3)]+[bones['R_%s_3' % name][1]]
        if name == 'thumb':
            c.egg(joints[0]+(wrist-joints[0])*.10, (.0245,)*3, k=.012)
        else:
            c.rope([wrist+(grip-wrist)*.35, joints[0]], [.0265, .0215], k=.022, n=10)
        c.rope(joints, [r*1.06, r, r*.98, r*1.03], k=.0045 if name != 'thumb' else .012, n=22)
    c.egg((wrist+bones['R_middle_1'][0])/2+np.array([.002, .004, 0]), (.036, .032, .040), k=.02)
    h = c.hide(0).smooth(3)
    crease = np.clip(-h.height(6)*220, 0, 1)
    low = lighten(h, 9000)
    from scipy.spatial import cKDTree
    near = cKDTree(h.v).query(low.v, k=5)[1]
    dark = crease[near].mean(1)
    tip = np.min([np.linalg.norm(low.v-bones['R_%s_3' % n][1], axis=1) for n in FAT], 0)
    tone = mix(MINT, AQUA, ease(.006, .040, tip))
    tone = mix(tone, TEAL, .85*ease(.045, .125, tip))*(1-.55*dark)[:, None]
    return Shape([('Gunmetal', low.v, [tuple(q) for q in low.f.tolist()], tone, True)])


def along(shape, at, way):
    """Stand something that was built along +Y on the bone."""
    y = np.array(way, float); y /= np.linalg.norm(y)
    x = np.cross(y, (0, 1., 0)); x /= np.linalg.norm(x)
    m = np.stack([x, y, np.cross(x, y)], 1)
    return shape.map(lambda v: v@m.T+np.array(at))


def sleeve(bones):
    elbow, wrist = bones['R_forearm']
    way = elbow-wrist
    o = ring('Leather', .0370, .0165, CREAM, 44, 14).move(0, .010, 0)+ring('Brass', .0385, .0080, GOLD, 44, 10).move(0, .031, 0)
    prof = [(.0330, .024), (.0350, .034)]
    for i in range(7):
        y = .042+.040*i; r = .0400+.0034*i
        prof += [(r*.93, y), (r*1.05, y+.012), (r*1.05, y+.026), (r*.93, y+.037)]
    o += lathe('Leather', [(p[0], p[1]) for p in smooth_path([(x, y, 0) for x, y in prof], 90)], lambda v: mix(VIOLET, '#a48af8', ease(.040, .052, np.hypot(v[:, 0], v[:, 2])-.09*np.clip(v[:, 1]-.05, 0, 1))), 40, cap=False)
    for i in range(3):
        o += ball('Brass', .0062, .0062, .0062, CORAL, 14, 9).move(0, .010, .0515).turn(y=-.75+.75*i+2.6)
    return along(o, wrist, way)


def button(bones):
    """A star on the back of the hand."""
    o = ball('Brass', .0150, .0150, .0060, GOLD, 26, 10)+ring('Brass', .0150, .0030, '#ffe08a', 30, 8).turn(x=pi/2)
    for i in range(5):
        o += ball('Leather', .0026, .0052, .0022, CORAL, 10, 7).move(0, .0052, .0056).turn(z=tau*i/5)
    p = (bones['R_hand'][0]+bones['R_index_1'][0])/2
    return o.map(lambda v: np.c_[v[:, 0], -v[:, 2], v[:, 1]]).move(*(p+np.array([.016, -.0245, .012])))


def dial():
    """The sun you are about to throw, seen from behind its ring."""
    o = ball('Amber', .0330, .0330, .0130, lambda v: mix('#fff0a0', '#ffa428', ease(.006, .032, np.hypot(v[:, 0], v[:, 1]))), 36, 14)+ring('Brass', .0345, .0056, GOLD, 44, 10).turn(x=pi/2)
    for i in range(10):
        o += turned_('Ray', [(.0070, 0), (.0058, .0055), (0, .0125 if i % 2 else .0155)], '#ff9a2a' if i % 2 else '#ffc83c', 11, 8).move(0, .0375, 0).turn(z=tau*i/10)
    return o.map(lambda v: np.c_[v[:, 0], -v[:, 2], v[:, 1]])


def weigh(v, bones, soft=.0042):
    """How much each bone pulls on each point: the nearest ones win, softly."""
    names = list(bones)
    d = []
    for n in names:
        a, b = bones[n]
        t = np.clip(((v-a)@(b-a))/((b-a)@(b-a)), 0, 1)
        d.append(np.linalg.norm(v-(a+t[:, None]*(b-a)), axis=1))
    d = np.array(d).T
    w = np.exp(-(d-d.min(1)[:, None])/soft)
    order = np.argsort(-w, 1)[:, :4]
    keep = np.zeros_like(w); np.put_along_axis(keep, order, np.take_along_axis(w, order, 1), 1)
    keep[keep < .02] = 0
    return names, keep/keep.sum(1)[:, None]


def pack(arm, bones, parts, file):
    """Wrap (name, shape, which bones pull on it) around the skeleton and write it down. A part without bones stays in the fingers."""
    scene = bpy.context.scene
    for name, shape, skin in parts:
        by = {}
        for f, v, q, c, _ in shape.parts:
            by.setdefault(f, []).append((v, q, c))
        for finish, chunks in by.items():
            v = np.concatenate([a for a, *_ in chunks]); c = np.concatenate([a for *_, a in chunks]); faces, base = [], 0
            for a, q, _ in chunks:
                faces += [tuple(i+base for i in f) for f in q]; base += len(a)
            me = bpy.data.meshes.new(name+finish); me.from_pydata(v, [], faces)
            me.polygons.foreach_set('use_smooth', [True]*len(faces))
            tone = me.color_attributes.new('Tone', 'FLOAT_COLOR', 'POINT')
            tone.data.foreach_set('color', np.c_[np.sqrt(np.clip(c, 0, 1)), np.ones(len(c))].ravel())
            me.color_attributes.render_color_index = 0; me.color_attributes.active_color_index = 0
            me.materials.append(bpy.data.materials.get(finish) or bpy.data.materials.new(finish))
            me.validate()
            o = bpy.data.objects.new(name+'_'+finish, me); scene.collection.objects.link(o)
            if skin is not None:
                names, w = weigh(v, {k: bones[k] for k in skin} if skin else bones)
                for i, n in enumerate(names):
                    g = o.vertex_groups.new(name=n)
                    for j in np.nonzero(w[:, i])[0]:
                        g.add([int(j)], float(w[j, i]), 'REPLACE')
                o.parent = arm
                o.modifiers.new('Armature', 'ARMATURE').object = arm
            print(o.name, len(v), len(faces))
    for m in list(bpy.data.materials):
        if m.users == 0:
            bpy.data.materials.remove(m)
    bpy.ops.export_scene.gltf(filepath=file, export_format='GLB', export_animations=True, export_force_sampling=False, export_skins=True,
                              export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_materials='EXPORT', export_yup=True, export_apply=False,
                              export_animation_mode='ACTIONS', export_optimize_animation_size=False, export_def_bones=False)


def build():
    arm, bones = skeleton()
    pack(arm, bones, [('Hand', hand(bones), []), ('Sleeve', sleeve(bones), ['R_forearm']), ('Button', button(bones), ['R_hand']), ('Dial', dial(), None)], FILE)


if __name__ == '__main__':
    build()
