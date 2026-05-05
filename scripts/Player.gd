extends CharacterBody2D

@export var speed: float = 120.0
@export var death_screen_scene: PackedScene

var _dying: bool = false

func _ready() -> void:
	add_to_group("player")
	
func _physics_process(_delta: float) -> void:
	if _dying:
		return

	var input_dir := Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)

	if input_dir.length() > 0.0:
		input_dir = input_dir.normalized()

	velocity = input_dir * speed
	move_and_slide()

	for i in range(get_slide_collision_count()):
		var collision := get_slide_collision(i)
		if collision == null:
			continue
		var collider := collision.get_collider()
		if collider != null and collider.is_in_group("enemy"):
			die()
			break

func die() -> void:
	# Guard against multiple hits in the same frame / during scene changes.
	if _dying:
		return
	_dying = true

	# Stop movement/input immediately.
	set_physics_process(false)
	velocity = Vector2.ZERO

	# Always play death SFX if MusicManager exists
	if is_instance_valid(get_node_or_null("/root/MusicManager")):
		MusicManager.play_death()

	var tree := get_tree()
	if tree == null:
		return

	# ✅ If we're reloading the current level directly, force calm music to restart now.
	# (MusicManager is an autoload, so it survives reload_current_scene.)
	if death_screen_scene == null:
		if is_instance_valid(get_node_or_null("/root/MusicManager")):
			MusicManager.reset_to_calm(true)

	# Defer scene change so we don't crash if this node gets removed mid-frame.
	if death_screen_scene != null:
		tree.call_deferred("change_scene_to_packed", death_screen_scene)
	else:
		tree.call_deferred("reload_current_scene")

# Backwards-compatibility for any older callers
func _on_hit_by_enemy() -> void:
	die()
