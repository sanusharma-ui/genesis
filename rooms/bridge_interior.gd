extends Node3D

const FLAT := Vector3(-PI/2,0,0)
const SIDES: Array[float] = [-1.0,1.0]
var kit

func _ready():
	kit = preload("res://rooms/bridge_kit.gd").new(self)
	_deck()
	_pressure_shell()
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
