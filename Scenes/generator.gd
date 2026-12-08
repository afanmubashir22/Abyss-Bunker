extends Node3D

@export var required_fuel: int = 2
@export var vibration_intensity: float = 0.03
@export var target_gate: Node3D
@export var gate_open_height: float = 8.0
@export var gate_slide_duration: float = 3.0

@onready var machine_mesh: StaticBody3D = $MachineMesh
@onready var detect_area: Area3D = $DetectArea
@onready var engine_sound: AudioStreamPlayer3D = get_node_or_null("EngineSound")

var player_in_range: Node = null
var is_running: bool = false
var base_mesh_pos: Vector3

func _ready() -> void:
		base_mesh_pos = machine_mesh.position
		detect_area.body_entered.connect(_on_body_entered)
		detect_area.body_exited.connect(_on_body_exited)
		
func _on_body_entered(body: Node3D) -> void:
		if is_running:
			return
		if body.is_in_group("player"):
				player_in_range = body
				check_status(body)

func _on_body_exited(body: Node3D) -> void:
		if body == player_in_range:
				player_in_range = null
				
func _process(_delta: float) -> void:
		if is_running:
				machine_mesh.position = base_mesh_pos + Vector3(
						randf_range(-vibration_intensity, vibration_intensity),
						randf_range(-vibration_intensity * 0.5, vibration_intensity * 0.5),
						randf_range(-vibration_intensity, vibration_intensity)
				)
				return
		if player_in_range == null:
				return
				
		if Input.is_action_just_pressed("interact"):
				if player_in_range.fuel_cans >= required_fuel:
						start_machine()
				else:
						check_status(player_in_range)
func check_status(player: Node3D) -> void:
		var missing = required_fuel - player.fuel_cans
		if missing <= 0:
				player.show_message("Press E to fuel and start machine")
		else:
				player.show_message("Need " + str(missing) + " more fuel can(s) to start")
func start_machine() -> void:
		if not is_inside_tree():
				return
		is_running = true
		player_in_range.fuel_cans -= required_fuel
		player_in_range.show_message("Power restored! Gate opening...")
		if player_in_range.has_method("advance_objective"):
				player_in_range.advance_objective(3)
		if is_instance_valid(engine_sound) and engine_sound.is_inside_tree() and engine_sound.stream != null:
				engine_sound.play()
				
		if is_instance_valid(target_gate):
				var open_pos = target_gate.position + Vector3(0, gate_open_height, 0)
				var tween = create_tween()
				tween.tween_property(target_gate, "position", open_pos, gate_slide_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
