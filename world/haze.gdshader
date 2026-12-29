shader_type spatial;
// Back faces provide the exit point even when the eye is inside a beam.
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_front, shadows_disabled, fog_disabled;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 tint : source_color;
uniform float strength=.25;
uniform float radius=1.;
uniform float length_m=3.;
uniform int samples=10;
uniform float circuit=1.;
varying vec3 local_eye;
varying vec3 local_exit;

void vertex(){
 local_eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
 local_exit=VERTEX;
}
void fragment(){
 // Compatibility uses OpenGL clip coordinates and a reversed Z buffer.
 float z=texture(scene_depth,SCREEN_UV).r;
 vec4 scene=INV_PROJECTION_MATRIX*vec4(vec3(SCREEN_UV,z)*2.-1.,1.);
 vec3 delta=local_exit-local_eye;
 float far_t=length(delta);
 vec3 dir=delta/max(.0001,far_t);
 float stop=min(far_t,length(scene.xyz/scene.w));
 float start=max(0.,far_t-length(vec2(length_m,2.*radius)));
 if(stop<=start) discard;
 float stride=(stop-start)/float(samples);
 float jitter=fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(.06711,.005837))));
 float sum=0.;
 for(int i=0;i<samples;i++){
   vec3 p=local_eye+dir*(start+(float(i)+jitter)*stride);
   float v=.5-p.y/length_m;
   float r=mix(.14,radius,clamp(v,0.,1.));
   float radial=dot(p.xz,p.xz)/(r*r);
   float density=pow(max(0.,1.-radial),2.);
   float dust=.88+.12*sin(dot(p,vec3(5.,2.,3.))+TIME*.43);
   sum+=density*dust*smoothstep(0.,.04,v)*(1.-smoothstep(.66,1.,v))/(.33+max(v,0.));
 }
 ALBEDO=tint;
 ALPHA=(1.-exp(-sum*stride*strength*circuit))*exp(-start*.036);
}
