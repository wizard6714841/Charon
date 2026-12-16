extends CharacterBody3D

@export var speed : float = 5.0
@export var attack_speed : float = 1.9
@export var dodge_speed : float = 7.0
@export var dodge_imortal : float = 0.5
@export var dodge_cooldown : float = 0.3
@export var rotation_to_mouse : bool = false
@export var camera: Camera3D
@export var hurt_box : CollisionShape3D

var is_dodgeing : bool = false
var can_dodge : bool = true

var is_imortal : bool = false

##Benötigt für Rotation zur Maus
const dead_zone := 0.5

##Wie schnell sich der Character drehen soll
const smooth := 10.0

@onready var animations_player : AnimationPlayer = $AnimationPlayer
@onready var state_chart : StateChart = $StateChart
@onready var attack_timer : Timer = $attack_timer
@onready var attack_speed_timer: Timer = $attack_speed_timer
@onready var animation_tree: AnimationTree = $AnimationTree

enum {ATTACK_01, ATTACK_02, BOOMERANG, DRUCKWELLE, SEELENBOMBE,
	DODGE, DEATH, HEAL, HIT, IDLE, WALK}

var current_Anim : int

###Ob ein zweiter Angriff ausgeführt werden soll
var second_attack : bool = false

func _ready() -> void:
	current_Anim = IDLE
	hurt_box.disabled = true
	attack_speed_timer.wait_time = attack_speed
	
	Signalsglobal.PlayerPositionFrage.connect(on_position_frage)

func update_animation_parameters() -> void:
	match current_Anim:
		ATTACK_01:
			_set_all_anims_false()
			animation_tree["parameters/conditions/attack_animations"] = true
			animation_tree["parameters/Attack_Animations/conditions/attack_01"] = true
		ATTACK_02:
			_set_all_anims_false()
			animation_tree["parameters/conditions/attack_animations"] = true
			animation_tree["parameters/Attack_Animations/conditions/attack_01"] = true
			animation_tree["parameters/Attack_Animations/conditions/attack_02"] = true
		BOOMERANG:
			_set_all_anims_false()
			animation_tree["parameters/conditions/attack_animations"] = true
			animation_tree["parameters/Attack_Animations/conditions/boomerang"] = true
		DRUCKWELLE:
			_set_all_anims_false()
			animation_tree["parameters/conditions/attack_animations"] = true
			animation_tree["parameters/Attack_Animations/conditions/druckwelle"] = true
		SEELENBOMBE:
			_set_all_anims_false()
			animation_tree["parameters/conditions/attack_animations"] = true
			animation_tree["parameters/Attack_Animations/conditions/seelenbombe"] = true
		DODGE:
			_set_all_anims_false()
			animation_tree["parameters/conditions/dodge"] = true
		DEATH:
			_set_all_anims_false()
			animation_tree["parameters/conditions/health_animations"] = true
			animation_tree["parameters/Health_Animations/conditions/death"] = true
		HEAL:
			_set_all_anims_false()
			animation_tree["parameters/conditions/health_animations"] = true
			animation_tree["parameters/Health_Animations/conditions/heal"] = true
		HIT:
			_set_all_anims_false()
			animation_tree["parameters/conditions/health_animations"] = true
			animation_tree["parameters/Health_Animations/conditions/hit"] = true
		IDLE:
			_set_all_anims_false()
			animation_tree["parameters/conditions/idle"] = true
		WALK:
			_set_all_anims_false()
			animation_tree["parameters/conditions/walk"] = true

func _set_all_anims_false() -> void:
	animation_tree["parameters/conditions/attack_animations"] = false
	animation_tree["parameters/Attack_Animations/conditions/attack_01"] = false
	animation_tree["parameters/Attack_Animations/conditions/attack_02"] = false
	animation_tree["parameters/Attack_Animations/conditions/boomerang"] = false
	animation_tree["parameters/Attack_Animations/conditions/druckwelle"] = false
	animation_tree["parameters/Attack_Animations/conditions/seelenbombe"] = false
	animation_tree["parameters/conditions/dodge"] = false
	animation_tree["parameters/conditions/health_animations"] = false
	animation_tree["parameters/Health_Animations/conditions/death"] = false
	animation_tree["parameters/Health_Animations/conditions/heal"] = false
	animation_tree["parameters/Health_Animations/conditions/hit"] = false
	animation_tree["parameters/conditions/idle"] = false
	animation_tree["parameters/conditions/walk"] = false

func _physics_process(delta):
	update_animation_parameters()
	
	if not is_imortal:
		#print("Not Imortal")
		pass
	
	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if Input.is_action_just_pressed("attack"):
		if attack_speed_timer.is_stopped():
			var mouse_pos := get_viewport().get_mouse_position()
			var ray_origin := camera.project_ray_origin(mouse_pos)
			var ray_dir := camera.project_ray_normal(mouse_pos)
			
			var ground := Plane(Vector3.UP, global_position.y)
			var hit = ground.intersects_ray(ray_origin, ray_dir)
			
			if hit != null:
				var to_target: Vector3 = hit - global_position
				to_target.y = 0
				if to_target.length() > dead_zone:
					var target_angle := atan2(to_target.x, to_target.z)
					rotation.y = target_angle
		state_chart.send_event("toAttack")
	
	if second_attack == true:
		state_chart.send_event("toAttack")
	
	if not hurt_box.disabled:
		if animations_player.current_animation_position >= 0.1 and animations_player.current_animation_position <= 0.6:
			var attack_direction = transform.basis.z.normalized()
			velocity = attack_direction * 0.7
			move_and_slide()
		return
	
	if Input.is_action_just_pressed("dodge_roll") and can_dodge:
		state_chart.send_event("toDodge")
	
	# Movement (relativ zur Kamera, nicht zum Charakter)
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := Vector3(input_dir.x, 0, input_dir.y)
	direction = direction.rotated(Vector3.UP, camera.global_rotation.y).normalized()

	if is_dodgeing:
		var dodge_direction = transform.basis.z.normalized()
		velocity = dodge_direction * dodge_speed
	else:
		if direction:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)

	if velocity != Vector3.ZERO:
		state_chart.send_event("toRun")
	else:
		state_chart.send_event("toIdle")
	
	move_and_slide()

	if rotation_to_mouse:
		# --- Rotation zur Maus ---
		var mouse_pos := get_viewport().get_mouse_position()
		var ray_origin := camera.project_ray_origin(mouse_pos)
		var ray_dir := camera.project_ray_normal(mouse_pos)
		
		var ground := Plane(Vector3.UP, global_position.y)
		var hit = ground.intersects_ray(ray_origin, ray_dir)
		
		if hit != null:
			var to_target: Vector3 = hit - global_position
			to_target.y = 0
			if to_target.length() > dead_zone:
				var target_angle := atan2(to_target.x, to_target.z)
				rotation.y = lerp_angle(rotation.y, target_angle, smooth * delta)
	else:
		# --- Rotation in Bewegungsrichtung ---
		if velocity.x != 0 or velocity.z != 0:
			var target_angle := atan2(velocity.x, velocity.z)
			rotation.y = lerp_angle(rotation.y, target_angle, smooth * delta)   


func _on_idle_state_state_entered() -> void:
	if is_dodgeing:
		return
	if (current_Anim == ATTACK_01 or current_Anim == ATTACK_02):
		return
	current_Anim = IDLE

func _on_run_state_state_entered() -> void:
	if is_dodgeing:
		return
	current_Anim = WALK

func _on_dodge_state_state_entered() -> void:
	is_dodgeing = true
	can_dodge = false
	
	current_Anim = DODGE
	
	var dodge_duration : float = 1.0
	is_imortal = true
	await get_tree().create_timer(dodge_duration).timeout
	
	is_dodgeing = false
	is_imortal = false
	
	await  get_tree().create_timer(dodge_cooldown).timeout
	can_dodge = true
	
	state_chart.send_event("toIdle")

func _on_idle_state_state_physics_processing(_delta: float) -> void:
	pass

func _on_run_state_state_physics_processing(_delta: float) -> void:
	pass

func _on_attack_state_state_entered() -> void:
	if second_attack == true:
		if animations_player.current_animation_position >= 0.5:
			attack_timer.start()
			current_Anim = ATTACK_02
			hurt_box.disabled = false
			second_attack = false
	elif current_Anim == ATTACK_01:
		if animations_player.current_animation_position >= 0.1 and animations_player.current_animation_position <= 0.95:
			second_attack = true
	else:
		if current_Anim == ATTACK_02:
			await animations_player.animation_finished
		current_Anim = ATTACK_01
		attack_timer.start()
		hurt_box.disabled = false
	if attack_speed_timer.is_stopped():
		attack_speed_timer.start()

func _on_attack_timer_timeout() -> void:
	hurt_box.disabled = true

func _on_hit_state_state_entered() -> void:
	current_Anim = HIT
<<<<<<< Updated upstream
	await animations_player.animation_finished

func on_position_frage() -> void:
	Signalsglobal.PlayerPositionAntwort.emit(position)
=======
	await playback_health.state_finished

func _on_start_asked() -> void:
	get_tree().call_group("skill","_on_start_recieved", position)
>>>>>>> Stashed changes
