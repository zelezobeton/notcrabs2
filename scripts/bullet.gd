extends Area2D
class_name Bullet

const SPEED: float = 400
var velocity: Vector2

func set_mouse_direction(mouse_direction: Vector2):
	velocity = mouse_direction * SPEED
	
func _physics_process(delta: float) -> void:
	position += velocity * delta

func _on_body_entered(body: Node2D) -> void:
	if body is not Player:
		queue_free()
