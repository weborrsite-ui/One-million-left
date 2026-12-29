// One world-space bounce. Intersect coarse solids even when they are behind the camera.
uniform bool trace_tiles = false;
uniform float circuit = 1.;
uniform float door_x = 0.;
uniform vec3 shopper = vec3(0.,-50.,0.);
uniform vec3 shopper_head = vec3(0.,-50.,0.);
uniform vec3 pet = vec3(0.,-50.,0.);
uniform vec3 pet_head = vec3(0.,-50.,0.);

void hit_box(vec3 o, vec3 inv, vec3 center, vec3 extent, int material_id, inout float nearest, inout int surface){
 vec3 middle = (center-o)*inv;
 vec3 reach = extent*abs(inv);
 vec3 lo = middle-reach, hi = middle+reach;
 float enter = max(max(lo.x,lo.y),lo.z);
 float leave = min(min(hi.x,hi.y),hi.z);
 if(enter>0. && enter<nearest && leave>=enter){
   nearest=enter;
   surface=material_id;
 }
}

vec3 bounce(vec3 o, vec3 d){
 vec3 inv = 1./mix(vec3(.00001),d,greaterThan(abs(d),vec3(.00001)));
 float t = (3.34-o.y)*inv.y;
 int mat = 0;
 hit_box(o,inv,vec3(1.33,1.8,4.),vec3(5.52,1.8,.02),1,t,mat);
 hit_box(o,inv,vec3(1.33,1.8,-6.),vec3(5.52,1.8,.08),2,t,mat);
 hit_box(o,inv,vec3(-4.18,1.8,-1.),vec3(.09,1.8,5.),2,t,mat);
 hit_box(o,inv,vec3(6.85,1.8,-1.),vec3(.09,1.8,5.),2,t,mat);
 hit_box(o,inv,vec3(-1.7,.91,-2.),vec3(.52,.91,1.77),3,t,mat);
 hit_box(o,inv,vec3(1.2,.91,-2.),vec3(.52,.91,1.77),3,t,mat);
 hit_box(o,inv,vec3(4.69,.93,-2.16),vec3(.425,.93,1.435),4,t,mat);
 hit_box(o,inv,vec3(6.19,1.13,-4.145),vec3(.53,1.13,1.39),5,t,mat);
 hit_box(o,inv,vec3(3.47,.52,1.52),vec3(1.77,.52,.45),6,t,mat);
 hit_box(o,inv,vec3(4.72,1.43,1.26),vec3(.43,.34,.12),7,t,mat);
 hit_box(o,inv,vec3(-2.87,.64,3.22),vec3(1.06,.64,.51),4,t,mat);
 hit_box(o,inv,vec3(3.,3.12,.54),vec3(.82,.044,.18),10,t,mat);
 hit_box(o,inv,vec3(-.25,3.12,-4.55),vec3(.82,.044,.18),10,t,mat);
 hit_box(o,inv,shopper,vec3(.26,.51,.17),8,t,mat);
 hit_box(o,inv,shopper_head,vec3(.16,.2,.16),8,t,mat);
 hit_box(o,inv,shopper+vec3(.12,-.72,0.),vec3(.09,.46,.12),8,t,mat);
 hit_box(o,inv,shopper+vec3(-.12,-.72,0.),vec3(.09,.46,.12),8,t,mat);
 hit_box(o,inv,pet,vec3(.29,.26,.34),9,t,mat);
 hit_box(o,inv,pet_head,vec3(.18),9,t,mat);
 vec3 h=o+d*t;
 vec3 c=vec3(.035,.045,.054);
 float lit=.25+.75*circuit;
 if(mat==10){
   float center=h.x>1.? .54 : -4.55;
   c=vec3(.78,1.,.98)*circuit*(.42+1.23*smoothstep(.02,.07,abs(h.z-center)));
 }else if(mat==0){
   // Paired fluorescent strips, including the missing tubes over the centre aisle.
   float row = round((h.x+3.)*.25);
   float dz = min(abs(h.z+4.13),abs(h.z-.87));
   if(row!=1.) dz=min(dz,min(abs(h.z+3.87),abs(h.z-1.13)));
   float dx=abs(h.x+3.-4.*row);
   float lamp=(1.-smoothstep(.92,1.1,dx))*(1.-smoothstep(.04,.115,dz));
   c+=circuit*vec3(.7,.95,.89)*(1.55*lamp+.45*exp(-7.*dz-4.*max(dx-1.,0.)));
 }else if(mat==1){
   float x=abs(h.x);
   bool glass=h.y<2.22 && (h.y>.81 || x<1.);
   float frame=abs(fract((x-1.)/(h.x<0.?1.06:1.4625)+.5)-.5);
   if(x<1.) frame=abs(fract((h.x-door_x)/.91+.5)-.5);
   if(glass && frame>.047 && abs(x-1.)>.075){
     c=vec3(.24,.57,.79)*(.65+.4*h.y);
     c+=vec3(.99,.53,.18)*exp(-2.*abs(x-2.37));
   }
 }else if(mat==2){
   c=lit*(h.y<1. ? vec3(.06,.12,.13) : vec3(.21,.17,.13));
   if(abs(h.x-2.58)<.47 && abs(h.y-1.55)<.57 && h.z< -5.8) c=lit*vec3(.53,.37,.18);
 }else if(mat==3){
   float pack=hash(floor(h.zy*vec2(4.,2.33)));
   c=lit*mix(vec3(.05,.21,.23),vec3(.48,.16,.08),pack);
   if(fract((h.y-.16)/.43)>.41 && fract((h.y-.16)/.43)<.63) c+=vec3(.22,.19,.15)*lit;
   if(fract((h.y-.16)/.43)<.18) c*=.23;
 }else if(mat==4){
   c=vec3(.5,.23,.082)*(.36+.77*step(.73,h.y))*(.71+.29*sin(h.y*16.));
   c+=vec3(1.,.62,.21)*exp(-17.*abs(h.y-1.77));
 }else if(mat==5){
   c=vec3(.1,.26,.33)*(.7+.4*cos(14.*h.y))+vec3(.57,.84,1.)*exp(-20.*abs(h.y-2.09));
 }else if(mat==6){
   c=lit*vec3(.24,.12,.064);
 }else if(mat==7){
   c=vec3(.09,.37,.32);
 }else if(mat==8){
   c=vec3(.012,.018,.024);
 }else{
   c=vec3(.16,.091,.044)*lit;
 }
 return c*exp(-.073*t);
}
