extends Node3D

const Bus := preload("res://systems/cabin_bus.gd")
const DURATIONS := {"valve":3.6,"probe":2.2,"feed":.65,"fans":.65,"clamp":1.6,"socket":1.2,"release":1.1}
@onready var player = $PlayerSpawn/Player
@onready var aim: RayCast3D = $PlayerSpawn/Player/Camera3D/Aim
@onready var flashlight: SpotLight3D = $PlayerSpawn/Player/Camera3D/Flashlight
@onready var prompt: Label = $HUD/Prompt
@onready var status: Label = $HUD/Status
@onready var log_panel: PanelContainer = $HUD/Log
@onready var junction = $Architecture/FaultedPowerJunction

var gear := preload("res://systems/loadout.gd").new()
var bus := Bus.new()
var focus := preload("res://systems/interactions.gd").new()
var panel := preload("res://rooms/service_panel.gd").new()
var valve := preload("res://rooms/return_valve.gd").new()
var props := preload("res://rooms/cabin_props.gd").new()
var gloves := preload("res://player/flight_gloves.gd").new()
var display := preload("res://rooms/crew_display.gd").new()
var sound := preload("res://rooms/cabin_audio.gd").new()
var diagnosed := false
var locker_open := false
var trip_delay := -1.0
var bridge_preview := false
var command := preload("res://rooms/bridge_controls.gd").new()

func _ready() -> void:
	aim.add_exception(player)
	player.interact_requested.connect(_interact)
	player.flashlight_requested.connect(_equip.bind("lamp"))
	player.gear_requested.connect(_equip)
	player.footfall.connect(func(): sound.play_at("boot",player.global_position,-9))
	add_child(sound)
	junction.get_node("Interval").timeout.connect(func(): sound.play_at("arc",junction.global_position))
	for part in [$Furniture/TerminalDesk/Body,$Furniture/TerminalScreen/Body]:
		focus.bind(part,"terminal")
	focus.bind($Furniture/Locker/Body,"locker")
	focus.bind($Furniture/Storage/Body,"storage")
	focus.bind($Furniture/TableTop/Body,"table")
	for part in [$Furniture/NorthBunk/Base/Body,$Furniture/NorthBunk/Mattress/Body,$Furniture/NorthBunk/Pillow/Body]:
		focus.bind(part,"bunk")
	focus.region($Architecture/ExitDoor,"release",Vector3(.56,.16,-.19),Vector3(.29,.49,.17))
	focus.bind($Architecture/ExitDoor,"door")
	props.install(self,focus)
	valve.install(self,focus,sound)
	panel.install(junction,focus)
	panel.sync(bus)
	gloves.install(player.camera)
	display.install(self)
	command.install(self)
	props.power(self,false,false)
	display.notice("Reactor shutdown   /   Pressure falling      WASD  Move     Mouse or arrows  Look",7)
	sound.announce("wake")

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if command.station != "":
		command.command(event.keycode)
		get_viewport().set_input_as_handled()
	elif command.inside and player.controls_active and not event.get_modifiers_mask():
		if event.keycode==KEY_V:
			command.toggle_motion()
		elif event.keycode==KEY_B:
			command.toggle_graphics()

# Temporary Room 02 shortcut. Remove this handler once the bridge is complete.
func _unhandled_key_input(event: InputEvent) -> void:
	if not OS.has_feature("editor") or not player.controls_active:
		return
	if not (event is InputEventKey and event.pressed and not event.echo
			and event.keycode == KEY_P and not event.is_command_or_control_pressed()
			and not event.alt_pressed and not event.shift_pressed):
		return
	get_viewport().set_input_as_handled()
	focus.cancel()
	display.show("")
	bridge_preview = not bus.released
	player.global_transform = $CommandCenter/EntryMarker.global_transform
	player.velocity = Vector3.ZERO
	player.camera.rotation = Vector3.ZERO
	player.waking = 0.0
	gloves.wake = 0.0
	player.shock = 0.0
	player.reset_physics_interpolation()
	display.notice("DEV    /    02    Command Center")

func _target() -> String:
	var id := focus.target(aim)
	if id in gear.KIT and not locker_open:
		return "locker"
	if id in gear.NAMES and not props.pickups[id].visible:
		return ""
	if id == "socket" and bus.next_control() == "clamp":
		return "clamp"
	return id

func _hint(id: String) -> String:
	if id.begins_with("bridge_"):
		return command.hint(id)
	if id == "":
		return ""
	if gear.NAMES.has(id):
		return "[E] Take "+gear.NAMES[id]
	if display.RECORDS.has(id):
		return "[E] "+{"table":"Read watch log","photo":"Inspect photograph","bunk":"Read Mira’s note","storage":"Inspect service drawers"}[id]
	match id:
		"valve":
			if bus.sealed:
				return "V7 sealed"
			return "Hold [E] Close purge bypass" if bus.equalizing else "V7 purge   /   Run balance test at terminal"
		"terminal": return "[E] Crew diagnostics"
		"locker":
			if locker_open:
				return "Aim at each item" if not gear.kit_complete() else "Locker empty"
			return "[E] Open equipment locker" if diagnosed else "Read terminal for kit access"
		"door","release":
			if bus.released:
				return ""
			if not bus.can_release():
				return "Hatch locked    /    "+display.objective()
			return "Hold [E] Pull release" if id=="release" else "Aim at the orange release"
	if panel.ACTIONS.has(id):
		if bus.link == Bus.Link.DAMAGED:
			return "A1   /   Live fault   •   Check terminal and collect kit"
		if bus.circulating():
			return "A1   /   Supply stable"
		if bus.next_control() != id or not _allowed(id):
			return display.objective()
		return "Hold [E] "+panel.caption(id,bus,gear)
	return ""

func _allowed(id: String) -> bool:
	if id=="valve":
		return bus.equalizing and not bus.sealed
	if id=="release":
		return bus.can_release() and not bus.released
	if id != bus.next_control():
		return false
	if id in ["probe","clamp"]:
		return gear.tool
	return id != "socket" or bus.link != Bus.Link.EMPTY or gear.items.has("fuse")

func _interact() -> void:
	if log_panel.visible:
		if display.mode=="terminal" and bus.circulating():
			bus.equalizing = true
			display.notice(display.objective(),7)
		display.show("")
		return
	var id := _target()
	if id.begins_with("bridge_"):
		get_viewport().set_input_as_handled()
		command.interact(id)
	elif id == "terminal" or display.RECORDS.has(id):
		diagnosed = diagnosed or id=="terminal"
		display.show(id)
	elif id=="locker" and diagnosed and not locker_open:
		locker_open = true
		var shutter: Node3D = $Furniture/Locker/Shutter
		var retract := create_tween().set_parallel(true)
		retract.tween_property(shutter,"scale:y",.08,.55)
		retract.tween_property(shutter,"position:y",.68,.55)
		for item in gear.KIT:
			props.pickups[item].get_parent().show()
		sound.play_at("motor",shutter.global_position)
	elif gear.take(id):
		props.pickups[id].hide()
		display.notice("Collected    /    "+gear.NAMES[id])
		gloves.reach = 1
		sound.play_at("snap",aim.get_collision_point())
		if gear.kit_complete() and bus.link==Bus.Link.DAMAGED and trip_delay<0:
			trip_delay = 3.6
	elif DURATIONS.has(id) and _allowed(id):
		focus.held = id
		if id in ["valve","release"]:
			gear.tool = false

func _equip(id: String) -> void:
	if log_panel.visible:
		return
	var message := gear.use(id)
	if message != "":
		display.notice(message)
	sound.play_at("snap",player.camera.global_position,-12)

func _finish(id: String) -> void:
	if not _allowed(id):
		return
	if id=="valve":
		bus.sealed = true
		sound.play_at("snap",valve.wheel.global_position)
		display.notice("V7 sealed    /    Balancing to 95 kPa")
	elif id=="release":
		bus.released = true
		var slide := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		slide.tween_property($Architecture/ExitDoor/Release,"rotation:x",1.2,.23)
		slide.tween_property($Architecture/ExitDoor,"position:x",1.72,.88).set_trans(Tween.TRANS_SINE)
		sound.play_at("motor",$Architecture/ExitDoor.global_position)
		player.shock = .45
	elif bus.operate(id,gear):
		panel.sync(bus,true)
		sound.play_at("snap",junction.global_position)
		if bus.powered():
			props.power(self,false,true)
		if bus.circulating():
			sound.announce("online")
			player.shock = .6
		display.notice(display.objective())

func _physics_process(dt: float) -> void:
	command.update_location()
	prompt.text = ""
	if not player.controls_active:
		focus.cancel()
		prompt.text = "Click to resume"
		return
	if bus.link == Bus.Link.DAMAGED:
		var dip := sin(gear.elapsed*2.7) + sin(gear.elapsed*7.6)
		$Lighting/Aft.light_energy = .45 if dip>1.65 else .86
	if trip_delay >= 0:
		trip_delay -= dt
		if trip_delay <= 0:
			trip_delay = -1
			bus.link = Bus.Link.BLOWN
			junction._spark()
			player.shock = 1
			props.power(self,true,false)
			sound.announce("trip")
			display.notice("A1 lost    /    [F] Light    [M] Mask    [Tab] Wrist    [T] Driver",9)
	var lit := gear.lit
	var masked := gear.masked
	var charge := gear.charge
	gear.advance(dt)
	# A development jump bypasses the cabin repair and its air supply.
	if not bridge_preview:
		bus.advance(dt,gear.masked)
	if charge >= 15 and gear.charge < 15:
		display.notice("Light below 15%    /    [R] Replace pack")
	if lit and not gear.lit:
		display.notice("Light depleted   /   [R] Replace pack from storage")
	if masked and not gear.masked:
		display.notice("Bottle empty   /   Breathing cabin air")
	player.mobility = clampf((bus.saturation-55)/40,.5,1)
	flashlight.visible = gear.lit
	flashlight.light_energy = gear.beam_energy(player.steady_view)
	var id := "" if log_panel.visible else _target()
	if focus.advance(id,Input.is_action_pressed("interact"),dt,DURATIONS.get(id,1)):
		_finish(id)
	prompt.text = _hint(id)
	if focus.held != "":
		prompt.text += "   %d%%" % (focus.progress*100)
	if bus.released and player.global_position.z>3.25 and not bus.arrived:
		bus.arrived = true
		display.notice("01    /    Transit reached    •    Emergency power stable",12)
	display.update(dt)
	var clearance := aim.global_position.distance_to(aim.get_collision_point()) if aim.is_colliding() else 2.2
	gloves.animate(dt,gear,bus,focus.held!="",player.bob,clearance)
	props.advance(dt)
	valve.update(bus,focus,dt)
	sound.mix(player.camera,bus,gear)
