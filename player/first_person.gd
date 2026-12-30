extends CharacterBody3D

signal interact_requested
signal flashlight_requested
signal gear_requested(id: String)
signal footfall
var stride := 0.0
var bob := 0.0
var shock := 0.0
var mobility := 1.0
var waking := 2.8

@export var walk_speed := 2.6
@export var mouse_sensitivity := 0.0022
@export var keyboard_look_speed := 1.8

@onready var camera: Camera3D = $Camera3D
var controls_active := true
var reading_terminal := false
var steady_view := false


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		controls_active = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		controls_active = true
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif controls_active:
		if event is InputEventMouseMotion and not reading_terminal:
			var motion: Vector2 = event.screen_relative
			if motion.is_zero_approx():
				motion = event.relative
			_turn(-motion * mouse_sensitivity)
		elif event.is_action_pressed("interact"):
			interact_requested.emit()
		elif event.is_action_pressed("flashlight"):
			flashlight_requested.emit()
		elif event is InputEventKey and event.pressed and not event.echo:
			var keys := {KEY_TAB: "wrist", KEY_T: "driver", KEY_M: "mask", KEY_R: "cells"}
			if keys.has(event.physical_keycode):
				gear_requested.emit(keys[event.physical_keycode])


func _turn(angles: Vector2) -> void:
	rotate_y(angles.x)
	camera.rotation.x = clampf(camera.rotation.x + angles.y, -1.45, 1.45)


func _physics_process(delta: float) -> void:
	var movement := Vector2.ZERO
	if controls_active and not reading_terminal:
		movement = Input.get_vector("walk_left", "walk_right", "walk_forward", "walk_back")
		var look := Input.get_vector("ui_right", "ui_left", "ui_down", "ui_up")
		_turn(look * keyboard_look_speed * delta)
	var direction := global_transform.basis * Vector3(movement.x, 0, movement.y)
	velocity.x = direction.x * walk_speed * mobility
	velocity.z = direction.z * walk_speed * mobility
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()

	waking = maxf(0,waking-delta)
	shock = move_toward(shock,0,delta*1.8)
	var distance := get_position_delta().slide(Vector3.UP).length()
	stride += distance
	if stride >= .84 and is_on_floor():
		stride -= .84
		footfall.emit()
	bob = lerpf(bob,sin(stride*TAU/.84)*.012 if distance > .001 else 0.0,delta*10)
	if steady_view:
		bob = 0
		shock = 0
	camera.position.y = 1.63 - smoothstep(0,2.8,waking)*.68 + bob + shock*.018*sin(Time.get_ticks_msec()*.07)
	camera.rotation.z = waking*.086 + shock*.009*sin(Time.get_ticks_msec()*.046)
