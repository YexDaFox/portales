extends Area3D

@export var linked_portal: Area3D
@export var exit_offset := Vector3(0, 0, 1.5)
@export var cooldown_time := 0.4
@export var flip_exit_direction := true

var _cooldowns := {}

func _process(delta: float) -> void:
	for body in _cooldowns.keys():
		if not is_instance_valid(body):
			_cooldowns.erase(body)
			continue
		_cooldowns[body] -= delta
		if _cooldowns[body] <= 0.0:
			_cooldowns.erase(body)

func register_arrival(body: Node3D) -> void:
	_cooldowns[body] = cooldown_time

func _on_body_entered(body: Node3D) -> void:
	if linked_portal == null:
		return
	if _cooldowns.has(body):
		return

	if linked_portal.has_method("register_arrival"):
		linked_portal.register_arrival(body)

	var exit_basis := linked_portal.global_transform.basis
	if flip_exit_direction:
		exit_basis = exit_basis.rotated(linked_portal.global_transform.basis.y.normalized(), PI)

	var relative_rot := exit_basis * global_transform.basis.inverse()

	var destination_transform := linked_portal.global_transform
	destination_transform.origin += linked_portal.global_transform.basis * exit_offset
	destination_transform.basis = relative_rot * body.global_transform.basis

	if body is RigidBody3D:
		PhysicsServer3D.body_set_state(
			body.get_rid(),
			PhysicsServer3D.BODY_STATE_TRANSFORM,
			destination_transform
		)
		body.linear_velocity = relative_rot * body.linear_velocity
		body.angular_velocity = relative_rot * body.angular_velocity

	elif body is CharacterBody3D:
		body.global_transform = destination_transform
		body.velocity = relative_rot * body.velocity
