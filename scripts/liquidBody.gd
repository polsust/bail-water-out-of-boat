extends Node2D

var liquid_particle_scene = preload("res://scenes/liquid_particle.tscn")

@onready var viewport_x_position = get_viewport_rect().position[0]
@onready var viewport_width = get_viewport_rect().size[0]

@onready var min_x = viewport_x_position + viewport_width / 2
@onready var max_x = viewport_x_position - viewport_width / 2


func _physics_process(delta: float) -> void:
	return
	for i in range(800 * delta):
		spawn_liquid_particle()


func spawn_liquid_particle():
	var liquid_particle_instance = liquid_particle_scene.instantiate()

	liquid_particle_instance.position = Vector2(randf_range(min_x, max_x), self.position.y)

	add_child(liquid_particle_instance)
