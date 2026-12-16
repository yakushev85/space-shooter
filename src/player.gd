extends Node2D

const MOVE_SPEED = 300

@export var shot_scene: PackedScene   
@export var explosion_scene: PackedScene 

var can_shoot = true
var is_game_over = false

signal game_over


func _ready() -> void:
	$AnimatedSprite2D.play("default")
	$Area2D.add_to_group("player")


func _process(delta: float) -> void:
	if is_game_over:
		return
	
	var velocity = Vector2()
	
	if Input.is_key_pressed(KEY_UP):
		velocity.y -= 1.0
	if Input.is_key_pressed(KEY_DOWN):
		velocity.y += 1.0
	if Input.is_key_pressed(KEY_LEFT):
		velocity.x -= 1.0
	if Input.is_key_pressed(KEY_RIGHT):
		velocity.x += 1.0
	
	if Input.is_key_pressed(KEY_SPACE) and can_shoot:
		var stage_node = get_parent()
		var shot_instance = shot_scene.instantiate()
		
		shot_instance.position = position
		stage_node.add_child(shot_instance)
		
		can_shoot = false
		$ShootTimer.start()
		
	
	position += (delta * MOVE_SPEED) * velocity
	
	var max_width = get_viewport_rect().size.x
	var max_height = get_viewport_rect().size.y
	
	if position.x < 0.0:
		position.x = 0.0
	elif position.x > max_width:
		position.x = max_width
	if position.y < 0.0:
		position.y = 0.0
	elif position.y > max_height:
		position.y = max_height


func _on_shoot_timer_timeout() -> void:
	can_shoot = true 


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("rock") or area.is_in_group("bomb") or area.is_in_group("enemy"):
		var explosion_instance = explosion_scene.instantiate()
		add_child(explosion_instance)
		emit_signal("game_over")
	
