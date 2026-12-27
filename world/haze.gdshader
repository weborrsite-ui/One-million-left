shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled;
uniform vec3 tint : source_color;
uniform float strength=.25;
varying vec3 axis;
void vertex(){axis=normalize(MODEL_MATRIX[1].xyz);}
void fragment(){
 float fade=pow(max(0.,dot(NORMAL,VIEW)),1.6);
 float v=clamp(UV.y,0.,1.);
 float facing=abs(dot(axis,normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz)));
 ALBEDO=tint;
 ALPHA=strength*fade*(1.-smoothstep(.74,1.,facing))*pow(1.-v,1.52)*smoothstep(0.,.042,v);
}
