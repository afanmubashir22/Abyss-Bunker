extends Node3D

@export var open_height: float = 7.2
@export var open_duration: float = 1.5

@onready var  gate_mesh: StaticBody3D = $GateMesh
@onready var interact_area: Area3D = $InteractArea
@onready var open_sound: AudioStreamPlayer3D = get_node_or_null("OpenSound")

var player_in_range: Node3D = null
var is_open: bool = false

func _ready() -> void:
		interact_area.body_entered.connect(_on_body_entered)
		interact_area.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player") and not is_open:
				player_in_range = body
				if body.has_key:
						body.show_message("Press [E] to unlock Gate", 2.0)
				else:
						body.show_message("Locked! You need a key.", 2.0)

func _on_body_exited(body: Node3D) -> void:
		if body == player_in_range:
				player_in_range = null

func _unhandled_input(event: InputEvent) -> void:
		if player_in_range != null and  not is_open:
				if event is InputEventKey and event.pressed and event.keycode == KEY_E:
						if player_in_range.has_key:
								open_gate()
						else:
								player_in_range.show_message("Locked! Find the key first.", 2.0)

func open_gate() -> void:
		is_open = true
		player_in_range.show_message("Gate Unlocked!", 2.0)
		
		if is_instance_valid(open_sound) and open_sound.stream != null:
				open_sound.play()
				
		var target_pos = gate_mesh.position + Vector3(0, open_height, 0)
		var tween = create_tween()
		tween.tween_property(gate_mesh, "position", target_pos, open_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
