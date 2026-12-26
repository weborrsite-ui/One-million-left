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
void sky(){
 vec3 d=EYEDIR;
 float y=max(.001,d.y);
 vec3 m=normalize(vec3(.23,.334,-1.));
 float r=distance(d,m);
 vec3 c=mix(vec3(.021,.036,.087),vec3(.24,.395,.47),exp(-y*4.9));
 vec2 stars=SKY_COORDS*vec2(4096.,2048.);
 float a=h(floor(stars*.28));
 c+=step(.992,a)*smoothstep(.085,.35,y)*max(0.,1.-length(fract(stars*.28)-.5)*3.)*(.42+.2*sin(TIME*1.1+a*3928.));
 c+=vec3(.43,.64,.65)*exp(-r*8.6);
 c=mix(c,vec3(.97,.989,.852)-.18*noise2(floor(stars)/9.),1.-smoothstep(.042,.044,r));
 vec2 p=floor(d.xz/(y+.095)*246.)/246.+vec2(TIME*.012,0);
 float n=.47*noise2(p*1.4)+.27*noise2(p*3.1)+.15*noise2(p*7.3)+.08*noise2(p*16.)+.03*noise2(p*38.);
 float v=smoothstep(.43,.75,n);
 vec3 clouds=mix(vec3(.038,.062,.1),vec3(.22,.31,.36),exp(-y*4.));
 clouds+=vec3(.63,.8,.82)*exp(-r*5.)*(1.-v);
 c=mix(c,clouds,.95*v);
 COLOR=mix(vec3(.066,.099,.149),c,smoothstep(-.05,.14,d.y));
}
