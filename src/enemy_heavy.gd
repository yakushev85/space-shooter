extends Node2D

const MOVE_SPEED_X = 300.0
const MOVE_SPEED_Y = 150.0

var health = 1

@export var explosion_scene: PackedScene
@export var shot_scene: PackedScene

signal scored(sc: int)

func _ready() -> void:
	$AnimatedSprite2D.play("default")
	$Area2D.add_to_group("enemy")
	$ShotTimer.start()
 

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
		emit_signal("scored", 10)
		
		if health == 0:
			$Area2D.queue_free()
			$AnimatedSprite2D.queue_free()
			$ShotTimer.stop()
		else:
			health -= 1
		
		var explosion_instance = explosion_scene.instantiate()
		add_child(explosion_instance)


func _on_shot_timer_timeout() -> void:
	var stage_node = get_parent()
	var shot_instance = shot_scene.instantiate()
	
	shot_instance.position = position
	stage_node.add_child(shot_instance)
