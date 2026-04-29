extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var explosion_timer: Timer = $ExplosionTimer

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is Player and explosion_timer.is_stopped():
		explosion_timer.start()
		animated_sprite.play("exploding")
		%Player.take_hit()
		%Player.move_away(position)

func _on_explosion_timer_timeout() -> void:
	queue_free()
