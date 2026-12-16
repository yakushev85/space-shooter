extends Node2D

const MOVE_SPEED = 500.0

func _ready() -> void:
	$Area2D.add_to_group("shot")

func _process(delta):
	position += Vector2(MOVE_SPEED * delta, 0.0)
	if position.x >= get_viewport_rect().size.x + 8:
		queue_free()


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("rock") or area.is_in_group("bomb") or area.is_in_group("enemy"):
		queue_free()
