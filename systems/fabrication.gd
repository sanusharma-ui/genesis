extends RefCounted
## Sweep circular sections along a centre line. Radius can vary per station.
const RUBBER := "202631"
const STEEL := "899399"
const PAINT := "ce6022"
const IVORY := "dfd7bc"
const LED := "63edff"
var finishes := {}

func finish(code: String) -> StandardMaterial3D:
	if not finishes.has(code):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(code)
		mat.metallic = 0.68 if code == STEEL else 0.13
		mat.roughness = 0.38 if code == STEEL else 0.66
		if code in [LED, "ff4932"]:
			mat.emission_enabled = true
			mat.emission = Color(code)
		else:
			mat.uv1_triplanar = true
			mat.uv1_scale = Vector3.ONE * 3
			mat.albedo_texture = preload("res://rooms/materials/hull_finish.png")
			mat.roughness_texture = preload("res://rooms/materials/hull_roughness.png")
		finishes[code] = mat
	return finishes[code]

func node(parent, at: Vector3) -> Node3D:
	var pivot := Node3D.new()
	parent.add_child(pivot)
	pivot.position = at
	return pivot

func mesh(parent, at: Vector3, shape: Mesh, code: String) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = shape
	part.material_override = finish(code)
	parent.add_child(part)
	part.position = at
	return part

func block(parent, at: Vector3, size: Vector3, code: String) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = size
	return mesh(parent, at, box, code)

func sweep(parent, points: Array, radii: Array, code: String, sides := 12) -> MeshInstance3D:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var axis := Vector3.RIGHT
	for i in points.size():
		var tangent: Vector3 = (points[mini(i+1,points.size()-1)] - points[maxi(i-1,0)]).normalized()
		if absf(axis.dot(tangent)) > 0.98:
			axis = Vector3.UP if absf(tangent.y) < 0.9 else Vector3.FORWARD
		axis = axis.slide(tangent).normalized()
		for j in sides:
			var normal := axis.rotated(tangent, TAU*j/sides)
			surface.set_normal(normal)
			surface.add_vertex(points[i] + normal * radii[i])
			if i > 0:
				var a := (i-1)*sides+j
				var b := (i-1)*sides+(j+1)%sides
				for index in [a,a+sides,b,b,a+sides,b+sides]:
					surface.add_index(index)
	return mesh(parent, Vector3.ZERO, surface.commit(), code)

func barrel(parent, at: Vector3, radius: float, length: float, code: String) -> MeshInstance3D:
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = length
	cylinder.radial_segments = 20
	cylinder.rings = 0
	return mesh(parent, at, cylinder, code)

func label(parent, at: Vector3, caption: String, pitch: float) -> Label3D:
	var ink := Label3D.new()
	parent.add_child(ink)
	ink.position = at
	ink.pixel_size = pitch
	ink.font_size = 48
	ink.outline_size = 4
	ink.modulate = Color("c8e2e6")
	ink.text = caption
	return ink

func equipment(parent, id: String) -> Node3D:
	var root := node(parent, Vector3.ZERO)
	match id:
		"lamp","driver":
			barrel(root, Vector3.ZERO, .024, .145, RUBBER)
			for i in 6:
				barrel(root, Vector3(0,-.065+i*.012,0), .025, .004, "47494b")
			barrel(root, Vector3(0,.035,0), .025, .024, PAINT)
			if id == "lamp":
				sweep(root,[Vector3.UP*.055,Vector3.UP*.08,Vector3.UP*.109],[.024,.042,.042],STEEL,24)
				barrel(root,Vector3.UP*.105,.044,.014,RUBBER)
				barrel(root,Vector3.UP*.113,.035,.003,LED)
			else:
				barrel(root,Vector3.UP*.12,.009,.10,STEEL)
				barrel(root,Vector3.UP*.10,.014,.065,PAINT)
				block(root, Vector3.UP*.176, Vector3(.013,.02,.005),STEEL)
		"mask":
			var shell := SphereMesh.new()
			shell.radius = .09
			shell.height = .20
			mesh(root,Vector3.ZERO,shell,RUBBER).scale.z = .72
			for side in [-1,1]:
				var port := node(root, Vector3(.064*side,-.03,.043))
				port.rotation = Vector3(PI/2,side*.6,0)
				barrel(port,Vector3.ZERO,.042,.055,PAINT)
				barrel(port,Vector3.UP*.029,.036,.005,STEEL)
				for j in 5:
					block(port,Vector3(0,.033,(j-2)*.009),Vector3(.046,.003,.004),RUBBER)
		"wrist":
			block(root,Vector3.ZERO,Vector3(.123,.09,.046),RUBBER)
			block(root,Vector3.BACK*.024,Vector3(.106,.072,.005),STEEL)
			block(root,Vector3.BACK*.028,Vector3(.10,.065,.005),"0a2734")
			for i in 3:
				block(root,Vector3(-.013+i*.006,.015-i*.014,.031),Vector3(.057+i*.012,.005,.002),LED)
		"cells","fuse":
			for x in ([-.026,.026] if id=="cells" else [0]):
				barrel(root,Vector3(x,0,0),.022,.114,PAINT if id=="cells" else IVORY)
				for sign_y in [-1,1]:
					barrel(root,Vector3(x,.052*sign_y,0),.023,.026,STEEL)
	return root
