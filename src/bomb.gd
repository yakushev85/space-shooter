extends Node2D

const MOVE_SPEED_X = 300.0
const MOVE_SPEED_Y = 50.0

@export var explosion_scene: PackedScene

signal scored(sc: int)

func _ready() -> void:
	$AnimatedSprite2D.play("default")
	$Area2D.add_to_group("bomb")
	
 
func _process(delta):
	var dpy = position.y - get_parent().get_node("Player").position.y
	
	if dpy > 0: 
		dpy = 1
	elif dpy < 0:
		dpy = -1
	
	position -= Vector2(MOVE_SPEED_X * delta, dpy * MOVE_SPEED_Y * delta)
	
	if position.x < -10:
		queue_free()


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("shot"):
		emit_signal("scored", 3)
		
		$Area2D.queue_free()
		$AnimatedSprite2D.queue_free()
		
		var explosion_instance = explosion_scene.instantiate()
		add_child(explosion_instance)
	
	if area.is_in_group("player"):
		queue_free()
