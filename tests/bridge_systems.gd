extends SceneTree

var errors := 0

func check(ok: bool, what: String):
	if not ok:
		printerr("FAIL  ",what)
		errors += 1

func _initialize():
	var cabin := preload("res://systems/cabin_bus.gd").new()
	cabin.link = cabin.Link.REPLACED
	cabin.sealed = true
	cabin.equalizing = true
	cabin.pressure = 95
	var state = cabin.command
	state.online = true
	for station in ["captain","comms","security","flight"]:
		state.apply(station)
	check(not state.clearance and not state.transmitted and not state.flight_test,"early actions blocked")
	state.apply("table")
	state.draft = [0,12,10]
	state.apply("table")
	cabin.advance(15,false)
	check(cabin.oxygen_shortfall() and cabin.oxygen<20 and cabin.saturation==98,"warning before hypoxia")
	cabin.advance(90,false)
	check(cabin.saturation<90,"sustained loss")
	cabin.advance(10,true)
	check(cabin.saturation==98,"mask protection")
	state.draft = [15,12,10]
	state.apply("table")
	cabin.advance(20,false)
	check(cabin.oxygen>20 and not cabin.oxygen_shortfall(),"air recovery")
	state.apply("flight")
	check(not state.thrust_available(),"controller interlock")
	state.set_fault(state.Fault.REACTOR,false)
	check(state.capacity>40 and not state.thrust_available(),"reactor independent of thrusters")
	state.set_fault(state.Fault.THRUSTERS,false)
	check(not state.holding,"failed recovery cannot arm autopilot")
	state.apply("flight")
	cabin.advance(45,false)
	check(state.trajectory()=="STABLE","recovery after repairs")
	state.draft = [30,25,25]
	state.apply("table")
	check(state.supplied(0)==15,"degraded recycler cap")
	state.set_fault(state.Fault.RECYCLER,false)
	check(state.supplied(0)==30,"full recycler throughput")
	state.channel = 6
	state.apply("comms")
	check(state.transmitted and not state.linked,"broken antenna")
	state.set_fault(state.Fault.ANTENNA,false)
	state.apply("comms")
	check(state.linked,"repaired antenna")
	state.set_fault(state.Fault.ANTENNA,true)
	check(not state.linked and not state.follow_up().is_empty(),"lost antenna reinstates repair task")
	state.set_fault(state.Fault.REACTOR,true)
	check(not state.holding,"reactor trip suspends control")
	check(state.allocated==[15,5,8] and not state.ready(),"safe reactor fallback")
	print("Bridge systems failures = ",errors)
	quit(1 if errors else 0)
