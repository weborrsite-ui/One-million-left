shader_type canvas_item;
void fragment() {
	vec2 p=floor(FRAGCOORD.xy*.68);
	float n=fract(sin(dot(p,vec2(23.71,47.87)))*15289.);
	float scratch=fract(sin(dot(floor(p*vec2(.072,1.)),vec2(9.56,77.13)))*3738.2);
	COLOR.a*=1.-.56*step(.977,n)-.37*step(.986,scratch);
	COLOR.rgb*=.92+.08*n;
}
