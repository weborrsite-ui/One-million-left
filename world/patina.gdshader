shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
varying vec3 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float flea(vec3 p){
 p=fract(p*vec3(.103,.109,.137));
 p+=dot(p,p.yzx+31.71);
 return fract((p.x+p.y)*p.z);
}
void fragment(){
 vec3 grain=floor(pos*35.);
 float chips=flea(grain);
 float wear=.36*chips+.41*flea(floor(grain*.21))+.23*flea(floor(grain*.06));
 vec3 base=COLOR.rgb;
 if(OUTPUT_IS_SRGB){base=max(1.055*pow(base,vec3(.4166667))-.055,vec3(0.));}
 ALBEDO=base*(1.1-.29*wear-.36*smoothstep(.71,.81,wear));
 ROUGHNESS=.89;
}
