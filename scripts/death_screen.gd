extends Control

@export var level_scene: PackedScene
@export var title_scene: PackedScene


func _ready() -> void:
	$VBoxContainer/RetryButton.pressed.connect(_on_retry_pressed)
	$VBoxContainer/TitleButton.pressed.connect(_on_title_pressed)


func _on_retry_pressed() -> void:
	MusicManager.reset_to_calm()
	if level_scene:
		get_tree().change_scene_to_packed(level_scene)
	else:
		get_tree().reload_current_scene()


func _on_title_pressed() -> void:
	MusicManager.reset_to_calm()
	if title_scene:
		get_tree().change_scene_to_packed(title_scene)
	else:
		get_tree().quit()
