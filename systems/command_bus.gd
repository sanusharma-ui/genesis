extends RefCounted
## Emergency surplus is separate from the cabin's essential supply.
const EMERGENCY := 40
const MINIMUM := [15,12,10]
const LIMIT := [30,25,25]
const SYSTEMS := ["Life support","Communications","Navigation"]
const ZONES := ["Crew quarters","Command center","Engineering","Life support","Cargo","EVA"]
signal telemetry_changed
enum Fault { REACTOR, RECYCLER, ANTENNA, THRUSTERS }
var faults := [true,true,true,true]
var online := false
var drift := 0.35
var linked := false
var holding := false
var capacity: int:
	get: return EMERGENCY if faults[Fault.REACTOR] else LIMIT[0]+LIMIT[1]+LIMIT[2]

func set_fault(system: Fault, failed: bool):
	if faults[system] == failed:
		return
	faults[system] = failed
	if system == Fault.ANTENNA and failed:
		linked = false
	if failed and system in [Fault.REACTOR,Fault.THRUSTERS]:
		holding = false
	# Preserve the essential startup distribution after a reactor trip.
	if allocated[0]+allocated[1]+allocated[2] > capacity:
		allocated = [15,5,8]
		draft = allocated.duplicate()
	telemetry_changed.emit()

func supplied(i: int) -> int:
	if not online:
		return 0
	if i == 0 and faults[Fault.RECYCLER]:
		return mini(allocated[i],MINIMUM[i])
	return allocated[i]

func thrust_available() -> bool:
	return not faults[Fault.REACTOR] and not faults[Fault.THRUSTERS] and supplied(2)>=MINIMUM[2]

func advance(dt: float):
	if online:
		var previous := trajectory()
		# Unitless trend for the simulation. A diagnostic alone cannot correct drift.
		if not thrust_available():
			holding = false
		drift = move_toward(drift,0.0 if holding else 1.0,dt*(.04 if holding else .002))
		if trajectory()!=previous:
			telemetry_changed.emit()

func trajectory() -> String:
	if thrust_available() and holding:
		return "STABLE" if drift < .05 else "CORRECTING"
	return "DECAY" if drift >= .3 else "DRIFT"

func propulsion() -> String:
	if faults[Fault.THRUSTERS]:
		return "Controller fault"
	if faults[Fault.REACTOR]:
		return "Main reactor offline"
	return "Available" if thrust_available() else "Navigation power low"

var scanned := false
var allocated := [15,5,8]
var draft := allocated.duplicate()
var selected := 1
var channel := 1
var transmitted := false
var camera := 0
var reviewed := [false,false]
var evidence: bool:
	get: return reviewed[0] and reviewed[1]
var clearance := false
var navigation_test := false
var flight_test := false
var spare_taken := false
var zone := 0

func ready() -> bool:
	if not online or not scanned:
		return false
	for i in 3:
		if supplied(i) < MINIMUM[i]:
			return false
	return true

func objective() -> String:
	if not online:
		return "Restore command bus   /   Orange breaker beside entrance"
	if not scanned:
		return "Run station scan at the central table"
	if supplied(0)<MINIMUM[0]:
		return "O₂ falling   /   Restore 15 kW to life support"
	if not ready():
		return "Balance emergency power at the central table"
	if not transmitted:
		return "Attempt SOS   /   Communications"
	if not evidence:
		return "Review Engineering and Life Support   /   Surveillance"
	if not clearance:
		return "Read captain’s log   /   Command chair"
	return "Engineering authorized   /   Room 03 pending development"

func follow_up() -> String:
	if transmitted and faults[Fault.ANTENNA]:
		return "Deferred   /   Repair external antenna at EVA 06"
	return ""

func adjust(station: String, step: int):
	match station:
		"table":
			if scanned:
				draft[selected] = clampi(draft[selected]+step,0,LIMIT[selected])
		"comms":
			channel = wrapi(channel+step,1,9)
		"security":
			camera = wrapi(camera+step,0,4)

func camera_zone() -> int:
	return (camera+2)%4

func apply(station: String) -> String:
	if not online:
		return objective()
	match station:
		"table":
			if not scanned:
				scanned = true
				return "Scan   /   %s  •  %s  •  %s" % [zone_status(2),zone_status(5),trajectory()]
			if draft[0]+draft[1]+draft[2] > capacity:
				return "Over budget. Last safe allocation retained."
			allocated = draft.duplicate()
			if not thrust_available():
				holding = false
			return "Distribution saved. " + objective()
		"nav","flight":
			if not scanned or allocated[2] < MINIMUM[2]:
				return "Run scan and supply navigation with 10 kW."
			if station == "nav":
				navigation_test = true
				return trajectory()+"   /   "+propulsion()
			flight_test = true
			holding = thrust_available()
			return trajectory()+"   /   "+propulsion()
		"comms":
			if not ready():
				return objective()
			if channel != 6:
				return "No carrier. Tune toward the strongest signal."
			transmitted = true
			linked = not faults[Fault.ANTENNA]
			if linked:
				return "RELAY   /   Distress packet acknowledged."
			return "RELAY   /   Orbital station… losing your signal… repeat your position. [signal lost]"
		"security":
			if camera>=2:
				return "Live monitor only   /   Review records 03 and 04 for clearance."
			if not transmitted or not ready():
				return objective()
			reviewed[camera] = true
			return "Both records reviewed." if evidence else "Record reviewed. Select the other channel."
		"captain":
			if evidence and ready():
				clearance = true
			return objective()
	return ""

func report(station: String) -> String:
	match station:
		"table":
			if not scanned:
				return "Station topology available. Run a sweep to locate faults.\n\n[Enter]   Scan six sectors"
			var total: int = draft[0]+draft[1]+draft[2]
			var text := "%s   %d / %d kW     Reserve %d kW     •     Live → Plan" % [
				"EMERGENCY" if faults[Fault.REACTOR] else "MAIN",total,capacity,capacity-total]
			for i in 3:
				text += "\n%s  %-20s   %2d → %2d kW     Min %2d    %s" % [
					"›" if i==selected else " ",SYSTEMS[i],supplied(i),draft[i],MINIMUM[i],
					"LOW" if draft[i]<MINIMUM[i] else ("LIMIT" if i==0 and faults[Fault.RECYCLER] and draft[i]>15 else "OK")]
			text += "\n\n[↑ ↓]  Select     [← →]  1 kW     [Enter]  Apply     [R]  Reset"
			return text+"\n\n[Q]  Sector %02d    %s   /   "%[zone+1,ZONES[zone]]+zone_status(zone)
		"nav":
			return "Trajectory   /   "+(trajectory() if navigation_test else "Test required")+"\nPropulsion   /   "+propulsion()+"\n\n[Enter]  Analyze trajectory"
		"flight":
			return "Attitude hold   /   "+("ACTIVE" if holding else "SUSPENDED")+"\nRecovery   /   "+(propulsion() if flight_test else "Unchecked")+"\n\n[Enter]  Test recovery"
		"comms":
			return "DISTRESS   /   CH 0%d      Carrier %d%%\n%s\n\n[← →]  Tune     [Enter]  Transmit SOS" % [channel,100-abs(channel-6)*18,zone_status(5)]
		"security":
			if camera>=2:
				return "CAM 0%d   /   %s\nLIVE    •    Interior\n\n[← →]  Channel"%[camera_zone()+1,ZONES[camera_zone()]]
			return "CAM 0%d   /   %s    •    NO LIVE SIGNAL\nCached diagnostic   /   %s\n\n[← →]  Channel     [Enter]  Review record" % [camera+3,ZONES[camera+2],zone_status(camera+2)]
		"captain":
			if not evidence:
				return "Log sealed   /   "+objective()
			return "03:31    /    CAPTAIN   •   TRANSCRIPT\n\n“Mira took the service lift. Ken stopped answering near the airlock.\nI isolated the core. Get the coolant loop back before restart.”\n\n[Enter]  Authorize Engineering"
	return ""

func zone_status(index: int) -> String:
	match index:
		0: return "Local telemetry"
		1: return "Bus online" if online else "Offline"
		2: return ("Reactor trip" if faults[Fault.REACTOR] else "Main power")+"   /   "+("Cleared" if clearance else "Locked")
		3: return "Oxygen recycler degraded" if faults[Fault.RECYCLER] else "Recycler operational"
		4: return "No telemetry"
	return "Antenna fault • EVA repair" if faults[Fault.ANTENNA] else "Antenna online"
