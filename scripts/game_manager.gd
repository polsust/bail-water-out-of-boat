extends Node

@onready var boat = get_parent().get_node("Boat")
@onready var water = get_parent().get_node("Water")

@onready var win_timer = $WinTimer

@onready var winAmbientScene = preload("res://scenes/win_ambient_music.tscn")

@onready var lost_txt = $CanvasLayer/LostText
@onready var won_txt = $CanvasLayer/WonText

var is_game_over := false
var has_won := false


func _ready():
	boat.connect("boat_sunk", game_over)
	win_timer.connect("timeout", win)


func game_over():
	water.z_index = 10

	get_parent().get_node("Player").queue_free()
	var cam = Camera2D.new()
	cam.zoom = Vector2(1.8, 1.8)

	boat.add_child(cam)

	await get_tree().create_timer(1).timeout
	is_game_over = true
	lost_txt.visible = true


func win():
	if is_game_over:
		return

	has_won = true

	boat.stop()

	get_parent().get_node("Rain").queue_free()
	get_parent().get_node("/root/Music").queue_free()

	var winMusicInstance = winAmbientScene.instantiate()
	get_parent().add_child(winMusicInstance)
	won_txt.visible = true




func _process(delta: float) -> void:
	print(win_timer.time_left)
	if is_game_over:
		if Input.is_action_just_pressed("ui_accept"):
			get_tree().reload_current_scene()

func _on_first_text_timeout_timeout() -> void:
	boat.get_node("InitalText").queue_free()
