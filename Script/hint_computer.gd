extends Node3D

@export_multiline var hint_text: String = "SYSTEM HINT:\nType your hint here."

@onready var interact_area: Area3D = $InteractArea
@onready var hint_ui: CanvasLayer = $HintUI
@onready var hint_label: Label = $HintUI/Panel/HintLabel

var player: Node3D = null
var player_in_range: bool = false
var is_open: bool = false

func _ready() -> void:
		hint_ui.visible = false
		hint_label.text = hint_text + "\n\n[Press E to Close]"
		interact_area.body_entered.connect(_on_body_entered)
		interact_area.body_exited.connect(_on_body_exited)
		
func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player"):
				player_in_range = true
				player = body
				player.show_message("Press E to read computer", 2.0)
				
func _on_body_exited(body: Node3D) -> void:
		if body.is_in_group("player"):
				player_in_range = false
				if is_open:
						close_computer()
func _unhandled_input(event: InputEvent) -> void:
		if player_in_range and event is InputEventKey and event.pressed and not event.is_echo():
				if event.keycode == KEY_E:
						if is_open:
								close_computer()
						else:
								open_computer()
func open_computer() -> void:
		is_open = true
		hint_ui.visible = true
		if is_instance_valid(player):
				player.set_physics_process(false)
func close_computer() -> void:
		is_open = false
		hint_ui.visible = false
		if is_instance_valid(player):
				player.set_physics_process(true)
