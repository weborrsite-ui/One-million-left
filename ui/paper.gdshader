shader_type canvas_item;
uniform vec4 paper : source_color = vec4(.063,.088,.091,1.);
uniform float edge = .27;
uniform float grit = .036;
float noise(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
void fragment(){
	vec2 px=floor(FRAGCOORD.xy*.65);
	float m=noise(px)-.5;
	float stain=noise(floor(px*.1))*.13+noise(floor(px*.035))*.12;
	float glow=max(0.,1.-length((UV-vec2(.17,.18))*vec2(.68,.87)));
	COLOR=vec4(paper.rgb*(1.-edge*UV.x)+vec3(.037,.053,.058)*glow+(m+stain-.125)*grit,paper.a)*COLOR;
}
