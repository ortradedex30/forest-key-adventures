extends Area2D

@export var enemy_scene: PackedScene
@export var spawn_position: Vector2 = Vector2(900, 120)
@export var spawn_count: int = 1
@export var spawn_spread: float = 42.0
@export var trigger_once: bool = true

var _triggered := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if _triggered and trigger_once:
		return
	if body and body.is_in_group("player"):
		_triggered = true
		if enemy_scene:
			for i in range(max(spawn_count, 1)):
				var e := enemy_scene.instantiate()
				get_parent().add_child(e)
				# Stagger spawns a bit so enemies don't overlap perfectly
				var offset := Vector2(randf_range(-spawn_spread, spawn_spread), randf_range(-spawn_spread, spawn_spread))
				e.global_position = spawn_position + offset
			# Spawn happens at a distance, but the enemy will chase the player.
