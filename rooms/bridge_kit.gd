extends RefCounted
## Build static bridge fittings in local metres, one surface per finish.
const COLORS := {
	"graphite":"171d23", "rubber":"0c1016", "steel":"576574", "titanium":"94a2a9",
	"paint":"384451", "ivory":"b6b3a4", "safety":"ec7827", "leather":"302d2b",
	"glass":"0a202a", "white":"ffdda8", "alarm":"ff321e", "ice":"64ecff", "led":"ffae46"
}
var batches := {}
var finishes := {}
var origin := Transform3D.IDENTITY
var root: Node3D

func _init(parent: Node3D):
	root = parent
	for key in COLORS:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(COLORS[key])
		if key in ["white","alarm","ice","led"]:
			m.emission_enabled = true
			m.emission = m.albedo_color
			m.emission_energy_multiplier = 1.65
		elif key == "glass":
			m.roughness = .19
			m.metallic = .42
		else:
			m.roughness = .82 if key in ["rubber","leather"] else .55
			m.metallic = .04 if key in ["rubber","leather"] else .37
			m.uv1_triplanar = true
			m.uv1_scale = Vector3.ONE * 1.35
			m.albedo_texture = preload("res://rooms/materials/hull_finish.png")
			m.roughness_texture = preload("res://rooms/materials/hull_roughness.png")
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		finishes[key] = m

func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3):
	st.set_normal((c-a).cross(b-a).normalized())
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)

# Extrude a clipped rectangle. A narrower face ring catches edge highlights.
func part(p: Vector3, size: Vector3, finish: String, cut := .012, angles := Vector3.ZERO):
	if not batches.has(finish):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(finishes[finish])
		batches[finish] = surface
	var st: SurfaceTool = batches[finish]
	var t := origin * Transform3D(Basis.from_euler(angles),p)
	var h := size * .5
	var r := minf(cut,minf(h.x,h.y)*.85)
	var bevel := minf(.006,minf(r*.55,h.z*.65))
	var previous := PackedVector3Array()
	for ring in 4:
		var inset := bevel if ring in [0,3] else 0.0
		var z := [-h.z,-h.z+bevel,h.z-bevel,h.z][ring] as float
		var x := h.x-inset
		var y := h.y-inset
		var c := r-inset*.6
		var points := PackedVector3Array()
		for v in [Vector2(-x+c,-y),Vector2(x-c,-y),Vector2(x,-y+c),Vector2(x,y-c),
				Vector2(x-c,y),Vector2(-x+c,y),Vector2(-x,y-c),Vector2(-x,-y+c)]:
			points.append(t * Vector3(v.x,v.y,z))
		for i in 8:
			var j := (i+1)%8
			if ring == 0:
				_triangle(st,t*Vector3(0,0,z),points[i],points[j])
			else:
				_triangle(st,previous[i],points[i],previous[j])
				_triangle(st,previous[j],points[i],points[j])
			if ring == 3:
				_triangle(st,t*Vector3(0,0,z),points[j],points[i])
		previous = points

func label(at: Vector3, caption: String, scale: float, color := "ivory", pitch := 0.0) -> Label3D:
	var l := Label3D.new()
	l.text = caption
	l.pixel_size = scale
	l.font_size = 40
	l.outline_size = 0
	l.modulate = Color(COLORS[color])
	l.shaded = color in ["ivory","steel","safety"]
	l.transform = origin * Transform3D(Basis(Vector3.RIGHT,pitch),at)
	root.add_child(l)
	return l

func bake():
	var mesh := ArrayMesh.new()
	for st in batches.values():
		st.index()
		st.commit(mesh)
	var model := MeshInstance3D.new()
	model.name = "BridgeFittings"
	model.mesh = mesh
	root.add_child(model)
	batches.clear()
