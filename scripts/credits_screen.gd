extends Control

@export var title_scene: PackedScene


func _ready() -> void:
	$VBoxContainer/BackButton.pressed.connect(_on_back_button_pressed)


func _on_back_button_pressed() -> void:
	MusicManager.reset_to_calm()
	if title_scene:
		get_tree().change_scene_to_packed(title_scene)
	else:
		get_tree().quit()
