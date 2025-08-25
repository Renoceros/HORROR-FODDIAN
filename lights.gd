# lights.gd
extends Node3D

@onready var hall_a_node: Node3D = $HallA
@onready var hall_b_node: Node3D = $HallB
@onready var hall_c_node: Node3D = $HallC
@onready var hall_d_node: Node3D = $HallD
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var initial_delay_timer: Timer = $Timer # Assuming this is your first timer
@onready var looping_timer: Timer = $Timer2 # Assuming you add a second Timer node for this

# Export variables to easily adjust values in the Inspector
@export_range(10.0, 60.0) var initial_sequence_delay_time := 10.0 # Time until the initial light sequence starts
@export_range(0.1, 2.0) var light_toggle_interval := 1.0           # Interval between each light turning on/off in sequence
@export_range(2.0, 10.0) var all_lights_on_duration := 5.0        # Duration all lights stay on before turning off (after initial sequence)
@export_range(200.0, 400.0) var min_looping_time := 200.0          # Minimum time for the random looping timer
@export_range(200.0, 400.0) var max_looping_time := 400.0          # Maximum time for the random looping timer

# This will store a dictionary for each light: { "node": SpotLight3D, "original_light_energy": float }
var all_halls_lights_data: Array[Array] = [] 

func _ready() -> void:
	# Store all hall nodes in an array for easier iteration
	var hall_nodes = [hall_a_node, hall_b_node, hall_c_node, hall_d_node]
	
	# Populate all_halls_lights_data and ensure lights are initially off (light_energy = 0)
	for hall_node in hall_nodes:
		var lights_in_hall_data: Array = []
		# Iterate through children to find SpotLight3D nodes
		for child in hall_node.get_children():
			if child is SpotLight3D:
				var original_energy_value = child.light_energy # Store the original light_energy value
				child.light_energy = 0.0 # Turn off the light initially by setting light_energy to 0
				
				lights_in_hall_data.append({"node": child, "original_light_energy": original_energy_value})
				
		# Sort lights by their numerical suffix (biggest to smallest)
		# Assumes names like "SpotLight3D1", "SpotLight3D10", etc.
		lights_in_hall_data.sort_custom(func(a: Dictionary, b: Dictionary):
			var num_a = int(a.node.name.replace("SpotLight3D", ""))
			var num_b = int(b.node.name.replace("SpotLight3D", ""))
			return num_a > num_b # For biggest to smallest
		)
		all_halls_lights_data.append(lights_in_hall_data)
		
	# Setup the initial delay timer
	initial_delay_timer.wait_time = initial_sequence_delay_time
	initial_delay_timer.one_shot = true # Ensure it only runs once
	initial_delay_timer.autostart = true # Start automatically when the scene loads
	
	# Connect timer signals
	initial_delay_timer.timeout.connect(_on_initial_delay_timer_timeout)
	looping_timer.timeout.connect(_on_looping_timer_timeout)
	
	# Setup the looping timer (will be started after initial sequence)
	looping_timer.one_shot = true # It will be restarted manually with new random time

func _on_initial_delay_timer_timeout() -> void:
	print("Initial delay timer timed out. Starting light sequence (turning ON).")
	await _perform_initial_light_sequence() # Lights turn on one by one

	print("All lights are ON. Waiting for {duration} seconds before turning OFF.".format({"duration": all_lights_on_duration}))
	await get_tree().create_timer(all_lights_on_duration).timeout # Wait for 5 seconds (or configured duration)
	
	_turn_all_lights_off() # All lights turn off suddenly
	print("All lights turned OFF after initial sequence.")

	# After the initial sequence and turn-off, start the looping timer
	_start_looping_timer()

func _perform_initial_light_sequence() -> void:
	# Determine the maximum number of lights in any hall
	var max_lights_count = 0
	for hall_lights_data in all_halls_lights_data:
		max_lights_count = maxi(max_lights_count, hall_lights_data.size())
		
	print("Total light sequences to perform: {count}".format({"count": max_lights_count}))

	# Iterate from the biggest number of lights down to the smallest
	for i in range(max_lights_count):
		var lights_found_in_this_step = false
		
		# Iterate through all halls to toggle the current light number
		for hall_lights_data in all_halls_lights_data:
			# Check if this hall has a light at the current sorted index
			if i < hall_lights_data.size():
				var light_data = hall_lights_data[i]
				var light_node: SpotLight3D = light_data.node
				
				# Turn ON the light by setting its light_energy back to original
				light_node.light_energy = light_data.original_light_energy 

				lights_found_in_this_step = true
		
		if lights_found_in_this_step:
			audio_player.play() # Play sound for each synchronized step
			await get_tree().create_timer(light_toggle_interval).timeout # Wait for the interval
			
	print("Initial light sequence complete (all lights ON).")

func _turn_all_lights_off() -> void:
	for hall_lights_data in all_halls_lights_data:
		for light_data in hall_lights_data:
			var light_node: SpotLight3D = light_data.node
			light_node.light_energy = 0.0 # Turn OFF
			
	audio_player.play() # Play sound for the global turn off event

func _start_looping_timer() -> void:
	var random_time = randf_range(min_looping_time, max_looping_time)
	looping_timer.wait_time = random_time
	looping_timer.start()
	print("Looping timer started for {time:.2f} seconds.".format({"time": random_time}))

func _on_looping_timer_timeout() -> void:
	print("Looping timer timed out. Toggling all lights.")
	
	# Determine the current state of the lights by checking the first one's light_energy
	# If light_energy is 0, they are "off"; otherwise, they are "on".
	var are_lights_currently_on = false
	if all_halls_lights_data.size() > 0 and all_halls_lights_data[0].size() > 0:
		are_lights_currently_on = all_halls_lights_data[0][0].node.light_energy > 0
		
	# Toggle the state of ALL lights simultaneously
	for hall_lights_data in all_halls_lights_data:
		for light_data in hall_lights_data:
			var light_node: SpotLight3D = light_data.node
			if are_lights_currently_on:
				light_node.light_energy = 0.0 # Turn OFF
			else:
				light_node.light_energy = light_data.original_light_energy # Turn ON
			
	audio_player.play() # Play sound for the global toggle event
	
	# Reset and restart the looping timer for the next cycle
	_start_looping_timer()
