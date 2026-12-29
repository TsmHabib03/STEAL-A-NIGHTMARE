import bpy as b, numpy as np, math, bmesh
from pathlib import Path
from math import sin,cos,pi
from mathutils import Vector
R=Path(__file__).resolve().parents[2]; N='NM001_Tucklet_v003'; A=R/'assets/monsters'/N; B=R/'blender/models'/(N+'.blend'); F=R/'blender/exports'/(N+'.fbx')
assert not any(p.exists() for p in (A,B,F))
A.mkdir(parents=True)
s=b.data.scenes.new(N); b.context.window.scene=s; s.render.fps=24;s.frame_end=97
s.world=b.data.worlds.new('Midnight');s.world.color=(.075,.055,.14)
# Textile atlas, lower 320 rows for wrapped quilt, two mirrored-use detail panels above.
y,x=np.mgrid[:512,:512];u=x/512;v=y/320
rgb=np.zeros((512,512,3),float)
def paint(mask,c):rgb[mask]=c
rgb[:]=[129,117,175]; d=np.minimum(abs((u*16+v*4)%1-.5),abs((u*16-v*4)%1-.5))
rgb+=(((np.floor(u*16+v*4+.5)+np.floor(u*16-v*4+.5))%2)*10+v*23-22-25*np.exp(-(d/.042)**2)+10*np.exp(-((d-.07)/.04)**2))[:,:,None]
paint(v<.19,[68,57,111]);paint(abs(v-.175)<.014,[225,196,220]);paint((abs(v-.115)<.007)&((x%14)<8),[255,217,163]);paint(v<.065,[45,35,73]);
# Dark arched inset under quilt hood, bound edge and running stitch
r=np.sqrt(((u-.5)/.144)**2+((v-.37)/.354)**2)
paint((r<1.12)&(v>.115),[84,66,130]);paint((r<1.065)&(v>.115),[228,202,230]);paint((r<1)&(v>.115),[48,37,79]);paint((r<.965)&(v>.115),[38,30,64]);paint((abs(r-1.032)<.011)&((np.arctan2(v-.37,(u-.5)*2.46)*13)%1<.55)&(v>.13),[122,80,129]);
# Soft embroidered blush
for sign in [-1,1]:
 t=((x-256-sign*47)/10)**2+((y-105)/5)**2;rgb+=np.exp(-t)[:,:,None]*[126,53,67]
paint(y>=326,[206,184,226]);paint((y>=326)&(x<254)&(abs(y-360)<10),[128,88,153]);paint((y>=326)&(x<254)&(abs(y-360)<3)&(x%22<13),[255,230,168]);paint((y>=326)&(x<254)&(y<344),[100,72,139]);
# Domed buttons with cream lip, thread cross and glint
X=(x-384)/79;Y=(y-418)/79;h=np.hypot(X,Y);m=(y>=326)&(x>=254);paint(m,[26,20,47]);paint(m&(h<.957),[255,229,179]);paint(m&(h<.79),[98,73,112]);paint(m&(h<.725),[29,22,49]);paint(m&(abs(abs(X)-abs(Y))<.105)&(h<.48),[241,166,138]);paint(m&((X+.31)**2+(Y-.42)**2<.019),[255,251,227]);
rgb+=(np.random.default_rng(1).normal(0,2,x.shape)+1.8*np.sin(x*2)*np.sin(y*2))[:,:,None]
im=b.data.images.new(N+'_Cotton',512,512,alpha=False);rgba=np.ones((512,512,4),np.float32);rgba[:,:,:3]=np.clip(rgb/255,0,1);im.pixels.foreach_set(rgba.ravel());im.filepath_raw=str(A/(N+'.png'));im.file_format='PNG';im.save();im.pack()
mat=b.data.materials.new('Quilt | dusk cotton');mat.use_nodes=True;nt=mat.node_tree;tex=nt.nodes.new('ShaderNodeTexImage');tex.image=im;tex.location=(-400,250);bs=nt.nodes.get('Principled BSDF');bs.inputs['Roughness'].default_value=.83;nt.links.new(tex.outputs[0],bs.inputs['Base Color'])
V=[];P=[];UV=[];W=[]
def shell(rows,n,point,uv,weights):
 base=len(V)
 for j,row in enumerate(rows):
  for i in range(n):
   p=point(row,2*pi*(i/n-.5));V.append(p);W.append(weights(p))
 def add(cells):
  P.append([base+j*n+i%n for i,j in cells]);UV.append([(a/512,c/512) for a,c in [uv(i/n,j,V[base+j*n+i%n]) for i,j in cells]])
 for j in range(len(rows)-1):
  for i in range(n):add([(i,j),(i+1,j),(i+1,j+1),(i,j+1)])
 for j in (0,len(rows)-1):
  ids=[base+j*n+i for i in range(n)];P.append(ids);UV.append([((32+13*cos(i*2*pi/n))/512,((400 if len(rows)==9 and j else 288 if len(rows)==15 and j else 26)+13*sin(i*2*pi/n))/512) for i in range(n)])
def sp(a,k):return math.copysign(abs(a)**k,a)
rows=[(.01,1.58,1.2,4),(.055,2.06,1.52,20),(.18,2.2,1.66,38),(.34,2.17,1.66,57),(.53,2.04,1.6,73),(.91,1.88,1.55,101),(1.34,1.69,1.48,137),(1.74,1.49,1.36,175),(2.04,1.26,1.17,207),(2.31,1.02,.98,234),(2.56,.78,.77,258),(2.76,.57,.57,279),(2.91,.39,.42,295),(2.99,.22,.24,306),(3.01,.09,.11,316)]
def cloth(row,t):
 z,w,l,_=row;f=(.048*cos(8*t+.6*z)+.024*sin(5*t))*max(0,1-z/1.1);return ((w+f)*sp(sin(t),.85)-.23*(z/3)**3,-(l+f)*sp(cos(t),.71)+.09*z,z+.045*(1-cos(8*t))*max(0,1-z) if z>.02 else 0)
def body(p):
 a=min(1,p[2]/1.15);return {'Root':1-a,'Puff':a}
shell(rows,40,cloth,lambda u,j,p:(3+506*u,rows[j][3]),body)
for sign,side in [(-1,'L'),(1,'R')]:
 # Folded quilt tips lean inward, with binding wrapped along the lower fold.
 tips=[(.07,1.92,.27,.22),(.15,1.91,.48,.34),(.31,1.88,.61,.43),(.52,1.84,.63,.44),(.76,1.79,.52,.38),(1.03,1.73,.38,.29),(1.24,1.63,.24,.2),(1.37,1.5,.14,.13),(1.41,1.44,.06,.05)]
 def tip(row,t):
  z,a,w,l=row;return (sign*a+w*sin(t),-1.1-.25*z-l*cos(t),z+.16*w*sin(t)*sign)
 shell(tips,20,tip,lambda u,j,p:(6+238*u,331+j*21),lambda p:{'Corner_'+side:1})
 rings=[(.22,.08),(.365,.035),(.39,-.04),(.364,-.105),(.29,-.134),(.24,-.116),(.08,-.122)]
 def eye(row,t):
  r,dy=row;dx=r*sin(t);dz=-r*cos(t);return (sign*.56+dx,-1.44+dy+.28*dz+.11*sign*dx,1.31+dz)
 shell(rings,24,eye,lambda u,j,p:(384+79*(p[0]-sign*.56)/.39,418+79*(p[2]-1.31)/.39),lambda p:{'Puff':1})
 # map exposed central button cap, not the generic underside swatch
 UV[-1]=[((384+79*(V[k][0]-sign*.56)/.39)/512,(418+79*(V[k][2]-1.31)/.39)/512) for k in P[-1]]
me=b.data.meshes.new('Quilt');me.from_pydata(V,[],P);me.update();layer=me.uv_layers.new(name='Cotton');
for face,coords in zip(me.polygons,UV):
 for i,co in zip(face.loop_indices,coords):layer.data[i].uv=co
 face.use_smooth=True
bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));assert all(e.is_manifold for e in bm.edges);bm.to_mesh(me);bm.free();me.update()
def obj(name,data):
 o=b.data.objects.new(name,data);s.collection.objects.link(o);return o
q=obj(N,me);me.materials.append(mat);rig=obj(N+'_Rig',b.data.armatures.new('Tucklet'));b.context.view_layer.objects.active=rig;rig.select_set(True);b.ops.object.mode_set(mode='EDIT')
for name,head,tail,parent in [('Root',(0,0,0),(0,0,.4),None),('Puff',(0,0,.4),(0,0,2),'Root'),('Corner_L',(-1.9,-1.1,.2),(-1.5,-1.45,1.4),'Root'),('Corner_R',(1.9,-1.1,.2),(1.5,-1.45,1.4),'Root'),('Carry',(0,0,1.4),(0,0,1.7),'Root')]:
 bone=rig.data.edit_bones.new(name);bone.head=head;bone.tail=tail
 if parent:bone.parent=rig.data.edit_bones[parent]
 bone.use_deform=name!='Carry'
b.ops.object.mode_set(mode='OBJECT');q.parent=rig;q.modifiers.new('Breathe','ARMATURE').object=rig
for name in ['Root','Puff','Corner_L','Corner_R']:
 g=q.vertex_groups.new(name=name)
 for i,w in enumerate(W):
  if w.get(name,0)>0:g.add([i],w[name],'REPLACE')
for frame,k in [(1,0),(49,1),(97,0)]:
 pb=rig.pose.bones['Puff'];pb.scale=(1+.017*k,1+.042*k,1+.019*k);pb.keyframe_insert('scale',frame=frame)
rig.animation_data.action.name='NM001_Tucklet_Idle_v003';s.frame_set(1)
for name,loc,energy,size,color in [('Window',(-4,-5,7),850,5,(1,.84,.73)),('Bounce',(5,-3,4),480,4,(.65,.76,1)),('Moon',(1,4,6),1100,3,(.94,.75,1))]:
 lamp=obj(name,b.data.lights.new(name,'AREA'));lamp.location=loc;lamp.data.energy=energy;lamp.data.size=size;lamp.data.color=color;lamp.rotation_euler=(Vector((0,0,1))-lamp.location).to_track_quat('-Z','Y').to_euler()
cam=obj('Portrait',b.data.cameras.new('Portrait'));s.camera=cam;cam.data.type='ORTHO';cam.data.ortho_scale=6.2
cam.location=(3,-10,4);cam.rotation_euler=(Vector((0,0,1.34))-cam.location).to_track_quat('-Z','Y').to_euler();s.render.engine='BLENDER_EEVEE';s.render.resolution_x=s.render.resolution_y=768;s.render.resolution_percentage=100;s.render.image_settings.file_format='PNG';s.view_settings.view_transform='Standard'
rig.select_set(False);q.select_set(True);b.context.view_layer.objects.active=q;b.context.view_layer.update()
for area in b.context.screen.areas:
 if area.type=='VIEW_3D':
  spc=area.spaces.active;spc.region_3d.view_perspective='CAMERA';spc.shading.color_type='TEXTURE';spc.overlay.show_overlays=False
b.data.libraries.write(str(B),{s},fake_user=True)
result={'tri':len(me.loop_triangles),'size':list(q.dimensions),'source':B.stat().st_size,'version':b.app.version_string}
