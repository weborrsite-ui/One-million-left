extends MeshInstance3D

# Ring height, half-width, depth, forward bias. UV landmarks follow the atlas.
const RINGS = [
	[.202,.01,.01,0.],[.168,.109,.114,0.],[.112,.15,.144,0.],
	[.055,.16,.163,0.],[.018,.159,.155,0.],[-.018,.158,.164,0.],
	[-.055,.149,.158,.006],[-.074,.146,.152,.012],[-.115,.137,.142,.023],
	[-.151,.12,.117,.045],[-.184,.079,.077,.075],[-.202,.032,.03,.095]]
const SIDES = 32
static var skull: ArrayMesh
var face_material = ShaderMaterial.new()

func build(width,tint,row,index):
	if skull==null:
		var st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in RINGS.size():
			var ring = RINGS[j]
			for i in SIDES+1:
				var a = TAU*(float(i)/SIDES-.5)
				var nose = [0.,0.,0.,.002,.016,.03,.046,.017,0.,0.,0.,0.][j]*exp(-a*a*20.)
				var x = ring[1]*sin(a)
				st.set_uv(Vector2(.5+sin(a)*.56,(.108-ring[0])/.305))
				st.set_color(Color(1.,1.,1.,maxf(0.,cos(a))))
				st.add_vertex(Vector3(x,ring[0],-ring[2]*cos(a)-ring[3]-nose))
				if i and j:
					var v = j*(SIDES+1)+i
					for k in [v-SIDES-2,v-1,v,v-SIDES-2,v,v-SIDES-1]: st.add_index(k)
		st.generate_normals()
		skull = st.commit()
	mesh = skull
	scale.x = width/.32
	face_material.shader = preload("res://world/portrait.gdshader")
	face_material.set_shader_parameter("atlas",preload("res://assets/portraits.png"))
	face_material.set_shader_parameter("tile",Vector2(index,row))
	face_material.set_shader_parameter("tone",Color(tint))
	material_override = face_material
