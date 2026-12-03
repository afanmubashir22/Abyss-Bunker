extends Node3D

@export var open_height: float = 7.0
@onready var door_mesh: StaticBody3D = $DoorMesh

func _ready() -> void:
		add_to_group("shooting_door")
		
func open_door() -> void:
		var target_pos = door_mesh.position + Vector3(0, open_height, 0)
		var tween = create_tween()
		tween.tween_property(door_mesh, "position", target_pos, 1.2).set_trans(Tween.TRANS_SINE)
