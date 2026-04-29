extends CharacterBody2D
class_name CanonTurret

const SPEED = 60
var direction = 1
var move = true
var player_exited_hitbox = false

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_down: RayCast2D = $RayCastDown
@onready var bullet_attack_timer: Timer = $BulletAttackTimer
@onready var collision_attack_timer: Timer = $CollisionAttackTimer
@export var bullet_scene: PackedScene

func _ready() -> void:
	_bullet_attack()

func _physics_process(delta: float) -> void:
	if move:
		if ray_down.is_colliding():
			var normal = ray_down.get_collision_normal()
			var target_rotation = normal.angle() + PI/2
			rotation = lerp_angle(rotation, target_rotation, 0.2)
			var tangent = Vector2(normal.y, -normal.x)
			velocity = -tangent * SPEED * direction
		move_and_slide()
		
func _on_hitbox_body_entered(body: Node2D) -> void:
	if body is Player:
		player_exited_hitbox = false
		move = false
		collision_attack_timer.start()

func _on_hitbox_body_exited(body: Node2D) -> void:
	if body is Player:
		player_exited_hitbox = true

func _on_collision_attack_timer_timeout() -> void:
	if player_exited_hitbox:
		move = true
	else:
		move = false
		collision_attack_timer.start()

func _bullet_attack():
	bullet_attack_timer.start()
	var bullet_instance: Node2D = bullet_scene.instantiate()
	get_parent().add_child(bullet_instance)
	bullet_instance.position = position
	bullet_instance.set_bullet_direction(ray_down.get_collision_normal())


func _on_bullet_attack_timer_timeout() -> void:
	_bullet_attack()
