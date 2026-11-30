extends Area3D

@export  var spin_speed: float = 2.0
@onready var pickup_sound: AudioStreamPlayer =  get_node_or_null("PickupSound")

var player_in_range:Node3D = null
var picked_up: bool = false

func _ready() -> void:
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)
func _process(delta: float) -> void:
		rotate_y(spin_speed * delta)
func _on_body_entered(body: Node3D) -> void:
		if body.is_in_group("player") and not picked_up:
				player_in_range = body
				body.show_message("Press[E] to pickup Key", 1.5)
func _on_body_exited(body: Node3D) -> void:
		if body == player_in_range:
				player_in_range = null
func _unhandled_input(event: InputEvent) -> void:
		if player_in_range != null and not picked_up:
				if event is InputEventKey and event.pressed and event.keycode == KEY_E:
						pick_up()
func pick_up() -> void:
		picked_up = true
		player_in_range.pickup_key()
		visible = false
		if is_instance_valid(pickup_sound) and pickup_sound.stream != null:
				pickup_sound.play()
				await pickup_sound.finished
		queue_free()
