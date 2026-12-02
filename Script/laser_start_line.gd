extends Area3D

@export var time_limit: float = 21.0
var triggered: bool = false

func _ready() -> void:
		body_entered.connect(_on_body_entered)
		
func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player") and not triggered:
				triggered = true
				body.start_laser_timer(time_limit)
