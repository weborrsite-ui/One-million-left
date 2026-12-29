shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D clouds : repeat_enable, filter_linear;
uniform int samples=36;
uniform float moisture=1.;
void vertex(){
 POSITION=vec4(VERTEX.xy,1.,1.);
}

void fragment(){
 // The isolated scare stage is below the shop, outside the weather volume.
 if(CAMERA_POSITION_WORLD.y < -50.) discard;
 vec2 uv=SCREEN_UV;
 float z=texture(scene_depth,uv).r;
 vec4 view=INV_PROJECTION_MATRIX*vec4(vec3(uv,z)*2.-1.,1.);
 vec3 v=view.xyz/view.w;
 vec3 dir=normalize(mat3(INV_VIEW_MATRIX)*v);
 vec3 eye=CAMERA_POSITION_WORLD;
 vec3 moon=normalize(vec3(.268,.357,-1.));
 float facing=max(0.,dot(dir,moon));
 float reach=min(length(v),54.);
 // Clip the sample interval against the shop. The moon cannot illuminate its interior.
 vec3 inv=1./mix(vec3(.00001),dir,greaterThan(abs(dir),vec3(.00001)));
 vec3 mid=(vec3(1.335,1.8,-2.425)-eye)*inv;
 vec3 halfspan=vec3(5.52,1.84,6.43)*abs(inv);
 vec3 a=mid-halfspan,b=mid+halfspan;
 float enter=max(a.x,max(a.y,a.z)), leave=min(b.x,min(b.y,b.z));
 float start=0.;
 if(leave>max(enter,0.)){
   if(enter<0.) start=leave;
   else reach=min(reach,enter);
 }
 if(dir.y>0.) reach=min(reach,(14.-eye.y)/dir.y);
 if(reach<=start) discard;
 float dt=(reach-start)/float(samples);
 float jitter=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.005837))));
 vec2 wind=vec2(.006,-.003)*TIME;
 float phase=.2+.42*facing*facing+.72*pow(facing,14.);
 float transmit=1.;
 vec3 scatter=vec3(0.);
 for(int i=0;i<samples;i++){
   float t=start+(float(i)+jitter)*dt;
   vec3 p=eye+dir*t;
   float h=max(0.,p.y);
   vec2 drift=p.xz*.052+wind+vec2(.047,-.053)*h;
   float cloud=textureLod(clouds,drift,0.).r;
   float veil=textureLod(clouds,drift*2.7-wind*1.6,0.).r;
   float bank=smoothstep(.22,.78,.69*cloud+.31*veil);
   // Broad drifting banks obscure the road at eye height. The layer thins
   // above the signs and close to the viewer so the player can still navigate.
   float ground=exp(-h*(.48+.38*veil));
   float ceiling=1.45+2.55*cloud+.55*veil;
   float rolling=1.-smoothstep(ceiling-1.45,ceiling+.82,h);
   float near_fade=smoothstep(.35,3.8,t-start);
   float density=(.024*exp(-h*.28)+ground*(.045+.18*bank)
                 +rolling*(.048+.145*bank))*moisture*near_fade;
   // Project a broken cloud field along the moon direction. The shop casts a long shadow.
   vec2 projected=p.xy+p.z*vec2(.268,.357);
   float gap=textureLod(clouds,projected*vec2(.127,.071)+wind*.38,0.).r;
   float shaft=smoothstep(.43,.61,gap);
   float wall=p.z-4.;
   float shadow=step(0.,wall)*(1.-smoothstep(5.42,5.75,abs(p.x+.268*wall-1.335)))*(1.-smoothstep(3.55,3.98,p.y+.357*wall));
   float direct=(.045+.955*shaft)*(1.-shadow);
   vec3 light=vec3(.034,.15,.235)+direct*phase*vec3(.32,.68,.89);
   light+=vec3(.07,.24,.34)*exp(-.086*abs(p.z-16.))*ground;
   float alpha=1.-exp(-density*dt);
   scatter+=transmit*alpha*light;
   transmit*=1.-alpha;
   if(transmit<.006) break;
 }
 ALBEDO=scatter/max(.0001,1.-transmit);
 ALPHA=1.-transmit;
}
