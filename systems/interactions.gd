extends RefCounted
## Register existing bodies or add individual hit regions to a mechanism.
var bindings := {}
var held := ""
var progress := 0.0

func bind(body: CollisionObject3D, id: String) -> void:
	bindings[body] = id

func region(parent: Node3D, id: String, at: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collider.shape = box
	body.add_child(collider)
	body.position = at
	body.collision_layer = 2
	parent.add_child(body)
	bind(body, id)
	return body

func target(ray: RayCast3D) -> String:
	ray.force_raycast_update()
	return bindings.get(ray.get_collider(), "")

func cancel() -> void:
	held = ""
	progress = 0

func advance(id: String, pressed: bool, dt: float, duration: float) -> bool:
	if not pressed or id != held or held.is_empty():
		cancel()
		return false
	progress += dt / duration
	if progress < 1:
		return false
	cancel()
	return true
