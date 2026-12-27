shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform vec3 tint : source_color;
uniform bool sheen=false;
uniform bool rain=true;
uniform float worn = .3;
uniform float pattern = 0.;
uniform float detail = 32.;
varying vec3 wp;
void vertex(){ wp = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float hash(vec2 p){vec3 a = fract(p.xyx*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
void fragment(){
 vec2 uv=pattern==2.?vec2(wp.x+wp.z,wp.y):wp.xz;
 vec2 p=floor(uv*detail)/detail;
 float speck=hash(p);
 float patch=hash(floor(p*5.));
 float grime=.41*speck+.32*patch+.27*hash(floor(p*1.8));
 float wear=smoothstep(.51,.83,grime);
 vec3 base=tint;
 float shade=1.-.15*speck-worn*wear;
 if(pattern==1.){
   vec2 tile=uv*1.62;
   vec2 edge=abs(fract(tile)-.5);
   float e=max(edge.x,edge.y);
   float slab=hash(floor(tile));
   shade*=.47+.53*(1.-smoothstep(.476,.50,e));
   shade*=.8+.2*slab;
   base=mix(base,base*vec3(.56,.73,.77),mod(floor(tile.x)+floor(tile.y),2.));
   if(e>.34 && grime>.74) base*=vec3(.49,.39,.33);
   float crack=fract((p.x+p.y*.46)*1.62+slab+patch*.12);
   if(slab<.2 && crack<.042) shade*=.5;
 }else if(pattern==2.){
   float wet=hash(vec2(p.x,1.))*.65+hash(vec2(floor(p.x*4.),3.))*.35;
   float strip=wp.y+.09*(grime-.5);
   float leak=smoothstep(3.28-wet*wet*1.52,3.98-wet,wp.y);
   shade*=mix(.24,1.,smoothstep(0.,.59+wet*.45,wp.y));
   shade*=1.-worn*leak;
   if(strip<1.04) base*=vec3(.42,.75,.73);
   if(wp.y>1.13 && wp.y<1.18) base*=vec3(.79,.36,.19);
   if(grime>.70-.15*leak || (strip<.76 && grime>.64))
     base=mix(base,vec3(.235,.142,.085),.84*worn);
   if(grime>.80) shade*=.63;
 }else{
   shade*=.68+.46*patch;
   if(fract(p.x*.44+sin(floor(p.y*8.)*.2)*.04+patch*.05)<.012) shade*=.39;
 }
 if(sheen && wp.z>5.76 && wp.z<22.5){
   vec3 ray=normalize(wp-CAMERA_POSITION_WORLD);
   vec2 ripple=floor(wp.xz*vec2(17.,41.));
   float jitter=hash(ripple)-.5;
   float wetness=smoothstep(.29,.64,.42*hash(floor(p*1.3))+.43*patch+.15*speck);
   float path=(5.6-wp.z)/min(-.01,ray.z);
   vec2 hit=vec2(wp.x+ray.x*path,-ray.y*path);
   hit+=vec2(jitter*.79,(hash(vec2(ripple.y,4.))-.5)*2.1);
   float width=abs(hit.x-1.32);
   float window=(1.-smoothstep(4.9,6.2,width))*smoothstep(.25,1.2,hit.y);
   vec3 glow=vec3(.98,.255,.063)*exp(-abs(hit.y-3.15)*1.46);
   glow+=vec3(.78,.67,.36)*exp(-abs(hit.y-3.52)*3.)*step(.22,fract(hit.x*1.22));
   glow+=vec3(.19,.62,.92)*exp(-abs(hit.y-1.56))*exp(-abs(hit.x-4.9)*1.9);
   float glass=wetness*(rain?.72:.16)*smoothstep(.01,.65,-ray.z);
   EMISSION=glass*(window*glow+vec3(.055,.105,.17));
   shade*=1.-wetness*.44;
 }
 if(pattern==1. && wp.y<.03 && wp.z>-.3){
   float stripe=step(.16,fract((p.x+.36*p.y)*.65));
   float fall=smoothstep(.25,3.98,p.y);
   EMISSION=vec3(.16,.27,.39)*fall*stripe*(.67+.33*patch);
 }
 ALBEDO=base*shade;
 ROUGHNESS=.89;
}
