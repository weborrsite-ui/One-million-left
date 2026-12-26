extends RefCounted

# Pixel streaks on the coat belong to the same visible head silhouette.
static func paint(kit,body):
	var stains = kit.group(body)
	for i in 9:
		var x = (i-4)*.027
		for j in 3+(i*5)%11:
			var at = Vector3(x+.005*sin(j*2.),1.459-.028*j,-.177)
			kit.box(stains,at,Vector3(.027 if j<3 else .014,.03,.008),"!751720" if (i+j)%3 else "!a12b24")
	kit.batch(stains)
