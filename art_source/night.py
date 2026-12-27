"""Run from the Godot project root with blender -b -t 3 -P art_source/night.py."""
import bpy as b, os, json, random as R, math
from math import sin,cos,pi,tau
from mathutils import Vector as V, Matrix
from pathlib import Path
R.seed(313)
r=R.uniform
pick=R.choice
b.ops.wm.read_factory_settings(use_empty=True)
sc=b.context.scene
def collection(name):
 c=b.data.collections.new(name);sc.collection.children.link(c);return c
def xyz(p):return (p[0],-p[2],p[1])
def rgb(c):
 v=bytes.fromhex(c[:6]);return tuple((a/255)**2.2 for a in v)+(1.,)
def material(key):
 if key in b.data.materials:return b.data.materials[key]
 m=b.data.materials.new(key);m.use_nodes=True
 n=m.node_tree.nodes.get('Principled BSDF')
 if key=='Patina':
  v=m.node_tree.nodes.new('ShaderNodeVertexColor');v.layer_name='Colour'
  m.node_tree.links.new(v.outputs[0],n.inputs[0])
 else:
  c=rgb(key.strip('!'));m.diffuse_color=c;n.inputs[0].default_value=c
  if key.startswith('!'):
   n.inputs['Emission Color'].default_value=c;n.inputs['Emission Strength'].default_value=1.5
  if len(key)==8:
   n.inputs['Alpha'].default_value=int(key[-2:],16)/255
 return m
def mesh(name,verts,faces,colors,coll):
 me=b.data.meshes.new(name);me.from_pydata(verts,[],faces);me.update()
 ob=b.data.objects.new(name,me);coll.objects.link(ob)
 attr=me.color_attributes.new(name='Colour',type='BYTE_COLOR',domain='POINT')
 slots={}
 for poly,c in zip(me.polygons,colors):
  k=c if c.startswith('!') or len(c)==8 else 'Patina'
  if k not in slots:slots[k]=len(slots);me.materials.append(material(k))
  poly.material_index=slots[k]
  col=rgb(c) if k=='Patina' else (1,1,1,1)
  for i in poly.vertices:attr.data[i].color=col
 return ob
def start(name):
 global vs,fs,cs,title
 vs=[];fs=[];cs=[];title=name
def end():
 return mesh(title,vs,fs,cs,zone)
def face(pts,c):
 fs.append(tuple(range(len(vs),len(vs)+len(pts))));vs.extend(map(xyz,pts));cs.append(c)
def box(x,y,z,w,h,d,c,rot=0):
 pts=[(x+i*w*.5*cos(rot)-k*d*.5*sin(rot),y+j*h*.5,z+i*w*.5*sin(rot)+k*d*.5*cos(rot)) for j in [-1,1] for i,k in [(-1,-1),(1,-1),(1,1),(-1,1)]]
 for f in [(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)]:face([pts[i] for i in f],c)
def pipe(a,b,w,c,n=8,tip=None):
 a,b=V(a),V(b);v=(b-a).normalized();u=v.orthogonal().normalized();k=v.cross(u)
 ring=[cos(tau*i/n)*u+sin(tau*i/n)*k for i in range(n)]
 lo=[a+q*w for q in ring];hi=[b+q*(w if tip is None else tip) for q in ring]
 for i in range(n):face([lo[i-1],lo[i],hi[i],hi[i-1]],c)
 face(lo[::-1],c);face(hi,c)
def post(x,z,y,h,w,c,n=8,tip=None):pipe((x,y,z),(x,h,z),w,c,n,tip)
iron='35414a';rust='995038';cream='e8d2a0';dark='141d27';red='!ff4321';gold='!ffbd64';ice='!a9f6fc'
zone=collection('01  •  Nacht Markt')
start('Fascia • awning / seams / scuppers')
for x in [-4.26,6.94]:
 box(x,3.8,-2.14,.21,.45,12.2,iron)
 for i in range(14):box(x,3.84,3.81-.92*i,.23,.48,.042,rust)
 for z in [-8.45,3.44]:
  post(x,z,0,3.9,.091,'656467')
  for j in range(5):post(x,z,.22+.8*j,.31+.8*j,.107,iron)
for i in range(75):box(-4.06+i*.146,3.79,-2.4,.039,.08,12.5,'50474a')
for i in range(24):
 x=-4.15+i*.48
 box(x,4.14,4.77,.474,.086,1.66,iron)
 box(x,2.788,5.46,.476,.14,.15,'bb5038' if i%2 else 'dec592')
 for y in [3.,3.93]:pipe((x,y,5.53),(x,y,5.59),.022,'9c9284',6)
for x in [-3.99,6.62]:
 for j in range(2):pipe((x,2.13+j*.22,4.15),(x,2.77,5.3-j*.26),.036,iron)
for x in [-3.9,6.57]:
 for i in range(9):box(x,.09+i*.33,4.168,.28,.31,.095,pick(['793925','984936','633932']))
end()
start('Roof • compressor batteries')
for x in [-2.4,1.8,4.7]:
 z=-2 if x<4 else .8
 box(x,4.18,z,1.67,.75,1.38,'827868')
 for j in range(11):box(x,3.9+j*.056,z+.7,1.49,.032,.06,iron)
 post(x,z,4.56,4.59,.59,dark,16)
 for i in range(8):box(x,4.6,z,1.2,.032,.021,'928673',i*pi/8)
 for k in [-1,1]:pipe((x+.86,4.,z+k*.13),(x+1.35,3.82,z+k*.13),.082,rust)
post(-2.6,2.6,3.8,7.58,.043,iron)
for i in range(7):box(-2.6,7.5-i*.218,2.6,1.89-i*.14,.028,.034,'958b79',-.36)
post(-2.6,2.6,7.58,7.67,.058,red)
end()
start('Vending • cold cans / payment slot')
x=5.01
box(x,1.02,4.59,1.26,2.04,.81,'98342a')
box(x,1.28,5.006,1.13,1.29,.033,dark)
box(x,1.87,5.05,1.05,.038,.06,ice)
for j in range(3):
 y=.82+j*.354
 for i in range(6):
  a=x-.45+i*.152
  post(a,5.075,y,y+.237,.065,pick(['fb7a30','cd3e2e','67b79f','4178a1',cream]))
  post(a,5.075,y+.08,y+.134,.066,cream)
  post(a,5.075,y+.234,y+.247,.063,iron)
  box(a,y-.056,5.084,.034,.022,.065,gold)
 box(x,y-.012,5.05,1.06,.023,.177,'87827b')
box(x,.29,5.01,.81,.26,.042,dark);box(x,.37,5.04,.77,.056,.06,iron)
box(x+.5,.52,5.05,.135,.22,.11,iron);box(x+.5,.54,5.11,.079,.023,.015,ice)
end()
start('Shop floor • aisle hardware and sales cards')
for x in [-1.7,1.2]:
 for y in [.16,.59,1.02,1.45]:
  for s in [-1,1]:
   box(x+s*.544,y,-2,.018,.042,3.5,'b54029')
   for j in range(13):
    z=-3.47+.245*j
    box(x+s*.566,y,z,.009,.012,.06,'684234')
 for z in [-.22,-3.78]:
  for s in [-1,1]:box(x+s*.5,.92,z,.048,1.84,.045,iron)
 for j in range(3):
  y=.25+j*.411
  box(x,y,-.211,.78,.36,.032,['467474','9c3d29','ad8643'][j])
  for k in range(4):box(x-.13,y+.09-.047*k,-.186,.38-.044*k,.018,.021,cream)
  pipe((x+.19,y,-.21),(x+.19,y,-.161),.114,cream,10)
 for j in range(16):box(x-.445+j*.059,1.84,-.237,.012,.063,.029,iron)
for i in range(14):
 z=3.54-i*.68
 box(-4.047,1.47,z,.052,2.87,.045,iron)
 for j in range(4):box(-4.016,2.7+j*.12,z,.051,.041,.656,'876348')
for j in range(3):
 z=1.7-j*2.7
 box(-4.01,1.88,z,.09,1.23,1.6,cream)
 box(-3.951,1.92,z,.032,.85,1.48,['347477','cc6638','803331'][j])
 for k in range(6):box(-3.93,1.51+.115*k,z+.31,.024,.044,.55-.058*k,cream)
 for k in range(3):pipe((-3.955,1.81+.14*k,z-.32),(-3.918,1.81+.14*k,z-.32),.198,['dfad42','a13625','70aa67'][k])
end()
start('Checkout • cabling / receipt rolls / keys')
for i in range(12):
 for j in range(4):box(2.13+i*.046,1.249,1.211+j*.052,.037,.023,.043,'d06536' if i>9 else 'b6ad98' if i<4 else iron)
for x in [1.92,2.117]:
 post(x,1.789,1.05,1.24,.088,cream)
 post(x,1.789,1.239,1.244,.026,iron)
for j in range(10):box(4.41+j*.066,1.826,1.53,.036,.012,.27,dark)
for j in range(4):box(4.45+j*.084,1.126,1.219,.052,.04,.055,red if j==0 else iron)
for j in range(10):box(1.95+j*.33,.56,1.931,.025,.89,.031,iron)
for y in [.14,.85]:box(3.47,y,1.956,3.42,.041,.021,'d79e57')
for x in [5.14,5.66,6.18]:
 box(x,1.72,-5.899,.43,.66,.073,iron)
 for i in range(8):box(x,1.48+i*.043,-5.851,.32,.022,.018,dark)
 box(x,1.95,-5.851,.17,.045,.02,gold)
 post(x,-5.85,2.,3.56,.024,iron)
end()
zone=collection('02  •  Service district')
start('Water tower • riveted tank 13')
x,z=12,-17
for i in range(8):
 a=tau*i/8;u,v=cos(a),sin(a);s,t=cos(a+pi/4),sin(a+pi/4)
 pipe((x+3*u,0,z+3*v),(x+2*u,10,z+2*v),.135,iron)
 for j in range(3):
  y=.4+3.1*j;w=3-y*.1
  pipe((x+w*u,y,z+w*v),(x+w*s,y,z+w*t),.088,rust)
  for m,n,o,p in [(u,v,s,t),(s,t,u,v)]:pipe((x+w*m,y,z+w*n),(x+(w-.31)*o,y+3.1,z+(w-.31)*p),.049,iron)
post(x,z,9.43,10.43,1.94,'51413a',20,3.18)
post(x,z,10.43,14.55,3.18,'9e5642',20)
post(x,z,11.38,12.76,3.193,'d1ac78',20)
for y in [10.47,11.35,12.78,14.53]:post(x,z,y,y+.104,3.24,iron,20)
post(x,z,14.61,16.15,3.45,iron,20,.14)
post(x,z,16.1,16.62,.092,rust);post(x,z,16.62,16.83,.14,red)
for i in range(20):
 a=tau*i/20;u,v=cos(a),sin(a)
 post(x+3.18*u,z+3.18*v,10.45,14.59,.036,'603d32')
 pipe((x+3.41*u,14.64,z+3.41*v),(x,16.19,z),.033,'6b6864')
for i in [-1,1]:post(x+.28*i,z+3.39,0,14.87,.038,rust)
for i in range(46):box(x,.32+i*.32,z+3.39,.6,.035,.07,iron)
end()
start('Substation • twin stacks / intake ducts')
for x in [16.4,19.5]:
 post(x,-11,4.87,5.3,1.28,iron,12)
 for j in range(6):
  post(x,-11,5.3+j*1.14,6.44+j*1.14,.79-j*.05,'a05136' if j%2 else 'b89f83',12,.74-j*.05)
 post(x,-11,12.14,12.37,.59,dark,12)
 post(x,-11,12.38,12.53,.1,red)
 for j in range(9):box(x,2.77+j*.117,-6.43,1.63,.042,.201,'635d53')
for j in range(4):
 z=-12.3+j*1.33
 pipe((14,3.29,z),(13.69,3.29,z),.47,iron,12)
 for k in range(7):box(13.51,3.29+.116*(k-3),z,.058,.042,.64,'82847f')
end()
start('West • elevated railway')
for i in range(9):
 z=-26+i*7
 box(-31.8,3.43,z,1.68,7.,1.61,'645c50')
 box(-31.8,6.88,z,3.65,.66,2.,iron)
 box(-31.8,7.46,z+3.5,3.93,.62,7.,iron)
 for a in range(7):
  box(-31.8,7.83,z+a+.5,3.41,.2,.29,'523d31')
  pipe((-30.1,7.79+(a%2)*2.12,z+a),(-30.1,7.79+((a+1)%2)*2.12,z+a+1),.072,rust)
 box(-30.1,9.95,z+3.5,.18,.16,7.,rust)
 if i in (2,3,4,5):
  box(-31.82,9.4,z+3.5,2.68,2.67,6.88,'683a2d')
  for j in range(6):box(-30.46,9.93,z+.65+j*1.12,.071,.68,.85,gold if j in [2,3] else dark)
  box(-30.441,9.26,z+3.5,.06,.153,6.88,cream)
end()
start('Bus stop • timetable / fare boxes')
for x in [-17.79,-14.2]:
 box(x,1.57,25.94,.97,1.3,.063,'bcb38d')
 for i in range(12):
  box(x,1.1+.08*i,25.9,.8 if i%3==0 else .45,.028,.023,'984126' if i%3==0 else iron)
for x in [-13.,-11.94]:
 box(x,.49,25.34,.69,1.05,.71,iron)
 box(x,1.065,25.34,.76,.14,.77,rust)
 box(x,.82,24.974,.52,.18,.036,dark)
post(-18.99,23.54,0,3.21,.05,iron)
pipe((-18.99,2.98,23.58),(-18.99,2.98,23.48),.43,cream,12)
pipe((-18.99,2.98,23.47),(-18.99,2.98,23.45),.362,'1e716d',12)
for i in [-1,1]:box(-18.99+i*.124,2.98,23.42,.066,.442,.043,cream)
box(-18.99,2.98,23.42,.256,.068,.04,cream)
end()
start('Forecourt • drain covers / markings')
for x in [-6,6]:
 for z in [6.94,12.45]:
  box(x,-.049,z,.7,.018,.39,dark)
  for i in range(12):box(x-.307+i*.056,-.035,z,.022,.017,.38,'766955')
for x in [-26,-20,-14,-8,8,14,20,26]:
 for z in [14.55,23.42]:
  box(x,.389,z,.124,.98,.12,'bfb69b');box(x,.73,z,.131,.215,.126,iron)
  box(x,.73,z,.137,.077,.131,gold)
for x in [-5.4,5.4]:
 box(x,-.044,13,.131,.011,1.21,'a88d5a')
 for k in [-1,1]:box(x+k*.182,-.044,12.62,.141,.012,.6,'a88d5a',-k*.73)
end()
zone=collection('03  •  Silhouette')
for k in range(4):
 start(['East estates','Southern mills','West embankment','Northern ridgeline'][k])
 for j in range(11):
  a=k*pi/2+(j-5)*.136;d=r(43,54)
  x,z=cos(a)*d,sin(a)*d
  h=r(6,23)
  if k==3 and abs(x)<14:h*=.39
  post(x,z,-4,h,r(10,18),pick(['223440','192634','23353b']),7,.32)
  if j%2==0 and k!=3:
   x,z=x*.84,z*.84
   box(x,h*.37,z,6,h*.74,5.,'282f33')
   for f in range(1,int(h*.74/2.5)+1):
    for i in range(5):
     if r(0,1)<.47:continue
     c=pick(['!ac683e','!50757b','!6c5946'])
     if k%2:box(x-2+i,2.38*f,z-2.51,.61,.8,.046,c)
     else:box(x+(-3.01 if k==0 else 3.01),2.38*f,z-1.77+i*.85,.045,.78,.46,c)
 for j in range(27):
  a=k*pi/2+r(-.75,.75);d=r(31.8,40.5)
  x,z=cos(a)*d,sin(a)*d
  if abs(x)<30.6 and -24<z<31.4:continue
  if abs(z-19)<4:continue
  h=r(4,11);post(x,z,-.6,h,.19,'30272a',6,.062)
  for v in range(6):
   y=h*(.24+.12*v);w=h*(.227-.024*v)
   top=(x,y+h*.32,z)
   for i in range(8):
    a=tau*i/8+v;u=a+tau/8
    p=(x+cos(a)*w,y,z+sin(a)*w);q=(x+cos(u)*w,y,z+sin(u)*w)
    mid=(x+cos(a+pi/8)*w*1.06,y-r(.24,.87),z+sin(a+pi/8)*w*1.06)
    face([p,top,mid],pick(['182d32','28403e','1e3836']))
    face([mid,top,q],pick(['192b31','102427','162a2e']))
 end()
for sector in range(4):
 start('Bracken '+str(sector))
 for i in range(120):
  x,z=r(-30,30),r(-23,30)
  if (x>0)+2*(z>0)!=sector or 14<z<23 or (abs(x)<12 and -13<z<15):continue
  for j in range(20):
   a=r(0,tau);u=x+r(-.62,.62);v=z+r(-.62,.62)
   face([(u-.063,-.06,v),(u+.37*cos(a),r(.15,.64),v+.37*sin(a)),(u+.063,-.06,v+.051)],pick(['4a623c','6d6639','a2874c','334535']))
 end()
zone=collection('05  •  Delivery court')
start('East • refrigeration lines and compressor cages')
for z in [2.,-1.6,-5.2]:
 box(7.05,2.52,z,.38,1.12,2.26,'aba18c')
 for s in [-.54,.54]:
  def fan(rad,col,x):pipe((x,2.52,z+s),(x+.022,2.52,z+s),rad,col,16)
  fan(.469,'62544a',7.248);fan(.422,dark,7.276);fan(.123,'807a6d',7.31)
  for j in range(12):
   a=tau*j/12
   pipe((7.323,2.52,z+s),(7.323,2.52+.42*sin(a),z+s+.42*cos(a)),.013,'887a69',5)
  for j in range(-4,5):box(7.35,2.52+j*.089,z+s,.028,.016,.8*math.sqrt(1-(j/5)**2),iron)
  pipe((7,1.55,z+s),(7.39,1.93,z+s),.033,iron)
 for i in [-1,1]:
  post(7.084,z+i*1.23,.29,3.54,.04,rust)
for y in [.31,.45,1.19]:
 pipe((7.04,y,3.22),(7.04,y,-8.63),.041,'7a5a46')
 for i in range(12):box(7.028,y,3.22-i,.181,.14,.08,iron)
for z in [-6.9,-7.59]:
 box(7.11,1.38,z,.28,.74,.56,'676c67')
 box(7.26,1.61,z,.029,.155,.39,dark)
 for j in range(5):box(7.28,1.605,z-.123+j*.061,.029,.064,.03,ice if j==3 else '747a78')
end()
start('Receiving bay • shutter / guide rails / awning')
box(2.42,1.45,-8.994,4.76,3.,.18,iron)
for i in range(24):
 y=.096+i*.111
 box(2.42,y,-9.097,4.52,.101,.063,pick(['484e50','525658','5b5e5e']))
box(2.42,2.97,-9.62,5.63,.18,1.62,iron)
for j in range(28):box(-.28+j*.2,3.08,-9.62,.038,.06,1.62,'61615e')
for x in [.034,4.81]:
 pipe((x,2.89,-10.4),(x,2.03,-9.084),.052,rust)
 for j in range(9):box(x,.12+j*.209,-9.159,.162,.209,.162,dark if j%2 else 'dda44c')
for x in [1.32,3.54]:
 box(x,2.833,-9.57,1.32,.05,.15,ice)
 for j in range(5):box(x-.5+j*.25,2.805,-9.57,.026,.089,.2,iron)
for x,z,n in [(-2.51,-10.,4),(-1.05,-10.,2),(-2.51,-11.27,1),(5.96,-9.93,5)]:
 for j in range(n):
  for dx in [-.58,0,.58]:box(x+dx,.076+.163*j,z,.1,.132,1.12,'68402e')
  for dz in range(7):box(x,.15+.163*j,z-.49+.163*dz,1.32,.034,.128,pick(['8d6443','86644a','b68b59']))
 for i in range(2):
  for j in range(2):
   xx=x-.309+i*.618;zz=z-.246+j*.492;y=n*.163+.286
   box(xx,y,zz,.593,.57,.465,pick(['bc945b','97714a','806146']))
   box(xx,y,zz,.085,.579,.471,'c69f6b')
   box(xx-.121,y+.064,zz-.242,.109,.138,.016,cream)
   for k in range(4):box(xx-.16+k*.021,y+.062,zz-.254,.012,.074,.009,dark)
end()
start('West elevation • translucent clerestory / conduits')
for i in range(6):
 z=2.69-i*1.95
 box(-4.3,2.54,z,.14,.89,1.67,iron)
 for j in range(4):
  box(-4.38,2.54,z-.59+j*.394,.03,.69,.36,pick(['!997956','!71543c','3a4e52']))
 for j in range(5):box(-4.41,2.27+j*.135,z,.032,.025,1.62,dark)
 box(-4.44,2.08,z,.4,.066,1.73,'655245')
for z in [-7.87,-7.13]:post(-4.49,z,0,4.2,.087,rust)
for j in range(15):box(-4.49,.31+j*.272,-7.5,.095,.041,.88,iron)
end()
start('Interior • cold case and shelf shadows')
for z in [-4.85,-3.44]:
 for s in [-.54,.54]:
  box(5.526,1.08,z+s,.047,1.94,.04,'a29d89')
 for j in range(11):box(5.547,.095,z-.53+j*.105,.036,.089,.023,dark)
 for y in [.36,.81,1.26,1.71]:
  for j in range(5):
   box(5.54,y,z-.46+j*.224,.021,.044,.135,'efbd74')
for x in [-1.7,1.2]:
 box(x,.063,-2,1.07,.116,3.51,'2c221f')
 for i in range(7):
  z=-3.43+i*.463
  box(x,1.804,z,.26,.17,.354,'4c3329')
  box(x,1.839,z,.27,.034,.359,'db9749')
for z in [2.26,-1.62,-4.29]:
 for i in range(3):box(6.6,3.27+i*.082,z,.16,.05,1.71,'997247')
end()

exec(compile(Path('art_source/props.py').read_text(), 'art_source/props.py', 'exec'))
# Only the authored additions are exported. The survey is editable in the master file.
b.ops.export_scene.gltf(filepath=os.path.abspath('world/night.glb'),export_format='GLB',export_animations=False,export_cameras=False,export_lights=False)
survey=Path(os.environ.get('OML_SURVEY',Path.home()/'.local/share/godot/app_userdata/ONE MILLION LEFT/survey.json'))
shapes,records=json.loads(survey.read_text())
zone=collection('04  •  Playable layout / Godot')
def vec(v):return V(xyz(v))
groups={}
for record in records:
 key,p,*rest=record
 if key=='light':
  c,e,radius=rest
  light=b.data.lights.new('Practical','POINT');light.color=rgb(c)[:3];light.energy=e*135;light.shadow_soft_size=.43
  o=b.data.objects.new('Pool',light);zone.objects.link(o);o.location=xyz(p);continue
 a,u,v,c,em,*size=rest
 mat=Matrix([vec(a),vec(u),vec(v)]).transposed()
 if key=='label':
  curve=b.data.curves.new('Type','FONT');curve.body=em;curve.size=size[0];curve.align_x='CENTER';curve.align_y='CENTER'
  ob=b.data.objects.new(em,curve);zone.objects.link(ob);ob.location=xyz(p);ob.rotation_euler=mat.to_euler();curve.materials.append(material('!'+c[:6]));continue
 col=('!' if em else '')+c[:6] if c.endswith('ff') else c
 name=('Market' if -4.4<p[0]<7 and -9<p[2]<5.7 else 'District')+' / '+str(int(p[0]//4))+' / '+str(int(p[2]//4))
 verts,faces,colors=groups.setdefault(name,([],[],[]))
 pts=shapes[key];offset=len(verts);pos=vec(p)
 verts.extend(pos+mat@V(q) for q in pts)
 for j in range(0,len(pts),3):
  faces.append((offset+j+2,offset+j+1,offset+j));colors.append(col)
for name,data in groups.items():mesh(name,*data,zone)
sc.world=b.data.worlds.new('After rain');sc.world.use_nodes=True
nodes=sc.world.node_tree.nodes;links=sc.world.node_tree.links
n=nodes.new
coord=n('ShaderNodeTexCoord');sep=n('ShaderNodeSeparateXYZ');ramp=n('ShaderNodeValToRGB')
ramp.color_ramp.elements[0].color=(.055,.128,.21,1)
ramp.color_ramp.elements[1].position=.52;ramp.color_ramp.elements[1].color=(.003,.009,.038,1)
links.new(coord.outputs['Normal'],sep.inputs[0]);links.new(sep.outputs['Z'],ramp.inputs[0])
links.new(ramp.outputs[0],nodes['Background'].inputs[0])
sun=b.data.lights.new('Moon','SUN');sun.energy=1.28;sun.color=(.49,.69,1.);sun.angle=.12
key=b.data.objects.new('Moon',sun);zone.objects.link(key);key.rotation_euler=(.69,-.38,-.2)
for i,node in enumerate([coord,sep,ramp,nodes['Background'],nodes['World Output']]):node.location=(i*302,0)
for o in zone.objects:
 if o.type=='MESH' and o.name.startswith(('Market','District')):
  for attr in o.data.color_attributes:
   for poly in o.data.polygons:
    m=o.data.materials[poly.material_index]
    if m.name!='Patina':
     for i in poly.vertices:attr.data[i].color=m.diffuse_color

sc.view_settings.view_transform='AgX'
cam=b.data.cameras.new('35 mm');cam.lens=31
ob=b.data.objects.new('Forecourt',cam);zone.objects.link(ob);ob.location=xyz((-4,1.72,17));ob.rotation_euler=(vec((1,2.5,4))-ob.location).to_track_quat('-Z','Y').to_euler();sc.camera=ob
for area in b.context.screen.areas:
 if area.type=='VIEW_3D':
  s=area.spaces.active;s.overlay.show_overlays=False;s.shading.color_type='VERTEX';s.shading.light='STUDIO';s.shading.show_cavity=True
  s.region_3d.view_distance=30;s.region_3d.view_location=(1,0,1);s.region_3d.view_rotation=(V((1,0,1))-V((-16,-24,17))).to_track_quat('-Z','Y')
sc.render.resolution_x=1600;sc.render.resolution_y=900
b.context.preferences.filepaths.save_version=0
b.ops.wm.save_as_mainfile(filepath=os.path.abspath('art_source/Nachtmarkt.blend'),compress=True)
