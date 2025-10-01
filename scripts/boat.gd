class_name Boat

extends RigidBody2D

signal character_body_water_update(state: Enums.LOCATION_STATE)

signal character_body_deck_update(state: Enums.LOCATION_STATE)

signal boat_sunk

@export var water_upward_speed := .3
# @export var water_upward_speed := 30

@export var float_force := 10.0

@export var water_drag := 0.05
@export var water_angular_drag := 0.05

@export var base_mass := 1.1

var is_submerged := false

# @onready var base_mass := self.mass

@onready var outside_water_height = get_parent().get_node("Water/Node2D").position.y

@onready var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var dynamic_water: DynamicWater2D = $Background/BgPolygon/Area2D/DynamicWater2D

@onready var base_of_boat_height: float = $BaseOfBoat.position.y

@onready var collider: CollisionShape2D = $Background/BgPolygon/Area2D/CollisionShape2D

@onready var deck_area: Area2D = $DeckArea

@onready var weight_switcher_timer: Timer = $WeightSwitcherTimer
var weight_switch_amount := .3
var weight_switches_count := 0
var sinking_speed = 2
var has_sunk := false
var stopped := false


func _ready() -> void:
	mass = base_mass
	weight_switcher_timer.start()


func _process(delta: float) -> void:
	var marker_a_pos := dynamic_water.top_left_marker.position

	collider.position.y = marker_a_pos.y

	if !has_sunk && !stopped:
		dynamic_water.top_left_marker.position.y -= water_upward_speed * delta

	if dynamic_water.top_left_marker.position.y <= deck_area.position.y:
		_sink()


func _physics_process(delta: float) -> void:
	# clamp rotation to 0
	self.rotation_degrees = 0

	is_submerged = false

	var depth = (global_position.y - 100) - outside_water_height

	# print(base_of_boat_height)

	if depth > 0:
		is_submerged = true
		# apply_central_force(Vector2.UP * float_force * gravity * depth)


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if is_submerged:
		state.linear_velocity *= 1 - water_drag
		state.angular_velocity *= 1 - water_angular_drag


func _on_water_collected():
	dynamic_water.top_left_marker.position.y += 1

	for i in 10:
		await get_tree().create_timer(.001).timeout
		dynamic_water.top_left_marker.position.y += 1


func _sink() -> void:
	position.y += sinking_speed

	if !has_sunk:
		has_sunk = true
		boat_sunk.emit()
		freeze = false


func _on_weight_switcher_timer_timeout() -> void:
	var progress_of_water = base_of_boat_height - dynamic_water.top_left_marker.position.y

	var increment = (progress_of_water * progress_of_water) / 1750 / 9  # Divide total mass_multiplier by 9 to spread it over the loop

	if progress_of_water > 15:
		for i in range(1, 10):
			await get_tree().create_timer(1).timeout
			var mass_multiplier = i * increment  # Gradually increase the mass_multiplier
			mass = mass * mass_multiplier

	water_upward_speed = (water_upward_speed + water_upward_speed) / 1.5

	# if weight_switches_count % 2 == 0:
	# 	weight_switch_amount = -weight_switch_amount
	# else:
	# 	weight_switch_amount = weight_switch_amount

	# for i in range(1, 20):
	# 	await get_tree().create_timer(1).timeout
	# 	mass = mass + weight_switch_amount

	# weight_switches_count += 1


func _on_water_area_body_entered(_body: CharacterBody2D) -> void:
	character_body_water_update.emit(Enums.LOCATION_STATE.ENTERED)


func _on_water_area_body_exited(_body: CharacterBody2D) -> void:
	character_body_water_update.emit(Enums.LOCATION_STATE.EXITED)


func _on_deck_area_body_entered(_body: CharacterBody2D) -> void:
	character_body_deck_update.emit(Enums.LOCATION_STATE.ENTERED)


func _on_deck_area_body_exited(_body: CharacterBody2D) -> void:
	character_body_deck_update.emit(Enums.LOCATION_STATE.EXITED)

func stop():
	stopped = true
