# game_over_screen.gd
extends CanvasLayer

func _on_StartAgainButton_pressed() -> void:
	print("Game Over: Start Again button pressed.")
	# Reset GameManager state before loading the main game scene
	Gamemanager.reset_game_state()
	# Load the main game scene
	get_tree().change_scene_to_file(Gamemanager.main_game_scene_path)
