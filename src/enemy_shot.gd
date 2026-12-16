extends Node2D

const MOVE_SPEED = 500.0

@export var explosion_scene: PackedScene

func _ready() -> void:
	$Area2D.add_to_group("enemy")

func _process(delta):
	position -= Vector2(MOVE_SPEED * delta, 0.0)
	if position.x < -8:
		queue_free()


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		queue_free()
		
	if area.is_in_group("shot"):
		$Area2D.queue_free()
		$Sprite2D.queue_free()
		
		var explosion_instance = explosion_scene.instantiate()
		add_child(explosion_instance)
