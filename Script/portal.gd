extends Node3D

@export var target_point: Node3D
@export var required_crystals: int = 0
@onready var teleport_area: Area3D = $TeleportArea

func _ready() -> void:
		teleport_area.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player") and is_instance_valid(target_point):
				if body.crystals_collected < required_crystals:
						body.show_message("Collect the crystal first!", 2.0)
						return
				body.global_position = target_point.global_position
				if "spawn_position" in body:
								body.spawn_position = target_point.global_position
				body.velocity = Vector3.ZERO
				body.show_message("Teleported!", 1.5)
