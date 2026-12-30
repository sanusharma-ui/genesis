extends Node3D

const FLAT := Vector3(-PI/2,0,0)
const SIDES: Array[float] = [-1.0,1.0]
var kit

func _ready():
	kit = preload("res://rooms/bridge_kit.gd").new(self)
	_deck()
	_pressure_shell()
	_viewport()
	_lighting()
	_furniture()
	_stations()
	_service_details()
	kit.bake()
	_projector()

func _deck():
	for i in 10:
		var z := i-4.5
		for x in [-3.15,-1.42,0.0,1.42,3.15]:
			var width := 1.65 if absf(x)>3 else 1.4
			kit.part(Vector3(x,.001,z),Vector3(width,.984,.024),"deck",.045,FLAT)
			for s in SIDES:
				var latch := Vector3(x+s*(width*.5-.09),.014,z-.414)
				kit.part(latch,Vector3(.048,.048,.006),"graphite",.023,FLAT)
				kit.part(latch+Vector3.UP*.004,Vector3(.026,.026,.005),"titanium",.01,FLAT)
				kit.part(Vector3(x+s*(width*.5-.09),.015,z+.388),Vector3(.09,.027,.006),"graphite",.008,FLAT)
		for s in SIDES:
			kit.part(Vector3(s*2.22,.006,z),Vector3(.18,.99,.02),"rubber",.02,FLAT)
			for j in 10:
				kit.part(Vector3(s*2.22,.018,z-.425+j*.094),Vector3(.15,.036,.009),"steel",.005,FLAT)
			kit.part(Vector3(s*1.98,.015,z),Vector3(.036,.968,.004),"safety",.003,FLAT)
			kit.part(Vector3(s*1.89,.016,z+.39),Vector3(.08,.023,.004),"ivory",.003,FLAT)
	kit.label(Vector3(0,.021,3.91),"02    /    COMMAND",.004,"ivory",-PI/2)

func _pressure_shell():
	for s in SIDES:
		kit.origin = Transform3D(Basis(Vector3.UP,-s*PI/2),Vector3(s*4,0,0))
		for i in 6:
			var x := s*(i*1.4-2.96)
			kit.part(Vector3(x,1.65,.042),Vector3(1.36,3.22,.12),"graphite",.12)
			for y in [.65,1.92]:
				kit.part(Vector3(x,y,.108),Vector3(1.27,1.17,.052),"steel" if i%2 else "paint",.095)
				for side in SIDES:
					kit.part(Vector3(x+side*.52,y+.44,.14),Vector3(.044,.044,.018),"rubber",.02)
			kit.part(Vector3(x,.32,.15),Vector3(1.23,.42,.12),"graphite",.045)
			for j in 5:
				kit.part(Vector3(x,.2+j*.06,.216),Vector3(1.08,.024,.04),"steel")
			kit.part(Vector3(x,2.77,.12),Vector3(1.34,.43,.23),"paint",.08)
			kit.part(Vector3(x,2.71,.24),Vector3(1.08,.16,.04),"rubber")
			kit.part(Vector3(x,2.71,.268),Vector3(.84,.036,.021),"alarm" if i%2 else "steel")
			var rib := x+s*.69
			kit.part(Vector3(rib,1.48,.16),Vector3(.129,2.96,.28),"graphite",.03)
			kit.part(Vector3(rib,1.51,.304),Vector3(.065,2.88,.032),"steel")
			kit.part(Vector3(rib,3.07,.42),Vector3(.17,1.13,.24),"steel",.02,Vector3(.81,0,0))
			for y in [.51,2.46]:
				kit.part(Vector3(rib,y,.29),Vector3(.158,.19,.088),"safety")
		kit.origin = Transform3D.IDENTITY
		for j in 4:
			kit.part(Vector3(s*(2.9+.13*j),3.23,0),Vector3(.11,.11,9.5),"safety" if j==2 else "graphite",.05)
		for i in 7:
			var z := i*1.4-4.28
			kit.part(Vector3(s*1.76,3.46,z),Vector3(2.04,1.34,.16),"paint",.12,FLAT)
			kit.part(Vector3(s*1.76,3.36,z),Vector3(1.58,.96,.08),"graphite",.08,FLAT)
			kit.part(Vector3(s*1.76,3.31,z),Vector3(1.42,.8,.05),"steel",.065,FLAT)
			kit.part(Vector3(s*1.94,3.23,z+.66),Vector3(3.36,.19,.155),"paint")
			kit.part(Vector3(s*.58,3.29,z),Vector3(.13,.23,1.4),"steel")
			kit.part(Vector3(s*.49,3.18,z),Vector3(.034,.05,1.32),"safety")
	kit.origin = Transform3D(Basis(Vector3.UP,PI),Vector3(0,0,4.8))
	for s in SIDES:
		for i in 3:
			kit.part(Vector3(s*(1.4+i),1.73,.03),Vector3(.975,3.36,.12),"paint",.09)
			kit.part(Vector3(s*(1.4+i),2.85,.12),Vector3(.88,.41,.1),"graphite",.045)
		kit.part(Vector3(s*.89,1.3,.135),Vector3(.24,2.6,.32),"steel")
		kit.part(Vector3(s*.89,1.33,.31),Vector3(.07,2.25,.035),"safety")
	kit.part(Vector3(0,2.83,.18),Vector3(2.26,.57,.28),"graphite",.1)
	kit.label(Vector3(0,2.83,.33),"01   /   CREW QUARTERS",.0028,"white")
	kit.origin = Transform3D.IDENTITY

var pane: ShaderMaterial

func _viewport():
	pane = ShaderMaterial.new()
	pane.shader = preload("res://rooms/orbital_glass.gdshader")
	for bay in $Architecture/PanoramicViewport.get_children():
		var w: float = bay.get_node("Sill").mesh.size.x-.09
		var window := MeshInstance3D.new()
		window.mesh = QuadMesh.new()
		window.mesh.size = Vector2(w+.02,2.16)
		window.material_override = pane
		window.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bay.add_child(window)
		window.position = Vector3(0,1.89,0)
		kit.origin = bay.transform
		for s in SIDES:
			var y := 1.89+s*1.105
			kit.part(Vector3(0,y,.19),Vector3(w,.19,.18),"graphite")
			kit.part(Vector3(0,y+s*.105,.23),Vector3(w,.04,.12),"titanium")
			for sign_x in SIDES:
				kit.part(Vector3(sign_x*(w/2-.19),y-s*.17,.16),Vector3(.14,.58,.23),"steel",.02,Vector3(0,0,-sign_x*s*.8))
			kit.part(Vector3(s*(w/2-.07),1.9,.19),Vector3(.19,3.1,.17),"graphite")
			for h in [.63,3.07]:
				kit.part(Vector3(s*(w/2-.07),h,.29),Vector3(.24,.38,.12),"safety",.04)
			kit.part(Vector3(s*w*.25,.39,.19),Vector3(w*.46,.54,.14),"paint",.07)
			kit.part(Vector3(s*w*.25,.69,.28),Vector3(w*.21,.028,.023),"white")
		if bay.name == "Forward":
			for s in SIDES:
				kit.part(Vector3(s*1.32,1.89,.155),Vector3(.085,2.12,.075),"graphite",.01,Vector3(0,0,s*.19))
	kit.origin = Transform3D.IDENTITY

func _pool(at: Vector3, color: Color, energy: float, reach: float):
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	light.omni_attenuation = .74
	$Lighting.add_child(light)

func _lighting():
	$Lighting/TableFill.light_energy = .86
	$Lighting/TableFill.shadow_enabled = true
	$Lighting/TableFill.shadow_bias = .04
	for i in 7:
		var z := i*1.4-4.28
		kit.part(Vector3(0,3.36,z),Vector3(.94,1.36,.21),"graphite",.075,FLAT)
		if i%2 == 1:
			for j in 10:
				kit.part(Vector3(0,3.23,z-.45+j*.1),Vector3(.72,.054,.07),"steel")
			continue
		kit.part(Vector3(0,3.2,z),Vector3(.58,1.23,.17),"steel",.065,FLAT)
		kit.part(Vector3(0,3.11,z),Vector3(.46,1.12,.08),"rubber",.052,FLAT)
		for s in SIDES:
			kit.part(Vector3(s*.091,3.063,z),Vector3(.149,.97,.032),"white",.04,FLAT)
		for j in 6:
			kit.part(Vector3(0,3.034,z-.47+j*.188),Vector3(.43,.032,.039),"graphite")
		_pool(Vector3(0,2.93,z),Color("ffce91"),1.32,3.8)
	for s in SIDES:
		_pool(Vector3(s*2.18,2.34,-4.2),Color("87cbff"),1.04,3.9)
		for z in [-1.56,1.24,4.04]:
			_pool(Vector3(s*3.55,2.6,z),Color("ff4325"),1.44,2.85)
		_pool(Vector3(s*2.91,.39,-.3),Color("ffbc79"),.56,2.15)

func _furniture():
	for piece in $Furniture/CaptainChair.get_children():
		if piece is MeshInstance3D:
			piece.hide()
	kit.origin = $Furniture/CaptainChair.transform
	for row in [[.05,.81,"graphite"],[.106,.57,"steel"],[.25,.21,"titanium"],[.391,.38,"graphite"]]:
		kit.part(Vector3(0,row[0],0),Vector3(row[1],row[1],.245 if row[0]==.25 else .087),row[2],.34,FLAT)
	kit.part(Vector3(0,.51,0),Vector3(.65,.18,.66),"leather",.077)
	kit.part(Vector3(0,.897,.251),Vector3(.584,.74,.168),"graphite",.102,Vector3(.14,0,0))
	for j in 5:
		kit.part(Vector3(0,.66+j*.119,.118+j*.016),Vector3(.433,.114,.134),"leather",.046)
	kit.part(Vector3(0,1.314,.29),Vector3(.46,.225,.23),"leather",.072)
	kit.part(Vector3(0,.934,.349),Vector3(.378,.434,.071),"paint",.05,Vector3(.14,0,0))
	kit.label(Vector3(0,1.015,.404),"C D R    /    0 1",.00094,"ivory",.14)
	for i in 5:
		kit.part(Vector3(0,.84+i*.022,.39),Vector3(.264,.012,.013),"rubber")
	for s in SIDES:
		kit.part(Vector3(.262*s,.889,.269),Vector3(.083,.68,.185),"steel",.032,Vector3(.14,0,0))
		kit.part(Vector3(.262*s,.889,.37),Vector3(.028,.49,.024),"safety",.01,Vector3(.14,0,0))
		kit.part(Vector3(.332*s,.62,.06),Vector3(.083,.31,.181),"steel")
		kit.part(Vector3(.332*s,.77,-.03),Vector3(.12,.113,.551),"leather",.044)
		kit.part(Vector3(.332*s,.745,.249),Vector3(.091,.04,.013),"led")
	$Furniture/UtilityCabinet.mesh = null
	kit.origin = Transform3D(Basis(Vector3.UP,PI),Vector3(2.8,0,3.7))
	kit.part(Vector3(0,.94,0),Vector3(1,1.88,.5),"graphite",.08)
	for i in 4:
		var y := .255+i*.421
		kit.part(Vector3(0,y,.247),Vector3(.91,.397,.087),"steel",.04)
		kit.part(Vector3(0,y,.296),Vector3(.71,.205,.02),"paint")
		kit.part(Vector3(0,y,.32),Vector3(.32,.047,.049),"safety")
	kit.label(Vector3(0,1.783,.27),"S P A R E S     /     B - 2",.00136)
	kit.origin = Transform3D.IDENTITY

var screens := {}
var breaker: Label3D
var lever := Node3D.new()
var guard := Node3D.new()
var keys := {}
var last_press: Tween
var pressed: Node3D
var schematic := Node3D.new()
var titles := ["NAVIGATION", "FLIGHT CONTROL", "COMMUNICATIONS", "SURVEILLANCE"]

func _moving_part(parent: Node3D, at: Vector3, size: Vector3, finish: String) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = size
	mesh.position = at
	mesh.material_override = kit.finishes[finish]
	parent.add_child(mesh)
	return mesh

func press_key(id: String):
	if not keys.has(id):
		return
	if last_press and last_press.is_valid():
		last_press.kill()
		pressed.position.y = pressed.get_meta("rest")
	pressed = keys[id]
	var rest: float = pressed.get_meta("rest")
	last_press = create_tween()
	last_press.tween_property(pressed,"position:y",rest-.017,.065)
	last_press.tween_property(pressed,"position:y",rest,.135).set_trans(Tween.TRANS_SINE)

func _stations():
	var index := 0
	for station in $Stations.get_children():
		if station is MeshInstance3D:
			station.mesh = null
		for piece in station.get_children():
			if piece is MeshInstance3D:
				piece.hide()
		if not station.name.ends_with("Console"):
			continue
		kit.origin = station.transform
		var button := _moving_part(station,Vector3(0,1.033,.294),Vector3(.094,.041,.056),"ice")
		button.set_meta("rest",button.position.y)
		keys[["nav","flight","comms","security"][index]] = button
		var width := 1.8 if index > 1 else 2.0
		kit.part(Vector3(0,.45,-.11),Vector3(width-.18,.82,.48),"paint",.09)
		kit.part(Vector3(0,.4,.138),Vector3(width-.31,.57,.057),"graphite",.048)
		for s in SIDES:
			var x := s*(width*.5-.152)
			kit.part(Vector3(x,.473,-.036),Vector3(.205,.906,.633),"steel",.046)
			kit.part(Vector3(x,.44,.288),Vector3(.118,.54,.035),"graphite")
			kit.part(Vector3(x,.775,.29),Vector3(.092,.095,.052),"safety")
			kit.part(Vector3(x,.084,0),Vector3(.284,.137,.7),"graphite")
			for i in 8:
				kit.part(Vector3(s*.36,.231+i*.046,.177),Vector3(.41,.019,.023),"steel")
		kit.part(Vector3(0,.915,0),Vector3(width,.128,.744),"steel",.039)
		kit.part(Vector3(0,.885,.379),Vector3(width-.28,.061,.035),"rubber")
		kit.part(Vector3(0,1.267,-.226),Vector3(width-.1,.654,.17),"graphite",.076,Vector3(-.23,0,0))
		for s in SIDES:
			kit.part(Vector3(s*(width*.5-.082),1.297,-.19),Vector3(.067,.51,.181),"safety",.03,Vector3(-.23,0,0))
			kit.part(Vector3(s*.536,1.596,-.25),Vector3(.311,.031,.066),"led")
		for j in 3:
			var x := (j-1)*(width-.31)/3
			kit.part(Vector3(x,1.269,-.136),Vector3((width-.35)/3,.515,.051),"steel",.03,Vector3(-.23,0,0))
			kit.part(Vector3(x,1.273,-.108),Vector3((width-.446)/3,.468,.029),"glass",.02,Vector3(-.23,0,0))
			kit.part(Vector3(x,.993,.141),Vector3((width-.4)/3,.352,.034),"graphite",.035,FLAT)
			for k in 6:
				for row in 3:
					var finish: String = ["paint","steel","steel","rubber","steel","safety"][(row+k+j)%6]
					kit.part(Vector3(x+(k-2.5)*.063,1.023,.045+row*.087),Vector3(.05,.06,.037),finish,.008,FLAT)
				kit.part(Vector3(x+(k-2.5)*.063,1.018,.279),Vector3(.036,.014,.02),"led" if k==0 else "paint",.005,FLAT)
		for s in SIDES:
			kit.part(Vector3(s*(width*.5-.075),1.026,.187),Vector3(.089,.089,.104),"rubber",.042,FLAT)
		kit.label(Vector3(0,.796,.167),titles[index],.0022)
		kit.label(Vector3(0,1.55,-.175),titles[index]+"   /   0"+str(index+1),.00116)
		screens[station.name] = kit.label(Vector3(0,1.277,-.078),"STANDBY",.00128,"led",-.23)
		for s in SIDES:
			var panel := MeshInstance3D.new()
			panel.mesh = QuadMesh.new()
			panel.mesh.size = Vector2((width-.505)/3,.425)
			panel.material_override = ShaderMaterial.new()
			panel.material_override.shader = preload("res://rooms/instrument.gdshader")
			panel.material_override.set_shader_parameter("instrument",1 if s>0 else index/2*2)
			panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			panel.rotation.x = -.23
			panel.position = Vector3(s*(width-.31)/3,1.278,-.086)
			station.add_child(panel)
			panel.visible = false
			meters.append(panel)
		index += 1
	_table()
	kit.origin = Transform3D(Basis(Vector3.UP,PI),$Stations/CommandBusPanel.position)
	kit.part(Vector3.ZERO,Vector3(1.02,1.18,.38),"safety",.089)
	kit.part(Vector3(0,0,.201),Vector3(.914,1.047,.095),"graphite",.065)
	kit.label(Vector3(0,.423,.258),"C B  -  0 2     /     COMMAND",.00158)
	breaker = kit.label(Vector3(0,.265,.26),"BUS OPEN",.00186,"alarm")
	for s in SIDES:
		kit.part(Vector3(.273*s,-.096,.312),Vector3(.08,.52,.16),"steel")
		kit.part(Vector3(.273*s,-.096,.4),Vector3(.025,.388,.029),"rubber")
	add_child(guard)
	guard.position = Vector3(-2.6,1.544,4.127)
	for s in SIDES:
		_moving_part(guard,Vector3(.341*s,-.287,0),Vector3(.042,.586,.045),"steel")
	_moving_part(guard,Vector3(0,-.561,0),Vector3(.699,.055,.057),"safety")
	_moving_part(guard,Vector3(0,-.021,0),Vector3(.764,.041,.053),"graphite")
	add_child(lever)
	lever.transform = kit.origin * Transform3D(Basis.IDENTITY,Vector3(0,-.266,.396))
	var bar := MeshInstance3D.new()
	bar.mesh = BoxMesh.new()
	bar.mesh.size = Vector3(.622,.097,.086)
	bar.material_override = kit.finishes.safety
	lever.add_child(bar)
	kit.origin = Transform3D.IDENTITY

func _table():
	kit.origin = $Stations/DiagnosticTable.transform
	kit.part(Vector3(0,.114,0),Vector3(1.61,.981,.201),"graphite",.155,FLAT)
	kit.part(Vector3(0,.476,0),Vector3(1.413,.826,.657),"steel",.112,FLAT)
	for s in SIDES:
		kit.part(Vector3(0,.452,s*.422),Vector3(.957,.424,.051),"graphite",.034)
		for i in 8:
			kit.part(Vector3(0,.32+i*.043,s*.456),Vector3(.737,.019,.02),"paint")
		for t in SIDES:
			kit.part(Vector3(s*.597,.497,t*.404),Vector3(.064,.554,.066),"safety")
			kit.part(Vector3(s*.63,.866,t*.507),Vector3(.137,.096,.064),"led")
	for layer in [[.797,1.53,.912,.111,"graphite"],[.87,1.65,1.058,.106,"paint"],
			[.943,1.7,1.1,.089,"titanium"],[.988,1.577,.982,.038,"rubber"],[1.007,1.482,.891,.024,"glass"]]:
		kit.part(Vector3(0,layer[0],0),Vector3(layer[1],layer[2],layer[3]),layer[4],.113,FLAT)
	for s in SIDES:
		kit.part(Vector3(s*.802,.999,0),Vector3(.075,.494,.038),"safety",.017,FLAT)
		for j in 6:
			kit.part(Vector3(s*.802,1.027,j*.067-.168),Vector3(.054,.045,.032),"graphite",.01,FLAT)
	kit.label(Vector3(0,1.025,.344),"O R B I T A L    /    DIAGNOSTICS",.00147,"white",-PI/2)
	var activate := _moving_part($Stations/DiagnosticTable,Vector3(.648,1.041,.343),Vector3(.1,.045,.062),"ice")
	activate.set_meta("rest",activate.position.y)
	keys.table = activate
	add_child(schematic)
	schematic.transform = kit.origin
	schematic.visible = false

var meters: Array[MeshInstance3D] = []
var zone_labels: Array[Label3D] = []
var powered := false

func _projector():
	var lines := ImmediateMesh.new()
	var wire := MeshInstance3D.new()
	wire.mesh = lines
	wire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	schematic.add_child(wire)
	var laser := StandardMaterial3D.new()
	laser.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	laser.albedo_color = Color("56e6ff")
	lines.surface_begin(Mesh.PRIMITIVE_LINES,laser)
	for i in 6:
		var center := Vector3(((i%3)-1)*.392,1.165,-.15 if i<3 else .15)
		var number := Label3D.new()
		number.text = "0"+str(i+1)
		number.position = center+Vector3.UP*.105
		number.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		number.pixel_size = .0014
		number.outline_size = 2
		schematic.add_child(number)
		zone_labels.append(number)
		for j in 8:
			var corner := Vector3(.145 if j&1 else -.145,.057 if j&2 else -.057,.09 if j&4 else -.09)
			for axis in 3:
				if j & (1<<axis):
					continue
				lines.surface_add_vertex(center+corner)
				corner[axis] *= -1
				lines.surface_add_vertex(center+corner)
				corner[axis] *= -1
		lines.surface_add_vertex(center)
		lines.surface_add_vertex(Vector3(center.x,center.y,0))
	lines.surface_add_vertex(Vector3(-.56,1.165,0))
	lines.surface_add_vertex(Vector3(.56,1.165,0))
	# Pressure collars around the central spine and docking ports.
	for offset in [-.53,-.5,-.201,-.19,.19,.201,.5,.53]:
		for j in 24:
			for k in [j,j+1]:
				var a: float = TAU*k/24
				lines.surface_add_vertex(Vector3(offset,1.165+.074*sin(a),.074*cos(a)))
	for s in SIDES:
		for j in 9:
			var x := s*(.516+j*.018)
			lines.surface_add_vertex(Vector3(x,1.165,-.19))
			lines.surface_add_vertex(Vector3(x,1.165,.19))
		for j in 5:
			lines.surface_add_vertex(Vector3(s*.516,1.165,j*.095-.19))
			lines.surface_add_vertex(Vector3(s*.66,1.165,j*.095-.19))
	lines.surface_end()
	var glow := OmniLight3D.new()
	glow.position = Vector3(0,1.29,0)
	glow.light_color = Color("43d9ff")
	glow.light_energy = .68
	glow.omni_range = 1.47
	schematic.add_child(glow)

func sync(bus):
	if not bus.online:
		return
	if not powered:
		powered = true
		breaker.text = "BUS CLOSED"
		breaker.modulate = Color("69efff")
		var boot := create_tween()
		boot.tween_property(guard,"rotation:x",1.82,.29).set_trans(Tween.TRANS_SINE)
		boot.tween_property(lever,"position:y",1.449,.26)
		boot.tween_property($Lighting/TableFill,"light_energy",1.46,.35)
		for meter in meters:
			boot.tween_callback(meter.show).set_delay(.055)
		boot.tween_callback(schematic.show)
	if not bus.faults[bus.Fault.REACTOR]:
		$Lighting/TableFill.light_energy = 2.16
	elif bus.scanned:
		$Lighting/TableFill.light_energy = 1.46
	var readings := ["ORBITAL\n"+(bus.trajectory() if bus.navigation_test else "STANDBY"),
		"THRUST\n"+("READY" if bus.thrust_available() else "INHIBIT"),
		"CH 0%d\n%s"%[bus.channel,"LINKED" if bus.linked else ("LINK LOST" if bus.transmitted else "RX")],
		"CAM 0%d\n%s"%[bus.camera_zone()+1,"LIVE" if bus.camera>=2 else "CACHED"]]
	for i in screens.size():
		var screen: Label3D = screens.values()[i]
		var load_index := 2 if i<2 else 1
		var low: bool = i!=3 and bus.supplied(load_index)<bus.MINIMUM[load_index]
		screen.text = "LOW\nPOWER" if low else readings[i]
		screen.modulate = Color("ff9d45" if low else "7bf0ff")
		var level: float = 0.0 if low else float(bus.supplied(load_index))/25.0
		for j in 2:
			meters[i*2+j].material_override.set_shader_parameter("level",level if i!=3 else 0.)
	var failed := [false,false,bus.faults[bus.Fault.REACTOR],bus.faults[bus.Fault.RECYCLER],
		false,bus.faults[bus.Fault.ANTENNA]]
	for i in 6:
		zone_labels[i].modulate = Color("ff9d45") if bus.scanned and failed[i] else Color("80ecff")
		zone_labels[i].font_size = 56 if bus.zone==i else 32

func debris_pass():
	var lamp := create_tween()
	var fill := $Lighting/TableFill
	var energy: float = fill.light_energy
	lamp.tween_property(fill,"light_energy",energy*.68,.21).set_delay(2.25)
	lamp.tween_property(fill,"light_energy",energy,.48)
	var motion := create_tween()
	motion.tween_method(func(x: float): pane.set_shader_parameter("fragment_x",x),-.98,.98,5.2)
	motion.tween_callback(func(): pane.set_shader_parameter("fragment_x",5.0))

func _loom(start: Vector3, end: Vector3, sag: float, finish: String, gauge: float):
	var previous := start
	for i in range(1,17):
		var f := i/16.0
		var point := start.lerp(end,f)+Vector3.DOWN*(4*sag*f*(1-f))
		var span := point-previous
		var rot := Basis.looking_at(span.normalized(),Vector3.UP).get_euler()
		kit.part((point+previous)*.5,Vector3(gauge,gauge,span.length()+.012),finish,gauge*.46,rot)
		previous = point

func _service_details():
	# Suspended instrument harness, well above standing clearance.
	for i in 4:
		_loom(Vector3(1.06+i*.032,3.37,-2.97),Vector3(2.98,3.25,-.63+i*.056),
			.48+i*.082,"safety" if i==1 else "rubber",.022 if i==1 else .036)
	kit.part(Vector3(1.64,3.125,-2.64),Vector3(1.24,.091,.834),"paint",.034,Vector3(.245,0,.036))
	for s in SIDES:
		kit.origin = Transform3D(Basis(Vector3.UP,-s*PI/2),Vector3(s*4,0,0))
		kit.part(Vector3(0,2.178,.312),Vector3(1.98,.468,.12),"graphite",.056)
		for t in SIDES:
			kit.part(Vector3(t*.7,2.52,.325),Vector3(.351,.143,.21),"rubber",.032)
			kit.part(Vector3(t*.7,2.45,.398),Vector3(.268,.027,.09),"white")
			for y in [2.04,2.32]:
				kit.part(Vector3(t*.743,y,.427),Vector3(.042,.042,.022),"titanium",.02)
		kit.part(Vector3(0,2.18,.394),Vector3(1.87,.375,.056),"paint",.04)
		kit.label(Vector3(0,2.18,.432),"C O M M S    /    0 3" if s<0 else "C C T V    /    0 4",.00386)
		for x in [-.83,.83]:
			kit.part(Vector3(x,2.18,.43),Vector3(.043,.209,.022),"led")
		for j in 2:
			var x := s*(2.63 if j==0 else -2.95)
			kit.part(Vector3(x,1.67,.188),Vector3(.74,1.394,.146),"graphite",.049)
			kit.part(Vector3(x,1.721,.264),Vector3(.661,1.137,.041),"steel",.04)
			kit.part(Vector3(x,1.962,.305),Vector3(.53,.49,.047),"rubber",.026)
			for k in 9:
				kit.part(Vector3(x,1.774+k*.046,.331),Vector3(.46,.024,.023),"paint")
			kit.label(Vector3(x,1.547,.294),"O2    /    RETURN",.00137)
			kit.part(Vector3(x,1.319,.321),Vector3(.36,.046,.057),"safety")
			for k in 2:
				_loom(Vector3(x-.23,1.06,.235+k*.034),Vector3(x+.21,1.06,.235+k*.034),.16+.06*k,"rubber",.025)
		# Stowage lamps and short maintenance stencils mark the outer lane.
		for i in 4:
			kit.part(Vector3(s*(i*1.4-2.96),.642,.168),Vector3(.384,.041,.042),"white")
	kit.origin = Transform3D.IDENTITY
	for station in $Stations.get_children():
		if not station.name.ends_with("Console"):
			continue
		kit.origin = station.transform
		for s in SIDES:
			kit.part(Vector3(.71*s,.95,.386),Vector3(.195,.026,.021),"safety")
			kit.part(Vector3(.572*s,1.087,-.028),Vector3(.332,.021,.023),"ice")
			for j in 4:
				kit.part(Vector3(s*(.09+j*.089),.932,.38),Vector3(.042,.017,.006),"titanium",.005)
		match station.name:
			"FlightControlConsole":
				for s in SIDES:
					kit.part(Vector3(s*.58,1.128,.172),Vector3(.055,.235,.069),"rubber",.024,Vector3(.33,0,0))
					kit.part(Vector3(s*.58,1.253,.212),Vector3(.122,.083,.077),"steel",.033)
					kit.part(Vector3(s*.58,1.299,.212),Vector3(.039,.023,.038),"alarm")
			"CommunicationsConsole":
				_loom(Vector3(-.63,.925,.421),Vector3(-.83,1.178,.027),.398,"rubber",.026)
				kit.part(Vector3(-.82,1.289,.024),Vector3(.081,.355,.08),"graphite",.034)
				for y in [1.135,1.442]:
					kit.part(Vector3(-.82,y,.049),Vector3(.122,.115,.132),"rubber",.042)
			"SurveillanceConsole":
				kit.part(Vector3(0,1.622,-.255),Vector3(.218,.12,.167),"steel",.036)
				kit.part(Vector3(0,1.622,-.155),Vector3(.092,.092,.045),"glass",.043)
				kit.part(Vector3(.078,1.622,-.164),Vector3(.015,.015,.025),"alarm")
	kit.origin = Transform3D.IDENTITY
	# Short wear marks cluster along tread paths and near workstation edges.
	var rng := RandomNumberGenerator.new()
	rng.seed = 982
	for i in 108:
		var x := rng.randf_range(1.06,1.91)*(-1 if i%2 else 1)
		kit.part(Vector3(x,.014,rng.randf_range(-3.1,4.55)),Vector3(.004,rng.randf_range(.03,.19),.001),
			"steel" if i%3 else "paint",.001,Vector3(-PI/2,rng.randf_range(-1,1),0))
