import bpy as b, math, random, os
from math import sin,cos,pi,tau
from mathutils import Vector
from pathlib import Path
src=Path(__file__).parent
out=src.parent/'Game/art'
b.ops.wm.read_factory_settings(use_empty=True)
random.seed(123)
mats={}
def mat(code):
 if code in mats:return mats[code]
 rgb=tuple((int(code[i:i+2],16)/255)**2.2 for i in [0,2,4])+(1,)
 m=b.data.materials.new(code);m.use_nodes=True;m.diffuse_color=rgb
 s=m.node_tree.nodes.get('Principled BSDF').inputs
 s['Base Color'].default_value=rgb;s['Roughness'].default_value=.3 if code in ['24183b','ffffed','453785'] else .49
 if code=='edaa4b':s['Metallic'].default_value=.65
 if code.endswith('+'):
  s['Emission Color'].default_value=rgb;s['Emission Strength'].default_value=2.2
 mats[code]=m
 return m
def V(p):return Vector((p[0],-p[2],p[1]))
def root(name,at=(0,0,0)):
 o=b.data.objects.new(name,None);col.objects.link(o);o.location=V(at);return o
def start(name):
 global col,R,parts
 col=b.data.collections.new(name);b.context.scene.collection.children.link(col)
 parts={};R=root(name)
def mesh(p,c,v,f):
 vs,fs=parts.setdefault((p,c),([],[]));n=len(vs);vs.extend(v);fs.extend([tuple(n+i for i in face) for face in f])
def finish(name):
 for (parent,c),(v,f) in parts.items():
  data=b.data.meshes.new(c);data.from_pydata(v,[],f);data.update()
  obj=b.data.objects.new(parent.name+'_'+c.rstrip('+'),data);col.objects.link(obj)
  obj.parent=parent;data.materials.append(mat(c))
  for face in data.polygons:face.use_smooth=True
 b.ops.object.select_all(action='DESELECT')
 for o in col.objects:o.select_set(True)
 b.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',use_selection=True,export_yup=True,export_animations=False,export_cameras=False,export_lights=False)
def bands(p,c,rows):
 n=len(rows[0]);f=[]
 for j in range(len(rows)-1):
  for i in range(n):
   k=j*n+i;l=j*n+(i+1)%n;f.append((k,l,l+n,k+n))
 f.extend([tuple(reversed(range(n))),tuple(range((len(rows)-1)*n,len(rows)*n))])
 mesh(p,c,[x for r in rows for x in r],f)
def lathe(p,c,pos,profile,n=24,lobes=0):
 a=V(pos);rows=[]
 for y,x,z in profile:
  row=[]
  for i in range(n):
   t=tau*i/n;d=1+lobes*cos(8*t)
   row.append(a+Vector((x*d*cos(t),z*d*sin(t),y)))
  rows.append(row)
 bands(p,c,rows)
def egg(p,c,pos,scale,n=16):
 x,y,z=scale
 lathe(p,c,pos,[(sin(t)*y,cos(t)*x,cos(t)*z) for t in [-1.565+3.13*j/(n//2) for j in range(n//2+1)]],n)
def bead(p,c,pos,r,n=12):egg(p,c,pos,(r,r,r),n)
def tube(p,c,path,radii,n=10):
 pts=list(map(V,path));rows=[];u=None
 for i,a in enumerate(pts):
  ab=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
  u=ab.orthogonal().normalized() if u is None else (u-ab*u.dot(ab)).normalized()
  v=ab.cross(u);r=radii[i] if isinstance(radii,list) else radii
  rows.append([a+r*(cos(tau*k/n)*u+sin(tau*k/n)*v) for k in range(n)])
 bands(p,c,rows)
def ring(p,c,pos,r,w,vertical=False,n=48):
 x,y,z=pos
 tube(p,c,[(x+r*cos(a),y+(r*sin(a) if vertical else 0),z+(0 if vertical else r*sin(a))) for a in [tau*i/n for i in range(n+1)]],w,8)
def arm(name,at):
 o=root(name,at);o.parent=R;return o
gold='edaa4b';ink='24183b';white='ffffed';glow='66ffee+';pearl='fff3cd';red='ed4451';pink='ff7881'
def eyes(p,x,y,z,r,iris):
 for s in [-1,1]:
  a=x*s
  egg(p,ink,(a,y,z),(r,.99*r,.76*r),24)
  egg(p,iris,(a,y-.05*r,z+.36*r),(.83*r,.88*r,.52*r),20)
  egg(p,ink,(a-.09*r,y+.07*r,z+.51*r),(.67*r,.76*r,.5*r),20)
  bead(p,white,(a-.34*r,y+.36*r,z+.95*r),.24*r)
  bead(p,white,(a+.24*r,y-.26*r,z+.94*r),.105*r)
def coral(p,x,y,z,h,c):
 for side in [-1,1]:
  path=[(x,y,z),(x+side*.08*h,y+.28*h,z),(x+side*.32*h,y+.42*h,z),(x+side*.34*h,y+.77*h,z-.05*h)]
  tube(p,c,path,[.115*h,.105*h,.08*h,.054*h],8);bead(p,pink,path[-1],.056*h,8)
  path=[path[2],(x+side*.51*h,y+.51*h,z),(x+side*.55*h,y+.65*h,z)]
  tube(p,c,path,[.067*h,.06*h,.038*h],7);bead(p,pink,path[-1],.04*h,8)
 tube(p,c,[(x,y,z),(x,y+.6*h,z),(x-.08*h,y+h,z)],[.115*h,.082*h,.065*h])
 bead(p,pink,(x-.08*h,y+h,z),.066*h,8)
start('CoralCrab')
egg(R,'922d50',(0,-.045,0),(.677,.382,.51),32)
egg(R,'ffb16b',(0,-.125,.081),(.635,.289,.48),32)
lathe(R,red,(0,0,0),[(-.09,.59,.46),(0,.75,.56),(.11,.7,.53),(.34,.52,.36),(.44,.25,.19),(.46,.02,.02)],40,.034)
for s in [-1,1]:
 for j in range(3):
  a=(.51*s,-.12,.25-.22*j);q=(s*(.96-j*.056),-.28,.39-.39*j);tip=(s*(.86-j*.06),-.67,.51-.47*j)
  tube(R,red,[a,q,tip],[.124,.092,.012]);bead(R,'ff8061',q,.098)
 for i in range(3):
  bead(R,'ffb566',(s*(.57-i*.09),.121+i*.07,.332+i*.021),.041-i*.006)
 claw=arm('PincerL' if s==-1 else 'PincerR',(s*.55,0,.03))
 tube(claw,'bc2842',[(0,0,0),(s*.39,.04,.16),(s*.48,.18,.28)],[.14,.11,.14])
 egg(claw,red,(s*.49,.25,.32),(.259,.233,.237),24)
 tube(claw,red,[(s*.61,.27,.3),(s*.72,.51,.28),(s*.57,.76,.26)],[.18,.137,.015],16)
 tube(claw,'ff7661',[(s*.42,.29,.33),(s*.29,.48,.36),(s*.37,.61,.36)],[.146,.092,.01],16)
 for i in range(3):bead(claw,'ffad77',(s*(.48+i*.084),.335+i*.03,.528-i*.026),.029)
 coral(R,s*.31,.31,-.15,.42,'ff663d')
 egg(R,red,(s*.245,.245,.31),(.178,.26,.18))
eyes(R,.25,.291,.447,.175,'fdb548')
tube(R,ink,[(-.086,.059,.565),(0,.015,.583),(.086,.059,.565)],.018)
for i in range(3):bead(R,pearl,(0,-.176-i*.073,.572-i*.025),.029)
finish('coral_crab')
start('LanternSquid')
lathe(R,'5942ac',(0,0,0),[(-.37,.35,.32),(-.21,.523,.47),(.14,.562,.5),(.39,.455,.42),(.67,.255,.24),(.81,.057,.06),(.82,.01,.01)],40,.019)
egg(R,'9865e5',(0,-.052,.241),(.48,.346,.323),28)
for s in [-1,1]:
 tube(R,'c264eb',[(s*.31,.17,-.05),(s*.59,.31,-.08),(s*.76,.5,-.14)],[.187,.123,.012],16)
 for i in range(3):bead(R,glow,(s*(.11+i*.083),.46-i*.053,.368-.023*i),.024)
ring(R,gold,(0,-.318,0),.399,.047)
ring(R,glow,(0,-.379,0),.361,.02)
eyes(R,.222,-.027,.509,.162,'48d9df')
egg(R,ink,(0,-.19,.535),(.049,.054,.03))
for i in range(8):
 t=tau*i/8;x=.26*cos(t);z=.26*sin(t)
 leg=arm('Frill'+str(i),(x,-.32,z))
 tube(leg,'ab70fa',[(0,0,0),(.37*x,-.23,.37*z),(.62*x,-.48,.61*z),(1.2*x,-.59,.98*z),(1.45*x,-.53,1.14*z)],[.115,.103,.071,.044,.017])
 bead(leg,glow,(1.45*x,-.53,1.14*z),.035)
tube(R,gold,[(0,.79,0),(.02,.986,.15),(.015,1.02,.37),(0,.9,.528)],[.037,.028,.023,.023])
bead(R,'fff18a+',(0,.8,.54),.137,24)
ring(R,gold,(0,.811,.54),.14,.014)
finish('lantern_squid')
start('TempleOfTides')
jade='26737a';deep='183b57';stone='4e9794'
def drum(at,r,h,c,n=16):
 lathe(R,c,at,[(0,.94*r,.94*r),(.08*h,r,r),(.92*h,r,r),(h,.94*r,.94*r)],n)
def column(x,z,h):
 for y,r,t,c in [(0,.86,.27,deep),(.27,.75,.19,stone),(.46,.61,.09,gold),(.55,.53,h,jade),(h+.55,.65,.16,gold),(h+.71,.79,.31,stone)]:
  drum((x,y,z),r,t,c)
 for i in range(10):
  a=tau*i/10
  tube(R,stone,[(x+.53*cos(a),.65,z+.53*sin(a)),(x+.53*cos(a),h+.47,z+.53*sin(a))],.049,7)
 for y in [.85,1.08,h+.21]:ring(R,gold,(x,y,z),.565,.046,n=20)
 for y in [.96,h+.33]:ring(R,glow,(x,y,z),.545,.017,n=20)
for side in [-1,1]:
 for i in range(6):column(side*(3.92+.19*cos(i)),3.-i*3.47,5.25 if i%4!=3 else 2.45)
 for z in [6.8,10.6]:column(4.44*side,z,5.)
 for i in range(10):
  x=side*random.uniform(6,13);z=random.uniform(-15,12)
  egg(R,deep,(x,-.4,z),(2,random.uniform(2,7),2.6),10)
for z in [-6.,12.]:
 for r,w,c in [(3.62,.49,deep),(3.23,.093,gold),(3.94,.09,gold),(3.09,.036,glow)]:
  ring(R,c,(0,.65,z),r,w,True,72)
 for i in range(17):
  t=pi*i/16
  bead(R,'89fff5+',(3.61*cos(t),.65+3.61*sin(t),z+(.49 if z<0 else -.49)),.082)
 for r,w,c in [(1.48,.13,stone),(1.22,.04,glow),(1.69,.06,gold)]:ring(R,c,(0,1.92,z-1),r,w,True)
 for i in range(12):
  t=tau*i/12
  tube(R,gold,[(.71*cos(t),1.92+.71*sin(t),z-1),(1.15*cos(t),1.92+1.15*sin(t),z-1)],[.095,.012])
 bead(R,glow,(0,1.92,z-1),.43,24)
for s in [-1,1]:
 for i in range(21):
  x=s*random.uniform(2.94,5.4);z=random.uniform(-6.5,5)
  egg(R,random.choice([jade,deep,'365078']),(x,-.05,z),(.78,.55,.72),10)
  coral(R,x,.32,z,random.uniform(.45,1.57),random.choice([red,'f0608c','b448aa','ed703d']))
  for j in range(4):
   h=random.uniform(.78,1.97);u=x+.17*j
   tube(R,random.choice(['167874','309985','55b780']),[(u,0,z),(u+.17,h*.4,z+.1),(u-.13,h*.81,z),(u+.03,h,z)],[.034,.095,.07,.004],6)
for i in range(24):
 a=tau*i/24
 x=4.2*cos(a);z=3.6+4.2*sin(a)
 if abs(x)>2.6:
  drum((x,0,z),.2,.51,deep,8);bead(R,'fff09b+',(x,.61,z),.146)
finish('sunken_temple')
for name in ['CoralCrab','LanternSquid']:
 b.data.objects[name].location=V((-1.12,.8,1) if name=='CoralCrab' else (1.1,2.1,1))
b.ops.wm.save_as_mainfile(filepath=str(src/'Sunken Temple.blend'))
