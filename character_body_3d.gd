extends CharacterBody3D

var is_crouching = false

var normal_height = 1.8
var crouch_height = 1.0
var normal_speed = 5.0
var crouch_speed = 2.5

@onready var collider = $CollisionShape3D
@onready var camera = $Camera3D

func _physics_process(delta):
	handle_movement(delta)
	handle_crouch()

func handle_movement(delta):
	var direction = Vector3.ZERO

	if Input.is_action_pressed("move_forward"):
		direction -= transform.basis.z
	if Input.is_action_pressed("move_backward"):
		direction += transform.basis.z
	if Input.is_action_pressed("move_left"):
		direction -= transform.basis.x
	if Input.is_action_pressed("move_right"):
		direction += transform.basis.x

	direction = direction.normalized()
	self.velocity = direction * (crouch_speed if is_crouching else normal_speed)
	move_and_slide()

func handle_crouch():
	if Input.is_action_pressed("crouch"):
		if not is_crouching:
			collider.shape.height = crouch_height
			camera.translation.y = crouch_height
			is_crouching = true
	else:
		if is_crouching:
			collider.shape.height = normal_height
			camera.translation.y = normal_height
			is_crouching = false
