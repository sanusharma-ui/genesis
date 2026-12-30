extends RefCounted

const KIT := ["lamp", "mask", "wrist", "driver"]
const NAMES := {
	"lamp": "Inspection light  [F]", "mask": "Oxygen mask  [M]",
	"wrist": "Wrist computer  [Tab]", "driver": "Insulated driver  [T]",
	"cells": "Spare battery pack  [R]", "fuse": "F3 ceramic fuse  /  15 A"
}
var items := {}
var charge := 48.0
var reserve := 240.0
var lit := false
var masked := false
var tool := false
var wrist := false
var elapsed := 0.0

func take(id: String) -> bool:
	if items.has(id) or not NAMES.has(id):
		return false
	items[id] = true
	return true

func kit_complete() -> bool:
	return KIT.all(func(id): return items.has(id))

func use(id: String) -> String:
	if not items.has(id):
		return "Missing   /   " + NAMES[id]
	match id:
		"lamp":
			if charge <= 0:
				return "Light depleted   /   [R] Replace pack"
			lit = not lit
			return "Light   %d%%    [R] Replace pack" % ceilf(charge)
		"mask":
			if reserve <= 0:
				return "Oxygen bottle empty"
			masked = not masked
			return "Mask sealed" if masked else "Breathing cabin air"
		"wrist":
			wrist = not wrist
		"driver":
			tool = not tool
			return "Driver ready" if tool else "Driver stowed"
		"cells":
			if charge > 90:
				return "Cell still full"
			items.erase(id)
			charge = 100
			return "Fresh pack installed   /   [F] Light"
	return ""

func advance(dt: float) -> void:
	elapsed += dt
	if lit:
		charge = maxf(0, charge - dt * 0.42)
		lit = charge > 0
	if masked:
		reserve = maxf(0, reserve - dt)
		masked = reserve > 0

func beam_energy(steady := false) -> float:
	if not lit:
		return 0
	if not steady and charge < 15 and sin(elapsed * 11) + sin(elapsed * 37) > 0.86:
		return 0.18
	return 4.6 * clampf(charge / 12, 0.38, 1)
