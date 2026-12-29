shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
uniform vec2 tile;
uniform bool enamel = false;
uniform float surge = 0.;
uniform float sweep = 0.;
uniform bool cheeks=false;
uniform float gape=0.;
void vertex(){
	if(cheeks) VERTEX.y-=gape*COLOR.a;
}
uniform float stain = 0.;
void fragment(){
	vec3 n=normalize(NORMAL);
	if(dot(n,VIEW)<0.) n=-n;
	vec3 key=normalize(vec3(-.69+sweep,.56,.58));
	vec3 rim=normalize(vec3(.81,-.19,-.31));
	float cool=max(dot(n,key),0.);
	float edge=pow(1.-max(0.,dot(n,VIEW)),2.);
	float wet=pow(max(0.,dot(n,normalize(key+VIEW))),36.);
	vec3 skin;
	float sheen;
	float glint=0.;
	if(enamel){
		float streak=sin(UV.x*843.+sin(UV.y*4.))*.035;
		float red=stain*(1.-smoothstep(.07,.38+.22*sin(UV.x*47.),UV.y));
		skin=mix(vec3(.65,.56,.39)+streak,vec3(.21,.015,.009),red);
		skin*=.32+.68*smoothstep(.02,.38,UV.y);
		sheen=.43;
	}else{
		vec2 uv=(tile+clamp(UV,vec2(.004),vec2(.996)))*.5;
		skin=texture(atlas,uv).rgb;
		float value=dot(skin,vec3(.24,.62,.14));
		float side=abs(UV.x-.5)*2.;
		float eye=length((vec2(side,UV.y)-vec2(.56,.39))*vec2(1.,1.7));
		glint=(1.-smoothstep(.009,.027,eye))*(.09+.18*surge);
		skin*=1.-.93*smoothstep(.73,1.,side);
		skin*=smoothstep(.0,.13,UV.y)*(1.-.8*smoothstep(.91,1.,UV.y));
		sheen=.043+.17*value;
		if(cheeks){
			skin*=.47+.21*side;
			sheen=.024;
		}
	}
	vec3 ice=vec3(.70,.89,1.03);
	vec3 rust=vec3(.74,.19,.115);
	vec3 light=vec3(.155,.135,.145)+ice*cool*(1.13+.61*surge)+rust*max(0.,dot(n,rim))*1.65;
	ALBEDO=skin*light+ice*(wet*sheen+glint)+rust*edge*(.13+.2*surge);
}
