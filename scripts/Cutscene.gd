extends Control

@export var lines: Array[String] = []

# Preferred: drag-drop Level1.tscn here (optional)
@export var next_scene_packed: PackedScene

# Fallback: if you forget to assign a PackedScene, this will be used
@export_file("*.tscn") var next_scene_path: String = "res://scenes/Level1.tscn"

# Optional: if set, this takes priority at the end
@export var credits_scene: PackedScene

@onready var label: Label = get_node_or_null("Label") as Label
var index := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process_input(true)
	set_process_unhandled_input(true)
	set_process_unhandled_key_input(true)

	focus_mode = Control.FOCUS_ALL
	grab_focus()

	if label:
		if lines.size() > 0:
			label.text = lines[index]
		else:
			label.text = "Press SPACE to continue"

func _input(event: InputEvent) -> void:
	_handle_advance(event)

func _unhandled_key_input(event: InputEvent) -> void:
	_handle_advance(event)

func _handle_advance(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
		return

	var advance := false

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			advance = true

	if event.is_action_pressed("ui_accept"):
		advance = true

	if not advance:
		return

	index += 1

	# Show next line
	if index < lines.size():
		if label:
			label.text = lines[index]
		return

	# Finished: change scene safely
	if credits_scene:
		get_tree().change_scene_to_packed(credits_scene)
		return

	if next_scene_packed:
		get_tree().change_scene_to_packed(next_scene_packed)
		return

	# Fallback to path (works even if you forgot to set the inspector field)
	if next_scene_path != "" and ResourceLoader.exists(next_scene_path):
		get_tree().change_scene_to_file(next_scene_path)
		return

	# Last resort
	get_tree().quit()
