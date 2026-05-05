extends Node2D

@export var dialog_text: String = "A group of thieves ran east with the key. Be careful!"

# --- Simple wandering movement (no pathfinding needed) ---
@export var wander_enabled: bool = true
@export var move_speed: float = 35.0
@export var roam_radius: float = 80.0           # how far from starting point the NPC can roam
@export var pause_time_min: float = 0.4
@export var pause_time_max: float = 1.2

@onready var area: Area2D = $Area2D

var _origin: Vector2
var _target: Vector2
var _pause_timer: float = 0.0


func _ready() -> void:
	randomize()
	_origin = global_position
	_pick_new_target()
	_pause_timer = 0.0

	# Dialog trigger
	if area and not area.body_entered.is_connected(_on_area_body_entered):
		area.body_entered.connect(_on_area_body_entered)


func _process(delta: float) -> void:
	if not wander_enabled:
		return

	# Pause between moves
	if _pause_timer > 0.0:
		_pause_timer -= delta
		return

	var to_target := _target - global_position
	var dist := to_target.length()

	if dist < 4.0:
		# Arrived: pause, then pick a new target
		_pause_timer = randf_range(pause_time_min, pause_time_max)
		_pick_new_target()
		return

	var step := to_target.normalized() * move_speed * delta
	if step.length() > dist:
		step = to_target
	global_position += step


func _pick_new_target() -> void:
	# Random point within a circle around origin
	var angle := randf() * TAU
	var r := sqrt(randf()) * roam_radius
	_target = _origin + Vector2(cos(angle), sin(angle)) * r


func _on_area_body_entered(body: Node) -> void:
	if body == null:
		return

	if body.is_in_group("player"):
		var dialogs := get_tree().get_nodes_in_group("dialog_ui")
		if dialogs.is_empty():
			return

		var dialog := dialogs[0]
		var cam := get_viewport().get_camera_2d()

		if cam:
			var screen_pos: Vector2 = cam.unproject_position(global_position)
			dialog.position = screen_pos + Vector2(0, -40)

		dialog.show_text(dialog_text)
