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
		
func _on_body_entered(body: Node3D) -> void:
		if is_open: 
				return
		if body.is_in_group("player"):
				player_in_range = body
				check_door_status(body)
				
func _on_body_exited(body: Node3D) -> void:
		if body == player_in_range:
				player_in_range = null

func _process(_delta: float) -> void:
		if is_open or player_in_range == null:
				return
				
		if Input.is_action_just_pressed("interact"):
				if has_all_parts(player_in_range):
						open_door()
				else:
						check_door_status(player_in_range)
		
func has_all_parts(player: Node3D) -> bool:
	return player.has_sparkplug and player.has_screw and player.has_wire_cutter
func check_door_status(player: Node3D) -> void:
		if has_all_parts(player):
				player.show_message("Press E  to repair and open door")
				return
		var missing: Array[String] = []
		if not player.has_sparkplug:
				missing.append("Sparkplug")
		if not player.has_screw:
				missing.append("Screw")
		if not player.has_wire_cutter:
				missing.append("Wire Cutter")
		player.show_message("Missing parts: "+", ".join(missing))

func open_door() -> void:
		if not is_inside_tree():
				return
		is_open = true
		player_in_range.show_message("Door Repaired & Unlocked!")
		
		if door_tween:
				door_tween.kill()
		if is_instance_valid(door_sound) and door_sound.is_inside_tree() and door_sound.stream != null:
				door_sound.play()
		door_tween = create_tween()
		door_tween.tween_property(door_mesh, "position", open_pos, slide_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
