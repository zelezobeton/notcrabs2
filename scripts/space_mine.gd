extends CharacterBody2D
class_name SpaceMine

const SPEED = 60
var direction = 1

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_down: RayCast2D = $RayCastDown
@onready var explosion_timer: Timer = $ExplosionTimer

func _physics_process(delta: float) -> void:
	if ray_down.is_colliding():
		var normal = ray_down.get_collision_normal()
		var target_rotation = normal.angle() + PI/2
		rotation = lerp_angle(rotation, target_rotation, 0.2)
		var tangent = Vector2(normal.y, -normal.x)
		velocity = -tangent * SPEED * direction
	move_and_slide()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is Player:
		explosion_timer.start()
		animated_sprite.play("exploding")
		%Player.take_hit()
		%Player.move_away(position)

func _on_explosion_timer_timeout() -> void:
	queue_free()
