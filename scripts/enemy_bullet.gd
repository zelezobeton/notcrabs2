extends Area2D
class_name EnemyBullet

const SPEED: float = 300
var velocity: Vector2

func set_bullet_direction(bullet_direction: Vector2):
	velocity = bullet_direction * SPEED
	
func _physics_process(delta: float) -> void:
	position += velocity * delta

func _on_body_entered(body: Node2D) -> void:
	if body is not Slime and body is not CanonTurret:
		queue_free()
