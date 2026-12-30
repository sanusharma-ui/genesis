extends SceneTree

var room
var errors := 0
var capture := false
var delayed := false

func _initialize() -> void:
	delayed = "--delayed" in OS.get_cmdline_user_args()
	capture = "--capture" in OS.get_cmdline_user_args()
	run.call_deferred()

func check(ok: bool, what: String) -> void:
	if not ok:
		errors += 1
		printerr("FAIL  ",what)

func wait_frames(count: int) -> void:
	for i in count:
		await physics_frame

func shot(id: String) -> void:
	if capture:
		RenderingServer.force_draw()
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/genesis-"+id+".png")

func walk_to(pos: Vector3) -> void:
	var player = room.player
	var heading: Vector3 = (pos-player.global_position).slide(Vector3.UP)
	if heading.length() < .065:
		return
	player.global_rotation.y = Vector3.FORWARD.signed_angle_to(heading.normalized(),Vector3.UP)
	key(KEY_W,true)
	for i in 240:
		await physics_frame
		if (pos-player.global_position).slide(Vector3.UP).length() < .065:
			break
	key(KEY_W,false)
	check((pos-player.global_position).slide(Vector3.UP).length()<.08,"walk to %s from %s" % [pos,player.global_position])

func walk_bridge() -> void:
	var bridge: Node3D = room.get_node("CommandCenter")
	await walk_to(Vector3(0, 0, 4.6))
	await walk_to(bridge.get_node("EntryMarker").global_position)
	await shot("bridge-entry")
	# Pass the chair and table on the left, then approach the central pane.
	for point in [Vector3(-1.6,0,3.4), Vector3(-1.6,0,-2.3), Vector3(0,0,-2.3), Vector3(0,0,-4.3)]:
		await walk_to(bridge.to_global(point))
	var player = room.player
	check(player.test_move(player.global_transform, bridge.global_basis * Vector3.FORWARD),
		"viewport blocks forward movement")
	for point in [Vector3(0,0,-2.3), Vector3(1.6,0,-2.3), Vector3(1.6,0,3.4), Vector3(0,0,4.35)]:
		await walk_to(bridge.to_global(point))
	await walk_to(Vector3(0, 0, 4))
	check(player.is_on_floor(), "return to transit on the same deck")

func aim_at(id: String, pos: Vector3) -> void:
	var player = room.player
	var here: Vector3 = player.global_position
	if absf(here.x-pos.x) > 1.2:
		await walk_to(Vector3(here.x,0,.34))
		await walk_to(Vector3(pos.x,0,.34))
	await walk_to(pos)
	await wait_frames(3)
	var body = room.focus.bindings.find_key("socket" if id=="clamp" else id)
	var point: Vector3 = body.global_position
	if id=="terminal":
		point = room.get_node("Furniture/TerminalScreen").global_position
	if id=="bunk":
		point.y = .57
	if id=="table":
		point.x = -.4
	player.global_rotation.y = Vector3.FORWARD.signed_angle_to((point-player.global_position).slide(Vector3.UP).normalized(),Vector3.UP)
	player.camera.look_at(point)
	await wait_frames(3)
	check(room._target()==id,"%s aimed at %s" % [id,room._target()])

func key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code: Key) -> void:
	key(code,true)
	key(code,false)

func press(duration := 0.0) -> void:
	key(KEY_E,true)
	await wait_frames(ceili(duration*60)+2)
	key(KEY_E,false)
	await wait_frames(2)

func run() -> void:
	room = load("res://rooms/room_01_crew_quarters.tscn").instantiate()
	root.add_child(room)
	await wait_frames(32)
	if "--bridge-preview" in OS.get_cmdline_user_args():
		tap(KEY_P)
		await wait_frames(5)
		var entry: Marker3D = room.get_node("CommandCenter/EntryMarker")
		check(room.player.global_position.distance_to(entry.global_position) < .02, "P reaches bridge")
		check(room.player.camera.global_basis.z.dot(entry.global_basis.z) > .99, "face viewport")
		check(room.player.waking == 0 and room.player.is_on_floor(), "awake on bridge deck")
		check(not room.bus.released and not room.bus.arrived, "preserve cabin progress")
		key(KEY_W,true)
		await wait_frames(15)
		key(KEY_W,false)
		check(entry.to_local(room.player.global_position).z < -.4, "walk after jump")
		for source in room.sound.get_children():
			source.stop()
		await wait_frames(10)
		OS.delay_msec(180)
		room.queue_free()
		await create_timer(.35).timeout
		print("Bridge preview failures = ",errors)
		quit(1 if errors else 0)
		return
	await shot("wake")
	await wait_frames(148)
	await shot("wide")
	check(room.player.waking<=.01,"wake")
	check(room.sound.ventilation.playing != room.sound.MUTE_AIR_AMBIENCE,"ventilation mute")
	check(room.valve.hiss.playing != room.sound.MUTE_AIR_AMBIENCE,"valve mute")
	check(room.sound.pa.playing,"PA active")
	check(not room.sound.breathing.playing,"ambient breathing off")
	check(room.props.wreck.rotation.x>.4,"wreck drift")
	var gear = room.gear
	var bus = room.bus
	var desk := Vector3(1.96,.01,-1.19)
	var locker := Vector3(1.76,.01,.54)
	var repair := Vector3(2.1,.01,-1.38)
	var store := Vector3(1.91,.01,1.74)
	await aim_at("locker",locker)
	await press()
	check(not room.locker_open,"locker interlock")
	for id in ["bunk","photo","table","storage"]:
		await aim_at(id,Vector3(-1.61,.01,-1.1) if id=="bunk" else (store if id=="storage" else Vector3(0,.01,-.23)))
		await press()
		check(room.display.mode==id,"record "+id)
		if id=="photo":
			await shot("photo")
		await press()
	await aim_at("terminal",desk)
	await press()
	await wait_frames(10)
	await shot("terminal")
	check(room.diagnosed,"diagnostics")
	await press()
	await aim_at("locker",locker)
	await press()
	await wait_frames(40)
	await shot("locker")
	for id in gear.KIT:
		await aim_at(id,locker)
		await press()
		check(gear.items.has(id),"pickup "+id)
	await wait_frames(224)
	check(bus.link==bus.Link.BLOWN and room.get_node("Lighting/Forward").light_energy==0,"blackout")
	await aim_at("probe",repair)
	await shot("blackout")
	tap(KEY_F)
	tap(KEY_M)
	tap(KEY_TAB)
	await wait_frames(28)
	await shot("wrist")
	check(gear.wrist and gear.masked and room.flashlight.visible,"equipment")
	check(not room.sound.breathing.playing,"mask breathing off")
	room._equip("wrist")
	check(not bus.operate("probe",gear),"tool interlock")
	tap(KEY_T)
	await wait_frames(22)
	await shot("panel")
	if delayed:
		# Exercise a late recovery after both supplies have been exhausted.
		for i in 320:
			gear.advance(1)
			bus.advance(1,gear.masked)
		await wait_frames(3)
		check(not gear.lit and not gear.masked and bus.saturation<90,"depleted recovery")
		check(not room.sound.breathing.playing,"low oxygen breathing off")
	await press(.5)
	check(not bus.tested and room.focus.held=="","cancel")
	check(not bus.operate("socket",gear),"live fuse interlock")
	for id in ["probe","feed","fans","clamp","socket"]:
		await aim_at(id,repair)
		await press(room.DURATIONS[id])
	check(bus.link==bus.Link.EMPTY and room.junction.interval.paused,"extract")
	await wait_frames(24)
	check(not room.panel.cartridge.visible,"removed link mesh")
	check(not bus.operate("socket",gear),"missing cartridge")
	for id in ["cells","fuse"]:
		await aim_at(id,store)
		await press()
	if not delayed:
		gear.charge = 10
		var low := false
		for i in 90:
			await physics_frame
			low = low or room.flashlight.light_energy < .3
		check(low,"flicker")
		gear.charge = .001
	await wait_frames(3)
	check(not gear.lit,"depleted")
	tap(KEY_R)
	check(gear.charge==100 and not gear.items.has("cells"),"new pack")
	room._equip("lamp")
	for id in ["socket","clamp","feed","fans"]:
		await aim_at(id,repair)
		await press(room.DURATIONS[id])
	check(bus.circulating() and not gear.items.has("fuse"),"restored")
	check(room.panel.cartridge.visible and room.get_node("Lighting/Forward").light_energy>1,"power restored")
	check(not bus.can_release(),"pressure interlock")
	await aim_at("terminal",desk)
	await press()
	await press()
	await wait_frames(60)
	check(bus.equalizing and not bus.can_release(),"leak detected")
	await aim_at("valve",Vector3(-1.41,.01,-1.33))
	await shot("valve")
	await press(3.7)
	check(bus.sealed,"purge valve")
	await wait_frames(1850 if delayed else 950)
	check(bus.can_release() and bus.saturation>=95,"balanced")
	await aim_at("release",Vector3(0,.01,1.28))
	await press(1.2)
	await wait_frames(80)
	await shot("hatch")
	check(bus.released,"door released")
	room.player.global_rotation.y = PI
	key(KEY_W,true)
	await wait_frames(60)
	key(KEY_W,false)
	check(bus.arrived,"walk into corridor")
	check(gear.reserve<240,"mask consumption")
	await walk_bridge()
	bus.link = bus.Link.BLOWN
	bus.advance(400,false)
	check(bus.saturation==72 and bus.pressure==59,"hypoxia")
	bus.advance(10,true)
	check(bus.saturation==98,"mask recovery")
	gear.advance(400)
	check(not gear.masked,"bottle exhaustion")
	for source in room.sound.get_children():
		source.stop()
	await wait_frames(10)
	OS.delay_msec(160)
	room.queue_free()
	await create_timer(.35).timeout
	print("Room 01 checks finished. Failures = ",errors)
	quit(1 if errors else 0)
