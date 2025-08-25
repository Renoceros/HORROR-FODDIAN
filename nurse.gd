extends Node3D

@export var target_path: NodePath
var player

@onready var agent = $NavigationAgent3D

func _ready():
	player = get_node(target_path)
	agent.set_target_position(player.global_transform.origin)

func _physics_process(delta):
	if not player or not agent.is_navigation_finished():
		agent.set_target_position(player.global_transform.origin)

	var next_path_point = agent.get_next_path_position()
	var direction = (next_path_point - global_transform.origin).normalized()
	var speed = 2.0
	global_translate(direction * speed * delta)
	
	
