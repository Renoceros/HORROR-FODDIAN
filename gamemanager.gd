# gamemanager.gd
extends Node

signal encounter_triggered(current_encounters_count: int, max_encounters_for_difficulty: int)

enum Difficulty { EASY, NORMAL, HARD, EXPERT }

@export var initial_difficulty: Difficulty = Difficulty.NORMAL
@export var base_score_per_second: float = 10.0

var current_difficulty: Difficulty
var max_encounters: int = 0
var current_encounters: int = 0

var current_score: float = 0.0 # This will still track the score
var score_multiplier: float = 1.0

var game_over_scene_path = "res://game_over_screen.tscn" # Ensure this path is correct
var main_game_scene_path = "res://maingame.tscn" # Corrected typo: "res://maingame.tscn"

func _ready() -> void:
	set_difficulty(initial_difficulty)
	print("GameManager initialized. Difficulty: {diff}, Max Encounters: {max}, Score Multiplier: {mult}x".format({
		"diff": current_difficulty, "max": max_encounters, "mult": score_multiplier
	}))

func _process(delta: float) -> void:
	# Score still accumulates here as long as the game is running
	# Use 'scene_file_path' instead of 'resource_path' for the current scene's path
	if not get_tree().paused and get_tree().current_scene != null and get_tree().current_scene.scene_file_path == main_game_scene_path:
		current_score += base_score_per_second * score_multiplier * delta
		# Removed: emit_signal("score_updated", current_score)

func set_difficulty(level: Difficulty) -> void:
	current_difficulty = level
	match current_difficulty:
		Difficulty.EASY:
			max_encounters = 5
			score_multiplier = 1.0
		Difficulty.NORMAL:
			max_encounters = 3
			score_multiplier = 1.5
		Difficulty.HARD:
			max_encounters = 2
			score_multiplier = 2.0
		Difficulty.EXPERT:
			max_encounters = 1
			score_multiplier = 3.0
		_:
			max_encounters = 3
			score_multiplier = 1.5
	reset_game_state()
	print("Difficulty set to: {diff}, Max Encounters: {max}, Score Multiplier: {mult}x".format({
		"diff": current_difficulty, "max": max_encounters, "mult": score_multiplier
	}))

func register_encounter() -> void:
	current_encounters += 1
	print("Encounter registered! Current: {current}/{max}".format({
		"current": current_encounters, "max": max_encounters
	}))
	
	emit_signal("encounter_triggered", current_encounters, max_encounters)
	
	if current_encounters >= max_encounters:
		_game_over()

func reset_game_state() -> void:
	current_encounters = 0
	current_score = 0.0 # Reset score here
	print("Game state reset.")

func _game_over() -> void:
	print("!!! GAME OVER !!! Final Score: {score:.2f}".format({"score": current_score}))
	
	#get_tree().paused = true # Pause the game
	
	var game_over_delay_timer = Timer.new()
	add_child(game_over_delay_timer)
	
	game_over_delay_timer.wait_time = 6.0
	game_over_delay_timer.one_shot = true
	game_over_delay_timer.start()
	
	await game_over_delay_timer.timeout
	
	game_over_delay_timer.queue_free()
	
	get_tree().paused = false # Unpause before changing scene
	
	get_tree().change_scene_to_file(game_over_scene_path)
