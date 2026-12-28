extends "res://systems/fabrication.gd"

var pickups := {}
var fragments := []
var wreck: Node3D
var terminal: Label3D
var blackout_lights := {}
var photo: Node3D

func install(room, focus) -> void:
	var locker: Node3D = room.get_node("Furniture/Locker")
	locker.get_node("Kit").hide()
	for i in 4:
		var id: String = preload("res://systems/loadout.gd").KIT[i]
		var rack := node(locker,Vector3(-.43,.42-(i/2)*.48,-.2+(i%2)*.40))
		rack.rotation.y = -PI/2
		block(rack,Vector3.ZERO,Vector3(.365,.411,.073),RUBBER)
		block(rack,Vector3(0,-.142,.08),Vector3(.34,.022,.16),STEEL)
		label(rack,Vector3(0,.149,.042),id.to_upper(),.00075)
		pickups[id] = equipment(rack,id)
		pickups[id].position.z = .092
		focus.region(rack,id,Vector3(0,0,.1),Vector3(.365,.4,.17))
		rack.hide()
	var tray_light := OmniLight3D.new()
	room.add_child(tray_light)
	tray_light.position = Vector3(2.27,1.36,1.71)
	tray_light.light_color = Color("ffc380")
	tray_light.light_energy = .19
	tray_light.omni_range = .78
	var drawer := node(room,Vector3(2.69,1.088,1.76))
	drawer.rotation.y = -PI/2
	for i in 2:
		var id := "cells" if i==0 else "fuse"
		var pos := Vector3(-.19+i*.38,.12,0)
		block(drawer,pos,Vector3(.344,.25,.075),RUBBER)
		pickups[id] = equipment(drawer,id)
		pickups[id].position = pos+Vector3.BACK*.07
		label(drawer,pos+Vector3(0,-.096,.045),"DC PACK" if i==0 else "15 A",.00056)
		focus.region(drawer,id,pos+Vector3.BACK*.075,Vector3(.34,.25,.13))
	terminal = label(room,Vector3(3.29,1.45,-1.24),"",.00096)
	terminal.rotation.y = -PI/2
	terminal.modulate = Color("65e5ff")
	photo = node(room,Vector3(.114,.85,-1.31))
	photo.rotation = Vector3(-PI/2,.24,0)
	block(photo,Vector3.ZERO,Vector3(.215,.162,.003),IVORY)
	var print_mesh := QuadMesh.new()
	print_mesh.size = Vector2(.201,.134)
	var print_mat := StandardMaterial3D.new()
	print_mat.albedo_texture = preload("res://rooms/materials/launch.png")
	mesh(photo,Vector3(0,.007,.003),print_mesh,IVORY).material_override = print_mat
	focus.region(photo,"photo",Vector3.ZERO,Vector3(.246,.192,.016))
	var note := node(room,Vector3(-2.39,1.32,-2.094))
	note.rotation = Vector3(.04,1.14,-.11)
	block(note,Vector3.ZERO,Vector3(.168,.224,.006),IVORY)
	block(note,Vector3(0,.104,.005),Vector3(.081,.037,.004),PAINT)
	for i in 6:
		block(note,Vector3(-.012,.061-i*.022,.006),Vector3(.083+.028*sin(i),.004,.002),RUBBER)
	focus.region(note,"bunk",Vector3.ZERO,Vector3(.234,.291,.038))
	var cup := node(room,Vector3(-.11,.844,-.96))
	barrel(cup,Vector3.UP*.064,.049,.128,IVORY)
	barrel(cup,Vector3.UP*.129,.044,.003,"321c16")
	sweep(cup,[Vector3(.04,.104,0),Vector3(.083,.099,0),Vector3(.087,.05,0),Vector3(.04,.035,0)],[.009,.009,.009,.009],STEEL)
	label(cup,Vector3(0,.068,.05),"02",.00069)
	block(drawer,Vector3(0,-.025,-.24),Vector3(.84,.055,.76),STEEL)
	for i in 3:
		var pipe := node(room,Vector3(-1.25-i*.116,2.57,0))
		pipe.rotation.x = PI/2
		barrel(pipe,Vector3.ZERO,.048,5,STEEL if i!=1 else PAINT)
		for j in 6:
			barrel(pipe,Vector3.UP*(j*.9-2.25),.057,.08,RUBBER)
	for i in 2:
		var x := 1.28+i*.09
		sweep(room,[Vector3(x,2.7,-2.4),Vector3(x,2.53,-1.4),Vector3(x+.14,2.28,-.64),Vector3(x+.2,2.4,.14),Vector3(x,2.7,1.13)],[.023,.023,.023,.023,.023],RUBBER)
	# Fractured photovoltaic wing, bus and torn cable harness.
	wreck = node(room,Vector3(.65,2.03,-8.6))
	wreck.rotation = Vector3(.37,-.19,.38)
	var spar := barrel(wreck,Vector3.ZERO,.045,2.64,STEEL)
	spar.rotation.z = PI/2
	var cell := finish("16263c")
	cell.emission_enabled = true
	cell.emission = Color("142337")
	for i in 9:
		var x := -1.16 + i*.25
		for side in [-1,1]:
			if (side==1 and i<2) or (side==-1 and i>5):
				continue
			var tile := node(wreck,Vector3(x,side*.271,0))
			tile.rotation.y = .48 if i==5 and side<0 else .0
			block(tile,Vector3.ZERO,Vector3(.234,.451,.018),"16263c")
			block(tile,Vector3(.119,0,0),Vector3(.009,.466,.025),STEEL)
	for i in 4:
		barrel(wreck,Vector3(.58+i*.098,0,0),.138,.088,PAINT if i==1 else STEEL).rotation.z = PI/2
	sweep(wreck,[Vector3(.73,0,0),Vector3(.79,-.24,.07),Vector3(1.11,-.36,.11),Vector3(1.18,-.65,.08)],[.014,.014,.014,.014],STEEL)
	var rng := RandomNumberGenerator.new()
	rng.seed = 109
	for i in 26:
		var shard := node(room,Vector3(rng.randf_range(-10,10),rng.randf_range(-1,4),rng.randf_range(-15,-5)))
		var size := rng.randf_range(.02,.24)
		var skin := block(shard,Vector3.ZERO,Vector3(size,.024,size*1.8),STEEL)
		skin.material_override = skin.material_override.duplicate()
		skin.material_override.emission_enabled = true
		skin.material_override.emission = Color("263445")
		shard.rotation = Vector3(i,i*.49,i*.85)
		fragments.append(shard)
	for parent in [room.get_node("Lighting"),room.get_node("CabinTrim")]:
		for light in parent.get_children():
			if light is OmniLight3D and light.name != "Corridor":
				blackout_lights[light] = light.light_energy

func power(room, dark: bool, restored: bool) -> void:
	room.get_node("Lighting/Ambient").environment.ambient_light_energy = .033 if dark else .14
	for light in blackout_lights:
		light.light_energy = 0 if dark else blackout_lights[light]
	for id in ["Aft","Forward"]:
		var lamp = room.get_node("Lighting/"+id)
		lamp.light_color = Color("93dfff" if restored else "ff3927")
		lamp.light_energy = 0 if dark else (1.25 if restored else .89)
		var strip = room.get_node("Lighting/"+id+"Strip")
		strip.material_override = finish(LED if restored else ("ff4932" if not dark else RUBBER))
	room.get_node("Lighting/PlanetLight").light_energy = .25 if dark else 1.65
	room.get_node("CabinTrim/lamp").visible = not dark

func advance(dt: float) -> void:
	wreck.position.x = wrapf(wreck.position.x + dt*.038,-10,10)
	wreck.rotate_x(dt*.082)
	wreck.rotate_z(dt*.031)
	for shard in fragments:
		shard.position.x = wrapf(shard.position.x + dt*.125,-10,10)
		shard.rotate_y(dt*.29)
		shard.rotate_x(dt*.14)
