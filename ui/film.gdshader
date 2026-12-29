shader_type canvas_item;
uniform bool full_precision=false;
uniform float grain = .04;
uniform float lines = .06;
uniform float warp = .001;
uniform float trail = 0.;
uniform float light = 1.;
uniform float contrast = 1.;
uniform float feed = 0.;
uniform float interference = 0.;
uniform float vignette = .55;
uniform float strike = 0.;
uniform float shutter = 0.;
uniform float panic = 0.;
uniform float black = 0.;
uniform float dread = 0.;
uniform float splash = 0.;
uniform float tape = 0.;
void fragment(){
 vec2 uv=UV;
 if(strike>0.){
   vec2 offset=uv-.5;
   uv-=offset*dot(offset,offset)*.32*strike;
 }
 float n=fract(sin(dot(floor(uv*vec2(850.,468.)),vec2(41.123,123.091))+floor(TIME*24.))*43758.5);
 uv.x+=warp*(sin(uv.y*55.+TIME*2.)*0.4+sin(uv.y*5.+TIME)) + panic*.04*sin(uv.y*33.+TIME*22.);
 // Sample the 3D layer on a fixed retro grid. Keep the HUD at native resolution.
 vec2 grid = vec2(504. * TEXTURE_PIXEL_SIZE.y/TEXTURE_PIXEL_SIZE.x,504.);
 grid = min(grid,1./TEXTURE_PIXEL_SIZE);
 if(!full_precision) uv = (floor(uv*grid)+.5)/grid;
 if(panic>0.) {
   float strip=fract(sin(floor(uv.y*34.)+floor(TIME*19.))*3429.279);
   uv.x+=step(.83,strip)*(strip-.91)*.41*panic;
 }
 vec3 c=texture(TEXTURE,uv).rgb;
 if(dread>0.) {
   vec2 axis=uv-.5;
   vec2 spread=axis*panic*.044;
   if(panic>0.) {
     c.r=texture(TEXTURE,uv+spread).r;
     c.b=texture(TEXTURE,uv-spread).b;
   }
   if(strike>0.){
     vec2 streak=axis*strike*.061;
     float rim=smoothstep(.12,.48,length(axis));
     vec3 smear=texture(TEXTURE,uv-streak).rgb+texture(TEXTURE,uv-streak*2.1).rgb;
     c=mix(c,smear*.5,.53*rim*strike);
     c*=1.-.44*rim*strike;
   }
   c*=1.-shutter*smoothstep(.015,.36,abs(axis.y)+.11*abs(axis.x));
   if(tape>0.) {
     c=dot(c,vec3(.24,.56,.20))*vec3(.48,1.22,1.03);
     c*=.81+.19*cos(uv.y*910.);
     c+=.16*(n-.5);
   }
   c+=(n-.5)*dread*.078;
   c*=1.-dread*smoothstep(.081,.53,dot(axis,axis));
 }
 if(splash>0.){
   vec2 cell=floor(uv*vec2(260.,146.))/vec2(260.,146.);
   float rand=fract(sin(floor(cell.x*78.)*12.9898)*43758.5453);
   float len=pow(rand,5.)*(.11+.28*splash);
   float edge=min(cell.x,1.-cell.x);
   float paint=max(1.-smoothstep(.0,.12,edge),1.-smoothstep(len,len+.105,cell.y));
   float drop=step(.73,n*.15+paint*splash);
   c=mix(c,vec3(.39+.17*rand,.028,.049),(.55*paint+.37*drop)*splash);
 }
 if(!full_precision) c=floor(c*48.+.5)/48.;
 if(trail>0.0001) c=(c*2.+texture(TEXTURE,uv+vec2(trail,0)).rgb+texture(TEXTURE,uv-vec2(trail,0)).rgb)*.25;
 if(feed>0.) {
   float grey=dot(c,vec3(.3,.55,.15));
   if(feed>1.5) {
     c=vec3(.45,1.,.52)*sqrt(max(grey,0.))*1.44+vec3(.0,.038,.007);
   } else {
     c=vec3(.69,1.,.88)*grey*1.15;
   }
   c=mix(c,vec3(n),interference);
 }
 float v=clamp(1.-vignette*dot(UV-.5,UV-.5)*1.8,.12,1.);
 c=(((c-.4)*contrast+.4)*light*(1.-lines*(.5+.5*cos(FRAGCOORD.y*3.14159))))*v;
 COLOR=vec4((c+(n-.5)*grain)*(1.-black),1.);
}
