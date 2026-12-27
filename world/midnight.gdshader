shader_type sky;
render_mode disable_fog;
float h(vec2 p) {
 vec3 q=fract(p.xyx*vec3(.1031,.11369,.13787));
 q+=dot(q,q.yzx+19.19);
 return fract((q.x+q.y)*q.z);
}
float noise2(vec2 p){
 vec2 a=floor(p), b=fract(p); b=b*b*(3.-2.*b);
 return mix(mix(h(a),h(a+vec2(1,0)),b.x),mix(h(a+vec2(0,1)),h(a+1.),b.x),b.y);
}
float cloud(vec2 p){
 return .48*noise2(p)+.266*noise2(p*2.15+1.4)+.15*noise2(p*4.4)+.074*noise2(p*9.7)+.03*noise2(p*22.);
}
void sky(){
 vec3 d=EYEDIR;
 float y=max(.001,d.y);
 vec3 m=normalize(vec3(.268,.357,-1.));
 float r=distance(d,m);
 vec3 c=mix(vec3(.021,.028,.095),vec3(.132,.31,.43),exp(-y*3.35));
 c+=vec3(.48,.16,.085)*exp(-abs(y-.065)*11.)*smoothstep(-.7,.76,-d.x);
 vec2 grid=SKY_COORDS*vec2(4096.,2048.);
 vec2 cell=grid*.22;
 float star=h(floor(cell));
 c+=step(.985,star)*smoothstep(.05,.4,y)*(1.-smoothstep(.08,.38,length(fract(cell)-.5)))*(.66+.19*sin(TIME*1.1+star*4305.));
 c+=vec3(.38,.66,.81)*exp(-r*7.)+vec3(.31,.37,.45)*exp(-r*26.);
 vec2 luna=floor(vec2(dot(d-m,normalize(cross(m,vec3(0,1,0)))),d.y-m.y)*1800.)/9.;
 float rock=smoothstep(.35,.68,cloud(luna*.41));
 c=mix(c,vec3(1.,.992,.849)-vec3(.15,.128,.09)*rock,1.-smoothstep(.046,.048,r));
 vec2 p=floor(d.xz/(y+.099)*305.)/305.;
 p=p*vec2(1.48,2.4)+vec2(TIME*.017,1.3);
 float f=cloud(p);
 float n=f+.16*(noise2(p*.51+TIME*.002)-.5);
 float cover=smoothstep(.412,.655,n)*smoothstep(.051,.29,r);
 float edge=clamp(.47+5.*(f-cloud(p+vec2(.06,.099))),0.,1.);
 vec3 mist=mix(vec3(.037,.052,.109),vec3(.237,.313,.39),exp(-y*3.6));
 mist+=vec3(.51,.76,.9)*exp(-r*3.9)*(.27+.89*edge)*(1.26-cover);
 c=mix(c,mist,cover);
 c+=vec3(.085,.089,.092)*exp(-abs(r-.118)*66.)*(1.-cover);
 COLOR=mix(vec3(.082,.125,.186),c,smoothstep(-.036,.102,d.y));
}
