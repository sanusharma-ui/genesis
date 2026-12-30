extends RefCounted
## Emergency surplus is separate from the cabin's essential supply.
const CAPACITY := 40
const MINIMUM := [15,12,10]
const LIMIT := [30,25,25]
const SYSTEMS := ["Life support","Communications","Navigation"]
const ZONES := ["Crew quarters","Command center","Engineering","Life support","Cargo","EVA"]
var online := false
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
	if not scanned:
		return false
	for i in 3:
		if allocated[i] < MINIMUM[i]:
			return false
	return true

func objective() -> String:
	if not online:
		return "Restore command bus   /   Orange breaker beside entrance"
	if not scanned:
		return "Run station scan at the central table"
	if not ready():
		return "Balance emergency power at the central table"
	if not transmitted:
		return "Attempt SOS   /   Communications"
	if not evidence:
		return "Review Engineering and Life Support   /   Surveillance"
	if not clearance:
		return "Read captain’s log   /   Command chair"
	return "Engineering authorized   /   Room 03 pending development"

func adjust(station: String, step: int):
	match station:
		"table":
			if scanned:
				draft[selected] = clampi(draft[selected]+step,0,LIMIT[selected])
		"comms":
			channel = wrapi(channel+step,1,9)
		"security":
			camera = 1-camera

func apply(station: String) -> String:
	if not online:
		return objective()
	match station:
		"table":
			if not scanned:
				scanned = true
				return "Scan complete   /   Reactor offline • Antenna damaged • Orbit decaying"
			if draft[0]+draft[1]+draft[2] > CAPACITY:
				return "Over budget. Last safe allocation retained."
			allocated = draft.duplicate()
			return "Distribution saved. " + objective()
		"nav","flight":
			if not scanned or allocated[2] < MINIMUM[2]:
				return "Run scan and supply navigation with 10 kW."
			if station == "nav":
				navigation_test = true
				return "Orbit decaying. Propulsion unavailable."
			flight_test = true
			return "Recovery blocked. Thruster controller fault."
		"comms":
			if not ready():
				return objective()
			if channel != 6:
				return "No carrier. Tune toward the strongest signal."
			transmitted = true
			return "RELAY   /   Orbital station… losing your signal… repeat your position. [signal lost]"
		"security":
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
			var text := "EMERGENCY   %d / %d kW      Reserve   %d kW\n" % [total,CAPACITY,CAPACITY-total]
			for i in 3:
				text += "\n%s  %-20s   %2d → %2d kW     Min %2d    %s" % [
					"›" if i==selected else " ",SYSTEMS[i],allocated[i],draft[i],MINIMUM[i],
					"LOW" if draft[i]<MINIMUM[i] else "OK"]
			text += "\n\n[↑ ↓]  Select     [← →]  1 kW     [Enter]  Apply     [R]  Reset"
			return text+"\n\n[Q]  Sector %02d    %s   /   "%[zone+1,ZONES[zone]]+zone_status(zone)
		"nav":
			return "Trajectory   /   "+("DECAY WARNING" if navigation_test else "Test required")+"\nPropulsion offline   •   Main reactor down\n\n[Enter]  Analyze trajectory"
		"flight":
			return "Attitude hold unavailable   /   Autopilot suspended\nController   /   "+("FAULT" if flight_test else "Unchecked")+"\n\n[Enter]  Test recovery"
		"comms":
			return "DISTRESS   /   CH 0%d      Carrier %d%%\nExternal antenna damaged   •   EVA repair required\n\n[← →]  Tune     [Enter]  Transmit SOS" % [channel,100-abs(channel-6)*18]
		"security":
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
		2: return "Reactor trip   /   "+("Cleared" if clearance else "Locked")
		3: return "Oxygen recycler degraded"
		4: return "No telemetry"
	return "Antenna feed damaged"
