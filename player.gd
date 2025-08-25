extends RigidBody3D

var mouse_sensitivity := 0.003
var twist_input := 0.0
var pitch_input := 0.0


@onready var twist_pivot := $TwistPivot
@onready var pitch_pivot := $TwistPivot/PitchPivot

# Player movement properties
@export var acceleration_force := 80.0 # Force applied for movement
@export var max_speed := 5.0            # Maximum linear velocity
@export var rotation_speed := 1.5       # Adjust mouse sensitivity for rotation
@export var custom_linear_damp := 5.0    # Custom linear damping to apply

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	# Set physics properties directly in code or via Inspector
	# For better control and consistency, it's often good to set these here
	# or in the RigidBody3D's properties in the Inspector.
	
	# Increase linear_damp to make the body slow down faster
	# This acts like air resistance or general environmental drag.
	# A higher value means more resistance.
	self.linear_damp = custom_linear_damp 
	
	# Increase angular_damp if you want the body's rotation to slow down
	self.angular_damp = 5.0 # Example value, adjust as needed

	# Ensure a good friction value on the RigidBody3D's PhysicsMaterial.
	# If no PhysicsMaterial is assigned, you might want to create one in code
	# or assign it in the Inspector.
	# For demonstration, we'll assume a PhysicsMaterial is set up.
	# If you're relying on default physics, ensure collision shapes have friction.

func _physics_process(delta: float) -> void:
	# --- Movement Input and Force Application ---
	var input_direction := Vector3.ZERO
	var applied_force := Vector3.ZERO

	input_direction.z = Input.get_axis("move_left", "move_right")
	input_direction.x = Input.get_axis("move_backwards", "move_forward")
	
	# Normalize input to prevent faster diagonal movement
	if input_direction.length_squared() > 1.0:
		input_direction = input_direction.normalized()
		
	# Apply force relative to the player's facing direction
	applied_force = twist_pivot.basis * input_direction * acceleration_force

	# Apply force only if current speed is below max_speed
	# This is a common way to limit velocity for character controllers.
	if linear_velocity.length() < max_speed or input_direction.dot(linear_velocity.normalized()) < 0:
		# The 'or' condition allows braking/changing direction even if at max speed
		apply_central_force(applied_force)
	else:
		# If already at max speed in the direction of movement, reduce force or apply negative force
		# This prevents overshooting max_speed slightly and helps in stopping.
		# You could also apply a slight opposing force here to keep it strictly at max_speed.
		pass # The linear_damp will handle the slowing down if no input is given

	# --- Mouse Mode Toggle ---
	if Input.is_action_just_pressed("ui_cancel"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		elif Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			
	# --- Rotation Application ---
	# Apply rotation directly to the pivots for instantaneous camera movement
	# Using 'rotate_y' and 'rotate_x' directly is generally fine for camera pivots
	# as they don't directly affect the RigidBody's physics.
	twist_pivot.rotate_y(twist_input * rotation_speed)
	pitch_pivot.rotate_x(pitch_input * rotation_speed)
	
	# Clamp pitch rotation
	pitch_pivot.rotation.x = clamp(pitch_pivot.rotation.x, deg_to_rad(-90), deg_to_rad(90))
	
	# Reset input values after applying them
	twist_input = 0.0
	pitch_input = 0.0
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			# Store mouse input for use in _physics_process
			twist_input = - event.relative.x * mouse_sensitivity
			pitch_input = - event.relative.y * mouse_sensitivity
