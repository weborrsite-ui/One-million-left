shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform float surge=0.;
void fragment(){
	vec2 p=(UV-.5)*vec2(2.4,1.9);
	float falloff=exp(-dot(p,p)*3.9);
	float left=exp(-dot(p+vec2(.36,.14),p+vec2(.36,.14))*7.);
	float right=exp(-dot(p-vec2(.31,.09),p-vec2(.31,.09))*10.);
	ALBEDO=vec3(.003,.004,.007)+(vec3(.035,.107,.145)*left+vec3(.155,.019,.012)*right+vec3(.024,.038,.06)*falloff)*(.64+.36*surge);
}
