extends RefCounted

const RECORDS := {
	"photo": "LAUNCH DAY    /    Reverse side\n\n‘First watch is yours. Last coffee is mine.’\nMira & Ken    •    Pad 6\n\nSomeone folded the corner over Ken’s face.",
	"table": "NIGHT WATCH    /    Ken   03:16\n\nMira, the lights dip every time the fans start.\nI left a spare 15 A link beside the locker.\nTest A1 first. Kill the feed, then shed the fan load.\nUse the insulated driver on the orange clamp.\n\n03:22    The knocking stopped when I killed the fans.\n03:24    It started again.",
	"bunk": "BERTH 02    /    Mira   03:29\n\nKen took his suit and went looking for that noise.\nHis badge still pings from the other side of the hatch.\nI’m going after him. Keep the cabin sealed until\nthe pressure matches transit.",
	"storage": "FIELD SERVICE    /    A1\n\nTop tray    •    spare lamp pack and 15 A fuse\nF3 protects the emergency converter.\nSecure the new cartridge before resetting the feed.\nReconnect the fans last, then balance at the terminal."
}
var visor := ShaderMaterial.new()
var readout: Label
var mode := ""
var room
var wrist := Label.new()
var print_view := TextureRect.new()
var notice_time := 0.0
var refresh := 0.0
var last_goal := ""

func install(owner) -> void:
	room = owner
	var shade := ColorRect.new()
	visor.shader = preload("res://player/visor.gdshader")
	shade.material = visor
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hud = room.get_node("HUD")
	hud.add_child(shade)
	hud.move_child(shade,0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("06141bf7")
	style.border_color = Color("5ddbe5")
	style.border_width_left = 3
	style.set_content_margin_all(22)
	room.log_panel.add_theme_stylebox_override("panel",style)
	readout = room.log_panel.get_node("Readout")
	readout.modulate = Color("bbecf1")
	room.get_node("HUD").add_child(wrist)
	wrist.position = Vector2(19,79)
	wrist.add_theme_stylebox_override("normal",style)
	wrist.modulate = Color("9ff2ff")
	print_view.texture = preload("res://rooms/materials/launch.png")
	print_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	print_view.custom_minimum_size = Vector2(312,208)
	print_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var row := HBoxContainer.new()
	room.log_panel.add_child(row)
	readout.reparent(row)
	row.add_child(print_view)
	row.add_theme_constant_override("separation",18)

func notice(message: String, seconds := 4.0) -> void:
	room.status.text = message
	notice_time = seconds

func show(id: String) -> void:
	mode = id
	room.log_panel.visible = id != ""
	room.player.reading_terminal = id != ""
	room.get_node("HUD/Reticle").visible = id == ""
	print_view.visible = id == "photo"
	refresh = 0

func objective() -> String:
	if room.command.inside:
		return room.bus.command.objective()
	var bus = room.bus
	if bus.arrived:
		return "Transit reached   /   Reactor remains offline"
	if not room.diagnosed:
		return "Read the blue terminal on the right wall"
	if not room.locker_open:
		return "Open the emergency locker beside the terminal"
	if not room.gear.kit_complete():
		return "Collect all four locker items"
	if bus.link == bus.Link.DAMAGED:
		return "Check your wrist computer   [Tab]"
	if bus.released:
		return "Enter the corridor"
	if bus.circulating():
		if bus.equalizing and not bus.sealed:
			return "Close V7 below the left side of the viewport"
		if bus.can_release():
			return "Pull the orange exit release"
		return "Balancing cabin to 95 kPa" if bus.equalizing else "Balance pressure at the terminal"
	var control: String = bus.next_control()
	return "A1 by viewport   /   "+room.panel.caption(control,bus,room.gear)

func update(dt: float) -> void:
	visor.set_shader_parameter("seal",float(room.gear.masked))
	visor.set_shader_parameter("waking",smoothstep(1.82,2.8,room.player.waking))
	visor.set_shader_parameter("hypoxia",clampf((92-room.bus.saturation)/20,0,1))
	notice_time -= dt
	refresh -= dt
	if refresh > 0:
		return
	refresh = .12
	var bus = room.bus
	var gear = room.gear
	var goal := objective()
	if goal != last_goal:
		last_goal = goal
		if notice_time <= 0 or not gear.items.has("wrist") and room.diagnosed:
			notice(goal,6)
	if notice_time <= 0:
		room.status.text = "" if gear.items.has("wrist") else goal
	var air := "%.1f kPa     O₂  %.1f%%" % [bus.pressure,bus.oxygen]
	if bus.oxygen_shortfall() and mode=="":
		room.status.text = air+"   /   "+bus.warning()
	if mode=="bridge" and room.command.station=="table":
		room.command.update_air()
	var power := "28 V" if bus.powered() else "OFFLINE"
	var hatch := "OPEN" if bus.released else ("READY" if bus.can_release() else "LOCKED")
	room.props.terminal.text = "01    /    UPS     •     "+air+"\nREACTOR   "+("OFF" if bus.command.faults[bus.command.Fault.REACTOR] else "ONLINE")+"     /     A1   "+power+"\n"+bus.warning()
	wrist.visible = gear.wrist and mode == ""
	if wrist.visible:
		var items := PackedStringArray()
		for id in gear.items:
			items.append(gear.NAMES[id])
		wrist.text = "01    /    SURVIVAL     •     "+power+"\n\n"+air+"\nSpO₂  %d%%    Mask  %s   %ds\nLight  %d%%    Hatch  %s\n" % [bus.saturation,"ON" if gear.masked else "OFF",gear.reserve,ceilf(gear.charge),hatch]
		if gear.charge < 15:
			wrist.text += "CELL LOW   /   [R] Replace pack\n"
		wrist.text += bus.warning()+"\n\n"+goal+"\n\n"+"\n".join(items)+"\n\n[Tab] Lower"
		if room.command.inside:
			wrist.text = wrist.text.replace("01    /    SURVIVAL","02    /    COMMAND")
		if not bus.command.follow_up().is_empty():
			wrist.text += "\n"+bus.command.follow_up()
	if mode == "" or mode == "bridge":
		return
	var contents: String = RECORDS.get(mode,"")
	if mode == "terminal":
		contents = "CREW    /    01      •      BACKUP TELEMETRY\n\nReactor shutdown    /    Crew signal lost at 03:31\nLocal bus   "+power+"     •     Hatch   "+hatch+"\n"+air+"    /    "+bus.warning()+"\nTransit   95 kPa    •    Δ %.1f kPa\n\n" % absf(bus.pressure-95)
		contents += "Watch log    /    Arc detected beside viewport.\nService procedure on mess table. Kit access granted.\n\n"+goal
		if bus.equalizing and not bus.sealed:
			contents += "\nV7 purge path open. Close clockwise to resume."
		if bus.circulating() and not bus.equalizing:
			contents += "\n\n[E] Start pressure balance and close"
			readout.text = contents
			return
	readout.text = contents+"\n\n[E] Close"
