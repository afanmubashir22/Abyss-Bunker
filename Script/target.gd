extends StaticBody3D

@onready var col_shape: CollisionShape3D = $CollisionShape3D

func _ready() -> void:
		add_to_group("target")
func hit() -> void:
		visible = false
		col_shape.set_deferred("disabled", true)
func reset_target() -> void:
		visible = true
		col_shape.set_deferred("disabled", false)
