extends "res://systems/fabrication.gd"

var arms := []
var watch: Node3D
var dial: Label3D
var tools := {}
var reach := 0.0
var wake := 2.8
var press_left := 0.0

func press_control():
	press_left = .42

func install(camera) -> void:
	for side in [-1,1]:
		var hand := node(camera,Vector3.ZERO)
		arms.append(hand)
		sweep(hand,[Vector3(.13*side,-.14,.36),Vector3(.08*side,-.073,.18),Vector3(.02*side,-.018,.062),Vector3.ZERO],[.089,.072,.056,.045],"594738",20)
		for j in 4:
			var cuff := barrel(hand,Vector3(.007*side,-.006,.025+j*.009),.059,.009,PAINT if j==2 else RUBBER)
			cuff.rotation.x = 1.22
		var palm := sweep(hand,[Vector3(0,0,.038),Vector3.ZERO,Vector3(0,.005,-.066),Vector3(0,0,-.092)],[.044,.049,.055,.033],"353337",20)
		palm.scale.y = .68
		for j in 4:
			var x: float = (j-1.5)*side*.023
			var tip := -.147 + absf(j-1.2)*.013
			sweep(hand,[Vector3(x,.012,-.065),Vector3(x,.017,-.104),Vector3(x,-.003,tip),Vector3(x,-.039,tip-.004),Vector3(x,-.049,tip+.005)],[.014,.013,.012,.011,.002],"484444")
			block(hand,Vector3(x,.029,-.088),Vector3(.017,.006,.029),RUBBER)
		sweep(hand,[Vector3(-.027*side,0,-.025),Vector3(-.056*side,-.009,-.048),Vector3(-.068*side,-.031,-.084),Vector3(-.062*side,-.037,-.098)],[.024,.021,.016,.003],"484444")
	watch = equipment(arms[0],"wrist")
	watch.position = Vector3(0,.058,.072)
	watch.rotation.x = -.75
	for i in range(3,6):
		watch.get_child(i).hide()
	dial = label(watch,Vector3(0,0,.032),"",.000134)
	dial.modulate = Color(LED)
	for id in ["lamp","driver"]:
		var prop := equipment(arms[1],id)
		prop.position = Vector3(0,-.027,-.128)
		prop.rotation.x = -1.03 if id=="driver" else -1.48
		tools[id] = prop
	for arm in arms:
		for part in arm.find_children("*","GeometryInstance3D",true,false):
			part.layers = 2
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arm.position = Vector3(-.19 if arm==arms[0] else .19,-.16,-.32)

func animate(dt: float, gear, bus, holding: bool, motion: float, clearance: float) -> void:
	wake = maxf(0,wake-dt)
	reach = move_toward(reach,1 if holding else 0,dt*5)
	var lift := smoothstep(0,1.4,wake)
	press_left = maxf(0,press_left-dt)
	var stroke := sin(PI*press_left/.42)
	var left := Vector3(-.19,-.26,-.32).lerp(Vector3(-.056,-.108,-.30),float(gear.wrist))
	var right := Vector3(.19,-.26,-.315)
	if gear.tool or gear.lit:
		right.y = -.15
	right += Vector3(-.097,.094,-.09)*reach
	right += Vector3(-.145,.143,-.123)*stroke
	tools.driver.rotation.x = lerpf(-1.03,-1.52,reach)
	for i in 2:
		var arm: Node3D = arms[i]
		var pos := left if i==0 else right
		pos.y += lift*.143 + sin(gear.elapsed*2)*.003 + motion
		var factor := clampf(clearance/.68,.36,1)
		arm.scale = Vector3.ONE*factor
		arm.position = arm.position.lerp(pos*factor,1-exp(-dt*12))
		arm.rotation.y = (.65 if i==0 else -.22) * (1-reach)
		arm.rotation.x = lift*.34 + (.08*reach-.28*stroke if i==1 else 0.0)
		arm.rotation.z = (1 if i==0 else -1)*.21 + (.18*sin(gear.elapsed*27)*reach if i==1 else 0.0)
	watch.visible = gear.items.has("wrist")
	dial.text = "AIR  %.1f kPa\nO2   %.1f %%\nSpO2  %d %%\nDC   %d %%" % [bus.pressure,bus.oxygen,bus.saturation,gear.charge]
	tools.lamp.visible = gear.lit and not gear.tool
	tools.driver.visible = gear.tool
