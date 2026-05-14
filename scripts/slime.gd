extends CharacterBody2D
class_name Slime

const SPEED = 60
var direction = 1
var health = 3
var move = true
var player_exited_hitbox = false
var player_exited_view = false
@onready var ray_down: RayCast2D = $RayCastDown
@onready var collision_attack_timer: Timer = $CollisionAttackTimer
@onready var bullet_attack_timer: Timer = $BulletAttackTimer
@export var bullet_scene: PackedScene
@export var animated_sprite: AnimatedSprite2D

func _physics_process(delta: float) -> void:
	if move:
		if ray_down.is_colliding():
			var normal = ray_down.get_collision_normal()
			var target_rotation = normal.angle() + PI/2
			rotation = lerp_angle(rotation, target_rotation, 0.2)
			var tangent = Vector2(normal.y, -normal.x)
			velocity = -tangent * SPEED * direction
		move_and_slide()

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area is Bullet:
		health -= 1
		area.queue_free()
		if health == 0:
			queue_free()

func _melee_attack():
	collision_attack_timer.start()
	move = false
	%Player.take_hit()

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is Player:
		player_exited_hitbox = false
		_melee_attack()

func _on_hitbox_body_exited(body: Node2D) -> void:
	if body is Player:
		player_exited_hitbox = true

func _on_collision_attack_timer_timeout() -> void:
	if player_exited_hitbox:
		move = true
	else:
		_melee_attack()

func _bullet_attack():
	bullet_attack_timer.start()
	var bullet_instance: Node2D = bullet_scene.instantiate()
	get_parent().add_child(bullet_instance)
	bullet_instance.position = position
	bullet_instance.set_bullet_direction(position.direction_to(%Player.position))
	
func _on_view_body_entered(body: Node2D) -> void:
	if body is Player:
		player_exited_view = false
		animated_sprite.play("attack")
		_bullet_attack()

func _on_view_body_exited(body: Node2D) -> void:
	if body is Player:
		player_exited_view = true
		animated_sprite.play("default")

func _on_bullet_attack_timer_timeout() -> void:
	if not player_exited_view:
		_bullet_attack()
		
	
