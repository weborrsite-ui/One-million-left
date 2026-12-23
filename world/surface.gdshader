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
 float grit=hash(p)+.7*hash(floor(p*4.))+.4*hash(floor(p*1.5));
 float wear=smoothstep(.95,1.8,grit);
 float shade=1.-.1*hash(p)-worn*wear;
 if(pattern==1.){
   vec2 tile=fract(uv*1.5);
   shade*=.64+.36*step(.018,min(tile.x,tile.y));
   shade*=.85+.15*mod(floor(uv.x*1.5)+floor(uv.y*1.5),2.);
 }else if(pattern==2.){
   shade*=mix(.48,1.,smoothstep(0.,1.4,wp.y));
   shade*=1.-worn*.46*hash(vec2(p.x,1.))*smoothstep(1.9,3.8,wp.y);
 }
 ALBEDO=tint*shade;
 ROUGHNESS=.89;
}
