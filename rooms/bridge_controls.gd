extends RefCounted

const NAMES := {
	"breaker":"Command bus", "table":"Station diagnostics", "captain":"Captain’s station",
	"nav":"Navigation", "flight":"Flight control", "comms":"Communications",
	"security":"Surveillance", "stores":"Battery cabinet", "window":"Observation glass"
}
var room
var bridge
var state
var station := ""
var feedback := ""
var report_text := ""
var buttons := HBoxContainer.new()
var radio := AudioStreamPlayer.new()
var inside := false
var layout := ""
var pending_pass := false
var reduced_motion := false
var monitor := SubViewport.new()
var camera_tick := Timer.new()
var economy := false
var original_scale := 1.0
var lens := Camera3D.new()
var feed := TextureRect.new()

func install(owner):
	room = owner
	original_scale = room.get_viewport().scaling_3d_scale
	room.tree_exiting.connect(restore_scale)
	bridge = room.get_node("CommandCenter")
	state = room.bus.command
	state.telemetry_changed.connect(sync_telemetry)
	room.add_child(radio)
	monitor.size = Vector2i(448,252)
	monitor.render_target_update_mode = SubViewport.UPDATE_DISABLED
	monitor.gui_disable_input = true
	room.add_child(monitor)
	camera_tick.wait_time = 1.0/15
	camera_tick.timeout.connect(render_camera)
	room.add_child(camera_tick)
	lens.cull_mask = 1
	lens.fov = 78
	monitor.add_child(lens)
	feed.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	feed.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	feed.custom_minimum_size = Vector2(384,216)
	feed.texture = monitor.get_texture()
	room.display.readout.get_parent().add_child(feed)
	feed.hide()
	radio.volume_db = -6
	var targets := {
		"Stations/CommandBusPanel":"breaker", "Stations/DiagnosticTable":"table",
		"Furniture/CaptainChair":"captain", "Furniture/UtilityCabinet":"stores",
		"Stations/NavigationConsole":"nav", "Stations/FlightControlConsole":"flight",
		"Stations/CommunicationsConsole":"comms", "Stations/SurveillanceConsole":"security",
		"Architecture/PanoramicViewport":"window"
	}
	for path in targets:
		for body in bridge.get_node(path).find_children("*","StaticBody3D",true,false):
			room.focus.bind(body,"bridge_"+targets[path])
	room.get_node("HUD").add_child(buttons)
	buttons.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	buttons.grow_horizontal = Control.GROW_DIRECTION_BOTH
	buttons.grow_vertical = Control.GROW_DIRECTION_BEGIN
	buttons.offset_bottom = -32
	buttons.hide()

func sync_telemetry():
	bridge.sync(state)
	if not station.is_empty():
		feedback = "System state changed   /   Verify power distribution"
		refresh()

func update_location():
	var here: bool = room.player.global_position.z >= 5.3
	if here != inside:
		inside = here
		update_scale()
		room.player.steady_view = inside and reduced_motion
		if inside:
			room.display.notice("02   /   "+state.objective()+"     [V] Motion    [B] Graphics",6)
		else:
			room.display.notice(room.display.objective())

func toggle_motion():
	reduced_motion = not reduced_motion
	room.player.steady_view = reduced_motion
	var message := "Reduced motion and flashing   /   "+("ON" if reduced_motion else "OFF")
	if station.is_empty():
		room.display.notice(message)
	else:
		feedback = message
		refresh()

func restore_scale():
	room.get_viewport().scaling_3d_scale = original_scale

func update_scale():
	room.get_viewport().scaling_3d_scale = original_scale*.78 if economy and inside else original_scale

func toggle_graphics():
	economy = not economy
	bridge.get_node("Lighting/TableFill").shadow_enabled = not economy
	update_scale()
	monitor.size = Vector2i(288,162) if economy else Vector2i(448,252)
	camera_tick.wait_time = 1.0/8 if economy else 1.0/15
	var message := "Bridge graphics   /   "+("Low" if economy else "Standard")
	if station.is_empty():
		room.display.notice(message)
	else:
		feedback = message
		refresh()

func hint(id: String) -> String:
	return "[E]   "+NAMES[id.trim_prefix("bridge_")]

func interact(id: String):
	var key := id.trim_prefix("bridge_")
	if not reduced_motion:
		room.gloves.press_control()
	bridge.press_key(key)
	room.sound.play_at("snap",room.aim.get_collision_point(),-10)
	match key:
		"window":
			room.display.notice("Observation glass   /   Pressure seal intact")
		"stores":
			if not state.spare_taken and room.gear.take("cells"):
				state.spare_taken = true
				room.display.notice("Spare battery collected   /   [R] Replace pack")
			else:
				room.display.notice("Cabinet empty" if state.spare_taken else "Spare already equipped")
		"breaker":
			if not state.online:
				if not room.bus.powered():
					room.display.notice("Emergency feed unavailable   /   Restore A1")
					return
				state.online = true
				bridge.sync(state)
				room.sound.play_at("online",bridge.lever.global_position)
			room.display.notice("Command bus online   /   "+state.objective())
		_:
			if not state.online:
				room.display.notice(state.objective())
				return
			station = key
			state.draft = state.allocated.duplicate()
			feedback = ""
			room.focus.cancel()
			room.display.show("bridge")
			room.status.hide()
			if station=="captain" and state.evidence:
				radio.stream = preload("res://rooms/audio/captain.wav")
				radio.play()
			room.player.set_process_input(false)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			refresh()

func render_camera():
	if feed.visible:
		monitor.render_target_update_mode = SubViewport.UPDATE_ONCE

func update_camera():
	var live: bool = station=="security" and state.camera>=2 and state.online
	feed.visible = live
	if not live:
		camera_tick.stop()
		monitor.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	# Only one world camera renders, and only while its feed is open.
	if state.camera_zone()==0:
		lens.look_at_from_position(room.to_global(Vector3(2.9,2.46,2.09)),room.to_global(Vector3(0,1,-.44)))
	else:
		lens.look_at_from_position(bridge.to_global(Vector3(-3.37,2.78,3.84)),bridge.to_global(Vector3(0,1,-.64)))
	render_camera()
	camera_tick.start()

func close():
	radio.stop()
	radio.stream_paused = false
	layout = ""
	room.status.show()
	station = ""
	update_camera()
	for child in buttons.get_children():
		child.queue_free()
	buttons.hide()
	room.display.show("")
	room.player.set_process_input(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	room.display.notice(state.objective())
	if pending_pass:
		pending_pass = false
		room.display.notice("Debris crossing forward glass   /   Distant impact   •   Seal intact",4)
		if not reduced_motion:
			bridge.debris_pass()
		room.sound.play_at("motor",bridge.to_global(Vector3(0,2,-4)),-14)

func update_air():
	var footer := ""
	if station=="table" and state.scanned:
		footer = "     •     "+room.bus.warning()+"     O₂ %.1f%%"%room.bus.oxygen
	room.display.readout.text = report_text+footer

func refresh():
	update_camera()
	report_text = "O R B I T A L    /    02      •      "+NAMES[station].to_upper()
	report_text += "\n\n"+state.report(station)+"\n\n"+feedback+"\n\n[E] Close"
	update_air()
	var requested := station+str(state.scanned)+str(feed.visible)
	if layout==requested:
		return
	layout = requested
	for child in buttons.get_children():
		buttons.remove_child(child)
		child.queue_free()
	if station == "table" and state.scanned:
		add_button("↑",KEY_UP)
		add_button("↓",KEY_DOWN)
		add_button("Sector",KEY_Q)
		add_button("Reset",KEY_R)
	if station in ["security","comms"] or (station=="table" and state.scanned):
		add_button("◀",KEY_LEFT)
		add_button("▶",KEY_RIGHT)
	if station=="captain" and state.evidence:
		add_button("Play / pause",KEY_SPACE)
	if station!="security" or state.camera<2:
		add_button("Confirm",KEY_ENTER)
	add_button("Motion",KEY_V)
	add_button("Close",KEY_ESCAPE)
	buttons.show()

func add_button(caption: String, code: Key):
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(62,38)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(command.bind(code))
	buttons.add_child(button)

func command(code: Key):
	if station.is_empty():
		return
	feedback = ""
	match code:
		KEY_V:
			toggle_motion()
			return
		KEY_B:
			toggle_graphics()
			return
		KEY_SPACE:
			if station=="captain" and state.evidence:
				if radio.playing:
					radio.stream_paused = not radio.stream_paused
				else:
					radio.play()
		KEY_ESCAPE,KEY_E:
			close()
			return
		KEY_UP,KEY_DOWN:
			state.selected = wrapi(state.selected+(1 if code==KEY_DOWN else -1),0,3)
		KEY_LEFT,KEY_RIGHT:
			state.adjust(station,1 if code==KEY_RIGHT else -1)
		KEY_Q:
			state.zone = (state.zone+1)%6
		KEY_R:
			state.draft = state.allocated.duplicate()
		KEY_ENTER,KEY_KP_ENTER:
			if not reduced_motion:
				room.gloves.press_control()
			bridge.press_key(station)
			var first_scan: bool = not state.scanned
			feedback = state.apply(station)
			if station=="comms" and state.ready() and state.channel==6 and not state.linked:
				radio.stream = preload("res://rooms/audio/relay.wav")
				radio.play()
			if first_scan and state.scanned:
				pending_pass = true
		_:
			return
	room.sound.play_at("snap",room.player.camera.global_position,-18)
	bridge.sync(state)
	refresh()
