extends Node3D

@onready var player = $PlayerSpawn/Player
@onready var aim: RayCast3D = $PlayerSpawn/Player/Camera3D/Aim
@onready var flashlight: SpotLight3D = $PlayerSpawn/Player/Camera3D/Flashlight
@onready var prompt: Label = $HUD/Prompt
@onready var status: Label = $HUD/Status
@onready var log_panel: PanelContainer = $HUD/Log

var locker_open := false
var equipment: Array[String] = []
var door_released := false


func _ready() -> void:
	aim.add_exception(player)
	player.interact_requested.connect(_interact)
	player.flashlight_requested.connect(_toggle_flashlight)


func _physics_process(_delta: float) -> void:
	prompt.text = ""
	if not player.controls_active:
		prompt.text = "Click to resume"
		return
	if log_panel.visible:
		return
	var target := _aimed_body()
	if target == null:
		return
	if target.is_in_group("locker"):
		if not locker_open:
			prompt.text = "[E]  Open equipment locker"
		elif equipment.is_empty():
			prompt.text = "[E]  Collect emergency kit"
		else:
			prompt.text = "Locker empty"
	elif target.is_in_group("terminal"):
		prompt.text = "[E]  Read crew terminal"
	elif target.is_in_group("exit_release") and not door_released:
		prompt.text = "[E]  Pull manual door release"


func _aimed_body() -> Node:
	aim.force_raycast_update()
	return aim.get_collider() as Node


func _interact() -> void:
	if log_panel.visible:
		_set_reading(false)
		return
	var target := _aimed_body()
	if target == null:
		return
	if target.is_in_group("locker"):
		if not locker_open:
			locker_open = true
			var shutter: MeshInstance3D = $Furniture/Locker/Shutter
			var retract := create_tween().set_parallel(true)
			retract.tween_property(shutter, "scale:y", 0.08, 0.45)
			retract.tween_property(shutter, "position:y", 0.68, 0.45)
		elif equipment.is_empty():
			equipment.assign(["Flashlight", "Wrist computer", "Emergency oxygen"])
			$Furniture/Locker/Kit.hide()
			status.text = "Collected: flashlight [F], wrist computer, emergency oxygen"
	elif target.is_in_group("terminal"):
		_set_reading(true)
		status.text = "Objective   Restore emergency power in Engineering"
	elif target.is_in_group("exit_release") and not door_released:
		door_released = true
		var slide := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		slide.tween_property($Architecture/ExitDoor, "position:x", 1.72, 0.8)


func _set_reading(reading: bool) -> void:
	log_panel.visible = reading
	player.reading_terminal = reading
	$HUD/Reticle.visible = not reading
	prompt.text = ""


func _toggle_flashlight() -> void:
	if equipment.has("Flashlight") and not log_panel.visible:
		flashlight.visible = not flashlight.visible
