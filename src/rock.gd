extends Node2D

const MOVE_SPEED = 300.0

@export var explosion_scene: PackedScene

var rtype = 0
var crock:  Node2D

signal scored(sc: int)


func _ready() -> void:
	$Var1/Area2D.add_to_group("rock")
	$Var2/Area2D.add_to_group("rock")
	$Var3/Area2D.add_to_group("rock")

func set_rtype(new_rtype: int) -> void:
	if new_rtype < 1 or new_rtype > 3:
		return
		
	if rtype > 0:
		return
	
	rtype = new_rtype
	
	if rtype == 1:
		$Var1.visible = true
		$Var2.queue_free()
		$Var3.queue_free()
		crock = $Var1
	elif rtype == 2:
		$Var1.queue_free()
		$Var2.visible = true
		$Var3.queue_free()
		crock = $Var2
	elif rtype == 3:
		$Var1.queue_free()
		$Var2.queue_free()
		$Var3.visible = true
		crock = $Var3


func _process(delta):
	position -= Vector2(MOVE_SPEED * delta, 0.0)
	if position.x < -10:
		queue_free()


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("shot"):
		crock.queue_free()
		
		var explosion_instance = explosion_scene.instantiate()
		add_child(explosion_instance)
		
		if rtype == 2:
			emit_signal("scored", 2)
		else:
			emit_signal("scored", 1)
	
	if area.is_in_group("player"):
		queue_free()
