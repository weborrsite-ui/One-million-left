extends RefCounted

# A continuous brow, orbital sockets, muzzle and swept cheekbones. Split heads
# share the same UV seam, but rotate about separate cheek pivots.
static func mask(parent,index,side=0):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cols = 48 if side==0 else 24
	for row in 33:
		var v = row/32.
		for column in cols+1:
			var u = (column+(24 if side==1 else 0))/48.
			var x = u*2.-1.
			var r = absf(x)
			var orbit = exp(-pow((r-.56)*5.,2.)-pow((v-.395)*9.,2.))
			var bridge = exp(-x*x*15.-pow((v-.73)*4.,2.))
			var brow = exp(-pow((v-.32+.12*r)*10.,2.))
			var z = .345-.198*r*r-.11*pow(1.-v,5.)-.045*orbit+.112*bridge+.034*brow
			var y = .46-.59*v-.108*r*r*(1.-v)+.068*r*r*v
			st.set_uv(Vector2(u,v))
			st.add_vertex(Vector3(x*(.493-.061*v)-.226*side,y,z))
			if column and row:
				var k = row*(cols+1)+column
				for n in [k-cols-2,k-cols-1,k,k-cols-2,k,k-1]: st.add_index(n)
	st.generate_normals()
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://world/nightmare.gdshader")
	mat.set_shader_parameter("atlas",preload("res://assets/nightmares.png"))
	mat.set_shader_parameter("tile",Vector2(index%2,index/2))
	var mesh = MeshInstance3D.new()
	mesh.mesh = st.commit()
	mesh.material_override = mat
	parent.add_child(mesh)
	return mat

# Curved, ridged canines with a tapering enamel tip. One draw per row.
static func teeth(parent,span,count,fang,direction,mat):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in count:
		var s = (i+.5)*2./count-1.
		var canine = i==2 or i==count-3
		var length = fang*(1.72 if canine else .87+.27*sin(i*8.15+direction))*(1. if direction<0 else .81)
		var radius = span/count*(.61 if canine else .49)
		for j in 7:
			var t = j/6.
			var width = radius*(1.-.98*pow(t,1.35))
			var x = s*span*.5-s*length*.25*t*t+.004*sin(i*31.)*t
			var y = s*s*span*.138+direction*(t*length-.032)
			var z = .076-s*s*.065+.053*t-.034*t*t*t
			for k in 11:
				var a = TAU*k/10.
				st.set_uv(Vector2((i+k*.1)/count,t))
				st.add_vertex(Vector3(x+cos(a)*width,y,z+sin(a)*width*.9))
				if j and k:
					var v = i*77+j*11+k
					for idx in [v-12,v-11,v,v-12,v,v-1] if direction<0 else [v-12,v,v-11,v-12,v-1,v]:
						st.add_index(idx)
	st.generate_normals()
	var mesh = MeshInstance3D.new()
	mesh.mesh = st.commit()
	mesh.material_override = mat
	parent.add_child(mesh)

# Connect temples to the moving chin. The inner edge follows the mouth arc,
# the outside tapers into the hairline. UVs sample the same cheek as the brow.
static func cheeks(parent,index,span):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		var base = 0 if side==-1 else 21*9
		for j in 21:
			var t = j/20.
			for i in 9:
				var f = i/8.
				var inner = span*(.49+.049*sin(PI*t)-.096*t*t)
				var x = lerpf(inner,.461-.11*t*t,f)
				var y = .044-.325*t-.103*t*t
				var z = .289-.209*f*f+.037*sin(PI*t)
				st.set_uv(Vector2(.5+side*(.35+.14*f),.714+.235*t))
				st.set_color(Color(1.,1.,1.,t))
				st.add_vertex(Vector3(side*x,y,z))
				if i and j:
					var v = base+j*9+i
					for n in [v-10,v-9,v,v-10,v,v-1] if side==1 else [v-10,v,v-9,v-10,v-1,v]: st.add_index(n)
	st.generate_normals()
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://world/nightmare.gdshader")
	mat.set_shader_parameter("atlas",preload("res://assets/nightmares.png"))
	mat.set_shader_parameter("tile",Vector2(index%2,index/2))
	mat.set_shader_parameter("cheeks",true)
	var node = MeshInstance3D.new()
	node.mesh = st.commit()
	node.material_override = mat
	parent.add_child(node)
	return mat
