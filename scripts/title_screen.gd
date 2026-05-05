extends CanvasLayer

@export var intro_cutscene_scene: PackedScene
signal start_game

func _on_play_button_pressed() -> void:
	start_game.emit()
	get_tree().paused = false

	MusicManager.reset_to_calm()

	if intro_cutscene_scene:
		get_tree().change_scene_to_packed(intro_cutscene_scene)
