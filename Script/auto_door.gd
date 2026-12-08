extends Node3D

@export var open_height: float = 8.0
@export var slide_duration: float = 3.0

@onready var door_mesh: StaticBody3D = $DoorMesh
@onready var detect_area: Area3D = $DetectArea
@onready var door_sound: AudioStreamPlayer3D = get_node_or_null("DoorSound")

var closed_pos: Vector3
var open_pos: Vector3
var door_tween: Tween

func _ready() -> void:
		closed_pos = door_mesh.position
		open_pos = closed_pos + Vector3(0, open_height, 0)
		detect_area.body_entered.connect(_on_body_entered)
		detect_area.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player"):
				move_door(open_pos)
				
func _on_body_exited(body: Node3D) -> void:
		if body.is_in_group("player"):
				move_door(closed_pos)
				
func move_door(target_pos: Vector3) -> void:
		if not is_inside_tree():
				return
		if door_tween:
				door_tween.kill()
		if is_instance_valid(door_sound)  and door_sound.is_inside_tree() and door_sound.stream != null:
				door_sound.play()
		
		door_tween = create_tween()
		door_tween.tween_property(door_mesh, "position", target_pos, slide_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
