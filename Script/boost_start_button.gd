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
				player.show_message("Press E for SUPER SPEED (10s Chanllange)", 2.0)
func _on_body_exited(body: Node) -> void:
		if body.is_in_group("playrer"):
				player_in_range = false
func _unhandled_input(event: InputEvent) -> void:
		if player_in_range and event is InputEventKey and event.pressed and not event.is_echo():
				if event.keycode == KEY_E and is_instance_valid(player):
						if not player.boost_timer_active:
								player.start_speed_challange(10.0)
								
