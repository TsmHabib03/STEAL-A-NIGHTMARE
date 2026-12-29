import bpy as b,math,json,numpy as np
from mathutils import Vector as V
from math import sin,cos,pi
from pathlib import Path
D=Path(__file__).parent
s=b.context.scene
assert s.name.startswith('Forgotten Dreamyard')
cam=s.camera
meshes=[o for o in s.objects if o.type=='MESH'];lib={o.data.name[3:]:o.data for o in meshes}
axes=[(V((sin(i*pi/3),cos(i*pi/3),0)),V((cos(i*pi/3),-sin(i*pi/3),0))) for i in range(6)]
def audit():
 b.context.view_layer.update();dg=b.context.evaluated_depsgraph_get();rows=[];spawn=[]
 def hit(p,t):
  v=t-p;h=s.ray_cast(dg,p,v.normalized(),distance=v.length);return h[4].name if h[0] else '-'
 bounds={o:[o.matrix_world@V(v) for v in o.bound_box] for o in meshes if o.name in s.objects and not o.hide_render}
 for o,pts in bounds.items():
  if min(p.z for p in pts)<12 and max(p.z for p in pts)>.055 and all(min(p[j] for p in pts)<15 and max(p[j] for p in pts)>-15 for j in [0,1]):spawn.append(o.name)
 for i,(u,v) in enumerate(axes):
  center=min([o for o in bounds if o.data==lib['Terrace']],key=lambda o:(o.location-78*u).length);obstacles=[];Z=V((0,0,1));route=min([o for o in bounds if o.data.name.startswith('DY_Walk')],key=lambda o:(o.location-48*u).length)
  for o,pts in bounds.items():
   if min(p.z for p in pts)>=9 or max(p.z for p in pts)<=.055:continue
   if max(p.dot(u) for p in pts)<=0 or min(p.dot(u) for p in pts)>=78 or min(p.dot(v) for p in pts)>=7 or max(p.dot(v) for p in pts)<=-7:continue
   obstacles.append(o.name)
  rows.append(dict(plot=i+1,center=[round(center.location.x,4),round(-center.location.y,4)],error=round((center.location-u*78).length,5),width=round(route.dimensions.x,3),candidates=obstacles,eye=[hit(Z*5,u*78+Z*5+v*j) for j in [-5,0,5]],third=[hit(Z*10-u*12,u*78+Z*4+v*j) for j in [-5,0,5]],landmark=[hit(u*78+Z*5,Z*j) for j in [22,32,45,51]]))
 return dict(spawn=spawn,checks=rows)
