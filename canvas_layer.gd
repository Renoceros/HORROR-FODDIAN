# game_over_screen.gd (Attached to the root CanvasLayer of your game_over_screen.tscn)
extends CanvasLayer

@onready var final_score_label: Label = $FinalScoreLabel # Path to your Label node
@onready var start_again_button: Button = $StartAgainButton # Path to your Start Again Button

func _ready() -> void:
	# Ensure GameManager is loaded and accessible
	# (It's an AutoLoad, so it should always be there)
	if Gamemanager == null:
		printerr("GameManager not loaded! Check Project Settings -> AutoLoad.")
		return
		
	# Display the final score from GameManager
	final_score_label.text = "Final score :" + str(Gamemanager.current_score)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	# Connect the "Start Again" button
	start_again_button.pressed.connect(_on_StartAgainButton_pressed)

func _on_StartAgainButton_pressed() -> void:
	print("Game Over: Start Again button pressed.")
	# Reset GameManager state before loading the main game scene
	Gamemanager.reset_game_state()
	# Load the main game scene
	get_tree().change_scene_to_file(Gamemanager.main_game_scene_path)
