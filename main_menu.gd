extends Control

# Use @onready to get references to your difficulty buttons
@onready var play_button: Button = $PlayButton
@onready var exit_button: Button = $ExitButton
@onready var easy_button: Button = $EasyButton
@onready var normal_button: Button = $NormalButton
@onready var hard_button: Button = $HardButton
@onready var expert_button: Button = $ExpertButton

# Declare GameManager as a global variable.
# This tells GDScript that 'GameManager' refers to your AutoLoad.
# You MUST add 'GameManager' to your Project Settings -> AutoLoad first.
# If it's already there, this line just makes it accessible in this script.
var Gamemanager = null 

func _ready() -> void:
	# --- Connect your main menu buttons ---
	play_button.pressed.connect(on_play_pressed) # This might change if you remove the Play button
	exit_button.pressed.connect(on_exit_pressed)

	# --- Connect your difficulty selection buttons ---
	easy_button.pressed.connect(func(): _start_game(Gamemanager.Difficulty.EASY))
	normal_button.pressed.connect(func(): _start_game(Gamemanager.Difficulty.NORMAL))
	hard_button.pressed.connect(func(): _start_game(Gamemanager.Difficulty.HARD))
	expert_button.pressed.connect(func(): _start_game(Gamemanager.Difficulty.EXPERT))

	# Get the GameManager AutoLoad instance
	# This must be done AFTER GameManager is loaded by the engine, so _ready() is a good place.
	Gamemanager = get_node("/root/Gamemanager") 
	
	# Optional: Initial setup for GameManager if it hasn't been set by default
	# For example, if you want a specific default difficulty when the menu loads
	# GameManager.set_difficulty(GameManager.Difficulty.NORMAL) 


func _start_game(difficulty: Gamemanager.Difficulty) -> void:
	if Gamemanager == null:
		printerr("GameManager not loaded! Check Project Settings -> AutoLoad.")
		return

	# First, set the chosen difficulty in the GameManager
	Gamemanager.set_difficulty(difficulty)
	print("Main Menu: Starting game with difficulty: {diff}".format({"diff": difficulty}))

	# Then, change to your main game scene
	get_tree().change_scene_to_file("res://maingame.tscn")

func on_play_pressed() -> void:
	# If you have a separate "Play" button that doesn't set difficulty,
	# it could default to a specific difficulty, or just directly call _start_game
	# with a default. For now, we'll assume difficulty buttons handle starting.
	# If "Play" button is meant to just start with default difficulty, you can do:
	_start_game(Gamemanager.Difficulty.NORMAL) # Or whatever your desired default is

func on_exit_pressed() -> void:
	get_tree().quit()
