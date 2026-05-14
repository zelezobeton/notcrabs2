extends CharacterBody2D
#class_name Blaster

var move = true
var smooth_normal = null
var player_exited_hitbox = false
var blasting = true
var player_in_blastbox = false
var player_took_hit = false

@export var animated_sprite: AnimatedSprite2D
@export var blastbox: Area2D
@export var blast_time: float = 0.0 # 0.0 for INF
@export var direction: int = 0 # -1, 0, 1
@export_range(1, 200) var speed: int = 60

@onready var ray_down: RayCast2D = $RayCastDown
@onready var collision_attack_timer: Timer = $CollisionAttackTimer
@onready var blast_timer: Timer = $BlastTimer
@onready var hitbox: Area2D = $Hitbox
@onready var hurt_timer: Timer = $HurtTimer

func _ready() -> void:
	blastbox.body_entered.connect(_on_blastbox_body_entered)
	blastbox.body_exited.connect(_on_blastbox_body_exited)
	
	if blast_time == 0.0:
		blast_timer.set("wait_time", INF)
	else:
		blast_timer.set("wait_time", blast_time) 
	_blast()
	
func _process(delta: float) -> void:
	if player_in_blastbox and blasting and not player_took_hit:
		%Player.take_hit()
		player_took_hit = true

func _physics_process(delta: float) -> void:
	if move:
		if ray_down.is_colliding():
			var normal = ray_down.get_collision_normal()
			if smooth_normal == null:
				smooth_normal = normal
			smooth_normal = smooth_normal.lerp(normal, 0.1).normalized()
			var target_rotation = smooth_normal.angle() + PI/2
			rotation = lerp_angle(rotation, target_rotation, 0.2)
			var tangent = Vector2(smooth_normal.y, -smooth_normal.x)
			velocity = -tangent * speed * direction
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

func _blast():
	blast_timer.start()
	if blasting:
		animated_sprite.play("blasting")
	else:
		animated_sprite.play("idle")

func _on_blast_timer_timeout() -> void:
	blasting = not blasting
	_blast()

func _on_blastbox_body_entered(body: Node2D) -> void:
	if body is Player:
		hurt_timer.start()
		player_in_blastbox = true

func _on_blastbox_body_exited(body: Node2D) -> void:
	if body is Player:
		player_in_blastbox = false
	
func _on_hurt_timer_timeout() -> void:
	player_took_hit = false
