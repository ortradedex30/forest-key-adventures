extends Area2D

@export var speed: float = 220.0
@export var lifetime: float = 3.0

var _velocity: Vector2 = Vector2.ZERO

func setup(direction: Vector2) -> void:
	_velocity = direction.normalized() * speed

func _ready() -> void:
	add_to_group("enemy") # so it is treated as a hazard
	body_entered.connect(_on_body_entered)
	# Auto-cleanup
	get_tree().create_timer(lifetime).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	global_position += _velocity * delta

func _on_body_entered(body: Node) -> void:
	if body and body.is_in_group("player"):
		if body.has_method("die"):
			body.die()
		queue_free()
