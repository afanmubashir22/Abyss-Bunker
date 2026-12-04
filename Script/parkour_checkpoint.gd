extends Area3D

@export var respawn_marker: Node3D

func _ready() -> void:
		body_entered.connect(_on_body_entered)
		
func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player") and "spawn_position" in body:
				if is_instance_valid(respawn_marker):
						body.spawn_position = respawn_marker.global_position
				else:
						body.spawn_position = global_position
