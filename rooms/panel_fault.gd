extends Node3D

@onready var interval: Timer = $Interval


func _ready() -> void:
	interval.timeout.connect(_spark)
	interval.start(1.3)


func _spark() -> void:
	$Sparks.restart()
	$Sparks.emitting = true
	$ArcLight.light_energy = 0.85
	create_tween().tween_property($ArcLight, "light_energy", 0.0, 0.16)
	interval.start(randf_range(2.8, 5.2))
