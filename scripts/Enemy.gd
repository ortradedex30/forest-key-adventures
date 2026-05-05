extends CharacterBody2D

@export var patrol_speed: float = 40.0
@export var chase_speed: float = 90.0
@export var patrol_distance: float = 150.0
@export var detection_radius: float = 260.0
@export var use_navigation: bool = false

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D if has_node("NavigationAgent2D") else null

var _start_pos: Vector2
var _dir: int = 1
var _player: Node2D = null

enum State { PATROL, CHASE }
var state: State = State.PATROL


func _ready() -> void:
	add_to_group("enemy")
	_start_pos = global_position
	_player = get_tree().get_first_node_in_group("player")
	if nav_agent:
		# Keep the enemy responsive but not jittery.
		nav_agent.path_desired_distance = 6.0
		nav_agent.target_desired_distance = 6.0
		# Let Godot build navigation in the scene; no extra setup needed.


func _physics_process(delta: float) -> void:
	if state == State.PATROL:
		_patrol(delta)
		_check_for_player()
	elif state == State.CHASE:
		_chase(delta)
		_check_lost_player()

	move_and_slide()


func _patrol(_delta: float) -> void:
	var offset: float = global_position.x - _start_pos.x
	if abs(offset) >= patrol_distance:
		_dir *= -1
	velocity = Vector2(_dir * patrol_speed, 0.0)


func _chase(_delta: float) -> void:
	# Refresh player ref if it went invalid (scene change, respawn, etc.)
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node2D

	if _player:
		var to_player: Vector2 = _player.global_position - global_position

		# If navigation is enabled AND we actually have a usable path, follow it.
		if use_navigation and nav_agent:
			nav_agent.target_position = _player.global_position

			# When there is no NavigationRegion2D/navmesh (or no path), the agent will
			# usually return the current position as the "next" point. In that case,
			# fall back to a simple direct chase so enemies don't freeze.
			var next_pos: Vector2 = nav_agent.get_next_path_position()
			var to_next: Vector2 = next_pos - global_position

			var has_path := to_next.length() > 1.0 and not nav_agent.is_navigation_finished()
			if has_path:
				velocity = to_next.normalized() * chase_speed
			else:
				if to_player.length() > 1.0:
					velocity = to_player.normalized() * chase_speed
				else:
					velocity = Vector2.ZERO
		else:
			# Direct chase (works in any level, even without navigation)
			if to_player.length() > 1.0:
				velocity = to_player.normalized() * chase_speed
			else:
				velocity = Vector2.ZERO
	else:
		velocity = Vector2.ZERO


func _check_for_player() -> void:
	if _player and global_position.distance_to(_player.global_position) <= detection_radius:
		if state != State.CHASE:
			state = State.CHASE
			MusicManager.enemy_started_chasing()


func _check_lost_player() -> void:
	if not _player:
		state = State.PATROL
		return

	if global_position.distance_to(_player.global_position) > detection_radius * 1.5:
		state = State.PATROL
		_start_pos = global_position
		MusicManager.enemy_stopped_chasing()
