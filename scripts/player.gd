extends CharacterBody2D

signal water_collected

@onready var jump_cooldown_timer: Timer = $JumpCooldownTimer
@onready var coyote_time_timer: Timer = $CoyoteTimeTimer

@onready var get_water_player: AudioStreamPlayer2D = $GetWaterPlayer
@onready var throw_water_player: AudioStreamPlayer2D = $ThrowWaterPlayer

@onready var water_buckey_sprite: Sprite2D = $AnimatedSprite2D/WaterBucket

const DEFAULT_SPEED := 70.0
var speed := DEFAULT_SPEED

const DEFAULT_JUMP_VELOCITY := -250.0
var jump_velocity := DEFAULT_JUMP_VELOCITY

const DEFAULT_VELOCITY_FACTOR := 1.0
var velocity_factor := DEFAULT_VELOCITY_FACTOR

var player_gravity := get_gravity()

var water_state := Enums.LOCATION_STATE.EXITED
var deck_state := Enums.LOCATION_STATE.EXITED

var is_carrying_water := false
var is_using_water_bucket := false

var can_jump := true

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _physics_process(delta: float) -> void:
	speed = DEFAULT_SPEED
	jump_velocity = DEFAULT_JUMP_VELOCITY
	player_gravity = get_gravity()
	velocity_factor = DEFAULT_VELOCITY_FACTOR

	if water_state == Enums.LOCATION_STATE.ENTERED:
		_in_water()

	if deck_state == Enums.LOCATION_STATE.ENTERED:
		_in_deck()

	if is_carrying_water:
		_while_carring_water()
	else:
		water_buckey_sprite.visible = false

	if !is_on_floor():
		velocity += player_gravity * delta
		coyote_time_timer.start()

	elif jump_cooldown_timer.is_stopped():
		can_jump = true

	if (
		Input.is_action_pressed("ui_accept")
		&& (can_jump || water_state == Enums.LOCATION_STATE.ENTERED)
	):
		jump_cooldown_timer.start()
		can_jump = false
		velocity.y = jump_velocity

	_handle_animations()

	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	velocity *= velocity_factor

	move_and_slide()

	for i in get_slide_collision_count():
		var c = get_slide_collision(i)

		if c.get_collider() is RigidBody2D && c.get_collider().name != "Boat":
			c.get_collider().apply_central_impulse(-c.get_normal())


func _in_water() -> void:
	velocity_factor = velocity_factor - .5

	if Input.is_action_just_pressed("interact") && !is_carrying_water:
		is_carrying_water = true
		water_collected.emit()

		var help_txt = get_parent().get_node("Boat").get_node("InitalTextBot")

		if help_txt:
			help_txt.queue_free()

		get_water_player.play()
		is_using_water_bucket = true
		animated_sprite.play("water")
		await get_tree().create_timer(.2).timeout
		is_using_water_bucket = false


func _in_deck() -> void:
	if Input.is_action_just_pressed("interact") && is_carrying_water:
		print("thow it away")
		is_carrying_water = false

		throw_water_player.play()
		is_using_water_bucket = true
		animated_sprite.play("water")
		await get_tree().create_timer(.2).timeout
		is_using_water_bucket = false


func _while_carring_water() -> void:
	water_buckey_sprite.visible = true
	velocity_factor = velocity_factor - .11


func _handle_animations() -> void:
	if is_using_water_bucket:
		return

	if !is_on_floor():
		animated_sprite.play("jump")

	if velocity.x:
		animated_sprite.play("run")

		if velocity.x > 0:
			animated_sprite.flip_h = false
		else:
			animated_sprite.flip_h = true

	else:
		animated_sprite.play("idle")


func _on_coyote_time_timer_timeout() -> void:
	can_jump = false


func _on_jump_cooldown_timer_timeout() -> void:
	if is_on_floor():
		can_jump = true


func _water_state_update(state: Enums.LOCATION_STATE) -> void:
	water_state = state


func _deck_state_update(state: Enums.LOCATION_STATE) -> void:
	deck_state = state
