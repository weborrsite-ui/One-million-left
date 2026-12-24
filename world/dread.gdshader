shader_type spatial;
render_mode unshaded, fog_disabled;
uniform vec4 tint : source_color;
varying vec3 local;
void vertex() { local=VERTEX; }
void fragment() {
	vec3 v = normalize(VIEW);
	vec3 nn = normalize(NORMAL);
	float key = max(dot(nn,normalize(vec3(-.72,.8,.44))),0.);
	float edge = pow(1.-clamp(dot(nn,v),0.,1.),2.);
	float side = max(dot(nn,normalize(vec3(1.,-.08,-.42))),0.);
	vec3 cell = floor(local*64.);
	float grit = fract(sin(dot(cell,vec3(19.77,31.05,29.3)))*37944.173);
	float shade = (.2+.92*key)*(.87+grit*.16);
	ALBEDO = tint.rgb*(vec3(.86,.95,1.)*shade + vec3(.91,.19,.09)*side)
		+ vec3(.18,.35,.37)*edge*key + vec3(.56,.09,.04)*edge*side;
}
