shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform vec3 tint : source_color;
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
 ALBEDO=base*shade;
 ROUGHNESS=.89;
}
