extends "res://systems/fabrication.gd"

var wheel: Node3D
var gauge: Label3D
var pointer: Node3D
var hiss: AudioStreamPlayer3D

func install(room, focus, sound) -> void:
	var bracket := node(room,Vector3(-1.45,.6,-2.29))
	block(bracket,Vector3(0,0,-.026),Vector3(.64,.49,.087),RUBBER)
	for side in [-1,1]:
		var pipe := node(bracket,Vector3(.233*side,-.242,.043))
		barrel(pipe,Vector3.ZERO,.041,.58,STEEL)
		for i in 3:
			barrel(pipe,Vector3.UP*(.148-i*.212),.059,.041,PAINT)
	barrel(bracket,Vector3(0,-.032,.06),.113,.398,STEEL).rotation.z = PI/2
	barrel(bracket,Vector3(0,-.032,.154),.055,.124,RUBBER).rotation.x = PI/2
	wheel = node(bracket,Vector3(0,-.032,.214))
	var rim := TorusMesh.new()
	rim.inner_radius = .14
	rim.outer_radius = .176
	mesh(wheel,Vector3.ZERO,rim,PAINT).rotation.x = PI/2
	for i in 3:
		var spoke := node(wheel,Vector3.ZERO)
		spoke.rotation.z = i*TAU/3
		barrel(spoke,Vector3.UP*.078,.013,.16,STEEL)
	barrel(wheel,Vector3.ZERO,.037,.043,IVORY).rotation.x = PI/2
	barrel(wheel,Vector3(0,.158,.042),.024,.102,RUBBER).rotation.x = PI/2
	pointer = block(wheel,Vector3(0,.158,.095),Vector3(.025,.025,.007),LED)
	gauge = label(bracket,Vector3(0,.212,.14),"",.00072)
	focus.region(bracket,"valve",Vector3(0,0,.218),Vector3(.55,.48,.148))
	hiss = sound.play_at("breath",bracket.global_position,-14,true,sound.MUTE_AIR_AMBIENCE)
	hiss.pitch_scale = 1.9
	hiss.unit_size = .56

func update(bus, focus, dt: float) -> void:
	var travel: float = 1.0 if bus.sealed else (focus.progress if focus.held=="valve" else 0.0)
	wheel.rotation.z = move_toward(wheel.rotation.z,-TAU*1.75*travel,dt*6)
	hiss.volume_db = -14-50*travel
	gauge.text = "V7    /    "+("SEALED" if bus.sealed else "BYPASS OPEN")
