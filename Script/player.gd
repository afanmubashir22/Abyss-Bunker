extends CharacterBody3D
@export var walk_speed: float = 10.0
@export var sprint_speed: float = 20
@export var jump_velocity: float = 10.0
@export var mouse_sensitivity: float = 0.003
@export var fall_death_height: float = -90.0
@export var crouch_speed: float = 8.0
@export var crouch_depth: float = 2.0
@export var crouch_lerp_speed: float = 10.0
@export var climb_speed: float = 4.0
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var crosshair: ColorRect = $HUD/Crosshair
@onready var hand_gun: Node3D = $Head/Camera3D/HandGun
@onready var gun_ray: RayCast3D = $Head/Camera3D/GunRay
@onready var flashlight: SpotLight3D = $Head/Camera3D/HandFlashlight/SpotLight3D
@onready var crystal_label: Label = %CrystalLabel
@onready var gun_sound: AudioStreamPlayer = $GunSoundPlayer
@onready var tick_sound: AudioStreamPlayer = get_node_or_null("TickSound")
@onready var bgm_player: AudioStreamPlayer = $BGMPlayer
@onready var hand_flashlight: Node3D = $Head/Camera3D/HandFlashlight
@onready var hand_screwdriver: Node3D = $Head/Camera3D/HandScrewdriver
@onready var hand_crowbar = $Head/Camera3D/HandCrowbar
@onready var jump_sound: AudioStreamPlayer = $JumpSoundPlayer
@onready var timer_label: Label = %TimerLabel
@onready var objectives: Array[String] = [
				"OBJECTIVE 1:\nFind something to pry open the sealed panels.",
				"OBJECTIVE 2:\nLocate a heavy tool capable of forcing vents.",
				"OBJECTIVE 3:\nThe bunker is dead. Find fuel and restore power.",
				"OBJECTIVE 4:\nAccess the locked locker room through the vents",
				"OBJECTIVE 5:\nSurvive the laser grid, cross the maze, and secure the Keycard.",
				"OBJECTIVE 6:\nUnseal the main Gate and recover all 3 Void Core.",
				"OBJECTIVE 7:\nSearch the Green Core maze for parts to repair the secondary gate.",
				"OBJECTIVE 8:\nRestorew the secondary bunker gate and evacuate."
]
var current_objective: int = 0
@onready var message_label: Label = %MessageLabel
@onready var objectives_label: Label = %ObjectivesLabel
var message_tween: Tween
var crystals_collected: int = 0
var is_hidden: bool = false
var has_flashlight: bool = false
var has_gun: bool = false
var holding_gun: bool = false
var ammo: int = 6
var targets_hit: int = 0
var shooting_won: bool = false
var has_key: bool = false
var has_screwdriver: bool = false
var holding_screwdriver: bool = false
var has_crowbar: bool = false
var boost_timer_active: bool = false
var boost_time_left: float = 10.0
var normal_walk_speed: float
var normal_sprint_speed: float
var normal_jump_velocity: float
var normal_fov: float = 75.0
var laser_timer_active:bool = false
var laser_time_left: float = 21.0
var holding_crowbar: bool = false
var has_keycard: bool = false
var has_sparkplug: bool = false
var has_screw: bool = false
var has_wire_cutter: bool = false
var fuel_cans: int = 0
var last_tick_second: int = -1
var is_climbing: bool = false
var  is_crouching: bool = false
var stand_head_y: float = 0.0
var stand_height: float = 5.0
var stand_col_y: float = 1.0
var spawn_position: Vector3
func _ready() -> void:
		add_to_group("player")
		spawn_position = global_position
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		update_hud()
		if is_instance_valid(hand_flashlight):
				hand_flashlight.visible = false
		if is_instance_valid(timer_label):
				timer_label.visible = false
		if is_instance_valid(flashlight):
				flashlight.visible = false
		if is_instance_valid(message_label):
				message_label.visible = false
		if is_instance_valid(hand_screwdriver):
				hand_screwdriver.visible = false
		stand_head_y = head.position.y
		stand_col_y = collision_shape.position.y
		if is_instance_valid(hand_screwdriver):
						hand_screwdriver.visible = false
		if is_instance_valid(hand_crowbar):
						hand_crowbar.visible = false
		if is_instance_valid(hand_gun):
				hand_gun.visible = false
		if is_instance_valid(crosshair):
				crosshair.visible = false
		if collision_shape.shape is CapsuleShape3D:
				stand_height = collision_shape.shape.height
		update_objective()
		if is_instance_valid(bgm_player):
				bgm_player.finished.connect(bgm_player.play)
		normal_walk_speed = walk_speed
		normal_sprint_speed = sprint_speed
		normal_jump_velocity = jump_velocity
		if is_instance_valid(camera):
				normal_fov = camera.fov
func _unhandled_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
						if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
										if holding_gun:
														shoot_gun()
										elif not get_tree().paused:
														Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				rotate_y(-event.relative.x * mouse_sensitivity)
				head.rotate_x(-event.relative.y * mouse_sensitivity)
				head.rotation.x = clamp(head.rotation.x, deg_to_rad(-80), deg_to_rad(80))
		if event is InputEventKey and event.pressed and not event.is_echo():
				if event.keycode == KEY_F:
								if has_flashlight:
												flashlight.visible = not flashlight.visible
				elif event.keycode == KEY_R:
						var victory_ui = get_node_or_null("%VictoryScreen")
						if is_instance_valid(victory_ui) and victory_ui.visible:
										get_tree().reload_current_scene()
				elif event.keycode == KEY_1:
						toggle_screwdriver()
				elif event.keycode == KEY_2:
						toggle_crowbar()
				elif event.keycode == KEY_3:
						toggle_gun()
				
func _physics_process(delta: float) -> void:
		if laser_timer_active:
				laser_time_left -= delta
				if is_instance_valid(timer_label):
						timer_label.text = "TIME LEFT: %.1f" % max(laser_time_left, 0.0)
				if laser_time_left <= 5.0 and laser_time_left > 0.0: 
						var current_sec = int(ceil(laser_time_left))
						if current_sec != last_tick_second:
								last_tick_second = current_sec
								if is_instance_valid(tick_sound) and tick_sound.stream != null:
										tick_sound.play()
				if laser_time_left <= 0.0:
								laser_timer_active = false
								get_tree().reload_current_scene()
								return
		is_crouching = Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_C)
		
		var target_head_y = stand_head_y - crouch_depth if is_crouching else stand_head_y
		head.position.y = lerp(head.position.y,target_head_y, crouch_lerp_speed * delta)
		if boost_timer_active:
				boost_time_left -= delta
				if is_instance_valid(timer_label):
						timer_label.text = "BOOST TIME: %.1f" %max(boost_time_left, 0.0)
				if boost_time_left <= 5.0 and boost_time_left > 0.0:
						var current_sec = int(ceil(boost_time_left))
						if current_sec != last_tick_second:
								last_tick_second = current_sec
								if is_instance_valid(tick_sound) and tick_sound.stream != null:
										tick_sound.play()
				if boost_time_left <= 0.0:
						boost_timer_active = false
						get_tree().reload_current_scene()
						return
		if collision_shape.shape is CapsuleShape3D:
				var target_height = stand_height - crouch_depth if is_crouching else stand_height
				collision_shape.shape.height = lerp(collision_shape.shape.height, target_height, crouch_lerp_speed * delta)
				
				var target_col_y = stand_col_y - (crouch_depth / 2.0) if is_crouching else stand_col_y
				collision_shape.position.y = lerp(collision_shape.position.y, target_col_y, crouch_lerp_speed * delta)
		if position.y < fall_death_height:
										respawn()
										return
		if is_climbing:
				var climb_dir := 0.0
				if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
						climb_dir += 1.0
				if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
						climb_dir -= 1.0
				var strafe_dir := 0.0
				if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
						strafe_dir -= 1.0
				if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
						strafe_dir += 1.0
				var forward_nudge := -0.15 if climb_dir > 0 else 0.0
				var move_dir := transform.basis * Vector3(strafe_dir, 0, forward_nudge)
				velocity.x = move_dir.x * climb_speed
				velocity.z = move_dir.z * climb_speed
				velocity.y = climb_dir * climb_speed
				if Input.is_key_pressed(KEY_SPACE):
						is_climbing = false
						velocity.y = jump_velocity
						if is_instance_valid(jump_sound):
								jump_sound.play()
				move_and_slide()
				return
		if not is_on_floor():
				velocity.y -= 18.0 * delta
		if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
						velocity.y = jump_velocity
						if is_instance_valid(jump_sound):
										jump_sound.play()
		var speed = walk_speed
		if is_crouching:
				speed = crouch_speed
		elif Input.is_key_pressed(KEY_SHIFT):
				speed = sprint_speed
		var input_dir := Vector2.ZERO
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
				input_dir.y -= 1
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
				input_dir.y += 1
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
				input_dir.x -= 1
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
				input_dir.x += 1
		input_dir = input_dir.normalized()
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
				velocity.x = direction.x * speed
				velocity.z = direction.z * speed
		else:
				velocity.x = move_toward(velocity.x, 0, speed)
				velocity.z = move_toward(velocity.z, 0, speed)
		move_and_slide()
func add_crystal() -> void:
		crystals_collected += 1
		print("Crystal collected! Total: ", crystals_collected)
		update_hud()
		var hud_panel = get_node_or_null("HUD/CrystalHUD")
		if is_instance_valid(hud_panel):
				var tween = create_tween()
				hud_panel.pivot_offset = hud_panel.size / 2.0
				hud_panel.scale = Vector2(1.15, 1.15)
				tween.tween_property(hud_panel, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if crystals_collected >= 3:
				advance_objective(6)
		update_objective()
func update_hud() -> void:
		if is_instance_valid(crystal_label):
				crystal_label.text = "Crystals: " + str(crystals_collected) + " / 3"
func trigger_victory() -> void:
				var victory_ui = get_node_or_null("%VictoryScreen")
				if is_instance_valid(victory_ui):
								victory_ui.visible = true
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				set_physics_process(false)
func pickup_flashlight() -> void:
		has_flashlight = true
		hand_flashlight.visible = true
		flashlight.visible = true
func pickup_keycard() -> void:
		has_keycard = true
		stop_laser_timer()
		print("Keycard acquired!")
		show_message("Keycard Acquired!")
		advance_objective(5)
func pickup_key() -> void:
		has_key = true
		stop_laser_timer()
		show_message("Key Acquired!")
		advance_objective(4)
func pickup_fuel_can() -> void:
		fuel_cans  += 1
		show_message("Fuel Can Acquired! (" + str(fuel_cans) + " / 2)")
func show_message(text: String, duration: float = 2.5) -> void:
		if not is_instance_valid(message_label):
				return
		message_label.text = text
		message_label.visible = true
		if message_tween:
				message_tween.kill()
		message_tween = create_tween()
		message_tween.tween_interval(duration)
		message_tween.tween_callback(func(): message_label.visible = false)
func update_objective() -> void:
		if is_instance_valid(objectives_label) and current_objective < objectives.size():
				objectives_label.text = objectives[current_objective]
func advance_objective(next_index: int) -> void:
		if current_objective < next_index:
				current_objective = next_index
				update_objective()
func pickup_screwdriver() -> void:
		has_screwdriver = true
		equip_screwdriver()
		show_message("Screwdriver Acquired!")
		advance_objective(1)
func pickup_crowbar() -> void:
		has_crowbar = true
		equip_crowbar()
		show_message("Crowbar Acquired!")
		advance_objective(2)
func pickup_repair_part(part_name: String) -> void:
		match part_name:
				"sparkplug":
						has_sparkplug = true
						show_message("Sparkplug Acquired!")
				"screw":
						has_screw = true
						show_message("Screw Acquired!")
				"wire_cutter":
						has_wire_cutter = true
						show_message("Wire Cutter Acquired!")
		if has_sparkplug and has_screw and has_wire_cutter:
				advance_objective(7)
func toggle_screwdriver() -> void:
				if not has_screwdriver:
								return
				if holding_screwdriver:
								unequip_tools()
				else:
								equip_screwdriver()
func toggle_crowbar() -> void:
				if not has_crowbar:
								return
				if holding_crowbar:
								unequip_tools()
				else:
								equip_crowbar()
func equip_screwdriver() -> void:
				holding_screwdriver = true
				holding_crowbar = false
				holding_gun = false
				if is_instance_valid(hand_screwdriver):
								hand_screwdriver.visible = true
				if is_instance_valid(hand_crowbar):
								hand_crowbar.visible = false
				if is_instance_valid(hand_gun):
								hand_gun.visible = false
func equip_crowbar() -> void:
				holding_crowbar = true
				holding_screwdriver = false
				holding_gun = false
				if is_instance_valid(hand_crowbar):
								hand_crowbar.visible = true
				if is_instance_valid(hand_screwdriver):
								hand_screwdriver.visible = false
				if is_instance_valid(hand_gun):
								hand_gun.visible = false
func unequip_tools() -> void:
				holding_screwdriver = false
				holding_crowbar = false
				holding_gun = false
				if is_instance_valid(hand_screwdriver):
								hand_screwdriver.visible = false
				if is_instance_valid(hand_crowbar):
								hand_crowbar.visible = false
				if is_instance_valid(hand_gun):
						hand_gun.visible = false
				if is_instance_valid(crosshair):
						crosshair.visible = false
func start_laser_timer(seconds: float = 21.0) -> void:
		laser_time_left = seconds
		last_tick_second = -1
		laser_timer_active = true
		if is_instance_valid(timer_label):
				timer_label.visible = true
		show_message("21 SECONDS! GET THE KEY!", 2.5)
func stop_laser_timer() -> void:
			if laser_timer_active:
						laser_timer_active  = false
						if is_instance_valid(timer_label):
							timer_label.visible = false
						if is_instance_valid(tick_sound):
							tick_sound.stop()
						show_message("Timer stopped!", 2.0)
func start_speed_challenge(seconds: float = 20.0) -> void:
		boost_time_left = seconds
		last_tick_second = -1
		boost_timer_active = true
		walk_speed = normal_walk_speed * 2.0
		sprint_speed = normal_sprint_speed * 1.8
		jump_velocity = normal_jump_velocity * 2.0
		if is_instance_valid(camera):
				var tween = create_tween()
				tween.tween_property(camera, "fov", normal_fov + 15.0, 0.25)
		if is_instance_valid(timer_label):
				timer_label.visible = true
		show_message("SUPER SPEED! REACH THE END IN 20 SECONDS!", 2.5)
func complete_speed_challenge() -> void:
		if boost_timer_active:
				boost_timer_active = false
				walk_speed = normal_walk_speed
				sprint_speed = normal_sprint_speed 
				jump_velocity = normal_jump_velocity
				if is_instance_valid(camera):
						var tween = create_tween()
						tween.tween_property(camera, "fov", normal_fov, 0.3)
				if is_instance_valid(timer_label):
						timer_label.visible = false
				if is_instance_valid(tick_sound):
						tick_sound.stop()
				show_message("CHALLENGE COMPLETE! CROWBAR UNLOCKED!", 3.0)
func pickup_gun() -> void:
		has_gun = true
		ammo = 6
		targets_hit = 0
		equip_gun()
		show_message("Gun Acquired! Shoot 5 Targets(6 Bullets)", 3.0)
func toggle_gun()  -> void:
		if not has_gun:
				return
		if holding_gun:
				unequip_tools()
		else:
				equip_gun()
func equip_gun() -> void:
		unequip_tools()
		holding_gun = true
		if is_instance_valid(hand_gun):
				hand_gun.visible = true
		if is_instance_valid(crosshair):
				crosshair.visible = true
func shoot_gun() -> void:
		if  shooting_won or ammo <= 0:
				return
		ammo -= 1
		if is_instance_valid(gun_sound):
						gun_sound.pitch_scale = randf_range(0.95, 1.05)
						gun_sound.play()
		
		if is_instance_valid(gun_ray) and gun_ray.is_colliding():
				var hit_obj = gun_ray.get_collider()
				if hit_obj.is_in_group("target") and hit_obj.has_method("hit"):
						hit_obj.hit()
						targets_hit += 1
						
		if targets_hit >= 5:
				shooting_won = true
				show_message("YOU WIN! DOOR OPENED!", 3.0)
				get_tree().call_group("shooting_door", "open_door")
		elif ammo <= 0:
				show_message("OUT OF AMMO! RESTARTING CHALLENGE...", 2.5)
				ammo = 6
				targets_hit = 0
				get_tree().call_group("target", "reset_target")
		else:
				show_message("Targets: %d/5 | Bullets left: %d" % [targets_hit, ammo], 1.5)
func respawn() -> void:
				global_position = spawn_position
				velocity = Vector3.ZERO
				show_message("Fell from world! Respawned.", 2.0)
