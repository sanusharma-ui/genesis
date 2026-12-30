extends "res://tests/room_01.gd"

var bridge: Node3D

func click_button(caption: String):
	for button in room.command.buttons.get_children():
		if button.text == caption:
			for pressed in [true,false]:
				var event := InputEventMouseButton.new()
				event.position = button.get_global_rect().get_center()
				event.button_index = MOUSE_BUTTON_LEFT
				event.pressed = pressed
				root.push_input(event,true)
				Input.flush_buffered_events()
			return
	check(false,"missing button "+caption)

func visit(id: String, at: Vector3, target: Vector3):
	if "--only-bridge" in OS.get_cmdline_user_args():
		room.player.global_position = bridge.to_global(at)
		room.player.velocity = Vector3.ZERO
	else:
		await walk_to(bridge.to_global(at))
	await wait_frames(3)
	room.player.camera.look_at(bridge.to_global(target))
	await wait_frames(3)
	check(room._target()=="bridge_"+id,id+" raycast: "+room._target())
	tap(KEY_E)
	await wait_frames(3)

func leave():
	tap(KEY_E)
	await wait_frames(2)
	check(room.player.is_processing_input() and not room.player.reading_terminal,"exit station")

func run() -> void:
	if "--only-bridge" not in OS.get_cmdline_user_args():
		await super.run()
		return
	# Short graphical runs use a repaired cabin fixture. No in-game bypass.
	room = load("res://rooms/room_01_crew_quarters.tscn").instantiate()
	root.add_child(room)
	bridge = room.get_node("CommandCenter")
	await wait_frames(10)
	room.bus.link = room.bus.Link.REPLACED
	room.bus.sealed = true
	room.bus.equalizing = true
	room.bus.pressure = room.bus.TRANSIT_KPA
	room.bus.released = true
	room.player.waking = 0
	room.gloves.wake = 0
	room.player.global_position = Vector3(0,0,4)
	await check_bridge()
	await cleanup()

func check_bridge() -> void:
	bridge = room.get_node("CommandCenter")
	var start: Vector3 = room.player.global_position
	tap(KEY_P)
	await wait_frames(3)
	check(room.player.global_position.distance_to(start)<.08,"P cannot bypass progression")
	await walk_to(bridge.get_node("EntryMarker").global_position)
	await wait_frames(6)
	check(room.command.inside and room.bus.powered(),"arrive with A1 emergency feed")
	var state = room.bus.command
	tap(KEY_V)
	check(room.player.steady_view,"reduce motion")
	tap(KEY_V)
	await walk_to(bridge.to_global(Vector3(-1.55,0,3.4)))
	await walk_to(bridge.to_global(Vector3(-1.55,0,1.04)))
	await visit("table",Vector3(0,0,1.04),Vector3(0,.94,0))
	check(room.command.station=="" and not state.scanned,"offline gate")
	await walk_to(bridge.to_global(Vector3(-1.65,0,1.04)))
	await visit("breaker",Vector3(-2.6,0,3.24),Vector3(-2.6,1.3,4.6))
	await walk_to(bridge.to_global(Vector3(-1.65,0,1.04)))
	check(state.online,"restore power")
	await wait_frames(96)
	check(bridge.get_node("Stations/CommandBusPanel")!=null and room.command.bridge.guard.rotation.x>1.7,"guard raised")
	check(room.get_node("CommandCenter").schematic.visible,"startup")
	await visit("table",Vector3(0,0,1.04),Vector3(0,.94,0))
	tap(KEY_ENTER)
	await wait_frames(4)
	check(state.scanned,"scan")
	check(room.command.pending_pass,"defer debris until the panel closes")
	for i in 15:
		tap(KEY_RIGHT)
	tap(KEY_ENTER)
	check(state.allocated==[15,5,8],"reject overload")
	tap(KEY_R)
	for i in 7:
		tap(KEY_RIGHT)
	tap(KEY_DOWN)
	tap(KEY_RIGHT)
	tap(KEY_RIGHT)
	tap(KEY_ENTER)
	check(state.ready(),"37 kW distribution")
	await wait_frames(10)
	await shot("distribution")
	await leave()
	check(not room.command.pending_pass,"scan pass consumed")
	await walk_to(bridge.to_global(Vector3(-1.65,0,1.04)))
	await visit("nav",Vector3(-2,0,-2.24),Vector3(-2,1.25,-3.6))
	tap(KEY_ENTER)
	await leave()
	await visit("flight",Vector3(2,0,-2.24),Vector3(2,1.25,-3.6))
	tap(KEY_ENTER)
	await leave()
	check(state.flight_test and state.navigation_test,"flight and nav")
	await walk_to(bridge.to_global(Vector3(-1.8,0,-2.24)))
	await visit("comms",Vector3(-1.8,0,-.3),Vector3(-3.2,1.3,-.3))
	tap(KEY_ENTER)
	check(not state.transmitted,"no carrier")
	for i in 5:
		tap(KEY_RIGHT)
	tap(KEY_ENTER)
	check(state.transmitted,"distress attempt")
	await leave()
	for x in [-1.8,1.8]:
		await walk_to(bridge.to_global(Vector3(x,0,-1.35)))
	await visit("security",Vector3(1.8,0,-.3),Vector3(3.2,1.3,-.3))
	tap(KEY_ENTER)
	check(not state.evidence,"second record needed")
	tap(KEY_RIGHT)
	tap(KEY_ENTER)
	check(state.evidence,"cached records")
	for i in 2:
		tap(KEY_RIGHT)
		await wait_frames(6)
		check(state.camera_zone()==i and room.command.feed.is_visible_in_tree(),"live interior camera")
		await shot("cam"+str(i+1))
	await leave()
	check(room.command.monitor.render_target_update_mode==SubViewport.UPDATE_DISABLED,"camera sleeps")
	check(room.command.camera_tick.is_stopped(),"surveillance timer sleeps")
	tap(KEY_B)
	check(room.command.monitor.size.x==288,"low graphics")
	tap(KEY_B)
	await walk_to(bridge.to_global(Vector3(1.65,0,3.2)))
	await visit("captain",Vector3(0,0,3.2),Vector3(0,1,2))
	tap(KEY_SPACE)
	check(room.command.radio.stream_paused,"pause log")
	tap(KEY_SPACE)
	check(not room.command.radio.stream_paused,"resume log")
	click_button("Confirm")
	await wait_frames(3)
	check(state.clearance,"engineering clearance")
	tap(KEY_ESCAPE)
	await wait_frames(5)
	check(room.player.is_processing_input() and room.player.controls_active,"escape returns focus")
	await visit("stores",Vector3(2.8,0,2.51),Vector3(2.8,1.35,3.7))
	check(state.spare_taken and room.gear.items.has("cells"),"battery pack")
	await walk_to(bridge.to_global(Vector3(1.65,0,3.2)))
	await walk_to(bridge.get_node("EntryMarker").global_position)
	await walk_to(Vector3(0,0,4))
	check(not room.command.inside,"return to corridor")
	await walk_to(bridge.get_node("EntryMarker").global_position)
	await wait_frames(5)
	check(state.clearance and room.gear.items.has("cells"),"revisit retains state")
	print("Bridge route complete. Failures = ",errors)

func cleanup():
	for source in room.sound.get_children():
		source.stop()
	await wait_frames(10)
	OS.delay_msec(180)
	room.queue_free()
	await create_timer(.4).timeout
	print("Bridge checks finished. Failures = ",errors)
	quit(1 if errors else 0)
