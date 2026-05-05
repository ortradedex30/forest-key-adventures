extends CanvasLayer

@onready var panel: Panel = $Panel
@onready var label: Label = $Panel/MarginContainer/Label

var _visible: bool = false

func _ready() -> void:
    panel.visible = false
    add_to_group("dialog_ui")

func show_text(text: String) -> void:
    label.text = text
    panel.visible = true
    _visible = true

func _process(delta: float) -> void:
    if _visible and Input.is_action_just_pressed("ui_accept"):
        panel.visible = false
        _visible = false

