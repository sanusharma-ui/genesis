extends Node3D

const MUTE_AIR_AMBIENCE := true

var clips := {}
var ventilation: AudioStreamPlayer3D
var breathing: AudioStreamPlayer3D
var pa: AudioStreamPlayer3D

func _ready() -> void:
	for id in ["boot","snap","arc","motor","air","breath","wake","trip","online"]:
		clips[id] = load("res://rooms/audio/%s.wav" % id)
	ventilation = play_at("air",Vector3(-.6,2.5,-1),-13,true,MUTE_AIR_AMBIENCE)
	breathing = play_at("breath",Vector3.ZERO,-60,true,MUTE_AIR_AMBIENCE)

func play_at(id: String, at: Vector3, gain := -5.0, loop := false, muted := false) -> AudioStreamPlayer3D:
	var source := AudioStreamPlayer3D.new()
	add_child(source)
	source.stream = clips[id]
	source.global_position = at
	source.volume_db = gain
	source.unit_size = 2.2
	if loop:
		source.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		source.stream.loop_end = source.stream.get_length() * source.stream.mix_rate
	else:
		source.finished.connect(source.queue_free)
	if id in ["boot","snap","arc"]:
		source.pitch_scale = randf_range(.85,1.12)
	if not muted:
		source.play()
	return source

func announce(id: String) -> void:
	if is_instance_valid(pa):
		pa.queue_free()
	pa = play_at(id,Vector3(0,2.45,0),2)

func mix(camera, bus, gear) -> void:
	ventilation.volume_db = -11 if bus.circulating() else (-22 if bus.link == bus.Link.DAMAGED else -60)
	breathing.global_position = camera.global_position
	breathing.volume_db = -10 if gear.masked or bus.saturation < 90 else -60

func _exit_tree() -> void:
	for source in get_children():
		source.stop()
