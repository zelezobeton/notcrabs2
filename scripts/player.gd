# Brackeys:
# https://www.youtube.com/watch?v=LOhfqjmasi0
# Export:
# https://www.youtube.com/watch?v=CkQzRnDUEko
# https://forum.godotengine.org/t/resolution-problems-with-web-export/112591
# TODO:
# - Make player walk on walls and ceiling 
# - Shooting with mouse
# - Add monsters
# - Make terrain of tiles, use raycast to keep character on ground
# - Add changing direction of sprite, animation, movement in air
# - Make possible jumps from ground to asteroid and from asteroid to asteroid
# - Make asteroids of different shapes, ie big hollow walkable asteroids, noodle, donut etc.
# - Make enemies that walk around asteroid
# - Make enemy hurt player (area entered/exited, timer, text displaying health)
# - Make enemy shoot when it sees player (area, timer for shooting)
# - Make shooting turret and space mine going around
# - Change color theme to space (dark background, grey rocks)
# - Add step on mine, and periodically turned laser and fire blasters
#   - Add and export variables animated sprite, direction, speed (0 = stationary) and blast time (0 = always),
#     for reusability even for laser blaster. Also rename scene to Blaster
#   - Add timer for hurtbox    
# - Add small rock for laser turret to go around
# - Make char die and fall
# - Change sprite to red when hurt
# - Put on Github and make playable on web
# - Figure out reusability of blaster
# - Invert color of ateroids and add halfcircle tile
# - Waste time on shitty slime pixel art (it's learning experience)
# - Brainstorm orbiting of asteroids - decided not to do that for close future
# - Use asteroid tilemap from before
#
# - Implement grapling hook
# - Create asteroid full of caves and tunnels using tilemap for asteroids
#
# - Add new monsters and maybe make reusable enemy scene
#   - Blue-purple-pink meduse with nozzles
#   - Flying snake spitting venom (first flying around one asteroid, later around more)
#   - Frog jumping from one rock to another and shooting tongue
#   - Octopus moving between asteroids by grapping rocks (use big area to choose closest collider point to grab,
#      use _draw() function to draw line or rectangle as tentacle)
#   - Fly like creature with jet nozzles for movement
#   - Bigger monsters can fly between asteroids using nozzles and interact somehow with asteroids,
#     one such monster can be big IK spider walking over asteroids, 
#     other monsters can be similar to sea creatures (fish, meduses, subnautica like monsters)
# - Make playable level with current assets
# - Add jump spring
# - Make health adding area
# - Put timer on monster for changing direction after while (for bigger asteroids)
# - Make smooth "artificial" surface tiles, that player is unable to grap onto, 
#  and maybe is only able to catch onto with grapling hook (that is usable with right mouse click) 
# - Make player more pretty?
#
# LONGTERM:
# - Make planets full of caves and tunnels. The surface can be full of lakes, mountains.
#   The center should be full of lava, with lava pits, lavafalls and lava geysers
# - Add water tiles to be used on big asteroids
# - Make camera follow rotation of player (with lerp)? Might be too disorienting though with fast rotations.
#   No, camera should probably be rotating respective to gravitational pull (current planet)
# - Use inverse kinematics for character and monster leg movement
#   - Individual body parts can be destructible too
# - Destructible terrain
# - Think about physical features of space about fire (might look different), 
#   falling (velocity of asteroid ring might make falling to sun/saturn slower)
# FIX:
# - Small wobble on curves and big wobble on edges, so I can use interesting terrain
# - Movement around rock (left, right) can seem not intuitive, might rethink controls

extends CharacterBody2D
class_name Player

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const EXPLOSION_SPEED = 1000
@onready var ray_down: RayCast2D = $RayCastDown
@onready var ray_up: RayCast2D = $RayCastUp
@onready var ray_left: RayCast2D = $RayCastLeft
@onready var ray_right: RayCast2D = $RayCastRight
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var label: Label = $CanvasLayer/Label
@onready var move_timer: Timer = $MoveTimer
@onready var die_timer: Timer = $DieTimer
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var hurt_timer: Timer = $HurtTimer

var jumping = false
var jump_happened = false
var falling = false

@export var bullet_scene: PackedScene

var health = 5
var move_away_from = null
var move_away_happened = false
var die = false
var hurt = false

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("left_mouse_click"):
		var bullet_instance: Node2D = bullet_scene.instantiate()
		get_parent().add_child(bullet_instance)
		
		bullet_instance.position = position
		bullet_instance.set_mouse_direction(position.direction_to(get_global_mouse_position()))

func _physics_process(delta: float) -> void:
	if die:
		velocity += get_gravity() * delta
		rotation = lerp_angle(rotation, deg_to_rad(180.0), 0.05)
		move_and_slide()
		return
	
	if hurt:
		animated_sprite.play("hurt")
		return
	
	var direction := Input.get_axis("move_left", "move_right")
	
	if move_away_from != null:
		if not move_away_happened:
			jumping = true
			velocity += move_away_from.direction_to(%Player.position) * EXPLOSION_SPEED
			move_timer.start()
			move_away_happened = true
		else:
			velocity += get_gravity() * delta
			rotation = lerp_angle(rotation, 0.0, 0.1)
			
	elif jumping or falling:
		velocity += get_gravity() * delta
		rotation = lerp_angle(rotation, 0.0, 0.1)
		if direction:
			velocity.x = direction * SPEED
			if direction == -1:
				animated_sprite.flip_h = true
			elif direction == 1:
				animated_sprite.flip_h = false
			
		for r in [ray_up, ray_left, ray_right]:
			if r.is_colliding():
				var normal = r.get_collision_normal()
				rotation = normal.angle() + PI/2
				break
		
		if velocity.y < 0:
			animated_sprite.play("jump")
		else:
			animated_sprite.play("fall")
			
		if jumping:
			# Check if char left ground
			if ray_down.is_colliding():
				if jump_happened:
					jumping = false
					jump_happened = false
			else: 
				jump_happened = true
		else:
			# Char landed after falling
			if ray_down.is_colliding():
				falling = false
	else:
		if ray_down.is_colliding():
			var normal = ray_down.get_collision_normal()
			var target_rotation = normal.angle() + PI/2
			rotation = lerp_angle(rotation, target_rotation, 0.2)
			var tangent = Vector2(normal.y, -normal.x)
			velocity = -tangent * SPEED * direction
			
			if direction:
				animated_sprite.play("run")
				if direction == -1:
					animated_sprite.flip_h = true
				elif direction == 1:
					animated_sprite.flip_h = false
			else:
				animated_sprite.play("idle")
			
			# Allow jump 
			if Input.is_action_just_pressed("jump"):
				jumping = true
				velocity = -normal * JUMP_VELOCITY
		else: # Allow fall
			falling = true

	move_and_slide()
	
	# Close with ESC
	if Input.is_action_pressed("ui_cancel"):
		get_tree().quit()

func _on_move_timer_timeout() -> void:
	move_away_from = null
	move_away_happened = false

func take_hit():
	health -= 1
	hurt_timer.start()
	hurt = true
	label.text = "Health: " + str(health)
	
	if health == 0:
		die_timer.start()
		collision_shape.queue_free()
		Engine.time_scale = 0.5
		animated_sprite.play("hurt")
		die = true

func move_away(pos):
	move_away_from = pos

func _ready() -> void:
	label.text = "Health: " + str(health)

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area is EnemyBullet:
		take_hit()

func _on_die_timer_timeout() -> void:
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()

func _on_hurt_timer_timeout() -> void:
	hurt = false
