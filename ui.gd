# ui.gd
extends CanvasLayer

@onready var blood_splatter_texture_rect: TextureRect = $BloodSplatterTextureRect # Path to your TextureRect
@export var player_pain_player: AudioStreamPlayer3D
# Preload player pain sound
var player_pain_sound: AudioStream = preload("res://playerpain.mp3") # Make sure this path is correct

func _ready() -> void:
	# Ensure the blood splatter is fully transparent at start
	blood_splatter_texture_rect.modulate.a = 0.0
	
	# Connect to GameManager's encounter_triggered signal
	# The GameManager is an AutoLoad, so it's globally available by its name.
	Gamemanager.encounter_triggered.connect(_on_encounter_triggered)
	print("UI: Connected to GameManager encounter signal.")

func _on_encounter_triggered(current_encounters_count: int, max_encounters_for_difficulty: int) -> void:
	print("UI: Encounter signal received! Updating blood splatter.")
	
	# Play player pain audio
	player_pain_player.stream = player_pain_sound
	player_pain_player.play()
	
	# Calculate new alpha based on current and max encounters
	var target_alpha = float(current_encounters_count) / max_encounters_for_difficulty
	target_alpha = clamp(target_alpha, 0.0, 1.0) # Ensure alpha is between 0 and 1
	
	# Use a Tween for smooth blood splatter opacity increase
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT) # Smooth easing
	tween.set_trans(Tween.TRANS_QUAD) # Quadratic transition
	tween.tween_property(blood_splatter_texture_rect, "modulate:a", target_alpha, 0.5) # Fade over 0.5 seconds
	
	print("UI: Blood splatter alpha set to: {alpha:.2f}".format({"alpha": target_alpha}))
