@tool
extends Node3D
## Cabin trim uses one MultiMesh per finish. All measurements are in room metres.

const FINISHES := {
	"alloy": Color("#677786"), "plating": Color("#435362"), "seal": Color("#202930"),
	"ceramic": Color("#acada1"), "canvas": Color("#748079"), "amber": Color("#e79b4b"),
	"lamp": Color("#ff9a4e"), "signal": Color("#85e3ed")
}
var batches := {}


func _ready() -> void:
	_pressure_hull()
	_sleeping_bays()
	_service_equipment()
	_cabin_fittings()
	_transit()
	_build_batches(self)
	batches.clear()
	_hatch()
	_build_batches(get_node("../Architecture/ExitDoor"))
	batches.clear()


func _build_batches(parent: Node3D) -> void:
	var grain := FastNoiseLite.new()
	grain.frequency = 0.22
	var brushed_metal := NoiseTexture2D.new()
	brushed_metal.width = 128
	brushed_metal.height = 128
	brushed_metal.generate_mipmaps = true
	brushed_metal.noise = grain
	brushed_metal.seamless = true
	brushed_metal.as_normal_map = true
	for finish in batches:
		var surface := StandardMaterial3D.new()
		surface.albedo_color = FINISHES[finish]
		surface.roughness = 0.58 if finish in ["alloy", "plating"] else 0.84
		surface.metallic = 0.38 if finish in ["alloy", "plating"] else 0.0
		if finish in ["plating", "alloy"]:
			surface.normal_enabled = true
			surface.normal_texture = brushed_metal
			surface.normal_scale = 0.043
			surface.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			surface.albedo_texture = preload("res://rooms/materials/hull_finish.png")
			surface.roughness_texture = preload("res://rooms/materials/hull_roughness.png")
			surface.uv1_triplanar = true
			surface.uv1_world_triplanar = true
			surface.uv1_scale = Vector3(0.8, 0.8, 0.8)
		if finish in ["lamp", "signal"]:
			surface.emission_enabled = true
			surface.emission = FINISHES[finish]
		var unit := BoxMesh.new()
		unit.size = Vector3.ONE
		unit.material = surface
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = unit
		batch.instance_count = batches[finish].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i, batches[finish][i])
		var part := MultiMeshInstance3D.new()
		part.name = finish
		part.multimesh = batch
		parent.add_child(part)


func plate(center: Vector3, size: Vector3, finish: String, roll := 0.0) -> void:
	if not batches.has(finish):
		batches[finish] = []
	var basis := Basis(Vector3.BACK, roll).scaled_local(size)
	batches[finish].append(Transform3D(basis, center))


func stencil(caption: String, center: Vector3, yaw: float, scale_m: float) -> void:
	var ink := Label3D.new()
	ink.text = caption
	ink.position = center
	ink.rotation.y = yaw
	ink.font_size = 56
	ink.pixel_size = scale_m
	ink.modulate = Color("#cbd7d0")
	ink.outline_size = 1
	add_child(ink)


func _pressure_hull() -> void:
	# Parallel service rails and transverse frames tie the walls into the roof.
	for z in [-2.29, -1.15, 0.0, 1.15, 2.29]:
		plate(Vector3(0, 2.74, z), Vector3(6.35, 0.12, 0.14), "plating")
		for side in [-1, 1]:
			plate(Vector3(side*3.23, 2.52, z), Vector3(0.15, 0.66, 0.18), "alloy", -side*0.77)
			plate(Vector3(side*3.46, 1.13, z), Vector3(0.08, 2.24, 0.16), "plating")
	for x in [-1.93, -1.77, 1.77, 1.93]:
		plate(Vector3(x, 2.66, 0), Vector3(0.065, 0.07, 4.96), "alloy")
	for side in [-1, 1]:
		for z in [-1.72, -0.57, 0.57, 1.72]:
			plate(Vector3(side*3.475, 1.43, z), Vector3(0.045, 2.35, 1.02), "plating")
			plate(Vector3(side*2.45, 2.77, z), Vector3(0.78, 0.05, 0.94), "seal")
			for slot in 6:
				plate(Vector3(side*2.45, 2.735, z-0.36+slot*0.14), Vector3(0.66, 0.04, 0.045), "alloy")
		for j in 6:
			plate(Vector3(side*(1.96+0.245*j), 1.56, -2.47), Vector3(0.18, 1.93, 0.055), "plating")
		plate(Vector3(side*0.88, 1.1, 2.45), Vector3(0.14, 2.2, 0.15), "alloy")
		for i in 4:
			plate(Vector3(side*0.88, 0.31+i*0.20, 2.36), Vector3(0.08, 0.10, 0.025), "amber", -0.45)
	for side in [-1, 1]:
		plate(Vector3(side*2.57,2.16,-2.39), Vector3(0.58,0.18,0.11), "seal")
		plate(Vector3(side*2.57,2.16,-2.326), Vector3(0.46,0.048,0.025), "lamp")
		var sconce := OmniLight3D.new()
		sconce.position = Vector3(side*2.57,2.04,-2.15)
		sconce.light_color = Color("#ff9d55")
		sconce.light_energy = 0.62
		sconce.omni_range = 1.95
		add_child(sconce)
	plate(Vector3(0, 2.32, 2.45), Vector3(1.92, 0.18, 0.16), "seal")
	stencil("A-01    /    TRANSIT", Vector3(0, 2.32, 2.35), PI, 0.0019)
	# A removable central service trench with separately framed grate sections.
	for row in 7:
		var z := -2.10 + row*0.70
		plate(Vector3(0, 0.007, z), Vector3(0.95, 0.014, 0.67), "seal")
		for slot in 9:
			plate(Vector3(0, 0.018, z-0.28+slot*0.07), Vector3(0.87, 0.014, 0.029), "plating")
		for side in [-1, 1]:
			plate(Vector3(side*0.48, 0.015, z), Vector3(0.043, 0.02, 0.67), "alloy")
			plate(Vector3(side*1.77, 0.006, z), Vector3(2.48, 0.012, 0.675), "plating")
			plate(Vector3(side*0.59, 0.016, z+0.23), Vector3(0.085, 0.008, 0.11), "amber")


func _sleeping_bays() -> void:
	for z in [-1.15, 1.15]:
		plate(Vector3(-2.96, 1.76, z), Vector3(1.02, 0.13, 2.06), "plating")
		plate(Vector3(-2.45, 1.76, z), Vector3(0.07, 0.19, 2.08), "alloy")
		for end in [-1, 1]:
			plate(Vector3(-2.95, 1.14, z+end*0.99), Vector3(1.0, 1.16, 0.055), "plating")
		plate(Vector3(-2.96, 1.68, z-0.32), Vector3(0.44, 0.025, 0.055), "lamp")
		var reading_light := OmniLight3D.new()
		reading_light.position = Vector3(-2.92, 1.50, z-0.32)
		reading_light.light_color = Color("#ff9c54")
		reading_light.light_energy = 0.36
		reading_light.omni_range = 1.28
		add_child(reading_light)
		stencil("BERTH  /  01" if z > 0 else "BERTH  /  02", Vector3(-2.408,1.76,z), PI/2, 0.0016)


func _service_equipment() -> void:
	stencil("CREW QUARTERS    /    01", Vector3(0, 2.61, -2.48), 0, 0.0028)
	plate(Vector3(2.746,1.79,0.53), Vector3(0.025,0.025,0.65), "lamp")
	plate(Vector3(0.57,2.31,2.35), Vector3(0.14,0.027,0.025), "signal")
	stencil("EMERGENCY  /  01", Vector3(2.73, 1.89, 0.52), -PI/2, 0.00165)
	for j in 5:
		plate(Vector3(2.77, 0.19+j*0.17, 1.76), Vector3(0.032,0.125,0.76), "plating")
		plate(Vector3(2.744, 0.21+j*0.17, 1.76), Vector3(0.032,0.025,0.22), "alloy")
	plate(Vector3(3.315,1.42,-1.24), Vector3(0.016,0.47,0.86), "seal")
	for i in 6:
		plate(Vector3(3.298,1.25,-1.51+i*0.09), Vector3(0.02,0.023,0.068), "signal" if i < 4 else "amber")
	plate(Vector3(2.96,1.025,-1.24), Vector3(0.47,0.05,0.88), "plating")
	for row in 3:
		for key in 8:
			plate(Vector3(2.84+row*0.075,1.06,-1.55+key*0.085), Vector3(0.047,0.023,0.061), "ceramic")
	# Clamped field tablet, service manual and a retaining strap on the mess table.
	plate(Vector3(-0.40,0.86,-1.21), Vector3(0.36,0.045,0.24), "seal")
	plate(Vector3(-0.40,0.885,-1.21), Vector3(0.30,0.008,0.18), "plating")
	plate(Vector3(0.38,0.86,-1.10), Vector3(0.26,0.036,0.33), "ceramic")
	plate(Vector3(0.43,0.883,-1.10), Vector3(0.045,0.012,0.33), "amber")


func _cabin_fittings() -> void:
	# Desk drawers and a recessed equipment grille.
	for row in 2:
		var y := 0.825 - row*0.212
		plate(Vector3(2.63,y,-1.24), Vector3(0.042,0.187,0.98), "plating")
		plate(Vector3(2.60,y,-1.24), Vector3(0.034,0.034,0.29), "alloy")
	for slot in 6:
		plate(Vector3(2.625,0.17+slot*0.05,-1.24), Vector3(0.038,0.024,0.84), "plating")
	plate(Vector3(2.612,0.49,-0.86), Vector3(0.009,0.016,0.085), "signal")
	for side in [-1, 1]:
		plate(Vector3(0,0.394,-1.18+side*0.24), Vector3(0.49,0.52,0.025), "plating")
		for end in [-1, 1]:
			plate(Vector3(side*0.275,0.394,-1.18+end*0.225), Vector3(0.054,0.56,0.055), "alloy")
	# Window sill heat exchanger and recessed guide lights.
	for side in [-1, 1]:
		var x: float = side * 1.21
		plate(Vector3(x,0.41,-2.46), Vector3(1.06,0.62,0.085), "plating")
		plate(Vector3(x,0.44,-2.41), Vector3(0.88,0.32,0.025), "seal")
		for slat in 6:
			plate(Vector3(x,0.31+slat*0.05,-2.39), Vector3(0.82,0.019,0.035), "alloy")
		plate(Vector3(x,0.16,-2.408), Vector3(0.24,0.013,0.025), "signal")
		# Roof fixtures with a black gasket and metal retaining clips.
		var lamp := Vector3(side,2.681,1.30 if side > 0 else -1.25)
		plate(lamp, Vector3(0.98,0.056,0.24), "seal")
		for end in [-1, 1]:
			plate(lamp+Vector3(end*0.415,-0.03,0), Vector3(0.049,0.081,0.21), "alloy")
		# Rear bulkhead access panels.
		for panel in 3:
			x = side * (1.37+panel*0.83)
			plate(Vector3(x,1.34,2.478), Vector3(0.79,2.48,0.06), "seal")
			for y in [0.72,1.96]:
				plate(Vector3(x,y,2.441), Vector3(0.725,1.18,0.045), "plating")
				plate(Vector3(x,y+0.43,2.412), Vector3(0.29,0.049,0.022), "seal")
		# Recessed belt and corner guards around the mess table.
		plate(Vector3(0,0.78,-1.18+side*0.42), Vector3(1.56,0.067,0.015), "seal")
		plate(Vector3(side*0.776,0.78,-1.18), Vector3(0.014,0.065,0.84), "seal")
		for end in [-1, 1]:
			plate(Vector3(side*0.715,0.78,-1.18+end*0.38), Vector3(0.13,0.126,0.115), "alloy")
	plate(Vector3(0,0.704,-1.18), Vector3(1.34,0.045,0.71), "plating")
	plate(Vector3(0,0.065,-1.18), Vector3(0.74,0.095,0.62), "alloy")
	for i in 5:
		var width := 0.08 + 0.023 * (i*3 % 5)
		plate(Vector3(-0.525+width/2,0.89,-1.27+i*0.028), Vector3(width,0.002,0.007), "signal")
	plate(Vector3(-0.31,0.89,-1.21), Vector3(0.058,0.002,0.12), "lamp")
	for i in 4:
		plate(Vector3(0.33,0.88,-1.21+i*0.022), Vector3(0.11,0.006,0.009), "seal")


func _transit() -> void:
	# Continue the cabin deck and ribs to the existing corridor boundary.
	for i in 4:
		var z := 2.92+i*.605
		plate(Vector3(0,.01,z),Vector3(.92,.018,.59),"seal")
		for j in 8:
			plate(Vector3(0,.023,z-.26+j*.074),Vector3(.86,.014,.036),"plating")
		for side in [-1,1]:
			plate(Vector3(side*.76,1.35,z),Vector3(.065,2.7,.086),"plating")
			plate(Vector3(side*.68,2.58,z),Vector3(.09,.57,.09),"alloy", -side*.7)
			plate(Vector3(side*.738,.38,z),Vector3(.049,.034,.34),"signal")
			plate(Vector3(side*.5,.012,z),Vector3(.045,.019,.31),"amber")
	plate(Vector3(0,1.36,5.06),Vector3(1.39,2.56,.066),"seal")
	for side in [-1,1]:
		plate(Vector3(side*.33,1.23,5.01),Vector3(.632,2.19,.061),"plating")
		for j in 4:
			plate(Vector3(side*.35,.32+j*.095,4.97),Vector3(.39,.043,.032),"seal")
	plate(Vector3(0,1.56,4.95),Vector3(1.08,.32,.038),"seal")
	stencil("TRANSIT   /   A",Vector3(0,1.56,4.919),PI,.00197)
	plate(Vector3(0,2.51,4.97),Vector3(.77,.043,.031),"lamp")


func _hatch() -> void:
	# Local to the sliding leaf so the hardware travels with the release.
	plate(Vector3(0,0,-0.097), Vector3(1.48,2.11,0.014), "seal")
	for side in [-1, 1]:
		plate(Vector3(0,side*0.78,-0.112), Vector3(1.31,0.43,0.025), "plating")
		plate(Vector3(side*0.64,0,-0.115), Vector3(0.055,1.04,0.03), "alloy")
		for slot in 4:
			plate(Vector3(side*0.45,-0.89+slot*0.067,-0.129), Vector3(0.29,0.026,0.018), "seal")
	plate(Vector3(-0.08,0,-0.116), Vector3(1.02,1.04,0.041), "plating")
	plate(Vector3(-0.08,0.18,-0.145), Vector3(0.71,0.33,0.022), "seal")
	plate(Vector3(-0.08,0.18,-0.16), Vector3(0.61,0.24,0.018), "alloy")
	plate(Vector3(0.55,0.41,-0.117), Vector3(0.087,0.033,0.028), "lamp")
