extends "res://systems/fabrication.gd"

const ACTIONS := {
	"probe": "Test continuity at A1", "feed": "Isolate main feed",
	"fans": "Disconnect fan load", "clamp": "Loosen retainer",
	"socket": "Extract blown F3"
}
var switches := {}
var retainer: Node3D
var cartridge: Node3D
var readout: Label3D
var junction: Node3D

func install(panel, focus) -> void:
	junction = panel
	for i in 4:
		var slot := junction.get_node("Fuse%d" % i)
		label(panel,Vector3(slot.position.x,.20,.17),"F%d" % (i+1),.00052)
		if i != 2:
			block(panel,slot.position+Vector3.BACK*.03,Vector3(.041,.032,.007),IVORY)
	junction.get_node("Fuse2").hide()
	cartridge = equipment(panel,"fuse")
	cartridge.position = Vector3(0,.12,.17)
	cartridge.get_child(0).material_override = finish("32211b")
	retainer = block(panel,Vector3(0,.12,.202),Vector3(.083,.018,.014),PAINT)
	barrel(panel,Vector3(-.042,.12,.208),.015,.022,STEEL).rotation.x = PI/2
	focus.region(panel,"socket",Vector3(0,.12,.2),Vector3(.106,.16,.072))
	for id in ["feed","fans"]:
		var x := -.245 if id=="feed" else -.104
		var p := Vector3(x,-.034,.181)
		block(panel,p,Vector3(.108,.129,.061),STEEL)
		block(panel,p+Vector3.BACK*.032,Vector3(.082,.109,.009),RUBBER)
		var lever := node(panel,p+Vector3.BACK*.04)
		switches[id] = lever
		block(lever,Vector3.BACK*.032,Vector3(.026,.018,.07),STEEL)
		barrel(lever,Vector3.BACK*.066,.016,.079,PAINT).rotation.z = PI/2
		label(panel,p+Vector3(0,-.083,.053),id.to_upper(),.00051)
		focus.region(panel,id,p+Vector3.BACK*.062,Vector3(.126,.151,.098))
	for x in [.218,.279]:
		barrel(panel,Vector3(x,.107,.156),.024,.066,STEEL).rotation.x = PI/2
		barrel(panel,Vector3(x,.107,.19),.016,.005,"ff4932" if x<.25 else RUBBER).rotation.x = PI/2
	focus.region(panel,"probe",Vector3(.25,.11,.19),Vector3(.15,.16,.084))
	label(panel,Vector3(.249,.182,.19),"TEST",.00057)
	readout = label(panel,Vector3(0,.301,.14),"",.00086)
	block(panel,Vector3(0,.30,.10),Vector3(.72,.103,.052),RUBBER)
	var pilot := OmniLight3D.new()
	panel.add_child(pilot)
	pilot.position = Vector3(0,.16,.51)
	pilot.light_color = Color("ff572c")
	pilot.light_energy = .25
	pilot.omni_range = .94
	for i in 3:
		var x := -.28+i*.057
		sweep(panel,[Vector3(x,.24,.06),Vector3(x,.42,.06),Vector3(x-.11,.63,.11),Vector3(x-.11,1.2,.11)],[.019,.019,.019,.019],PAINT if i==1 else RUBBER)

func caption(id: String, bus, gear) -> String:
	if not ACTIONS.has(id):
		return ""
	if id in ["probe","clamp"] and not gear.tool:
		return "[T] Equip driver"
	if id == "socket" and bus.link == bus.Link.EMPTY:
		return "Seat 15 A cartridge" if gear.items.has("fuse") else "Find 15 A fuse in storage beside locker"
	if id == "clamp" and not bus.clamped:
		return "Secure retainer"
	if id == "feed" and not bus.feed:
		return "Reset main feed"
	if id == "fans" and not bus.fans:
		return "Start air return"
	return ACTIONS[id]

func sync(bus, animate := false) -> void:
	junction.interval.paused = not bus.feed or bus.powered()
	for id in switches:
		var angle := -.64 if bus.get(id) else .64
		junction.create_tween().tween_property(switches[id],"rotation:x",angle,.2)
	junction.create_tween().tween_property(retainer,"rotation:z",0.0 if bus.clamped else 1.48,.32)
	retainer.position.x = 0 if bus.clamped else -.043
	if bus.link == bus.Link.EMPTY and cartridge.visible:
		var pull := junction.create_tween()
		pull.tween_property(cartridge,"position:z",.37,.32)
		pull.tween_callback(cartridge.hide)
	elif bus.link == bus.Link.REPLACED and not cartridge.visible:
		cartridge.get_child(0).material_override = finish(IVORY)
		cartridge.show()
		junction.create_tween().tween_property(cartridge,"position:z",.17,.32)
	readout.text = "A1    /    ARC FAULT"
	if bus.tested:
		readout.text = "F3   /   OPEN     15 A" if bus.link != bus.Link.REPLACED else "F3   /   CONTINUITY OK"
	if bus.powered():
		readout.text = "A1    /    28 V DC"
	if animate:
		junction.get_node("ArcLight").light_energy = 0
