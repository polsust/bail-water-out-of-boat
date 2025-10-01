extends RigidBody2D

var has_touched_ground := false


func _process(delta: float) -> void:
	if position.y > 400:
		queue_free()


func _draw() -> void:
	var size = [5, 5] if has_touched_ground else [1, 10]
	var color = Color.NAVY_BLUE if has_touched_ground else Color.WHITE_SMOKE

	draw_rect(Rect2(0, 0, size[0], size[1]), color)


func _on_area_2d_body_entered(body: Node2D) -> void:
	queue_free()
	# has_touched_ground = true
	# queue_redraw()
