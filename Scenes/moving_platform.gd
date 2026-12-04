extends AnimatableBody3D

@export var move_offset: Vector3 = Vector3(5.0, 0.0, 0.0)
@export var move_speed: float = 2.0
@export var time_offset: float = 0.0

var start_pos: Vector3
var elapsed: float = 0.0

func _ready() -> void:
		start_pos = global_position
		elapsed = time_offset
		
func _physics_process(delta: float) -> void:
		elapsed += delta *  move_speed
		var weight: float = (sin(elapsed) + 1.0) * 0.5
		global_position = start_pos.lerp(start_pos + move_offset, weight)
