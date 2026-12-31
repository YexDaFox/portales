extends AnimatableBody3D

const SPEED = 5.0

func _physics_process(delta: float) -> void:
	var vertical_dir := Input.get_axis("ui_down", "ui_up")
	var motion := Vector3(0.0, vertical_dir * SPEED * delta, 0.0)
	
	if vertical_dir != 0.0:
		move_and_collide(motion)
