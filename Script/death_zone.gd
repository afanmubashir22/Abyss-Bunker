extends Area3D

var triggered: bool = false

func _ready() -> void:
		body_entered.connect(_on_body_entered)
		
func _on_body_entered(body: Node3D) -> void:
		if triggered:
				return
		if body.is_in_group("player"):
				triggered = true
				set_deferred("monitoring", false)
				get_tree().call_deferred("current_scene")
