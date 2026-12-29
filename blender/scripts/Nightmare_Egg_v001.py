import bpy as b,numpy as np,bmesh,math,json
from mathutils import Vector as V
from pathlib import Path
from math import pi,cos,sin
R=Path(__file__).parents[2];N='Nightmare_Egg_v001';A=R/'assets/eggs'/N;B=R/'blender/models'/(N+'.blend');F=R/'blender/exports'/(N+'.fbx');T=A/(N+'_Cotton.png');side=F.with_suffix('.fbm')/T.name
assert not any(k.exists() for k in (A,B,F,side));A.mkdir(parents=True);side.parent.mkdir()
w=b.context.window;original=w.scene;s=b.data.scenes.new(N);w.scene=s;s.unit_settings.system='METRIC';s.unit_settings.scale_length=1
# Paint in unfolded longitude / meridian coordinates. Seam closes at the back.
y,x=np.mgrid[:512,:512];u=(x+.5)/512;v=(y+.5)/512;X=x-255.5;Y=y-249
left=u*8+v*4;right=u*8-v*4;d=np.minimum(abs((left+.5)%1-.5),abs((right+.5)%1-.5));sh=20*np.sin(pi*v)+14*v-22+9*((np.floor(left)+np.floor(right))%2)-28*np.exp(-(d/.041)**2)+8*np.exp(-((d-.065)/.04)**2);rgb=np.array([137,126,181])+sh[:,:,None];
def paint(dist,color,soft=.85):
 alpha=np.clip(.5-dist/soft,0,1)[:,:,None];rgb[:]=rgb*(1-alpha)+alpha*np.asarray(color)
def circ(a,b,r,c):paint(np.hypot(a,b)-r,c)
def stitch(a,b,dx,dy,width,c):
 t=np.clip((a*dx+b*dy)/(dx*dx+dy*dy),-1,1);paint(np.hypot(a-t*dx,b-t*dy)-width,c)
ink=[42,32,69];gold=[255,213,145];cream=[255,241,209]
paint(abs(X)-12,[75,60,113]);paint(abs(X)-10,[194,177,216]);paint(abs(X)-8,[61,48,92]);paint(abs(X)-5,[88,68,123]);
for h in range(10,513,20):
 for j in [-1,1]:
  circ(X+j*6,y-h-j*4,2.5,ink);stitch(X,y-h,6,j*4,1.48,gold);stitch(X,y-h-.7,5,j*3.3,.59,cream)
# Recessed, cord-bound single button embroidered with a sleeping eyelid
xx=X*1.46;rr=np.hypot(xx,Y);paint(rr-46,ink);paint(rr-43,[210,189,225]);paint(rr-39,[94,73,128]);paint(rr-36,gold);paint(rr-32,ink);paint(rr-28,[56,43,85]);ang=np.arctan2(Y,xx);paint(np.maximum(abs(rr-40.5)-1.4,(abs((ang*12/pi+.5)%1-.5)-.29)*10),cream)
paint(np.maximum(abs(Y+6-xx**2*.035)-2.5,abs(xx)-18),cream)
for i in [-1,0,1]:stitch(xx-i*11,Y+9-i*i*4,1.6*i,3.8,1.45,gold)
for j in [-1,1]:
 for h in range(4):
  a=X-j*(32+18*h);c=Y+73+16*h;paint(abs(a)/3.2+abs(c)/8-1,[223,205,229],.26)
# Quiet gathered end panels
for edge in [y,511-y]:paint(edge-22,[104,88,149]);paint(abs(edge-25)-2,[212,193,224]);paint(edge-18,[111,94,151])
im=b.data.images.new(N+'_Cotton',512,512,alpha=False);rgba=np.ones((512,512,4),np.float32);rgba[:,:,:3]=np.clip(rgb/255,0,1);im.pixels.foreach_set(rgba.ravel());im.filepath_raw=str(T);im.file_format='PNG';im.save();side.write_bytes(T.read_bytes());im.pack()
m=b.data.materials.new('Periwinkle Cotton');m.use_nodes=True;nt=m.node_tree;bs=nt.nodes.get('Principled BSDF');bs.inputs['Roughness'].default_value=.91;tex=nt.nodes.new('ShaderNodeTexImage');tex.image=im;tex.location=(-420,210);nt.links.new(tex.outputs[0],bs.inputs['Base Color'])
# 40 columns x 18 rings, pinched piping and integrated button relief
verts=[(0,0,0)];faces=[];maps=[];n=40;K=19
for j in range(1,K):
 t=pi*j/K;h=1.5*(1-cos(t));base=sin(t)**.83*(1+.19*cos(t));
 for i in range(n):
  a=(i/n-.5)*2*pi;dd=min(abs((8*i/n+4*j/K+.5)%1-.5),abs((8*i/n-4*j/K+.5)%1-.5));radius=base*(1+.014*sin(dd*pi)**2+.024*math.exp(-(a/.092)**2)+.029*math.exp(-((a/.34)**2+((h-1.43)/.42)**2)));verts.append((radius*sin(a),h,-radius*cos(a)))
verts.append((0,3,0));arr=np.array(verts);arr[:,0]*=1.2/arr[:,0].max();arr[:,2]=np.where(arr[:,2]<0,arr[:,2]*(-1.2/arr[:,2].min()),arr[:,2]*(1.2/arr[:,2].max()))
for j in range(K):
 for i in range(n):
  corners=[(i,j),(i+1,j),(i+1,j+1),(i,j+1)]
  if j==0:corners.pop(0)
  if j==K-1:corners.pop()
  faces.append([0 if k==0 else len(verts)-1 if k==K else 1+n*(k-1)+l%n for l,k in corners]);maps.append([((i+.5)/n if k in [0,K] else l/n,k/K) for l,k in corners])
me=b.data.meshes.new('EggMesh');me.from_pydata(arr.tolist(),[],faces);me.update();uv=me.uv_layers.new(name='Cotton')
for face,coords in zip(me.polygons,maps):
 face.use_smooth=True
 for idx,co in zip(face.loop_indices,coords):uv.data[idx].uv=co
bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));assert all(e.is_manifold for e in bm.edges) and bm.calc_volume(signed=True)>0;bm.to_mesh(me);bm.free();me.update();me.materials.append(m)
c=b.data.collections.new('StarterEgg');s.collection.children.link(c);o=b.data.objects.new('EggMesh',me);c.objects.link(o);o.rotation_euler.x=pi/2;o.select_set(True);b.context.view_layer.objects.active=o
studio=b.data.collections.new('Preview only');s.collection.children.link(studio);s.world=b.data.worlds.new('Ink twilight');s.world.color=(.048,.038,.093)
def add(name,data,pos,target):
 obj=b.data.objects.new(name,data);studio.objects.link(obj);obj.location=pos;obj.rotation_euler=(V(target)-obj.location).to_track_quat('-Z','Y').to_euler();return obj
for name,pos,power,size,color in [('Lamp',(4,5,6),610,4,(1,.87,.74)),('Dusk',(-4,3,3),340,5,(.72,.75,1)),('Moon',(-2,-4,5),780,3,(.64,.88,1))]:
 light=add(name,b.data.lights.new(name,'AREA'),pos,(0,0,1.4));light.data.energy=power;light.data.size=size;light.data.color=color
cam=add('Portrait',b.data.cameras.new('Portrait'),(0,9,1.5),(0,0,1.5));s.camera=cam;cam.data.type='ORTHO';cam.data.ortho_scale=3.8;s.render.engine='BLENDER_EEVEE';s.render.resolution_x=s.render.resolution_y=896;s.render.resolution_percentage=100;s.render.image_settings.file_format='PNG';s.view_settings.view_transform='AgX';b.context.view_layer.update();b.data.libraries.write(str(B),{s},fake_user=True)
export=b.data.scenes.new('Egg export');w.scene=export;ex=o.copy();ex.data=me.copy();export.collection.objects.link(ex);ex.select_set(True);b.context.view_layer.objects.active=ex;b.context.view_layer.update();b.ops.export_scene.fbx(filepath=str(F),use_selection=True,object_types={'MESH'},axis_forward='-Z',axis_up='Y',apply_scale_options='FBX_SCALE_UNITS',use_triangles=True,bake_anim=False,path_mode='COPY',embed_textures=True)
check=b.data.scenes.new('Egg reimport');w.scene=check;b.ops.wm.fbx_import(filepath=str(F));b.context.view_layer.update();q,=check.objects;qm=q.data;image=next(n.image for n in qm.materials[0].node_tree.nodes if n.type=='TEX_IMAGE');pts=np.array([tuple(q.matrix_world@v.co) for v in qm.vertices]);dims=np.ptp(pts,axis=0);report=dict(version=b.app.version_string,xyz=dims.tolist(),bottom=float(pts[:,2].min()),verts=len(qm.vertices),tri=len(qm.loop_triangles),uv=len(qm.uv_layers),materials=len(qm.materials),image=list(image.size),embedded=T.read_bytes() in F.read_bytes(),sidecar=side.read_bytes()==T.read_bytes(),path=image.filepath,bytes=F.stat().st_size);w.scene=s
for label,pos,target,size in [('Front',(0,9,1.5),(0,0,1.5),3.8),('Quarter',(5,7,3.5),(0,0,1.5),3.95),('Side',(9,0,1.5),(0,0,1.5),3.8),('Detail',(1,9,2),(0,1,1.44),1.65),('Presentation',(-3,9,3.6),(0,0,1.5),4.15)]:
 cam.location=pos;cam.rotation_euler=(V(target)-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.ortho_scale=size;s.render.filepath=str(A/(label+'.png'));b.ops.render.render(write_still=True,scene=s.name)
(A/'Verification.json').write_text(json.dumps(report,indent=2));w.scene=original;result=report
