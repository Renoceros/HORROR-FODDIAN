# random_noises.gd
extends Node3D

@onready var random_player: AudioStreamPlayer3D = $RandomPlayer
@onready var noise_timer: Timer = $Timer

# Preload your audio streams. Ensure these paths are exact relative to your project root.
var footstep_sound: AudioStream = preload("res://Ghost Footstep.mp3")
var arena_lights_sound: AudioStream = preload("res://Arena Lights.mp3")
var minecraft_door_sound: AudioStream = preload("res://minecraft-door.mp3")
var roar_sound: AudioStream = preload("res://roar.mp3")

# An array to easily pick a random sound from
var available_sounds: Array[AudioStream] = []

func _ready() -> void:
	# Add all preloaded sounds to our array
	available_sounds.append(footstep_sound)
	available_sounds.append(arena_lights_sound)
	available_sounds.append(minecraft_door_sound)
	
	# Connect the Timer's timeout signal to our function
	noise_timer.timeout.connect(_on_noise_timer_timeout)
	
	# Ensure the Timer is set up to start automatically or start it manually
	# In the Inspector, for the 'Timer' node under 'RandomNoises':
	# - Set 'Wait Time' to your desired interval (e.g., 10.0 for 10 seconds)
	# - Check 'Autostart' if you want it to begin counting down when the scene starts
	# - Check 'One Shot' if you want it to fire only once per cycle (and we'll restart it)
	#   or uncheck 'One Shot' for it to repeat automatically at a fixed interval.
	
	# Example of how to start it manually if 'Autostart' is off:
	# noise_timer.start()

func _on_noise_timer_timeout() -> void:
	# Check if we have any sounds to play
	if available_sounds.is_empty():
		print("RandomNoises: No sound effects loaded to play!")
		return

	# Choose a random index from the array of available sounds
	var random_index = randi() % available_sounds.size()
	var chosen_sound = available_sounds[random_index]
	
	# Assign the chosen sound to the AudioStreamPlayer3D's stream property
	random_player.stream = chosen_sound
	
	# Play the sound
	random_player.play()
	
	print("RandomNoises: Played '{sound_name}'".format({"sound_name": chosen_sound.resource_path.get_file()}))

	# If your Timer is 'One Shot', you might want to restart it here with a new random wait time
	# for truly random intervals between noises:
	# noise_timer.wait_time = randf_range(5.0, 20.0) # Example: Random time between 5 and 20 seconds
	# noise_timer.start()
