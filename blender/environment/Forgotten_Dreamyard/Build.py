import bpy as b, bmesh, numpy as np, random, math, json
from math import sin,cos,pi,tau
from pathlib import Path
from mathutils import Vector as V, Matrix
D=Path(__file__).parent
for sub in ['textures','previews','assets','exports']:(D/sub).mkdir(exist_ok=True)
r=random.Random(418);U=r.uniform
s=b.data.scenes.new('Forgotten Dreamyard');b.context.window.scene=s
C={}
for i,k in enumerate('Terrain Architecture Player_Plots Pathways Vegetation Lighting Magical_Details Background Reference'.split(),1):
 c=b.data.collections.new('%02d_'%i+k);s.collection.children.link(c);C[i]=c
C[9].hide_render=True
colors=['aaa4a1','626681','41415b','638370','825b51','29283d','263831','316260','5b9580','8875aa','ffb663','62ffec','d0bc91','a95962','48859b','d2e9ce']
y,x=np.mgrid[:1024,:1024];a=x%256;d=y%256;noise=np.random.default_rng(81).normal(0,1,x.shape);f=7*np.sin(a/24+np.sin(d/17))+5*np.sin((d+a)/8)+noise*5+3*np.cos(d/2);f+=np.where((y//256*4+x//256)==4,13*np.sin(a*.34+np.sin(d*.045)*2),0);f+=12*np.exp(-((d-238)/11)**2)-16*np.exp(-((d-12)/25)**2);idx=y//256*4+x//256
for name,arr in [('Garden',np.array([list(bytes.fromhex(h)) for h in colors])[idx]+f[:,:,None]),('Roughness',np.repeat((np.where(idx==5,101,198)+f)[:,:,None],3,axis=2))]:
 im=b.data.images.new('DY_'+name,1024,1024,alpha=False);rgba=np.ones((1024,1024,4),np.float32);rgba[:,:,:3]=np.clip(arr/255,0,1);im.pixels.foreach_set(rgba.ravel());im.filepath_raw=str(D/'textures'/(name+'.png'));im.file_format='PNG';im.save();im.pack()
 if name=='Garden':albedo=im
 else:rough=im;rough.colorspace_settings.name='Non-Color'
M=[]
for j,label in enumerate(['Garden','Ember','Wisp']):
 m=b.data.materials.new('DY '+label);M.append(m);m.use_nodes=True;nt=m.node_tree;bs=nt.nodes.get('Principled BSDF');bs.inputs['Roughness'].default_value=.78
 for im,field,h in [(albedo,'Base Color',400),(rough,'Roughness',0)]:
  tex=nt.nodes.new('ShaderNodeTexImage');tex.image=im;tex.location=(-460,h);nt.links.new(tex.outputs[0],bs.inputs[field])
 if j:bs.inputs['Emission Color'].default_value=(1,.36,.075,1) if j==1 else (.045,.82,.76,1);bs.inputs['Emission Strength'].default_value=2.6
lib={};vert=[];faces=[];cols=[]
def loft(rows,col):
 n=len(rows[0]);start=len(vert);vert.extend([tuple(p) for row in rows for p in row]);end=len(vert)-n
 for k in range(start,end,n):
  for i in range(n):
   l=(i+1)%n;faces.append((k+i,k+l,k+n+l,k+n+i));cols.append(col)
 faces.extend([tuple(reversed(range(start,start+n))),tuple(range(end,end+n))]);cols.extend([col,col])
def box(x,y,z,w,l,h,c,e=.1,rot=0):
 e=min(e,w*.19,l*.19,h*.32);rows=[]
 for dz,sh in [(0,0),(h-e,0),(h,e*.72)]:
  W=w/2-sh;L=l/2-sh;rows.append([(x+i*cos(rot)-j*sin(rot),y+i*sin(rot)+j*cos(rot),z+dz) for i,j in [(-W+e,-L),(W-e,-L),(W,-L+e),(W,L-e),(W-e,L),(-W+e,L),(-W,L-e),(-W,-L+e)]])
 loft(rows,c)
def tube(points,rs,c,n=7):
 rows=[];axis=V((.31,.95,.19))
 for i,p in enumerate(points):
  t=(V(points[min(i+1,len(points)-1)])-V(points[max(i-1,0)])).normalized();u=t.cross(axis).normalized();axis=u.cross(t).normalized();rows.append([V(p)+rs[i]*(u*cos(tau*k/n)-axis*sin(tau*k/n)) for k in range(n)])
 loft(rows,c)
def pole(x,y,z,h,w,c,n=8):tube([(x,y,z),(x,y,z+h)],[w,w],c,n)
def puff(x,y,z,w,l,h,c,n=8):
 loft([[(x+w*q*cos(tau*i/n+.23*j)*U(.89,1.11),y+l*q*sin(tau*i/n+.23*j)*U(.89,1.11),z+h*t) for i in range(n)] for j,(q,t) in enumerate([(.49,-.84),(1,-.16),(.82,.53),(.35,.91)])],c)
def finish(group,name):
 me=b.data.meshes.new('DY_'+name);me.from_pydata(vert,[],faces);me.update();used=sorted(set(1 if c==10 else 2 if c==11 else 0 for c in cols));[me.materials.append(M[i]) for i in used];uv=me.uv_layers.new(name='Atlas')
 for p,c in zip(me.polygons,cols):
  p.material_index=used.index(1 if c==10 else 2 if c==11 else 0);co=np.array([vert[i] for i in p.vertices]);co=np.delete(co,np.argmax(np.abs(p.normal)),axis=1);co=(co-co.min(0))/np.maximum(np.ptp(co,axis=0),.00001)
  for k,pt in zip(p.loop_indices,co):uv.data[k].uv=((c%4+.05+.9*pt[0])/4,(c//4+.05+.9*pt[1])/4)
 bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bmesh.ops.triangulate(bm,faces=list(bm.faces));assert all(e.is_manifold for e in bm.edges);bm.to_mesh(me);bm.free();me.update();lib[name]=(group,me);vert.clear();faces.clear();cols.clear()
def put(name,k,x,y,z=0,angle=0,scale=1):
 o=b.data.objects.new(name,lib[name][1]);C[k].objects.link(o);o.location=(x,y,z);o.rotation_euler.z=angle;o.scale=(scale,)*3;return o
T='terrain';A='architecture';G='vegetation';L='landmarks';P='plots';H='decorations'
for name,w,l,n,m in [('Court',70,70,10,10),('Walk26',14,26,3,6),('WalkShort',14,20.59,3,5),('Terrace',56,40,8,6),('Moss',7,7,2,2)]:
 box(0,0,-.46,w,l,.35,2)
 for j in range(m):
  for i in range(n):box((i+.5-n/2)*w/n,(j+.5-m/2)*l/m,-.13,w/n-.07,l/m-.07,.13,3 if name=='Moss' else (0 if n==3 and i==1 else r.choice([1,1,1,3,2]) if n!=3 else 1),.12)
 if n==3:
  for sign in (-1,1):
   for j in range(m*2):box(sign*5.9,(j+.5-m)*l/(m*2),0,.14,1.25,.035,12)
 finish(P if name=='Terrace' else T,name)
for i in range(4):puff(U(-1,1),U(-1,1),.27,U(.47,1),.65,U(.4,.85),r.choice([1,2,3]),6)
finish(T,'Scree')
for i in range(3):box(i*2-2,0,0,1.97,1,U(.44,.68),1,.15)
finish(T,'Curb')
for i in range(3):puff(i*2-2,0,-.6,1.54,1.8,1.44,3 if i==1 else 2)
finish(T,'Bank')
def pillar(x,h):
 for z,w,Hh,c in [(0,1.98,.62,2),(.62,1.7,.48,0),(1.1,1.4,h-2.2,1),(h-1.1,1.62,.44,12),(h-.66,1.95,.66,0)]:pole(x,0,z,Hh,w,c)
 for i in range(8):pole(x+1.37*sin(i*pi/4),1.37*cos(i*pi/4),1.32,h-2.8,.12,0,5)
pillar(0,9);finish(A,'Pillar')
for full,name in [(True,'SanctuaryGate'),(False,'BrokenArch')]:
 w=12.5 if full else 6
 for sign in [-1,1]:
  pillar(sign*w,10)
  for j in range(9 if full else (5 if sign==1 else 3)):
   rows=[]
   for t in [(j+.02)*pi/18,(j+.98)*pi/18]:rows.append([(sign*(w+dx)*cos(t),dy,10+(w*.68+dx)*sin(t)) for dx,dy in [(-1.15,-1),(1.15,-1),(1.15,1),(-1.15,1)]])
   loft(rows,0 if j%3 else 1)
 if full:puff(0,-.98,18.5,1.45,.6,1.95,12);puff(0,-1.48,18.5,.65,.32,1.11,11)
 finish(A,name)
for j in range(3):
 for i in range(4-j):box((i-1.5)*2.44+j*.42,0,j*1.12,2.39,1.66,1.1,1 if j<2 else 3,.15)
finish(A,'AbbeyWall')
for j in range(6):box(U(-2,2),U(-1,1),0,1.4,.87,U(.46,1.4),r.choice([0,1,3]),.13,U(-1,1))
finish(A,'Rubble')
for big in (False,True):
 tube([(0,0,0),(-.75,.34,3),(1,0,6),(.45,-.75,9),(-1,0,12),(.7,0,15)],[2.2,1.5,1.28,1,.7,.32],4,11)
 for i in range(9):
  a=i*2.4;u=V((cos(a),sin(a),0));v=V((-sin(a),cos(a),0));p=V((.45,-.5,8+i*.56));tip=u*U(4.1,7)+V((0,0,12+i*.66));tube([p,p+u*2+v,tip-v*1.4-V((0,0,1.6)),tip],[.87,.62,.41,.15],4)
  for j in [-1,1]:
   e=tip+v*j*2+V((0,0,1.5));tube([tip,tip+v*j,e],[.29,.19,.06],4,5);puff(*e,3.6,3,1.92,r.choice([8,9,14] if big else [3,7,8]),9)
   if big and j==1:
    end=e-V((0,0,U(4,7)));tube([e,end],[.046,.046],12,4);puff(*end,.25,.25,.64,10,5)
  tube([(0,0,2),u*2+V((0,0,.8)),u*4+v*.6+V((0,0,.25)),u*6],[.9,.62,.35,.06],4)
 finish(L if big else G,'Elder' if big else 'Grove')
for i in range(4):tube([(0,0,0),(.4,0,2),(i-1.6,.2,3.5),(i*1.5-2.4,U(-1,1),U(4,6))],[.39,.28,.14,.025],4,5)
finish(G,'Snag')
tube([(-3,0,0),(-1,.3,.82),(1,0,.34),(3,.6,.04)],[.42,.66,.39,.05],4);finish(G,'Root')
for i in range(9):puff(U(-1.5,1.5),U(-1,1),U(.5,1.35),1.1,1,.88,r.choice([3,7,8]),6)
finish(G,'Hedge')
for name,count,h in [('Fern',9,1.6),('Sedge',13,1),('DreamBloom',6,2)]:
 for i in range(count):
  u=V((cos(i*2.4),sin(i*2.4),0));p=u*U(.6,1.3)*h+V((0,0,h*U(.45,1)));tube([(0,0,0),p*.52+V((0,0,h*.38)),p],[.046,.16,.015],8 if i%2 else 7,4)
  if name=='DreamBloom':puff(*p,.15,.15,.37,11,5)
  if name=='Fern':
   for k in (.35,.55,.75):
    for j in [-1,1]:
     a=p*k+V((0,0,.48));tube([a,a+V((-u.y,u.x,0))*j*.52+u*.23],[.13,.01],3,4)
 finish(G,name)
for x,h in [(-.58,.86),(.12,1.34),(.67,.5)]:pole(x,0,0,h,.12,15);puff(x,0,h,.54,.54,.32,13,7)
finish(G,'Caps')
def lamp(x,z):
 pole(x,0,z,.23,.74,5,6);pole(x,0,z+.23,1.45,.56,10,6);tube([(x,0,z+1.68),(x,0,z+2.25)],[.88,.17],5,6)
 for i in range(6):pole(x+.58*cos(i*pi/3),.58*sin(i*pi/3),z,1.76,.06,5,4)
lamp(0,0);finish(H,'Pendant');pole(0,0,0,1,.69,1);pole(0,0,1,7,.21,5);tube([(0,0,7),(.9,0,8),(2,0,8),(2,0,7.45)],[.16]*4,5);lamp(2,5.2);finish(H,'Lamplighter')
for i in range(7):
 for j in range(8):
  def link(t):return (.23*cos(t)*(i%2),.23*cos(t)*(1-i%2),.39+i*.61+.39*sin(t))
  tube([link(j*pi/4),link((j+1)*pi/4)],[.055,.055],5,4)
finish(H,'Chain')
for i in [-1,0,1]:tube([(i*.52,0,0),(i*.72,0,1.5),(i*.86,0,3-abs(i))],[.38,.43,.02],11,5)
finish(H,'Shard')
pole(0,0,0,4,.22,4);box(0,-.24,2,4,.32,1.8,4);box(0,-.44,2.75,2.6,.07,.12,12);finish(H,'Sign')
pole(0,0,0,.7,1.4,1);puff(0,0,2,1.36,1.1,1.69,0);puff(0,0,3.65,1.66,1.25,1.25,3)
for i in [-1,1]:puff(i*.63,-1,3.66,.59,.32,.56,2);puff(i*.63,-1.28,3.66,.18,.12,.18,12);tube([(i,0,4),(i*1.52,0,5.3)],[.51,.03],0)
finish(H,'Watcher');pole(0,0,0,1.8,.43,1);tube([(0,0,1.76),(0,0,2.34)],[.49,1.68],0,10);pole(0,0,2.35,.11,1.51,14,10);finish(H,'Birdbath')
for i in range(6):
 box(0,0,0,2.9,1.8,4.7,1,.27);box(0,0,4.7,3.22,2,.42,0);lamp(0,5.12)
 for j in range(i+1):puff((j-i/2)*.39,-.95,2.7,.145,.1,.38,12,5)
 finish(P,'Seal0'+str(i+1))
for rad,h,c in [(9,.24,2),(8.6,.28,12),(8.3,.31,1),(7.4,.35,14),(6.8,.37,11),(6.69,.39,14),(4,.42,3)]:pole(0,0,0,h,rad,c,36)
for i in range(18):
 a=i*tau/18;box(8*cos(a),8*sin(a),.34,1.1,2.52,.64,0,.13,a)
 if i%3==0:puff(8*cos(a),8*sin(a),1,.45,.45,.77,11)
finish(L,'Skywell')
for rad,w,c in [(13,.19,12),(11,.13,11),(8,.42,14)]:
 for i in range(48):
  a=i*tau/48;box(rad*cos(a),rad*sin(a),0,w,rad*.116,.04,c,.01,a)
finish(L,'Reflection')

put('Court',1,0,0);put('Reflection',7,0,0,.01);put('Skywell',7,0,0,21);put('Elder',7,0,0,21.42,0,1.76)
for i in range(6):
 a=i*pi/3;u=V((sin(a),cos(a)));v=V((cos(a),-sin(a)))
 def at(n,k,d,t,z=0,rot=0,sc=1):return put(n,k,*(d*u+t*v),z,-a+rot,sc)
 at('Terrace',3,78,0);length=26 if i%3==0 else 20.59;at('Walk26' if length==26 else 'WalkShort',4,60-length/2,0,-.025);at('SanctuaryGate',2,58,0);at('Seal0'+str(i+1),3,56,16);at('Watcher',3,56,-16);at('Sign',3,56,21);at('BrokenArch',2,101,0)
 for j in (-1,1):
  at('Lamplighter',6,49,j*10,0,pi if j==1 else 0);at('AbbeyWall',2,57,j*22);at('Pillar',2,99,25*j);at('Hedge',5,54,j*21);at('Bank',1,53,j*23);at('Curb',1,52,j*12);at('Birdbath',2,101,j*12);at('Chain',7,58,j*7,10);at('Pendant',6,58,j*7,7.8);at('Shard',7,47,j*13);at('Rubble',2,51,j*18)
  for k in range(6):
   at('AbbeyWall',2,62+k*6.4,j*29,0,pi/2,.69);at('Fern',5,62+k*6.4,j*30);at('Moss',1,62+k*6.4,j*32,-.25)
 for k in range(7):
  at('Grove',8,U(108,126),-46+15*k,-2,U(0,6),U(.85,1.77));at('AbbeyWall',8,100,(k-3)*9);at('Snag',8,103,(k-3)*9)
 for k,n in enumerate(['Root','Scree','Sedge','DreamBloom','Caps','Fern','Hedge']):
  for j in (-1,1):at(n,5,46+k*1.4,j*U(14,19),0,U(0,6))
 for k in range(4):at('DreamBloom',7,5+k*1.6,2,21.7,0,.6)
 for d in [46,83,122]:
  at('Grove',5 if d<100 else 8,d,d*.577,-1,a,1.1)
 for d in [13,16,19]:at('Shard',7,0,0,d,0,.45)
for label,size in [('Market envelope',40),('Safe envelope',30),('Baseplate',2048)]:
 o=b.data.objects.new(label,None);C[9].objects.link(o);o.empty_display_type='CUBE';o.scale=(size/2,size/2,.01)
# Visual underlay only
box(0,0,-3,320,320,2.5,6);finish(T,'Underlay');put('Underlay',8,0,0)
s.world=b.data.worlds.new('Blue hour');s.world.color=(.067,.092,.19);s.render.engine='BLENDER_EEVEE';s.render.resolution_percentage=100;s.render.image_settings.file_format='PNG';s.view_settings.view_transform='AgX';s.view_settings.exposure=.65
if hasattr(s,'eevee') and hasattr(s.eevee,'taa_render_samples'):s.eevee.taa_render_samples=6
def light(kind,p,color,energy):
 l=b.data.lights.new('Twilight',kind);l.color=color;l.energy=energy;o=b.data.objects.new('Twilight',l);C[6].objects.link(o);o.location=p;return o
sun=light('SUN',(0,0,90),(.63,.76,1),2.3);sun.rotation_euler=(.47,-.51,.17);sun.data.angle=.24
fill=light('SUN',(0,0,70),(1,.78,.65),1.1);fill.rotation_euler=(-.92,.65,0);fill.data.use_shadow=False
for o in list(C[6].objects):
 if o.name.startswith('Lamplighter'):
  l=light('POINT',o.location+V((0,0,6)),(1,.39,.11),1100);l.data.shadow_soft_size=2;l.data.use_shadow=False
light('POINT',(0,0,10),(.12,1,.91),4000).data.shadow_soft_size=5
cam=b.data.objects.new('Review',b.data.cameras.new('Review'));C[6].objects.link(cam);s.camera=cam;cam.data.type='ORTHO';cam.data.clip_end=1500
def aim(loc,target,width):
 cam.location=loc;cam.rotation_euler=(V(target)-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.ortho_scale=width
views=[('Overview',(0,-.01,330),(0,0,0),275),('Twilight',(132,-194,168),(0,0,8),285),('Skywell',(50,-86,51),(0,0,32),78),('Gate',(11,24,12),(0,58,8),48),('Territory',(28,26,49),(0,78,2),83),('Details',(28,33,13),(17,54,4),25)]
aim(*views[1][1:]);s.render.resolution_x=1400;s.render.resolution_y=1100;b.context.view_layer.update();master=D/'Forgotten_Dreamyard.blend';assert not master.exists();b.data.libraries.write(str(master),{s},fake_user=True)
