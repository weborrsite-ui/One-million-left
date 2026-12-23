shader_type canvas_item;
uniform float grain = .04;
uniform float lines = .06;
uniform float warp = .001;
uniform float trail = 0.;
uniform float light = 1.;
uniform float contrast = 1.;
uniform float feed = 0.;
uniform float vignette = .55;
uniform float panic = 0.;
void fragment(){
 vec2 uv=UV;
 float n=fract(sin(dot(floor(uv*vec2(850.,468.)),vec2(41.123,123.091))+floor(TIME*24.))*43758.5);
 uv.x+=warp*(sin(uv.y*55.+TIME*2.)*0.4+sin(uv.y*5.+TIME)) + panic*.04*sin(uv.y*33.+TIME*22.);
 // Sample the 3D layer on a fixed retro grid. Keep the HUD at native resolution.
 vec2 grid = vec2(384. * TEXTURE_PIXEL_SIZE.y/TEXTURE_PIXEL_SIZE.x,384.);
 grid = min(grid,1./TEXTURE_PIXEL_SIZE);
 uv = (floor(uv*grid)+.5)/grid;
 vec3 c=texture(TEXTURE,uv).rgb;
 c=floor(c*48.+.5)/48.;
 if(trail>0.0001) c=(c*2.+texture(TEXTURE,uv+vec2(trail,0)).rgb+texture(TEXTURE,uv-vec2(trail,0)).rgb)*.25;
 if(feed>0.) c=vec3(.69,1.,.88)*dot(c,vec3(.3,.55,.15))*1.15;
 float v=clamp(1.-vignette*dot(UV-.5,UV-.5)*1.8,.12,1.);
 c=(((c-.4)*contrast+.4)*light*(1.-lines*(.5+.5*cos(FRAGCOORD.y*3.14159))))*v;
 COLOR=vec4(c+(n-.5)*grain,1.);
}
