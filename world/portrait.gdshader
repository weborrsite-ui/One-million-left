shader_type spatial;
uniform sampler2D atlas : source_color, filter_linear, repeat_disable;
uniform vec2 tile;
uniform vec3 tone : source_color;
uniform float blink;
uniform float speech;
uniform float fear;
uniform float clock;
void fragment(){
	vec2 p=UV;
	vec2 eye=vec2(abs(p.x-.5)-.267,p.y-.268);
	float lid=1.-smoothstep(.7,1.,length(eye*vec2(6.,12.)));
	p.y+=blink*lid*.09;
	p.y+=fear*.029*exp(-abs(eye.y+.09)*18.);
	float lip=1.-smoothstep(.05,.24,abs(p.x-.5));
	float gap=speech*.047*lip;
	float dist=p.y-.825;
	p.y-=clamp(dist,-gap,gap)*(1.-smoothstep(.04,.16,abs(dist)));
	vec2 pixel=(floor(clamp(p,vec2(.01),vec2(.99))*128.)+.5)/128.;
	vec3 portrait=texture(atlas,(tile+pixel)/3.).rgb;
	portrait=mix(portrait,vec3(.022,.005,.006),lip*(1.-smoothstep(gap,gap+.006,abs(dist))));
	float weight=smoothstep(.43,.78,COLOR.a)*smoothstep(-.01,.11,UV.y)*(1.-smoothstep(.86,1.,UV.y));
	vec3 col=mix(tone,portrait,weight);
	float shine=0.;
	for(int i=0;i<5;i++){
		float n=float(i);
		float t=fract(clock*.59+n*.37);
		vec2 d=UV-vec2(.5+(mod(n,2.)*2.-1.)*(.36+.015*n+.012*sin(t*9.+n)),.06+.75*t*t);
		float r=length(d*vec2(1.,.52));
		shine+=smoothstep(0.,.13,t)*(1.-smoothstep(.76,1.,t))*(1.-smoothstep(.007,.019,r));
	}
	shine*=fear*weight*.53;
	ALBEDO=col+shine*vec3(.45,.64,.76);
	EMISSION=col*.10+shine*.34;
	ROUGHNESS=.79-.34*fear;
}
