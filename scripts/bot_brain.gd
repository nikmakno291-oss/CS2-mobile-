extends CharacterBody3D
class_name BotBrain

## Game-only navigation using NavigationAgent3D.

@export var move_speed: float = 3.2
@export var decision_interval: float = 1.0
@onready var navigation: NavigationAgent3D = $NavigationAgent3D
var decision_timer: float = 0.0
var destination: Vector3

func _ready() -> void:
	destination = global_position
	navigation.path_desired_distance = 0.5
	navigation.target_desired_distance = 0.8

func set_objective_point(point: Vector3) -> void:
	destination = point
	navigation.target_position = destination

func _physics_process(delta: float) -> void:
	decision_timer -= delta
	if decision_timer <= 0.0:
		decision_timer = decision_interval
		if navigation.is_navigation_finished():
			navigation.target_position = destination
	if navigation.is_navigation_finished():
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)
	else:
		var next_point := navigation.get_next_path_position()
		var direction := global_position.direction_to(next_point)
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()
