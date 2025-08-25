extends Node3D

@export var open_angle: float = 90.0
@export var auto_close_time: float = 5.0

var is_open = false
var player_near = false
var player_body = null
var auto_close_timer = 0.0

func _ready():
	# Connect signals from the Area3D
	$RigidBody3D/Area3D.body_entered.connect(_on_body_entered)
	$RigidBody3D/Area3D.body_exited.connect(_on_body_exited)

func _process(delta):
	# Interaction input
	if player_near and Input.is_action_just_pressed("E (Interact)"):
		toggle_door()

	# Handle auto-close
	if is_open:
		auto_close_timer -= delta
		if auto_close_timer <= 0.0:
			close_door()

func _on_body_entered(body):
	if body.name == "Player":
		player_near = true
		player_body = body

func _on_body_exited(body):
	if body.name == "Player":
		player_near = false
		player_body = null

func toggle_door():
	if is_open:
		close_door()
	else:
		open_door()

func open_door():
	if not player_body:
		return

	var door_forward = -global_transform.basis.z.normalized()
	var player_direction = (player_body.global_transform.origin - global_transform.origin).normalized()
	var dot = door_forward.dot(player_direction)

	var target_angle = open_angle if dot >= 0.0 else -open_angle
	$RigidBody3D/Pivot.rotation_degrees.y = target_angle
	$RigidBody3D/CollisionShape3D.disabled = true
	$AudioStreamPlayer3D.play()
	is_open = true
	auto_close_timer = auto_close_time

func close_door():
	$RigidBody3D/Pivot.rotation_degrees.y = 0
	$RigidBody3D/CollisionShape3D.disabled = false
	$AudioStreamPlayer3D.play()
	is_open = false
	auto_close_timer = 0.0
	
