extends Node3D

@onready var interact_area: Area3D = $InteractArea

var player: Node3D = null
var player_in_range: bool = false

func _ready() -> void:
		interact_area.body_entered.connect(_on_body_entered)
		interact_area.body_exited.connect(_on_body_exited)
func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player"):
				player_in_range = true
				player = body
				player.show_message("Press E to pick up gun", 2.0)
func _on_body_exited(body: Node3D) -> void:
		if body.is_in_group("player"):
				player_in_range = false
func _unhandled_input(event: InputEvent)-> void:
		if player_in_range and event is InputEventKey and event.pressed and not event.is_echo():
				if event.keycode == KEY_E and is_instance_valid(player):
						player.pickup_gun()
						queue_free()
