// One world-space bounce. Intersect coarse solids even when they are behind the camera.
uniform vec2 flicker=vec2(1.);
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

const vec3 MOON=vec3(.268,.357,-1.);

vec3 bounce(vec3 o,vec3 d){
 vec3 inv=1./mix(vec3(.00001),d,greaterThan(abs(d),vec3(.00001)));
 float t=75.;
 int mat=0;
 // Shop envelope, canopy, rear service door and the two rows of lights.
 hit_box(o,inv,vec3(1.335,1.81,-2.425),vec3(5.515,1.82,6.425),1,t,mat);
 hit_box(o,inv,vec3(1.335,3.46,4.73),vec3(5.775,.655,.93),2,t,mat);
 hit_box(o,inv,vec3(1.335,.02,4.9),vec3(7.5,.04,.93),3,t,mat);
 for(int i=0;i<2;i++){
   float s=float(i)*2.-1.;
   hit_box(o,inv,vec3(s*9.3,3.2,8.5),vec3(.09,3.2,.09),3,t,mat);
   hit_box(o,inv,vec3(s*9.3,6.4,8.5),vec3(.62,.09,.19),4,t,mat);
   hit_box(o,inv,vec3(s*2.95,.53,5.33),vec3(.085,.54,.085),5,t,mat);
   hit_box(o,inv,vec3(s*6.6,.53,5.33),vec3(.085,.54,.085),5,t,mat);
   for(int j=0;j<2;j++){
     float x=s*(9.+16.*float(j));
     hit_box(o,inv,vec3(x,3.89,14.),vec3(.135,3.94,.135),3,t,mat);
     hit_box(o,inv,vec3(x,5.37,16.18),vec3(.30,.09,.51),4,t,mat);
   }
 }
 hit_box(o,inv,vec3(-6.73,.69,9.52),vec3(.97,.71,2.06),6,t,mat);
 hit_box(o,inv,vec3(11.12,.69,9.41),vec3(.97,.71,2.06),6,t,mat);
 hit_box(o,inv,vec3(8.15,.72,10.15),vec3(1.,.75,2.11),6,t,mat);
 hit_box(o,inv,vec3(-8.1,.72,-4.),vec3(1.,.75,2.11),6,t,mat);
 hit_box(o,inv,vec3(18.61,4.,5.5),vec3(5.61,.3,4.),7,t,mat);
 hit_box(o,inv,vec3(15.34,1.7,5.5),vec3(.67,1.7,3.11),3,t,mat);
 hit_box(o,inv,vec3(21.88,1.7,5.5),vec3(.67,1.7,3.11),3,t,mat);
 hit_box(o,inv,vec3(13.45,2.,29.52),vec3(10.4,2.,1.44),8,t,mat);
 hit_box(o,inv,shopper,vec3(.27,.53,.18),3,t,mat);
 hit_box(o,inv,shopper_head,vec3(.16,.2,.16),3,t,mat);
 hit_box(o,inv,shopper+vec3(0.,-.7,0.),vec3(.19,.46,.13),3,t,mat);
 hit_box(o,inv,pet,vec3(.29,.26,.34),3,t,mat);
 hit_box(o,inv,pet_head,vec3(.18),3,t,mat);
 vec3 h=o+d*t;
 float r=distance(d,normalize(MOON));
 vec3 sky=vec3(.025,.107,.174)+vec3(.23,.54,.7)*exp(-r*4.)+vec3(.48,.62,.7)*(1.-smoothstep(.064,.094,r));
 if(mat==0) return sky;
 vec3 c=vec3(.012,.026,.043);
 if(mat==1){
   float x=abs(h.x);
   if(h.z>3.98 && h.y<2.26 && (h.y>.81 || x<1.)){
     float bar=abs(fract((x-1.)/(h.x<0.?1.06:1.4625)+.5)-.5);
     if(x<1.) bar=abs(fract((h.x-door_x)/.91+.5)-.5);
     if(bar>.047 && abs(x-1.)>.075){
       c=vec3(.12,.33,.41)+vec3(.52,.48,.32)*circuit;
       c+=vec3(.95,.48,.13)*exp(-abs(h.x+2.2));
     }
   }else if(h.z< -8.8) c+=vec3(.16,.73,.95)*exp(-.74*length(h.xy-vec2(2.42,2.56)));
 }else if(mat==2){
   float letter=(h.x-1.335)/.81+5.;
   float index=round(letter);
   float power=index==3.?flicker.x:(index==9.?flicker.y:1.);
   if(h.z>5.63 && index>=0. && index<=10. && index!=5.){
     float glyph=(1.-smoothstep(.17,.34,abs(letter-index)))*(1.-smoothstep(.23,.42,abs(h.y-3.51)));
     c+=power*vec3(1.,.64,.24)*(.17+1.52*glyph);
   }
   if(h.y<2.82) c+=vec3(1.,.66,.31)*(.15+.81*step(.51,cos((h.x+.1)*2.59)));
   c+=vec3(1.3,.16,.031)*exp(-22.*abs(abs(h.y-3.5)-.55));
 }else if(mat==4) c=vec3(2.1,1.22,.42);
 else if(mat==5) c=h.y>.78?vec3(.77,.68,.49):vec3(.42,.12,.038);
 else if(mat==6) c+=vec3(.085,.17,.22)*smoothstep(.64,1.3,h.y);
 else if(mat==7) c=vec3(.31,.77,.94);
 else if(mat==8) c+=vec3(.86,.32,.11)*step(.32,fract(h.x*.43))*step(.45,fract(h.y*.55));
 return mix(c,vec3(.033,.12,.18),1.-exp(-.031*t));
}

float drops(vec2 pos){
 vec2 cell=floor(pos);
 vec2 center=fract(pos)-.5+.32*(vec2(hash(cell),hash(cell+7.))-.5);
 float a=fract(TIME*1.35+hash(cell+24.));
 float wave=length(center)-.34*a;
 return sin(97.*wave)*exp(-abs(wave)*35.)*(1.-a);
}
