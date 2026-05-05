extends Node2D

@export var detection_radius: float = 180.0
@export var fire_interval: float = 0.8
@export var rotate_toward_player: bool = true

# Assign your projectile scene in the Inspector (e.g., res://scenes/Projectile.tscn)
@export var projectile_scene: PackedScene

# Optional: if you have a child Node2D named "Muzzle", projectiles will spawn there.
@export var use_muzzle_if_present: bool = true

@onready var detection_area: Area2D = $DetectionArea
@onready var detection_collision: CollisionShape2D = $DetectionArea/CollisionShape2D
@onready var timer: Timer = $Timer

var _player: Node2D = null
var _can_fire: bool = false
var _muzzle: Node2D = null


func _ready() -> void:
	# Optional muzzle support (won't error if it doesn't exist)
	if use_muzzle_if_present:
		_muzzle = get_node_or_null("Muzzle") as Node2D

	# Ensure the detection shape exists and is a CircleShape2D with your radius
	_ensure_detection_circle()

	# Configure timer
	timer.wait_time = fire_interval
	timer.one_shot = false

	# Connect signals safely (prevents double-connect errors)
	if not detection_area.body_entered.is_connected(_on_body_entered):
		detection_area.body_entered.connect(_on_body_entered)
	if not detection_area.body_exited.is_connected(_on_body_exited):
		detection_area.body_exited.connect(_on_body_exited)
	if not timer.timeout.is_connected(_on_timer_timeout):
		timer.timeout.connect(_on_timer_timeout)

	timer.stop()


func _process(_delta: float) -> void:
	if rotate_toward_player and is_instance_valid(_player):
		look_at(_player.global_position)


func _ensure_detection_circle() -> void:
	# If no shape exists, create one
	if detection_collision.shape == null:
		var new_shape := CircleShape2D.new()
		new_shape.radius = detection_radius
		detection_collision.shape = new_shape
		return

	# If shape exists, make sure it's a CircleShape2D and set its radius
	var shape: Shape2D = detection_collision.shape
	if shape is CircleShape2D:
		(shape as CircleShape2D).radius = detection_radius
	else:
		# Replace non-circle shapes with a circle so the turret works consistently
		var circle := CircleShape2D.new()
		circle.radius = detection_radius
		detection_collision.shape = circle


func _on_body_entered(body: Node) -> void:
	# Detect player by group OR by name fallback
	if body == null:
		return

	if body.is_in_group("player") or body.name == "Player":
		_player = body as Node2D
		_can_fire = true
		if timer.is_stopped():
			timer.start()


func _on_body_exited(body: Node) -> void:
	if body == null:
		return

	if body == _player:
		_player = null
		_can_fire = false
		timer.stop()


func _on_timer_timeout() -> void:
	if not _can_fire:
		return

	if not is_instance_valid(_player):
		_can_fire = false
		timer.stop()
		return

	if projectile_scene == null:
		push_warning("Turret.gd: projectile_scene is not assigned in the Inspector.")
		return

	var projectile: Node = projectile_scene.instantiate()

	# Spawn location: Muzzle if present, otherwise turret position
	var spawn_pos: Vector2 = global_position
	if is_instance_valid(_muzzle):
		spawn_pos = _muzzle.global_position

	# Add projectile to the current scene (preferred) or this turret as fallback
	var scene_root: Node = get_tree().current_scene
	if scene_root != null:
		scene_root.add_child(projectile)
	else:
		add_child(projectile)

	# Place it
	if projectile is Node2D:
		(projectile as Node2D).global_position = spawn_pos
		(projectile as Node2D).rotation = ( _player.global_position - spawn_pos ).angle()

	# If your projectile supports a direction/velocity API, set it automatically
	# (This won't error if those don’t exist.)
	var dir: Vector2 = (_player.global_position - spawn_pos).normalized()

	# Preferred API for this project (Projectile.gd)
	if projectile.has_method("setup"):
		projectile.call("setup", dir)
	elif projectile.has_method("set_direction"):
		projectile.call("set_direction", dir)
	elif projectile.has_method("set_velocity"):
		# Common pattern: set_velocity(Vector2)
		projectile.call("set_velocity", dir)
	elif "direction" in projectile:
		projectile.direction = dir
	elif "velocity" in projectile:
		# If it expects velocity magnitude, multiply dir by whatever speed you use in that script
		projectile.velocity = dir


	if projectile.has_method("set_direction"):
		projectile.call("set_direction", dir)
	elif projectile.has_method("set_velocity"):
		# Common pattern: set_velocity(Vector2)
		projectile.call("set_velocity", dir)
	elif "direction" in projectile:
		projectile.direction = dir
	elif "velocity" in projectile:
		# If it expects velocity magnitude, multiply dir by whatever speed you use in that script
		projectile.velocity = dir
