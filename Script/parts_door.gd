extends Node3D

@export var open_height: float = 8.0
@export var slide_duration: float = 2.5

@onready var door_mesh: StaticBody3D = $DoorMesh
@onready var detect_area : Area3D = $DetectArea
@onready var door_sound: AudioStreamPlayer3D = get_node_or_null("DoorSound")

var player_in_range: Node3D = null
var is_open: bool = false
var open_pos: Vector3
var door_tween: Tween

func _ready() -> void:
		open_pos = door_mesh.position + Vector3(0, open_height, 0)
		detect_area.body_entered.connect(_on_body_entered)
		detect_area.body_exited.connect(_on_body_exited)
