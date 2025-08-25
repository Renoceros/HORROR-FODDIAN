# Enemy.gd
extends Node3D

@onready var nurse_node: Node3D = $Nurse
@onready var teleport_timer: Timer = $Timer # This is the timer for regular teleport intervals
@onready var fov_check_timer: Timer = Timer.new() # Separate timer for FOV checks
@onready var random_enemy_noise_player: AudioStreamPlayer3D = $RandomEnemyNoisePlayer # Renamed for clarity

# New timer for encounter cooldown
var encounter_cooldown_timer: Timer = Timer.new() 

@export var player_node: Node3D # Drag your player's main node here (e.g., CharacterBody3D)
@export var player_camera: Camera3D
@export var teleport_locations: Array[Vector3]
@export_range(5.0, 30.0) var min_teleport_time := 10.0
@export_range(5.0, 30.0) var max_teleport_time := 20.0
@export_range(0.05, 0.5) var fov_check_interval := 0.1
@export_range(30.0, 90.0) var min_ambient_noise_time := 60.0
@export_range(30.0, 90.0) var max_ambient_noise_time := 60.0
@export_range(0.5, 5.0) var encounter_radius := 1.0 # New: Radius for encounter trigger
@export_range(2.0, 10.0) var encounter_teleport_cooldown_time := 5.0 # New: Time nurse stays out of bounds

var can_teleport := true # Flag to determine if the nurse is currently allowed to perform regular teleport
var is_on_encounter_cooldown := false # New: Flag for encounter cooldown

# Preload the sounds
var jumpscare_sound: AudioStream = preload("res://jumpscare.mp3") # New: Jumpscare sound
var laugh_sound: AudioStream = preload("res://laugh.mp3")
var cansee_sound: AudioStream = preload("res://behindu.mp3")
var whereru_sound: AudioStream = preload("res://whereru.mp3")

var ambient_sounds: Array[AudioStream] = [] # Array of ambient sounds

func _ready() -> void:
	# Essential checks for exported node references
	if player_node == null:
		printerr("Enemy: 'player_node' is not assigned! Assign the player's main node in the Inspector.")
		set_process_mode(Node.PROCESS_MODE_DISABLED)
		return
	if player_camera == null:
		printerr("Enemy: 'player_camera' is not assigned! Assign the player's Camera3D in the Inspector.")
		set_process_mode(Node.PROCESS_MODE_DISABLED)
		return
	if teleport_locations.is_empty():
		printerr("Enemy: 'teleport_locations' is empty! Add teleport points in the Inspector.")
		set_process_mode(Node.PROCESS_MODE_DISABLED)
		return

	# Setup teleport timer
	teleport_timer.one_shot = true
	teleport_timer.timeout.connect(_on_teleport_timer_timeout)
	_start_teleport_timer()

	# Setup FOV check timer
	add_child(fov_check_timer)
	fov_check_timer.wait_time = fov_check_interval
	fov_check_timer.autostart = true
	fov_check_timer.timeout.connect(_on_fov_check_timer_timeout)

	# Setup encounter cooldown timer
	add_child(encounter_cooldown_timer) # Add to scene tree to process
	encounter_cooldown_timer.one_shot = true
	encounter_cooldown_timer.timeout.connect(_on_encounter_cooldown_timer_timeout)

	# Setup ambient noise timer (start after all initial setup)
	_start_ambient_noise_timer()

	# Populate the array of ambient sounds
	ambient_sounds.append(laugh_sound)
	ambient_sounds.append(cansee_sound)
	ambient_sounds.append(whereru_sound)

func _physics_process(delta: float) -> void:
	# Only check for encounter if not already on cooldown
	if not is_on_encounter_cooldown:
		var distance_to_player = nurse_node.global_position.distance_to(player_node.global_position)
		if distance_to_player <= encounter_radius:
			_trigger_encounter()

func _trigger_encounter() -> void:
	print("!!! ENCOUNTER TRIGGERED !!!")
	is_on_encounter_cooldown = true # Activate cooldown immediately
	
	# 1. Play jumpscare audio
	random_enemy_noise_player.stream = jumpscare_sound
	random_enemy_noise_player.play()
	
	# 2. Teleport nurse out of bounds
	nurse_node.global_position = Vector3(0, 20, 0) # Out of sight, out of mind
	
	# 3. Inform GameManager
	Gamemanager.register_encounter()
	
	# 4. Start cooldown timer before resuming normal TP
	encounter_cooldown_timer.wait_time = encounter_teleport_cooldown_time
	encounter_cooldown_timer.start()
	print("Nurse teleported out of bounds. Cooldown for {time:.2f} seconds.".format({"time": encounter_teleport_cooldown_time}))

func _on_encounter_cooldown_timer_timeout() -> void:
	# Cooldown finished, Nurse can return to normal routine
	is_on_encounter_cooldown = false
	# Teleport nurse back to a valid location after cooldown, ready for next routine
	_perform_teleport() # This will place her at a random teleport location and restart the regular timer
	print("Encounter cooldown over. Nurse resumed normal teleport routine.")

func _on_teleport_timer_timeout() -> void:
	if not is_on_encounter_cooldown and can_teleport:
		_perform_teleport()
	else:
		# If nurse is visible or on encounter cooldown, cannot teleport.
		# Restart the timer to try again after the current wait_time has passed.
		print("Nurse is visible or on encounter cooldown, cannot perform regular teleport. Restarting timer for next attempt.")
		_start_teleport_timer()

func _perform_teleport() -> void:
	if teleport_locations.is_empty():
		return

	var chosen_location = teleport_locations[randi() % teleport_locations.size()]
	if teleport_locations.size() > 1:
		while chosen_location.is_equal_approx(nurse_node.global_position) or chosen_location.is_equal_approx(Vector3(0, 20, 0)):
			chosen_location = teleport_locations[randi() % teleport_locations.size()]
			if teleport_locations.size() == 1:
				break

	nurse_node.global_position = chosen_location
	nurse_node.global_rotation.y = randf_range(0.0, PI * 2.0)

	# Play laugh sound if not just coming off an encounter cooldown
	# We use a check to ensure it doesn't overlap with the jumpscare sound
	if not is_on_encounter_cooldown:
		random_enemy_noise_player.stream = laugh_sound
		random_enemy_noise_player.play()

	print("Nurse teleported to: {pos} with Y rotation: {rot_deg:.2f} degrees.".format({
		"pos": chosen_location,
		"rot_deg": rad_to_deg(nurse_node.global_rotation.y)
	}))

	_start_teleport_timer()

func _start_teleport_timer() -> void:
	var random_time = randf_range(min_teleport_time, max_teleport_time)
	teleport_timer.wait_time = random_time
	teleport_timer.start()
	print("Next regular teleport attempt in: {time:.2f} seconds.".format({"time": random_time}))

func _on_fov_check_timer_timeout() -> void:
	# Only check FOV if not on encounter cooldown
	if not is_on_encounter_cooldown:
		_check_fov_and_los()
	else:
		can_teleport = true # During encounter cooldown, regular TP is suppressed anyway

func _check_fov_and_los() -> void:
	if player_camera == null:
		can_teleport = true
		return

	var nurse_pos = nurse_node.global_position
	var camera_pos = player_camera.global_position

	if not player_camera.is_position_in_frustum(nurse_pos):
		can_teleport = true
		return

	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.new()
	query.from = camera_pos
	query.to = nurse_pos
	query.exclude = [nurse_node, player_node] # Exclude player too, so it doesn't block LOS

	var result = space_state.intersect_ray(query)

	if result.is_empty():
		can_teleport = false
	else:
		can_teleport = true

func _start_ambient_noise_timer() -> void:
	var ambient_noise_timer = Timer.new()
	add_child(ambient_noise_timer)
	ambient_noise_timer.one_shot = true
	ambient_noise_timer.wait_time = randf_range(min_ambient_noise_time, max_ambient_noise_time)
	ambient_noise_timer.timeout.connect(_on_ambient_noise_timer_timeout)
	ambient_noise_timer.start()
	print("Next ambient noise in: {time:.2f} seconds.".format({"time": ambient_noise_timer.wait_time}))

func _on_ambient_noise_timer_timeout() -> void:
	if ambient_sounds.size() > 0:
		# Don't play ambient noise if a jumpscare is currently playing
		if not random_enemy_noise_player.playing or random_enemy_noise_player.stream != jumpscare_sound:
			random_enemy_noise_player.stream = ambient_sounds[randi() % ambient_sounds.size()]
			random_enemy_noise_player.play()
			print("Played ambient noise: {sound}".format({"sound": random_enemy_noise_player.stream.resource_path.get_file()}))

	_start_ambient_noise_timer()
