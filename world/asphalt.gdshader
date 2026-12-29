shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
uniform vec3 tint : source_color;
uniform bool sheen=false;
uniform bool rain=true;
uniform float worn = .3;


varying vec3 wp;
void vertex(){ wp = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float hash(vec2 p){vec3 a = fract(p.xyx*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
#include "res://world/rain_trace.gdshaderinc"
float pool_noise(vec2 coord){
 vec2 a=floor(coord), f=smoothstep(vec2(0.),vec2(1.),fract(coord));
 return mix(mix(hash(a),hash(a+vec2(1.,0.)),f.x),mix(hash(a+vec2(0.,1.)),hash(a+1.),f.x),f.y);
}
void fragment(){
 vec2 uv=wp.xz;
 float speck=hash(floor(uv*83.));
 float patch=pool_noise(uv*4.8);
 vec3 base=tint;
 float shade=(.61+.28*patch+.11*speck)*(1.-worn*smoothstep(.43,.88,pool_noise(uv*1.39)));
 if(sheen && rain && wp.y>-.065 && CAMERA_POSITION_WORLD.y>.0){
   // The covered entrance and the entire shop footprint stay dry.
   bool covered=wp.x> -4.5 && wp.x<7.2 && wp.z> -9. && wp.z<5.68;
   if(!covered){
     vec3 incident=normalize(wp-CAMERA_POSITION_WORLD);
     vec2 cell=wp.xz*vec2(54.,107.);
     float ripple=drops(wp.xz*2.3);
     vec2 jitter=vec2(hash(floor(cell)),hash(floor(cell.yx*.64)))-.5;
     float pooling=smoothstep(.26,.65,.25*patch+.07*speck+.46*pool_noise(uv*1.43)+.22*pool_noise(uv*.52));
     vec2 slope=jitter*vec2(.032,.086)*(1.2-.88*pooling)+vec2(.024,.048)*ripple;
     vec3 ray=reflect(incident,normalize(vec3(slope.x,1.,slope.y)));
     ray.y=max(.003,ray.y);
     float fresnel=.27+.73*pow(1.-abs(incident.y),3.);
     float gloss=.36+.64*pooling;
     shade*=.64-.42*gloss;
     EMISSION=bounce(wp,ray)*gloss*fresnel;
   }
 }
 ALBEDO=base*shade;
 ROUGHNESS=.89;
}
