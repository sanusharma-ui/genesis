extends RefCounted

enum Link { DAMAGED, BLOWN, EMPTY, REPLACED }
var link := Link.DAMAGED
var feed := true
var fans := true
var tested := false
var clamped := true
var pressure := 84.0
var oxygen := 20.6
var saturation := 98.0
var sealed := false
var released := false
var equalizing := false
var arrived := false
var command := preload("res://systems/command_bus.gd").new()
const TRANSIT_KPA := 95.0

func powered() -> bool:
	return feed and link == Link.REPLACED and clamped

func circulating() -> bool:
	return powered() and fans

func can_release() -> bool:
	return circulating() and sealed and equalizing and absf(pressure - TRANSIT_KPA) < 1 and oxygen >= 19

func oxygen_shortfall() -> bool:
	return command.online and command.supplied(0) < command.MINIMUM[0]

func advance(dt: float, protected: bool) -> void:
	command.advance(dt)
	if circulating():
		var target := TRANSIT_KPA if equalizing else 86.0
		pressure = move_toward(pressure, target if sealed else 78.0, dt * 1.3)
		if oxygen_shortfall():
			var deficit := 1.0-float(command.supplied(0))/command.MINIMUM[0]
			oxygen = move_toward(oxygen,13.5,dt*.085*deficit)
		else:
			oxygen = move_toward(oxygen,20.8,dt*.46)
	else:
		# Mechanical reserve regulator prevents an unrecoverable vacuum.
		var loss := 0.13 if link != Link.DAMAGED else 0.035
		pressure = maxf(59, pressure - dt * loss)
		oxygen = maxf(15, oxygen - dt * loss * 0.22)
	var safe := protected or pressure * oxygen / 100.0 >= 14
	saturation = move_toward(saturation, 98 if safe else 72, dt * (3 if safe else 0.8))

func warning() -> String:
	if circulating() and equalizing and not sealed:
		return "V7 LEAK    /    BALANCE INHIBITED"
	if saturation < 90:
		return "HYPOXIA    /    [M] Seal mask"
	if oxygen_shortfall():
		return "O₂ FALLING   /   Restore 15 kW at diagnostics"
	if not circulating():
		return "AIR RETURN OFFLINE"
	return "BALANCING" if equalizing and not can_release() else "AIR RETURN ACTIVE"

func next_control() -> String:
	if link == Link.DAMAGED:
		return ""
	if not tested:
		return "probe"
	if feed and link != Link.REPLACED:
		return "feed"
	if fans and not powered():
		return "fans"
	if link == Link.BLOWN:
		return "clamp" if clamped else "socket"
	if link == Link.EMPTY:
		return "socket"
	if not clamped:
		return "clamp"
	if not feed:
		return "feed"
	if not fans:
		return "fans"
	return ""

func operate(control: String, gear) -> bool:
	if control != next_control() or control.is_empty():
		return false
	match control:
		"probe":
			if not gear.tool:
				return false
			tested = true
		"feed": feed = not feed
		"fans": fans = not fans
		"clamp":
			if not gear.tool:
				return false
			clamped = not clamped
		"socket":
			if link == Link.BLOWN:
				link = Link.EMPTY
			elif gear.items.erase("fuse"):
				link = Link.REPLACED
			else:
				return false
	return true
