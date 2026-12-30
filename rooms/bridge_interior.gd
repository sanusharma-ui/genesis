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
	kit.bake()

func _deck():
	for i in 10:
		var z := i-4.5
		for x in [-3.15,-1.42,0.0,1.42,3.15]:
			var width := 1.65 if absf(x)>3 else 1.4
			kit.part(Vector3(x,.001,z),Vector3(width,.984,.024),"paint" if i%3 else "steel",.045,FLAT)
			for s in SIDES:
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

func _viewport():
	var pane := ShaderMaterial.new()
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
		_pool(Vector3(s*2.18,2.34,-4.2),Color("87cbff"),1.26,3.9)
		for z in [-1.56,1.24,4.04]:
			_pool(Vector3(s*3.55,2.6,z),Color("ff3a20"),.86,2.42)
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
