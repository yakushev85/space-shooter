extends Node2D

const MAX_TIME_SPAWN = 5
const MIN_TIME_SPAWN = 0.5
const RESPAWN_OFFSET = 10
const FILENAME_DATA = "user://space_shooter.dat"

@export var rock_scene: PackedScene
@export var bomb_scene: PackedScene
@export var enemy_light_scene: PackedScene
@export var enemy_heavy_scene: PackedScene

var score = 0
var high_score = 0 
var spawn_objects = 3
var count_spawn_objects = 0


func _ready() -> void:
	$UI/GameOverLabel.hide()
	$Player.is_game_over = true
	$Player.hide()
	load_fdata()


func start_game():
	load_fdata()
	$SpawnTimer.start()
	$UI/GameOverLabel.hide()
	$UI/StartButton.hide()
	$Player.is_game_over = false
	$Player.show()
	clear_score()
	count_spawn_objects = 0
	spawn_objects = 3
	
	
func load_fdata():
	if !FileAccess.file_exists(FILENAME_DATA):
		return
	
	var data_file = FileAccess.open(FILENAME_DATA, FileAccess.READ)
	
	if data_file.is_open():
		high_score = data_file.get_var()
		$UI/HighScoreLabel.text = "High Score " + format_score(high_score)
	else:
		print("Can't load ", FILENAME_DATA)
	
	data_file.close()
	
	
func save_fdata():
	var data_file = FileAccess.open(FILENAME_DATA, FileAccess.WRITE)
	
	if data_file.is_open():
		data_file.store_var(high_score)
		
	else:
		print("Can't save ", FILENAME_DATA)
	
	data_file.close()
	

func _input(event):
	if Input.is_key_pressed(KEY_ESCAPE):
		get_tree().quit()
	if $Player.is_game_over and Input.is_key_pressed(KEY_ENTER):
		start_game()


func gen_obj(obj_scene: PackedScene, is_rock = false):
	var obj_instance = obj_scene.instantiate()
	
	var max_width = get_viewport_rect().size.x
	var max_height = get_viewport_rect().size.y
	var gen_y = randi_range(RESPAWN_OFFSET, max_height - RESPAWN_OFFSET)
	
	obj_instance.position = Vector2(max_width, gen_y)
	if is_rock:
		obj_instance.set_rtype(randi_range(1, 3))
	obj_instance.scored.connect(_on_player_scored)
	add_child(obj_instance)


func _on_spawn_timer_timeout() -> void:
	var ri = randi_range(1, spawn_objects)
	if ri <= 3:
		gen_obj(rock_scene, true)
	elif ri == 4:
		gen_obj(bomb_scene)
	elif ri == 5:
		gen_obj(enemy_light_scene)
	else:
		gen_obj(enemy_heavy_scene)
	
	count_spawn_objects += 1
	
	if count_spawn_objects == 30:
		spawn_objects = 4
	if count_spawn_objects == 50:
		spawn_objects = 5
	if count_spawn_objects == 70:
		spawn_objects = 6
	
	var new_time = randi_range(0, MAX_TIME_SPAWN)
	if new_time == 0:
		new_time = MIN_TIME_SPAWN
		
	$SpawnTimer.start(new_time)


func update_score(score_to_add: int):
	score += score_to_add
	$UI/ScoreLabel.text = "Score: " + format_score(score)


func clear_score():
	score = 0
	$UI/ScoreLabel.text = "Score: 000000"
	

func update_hight_score():
	$UI/HighScoreLabel.text = "High " + $UI/ScoreLabel.text
	high_score = score
	save_fdata()


func _on_player_game_over() -> void:
	$UI/GameOverLabel.show()
	$SpawnTimer.stop()
	$Player.is_game_over = true
	
	if score > high_score:
		update_hight_score()


func _on_player_scored(sc: int):
	update_score(sc)


func _on_button_pressed() -> void:
	start_game()
	
	
func format_score(sc: int) -> String:
	var str_score = str(sc)
	var to_add_zero = 6 - len(str_score)
	
	if to_add_zero > 0:
		for i in range(to_add_zero):
			str_score = "0" + str_score
	
	return str_score
