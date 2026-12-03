extends Node3D

@export var reward_crowbar: Node3D
@onready var interact_area: Area3D = $InteractArea

var player: Node3D = null
var player_in_range: bool = false
var completed: bool = false

func _ready() -> void:
		interact_area.body_entered.connect(_on_body_entered)
		interact_area.body_exited.connect(_on_body_exited)
		if is_instance_valid(reward_crowbar):
				reward_crowbar.visible = false
				reward_crowbar.process_mode = Node.PROCESS_MODE_DISABLED
				
func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player") and not completed:
				player_in_range = true
				player = body
				if player.boost_timer_active:
						player.show_message("Press E to Stop TIMER & UNLOCK CROWBAR!", 2.0)
func _on_body_exited(body: Node3D) -> void:
		if body.is_in_group("player"):
				player_in_range = false

func _unhandled_input(event: InputEvent) -> void:
		if player_in_range and not completed and event is InputEventKey and event.pressed and not event.is_echo():
				if event.keycode == KEY_E and is_instance_valid(player):
						if player.boost_timer_active:
								completed = true
								player.complete_speed_challenge()
								if is_instance_valid(reward_crowbar):
										reward_crowbar.visible = true
										reward_crowbar.process_mode = Node.PROCESS_MODE_INHERIT
