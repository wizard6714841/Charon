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

#@onready var anim_player : AnimationPlayer = $AnimationPlayer
@onready var state_chart : StateChart = $StateChart
@onready var attack_speed_timer: Timer = $attack_speed_timer
@onready var attack_reset_timer: Timer = $attack_reset_timer
@onready var animation_tree: AnimationTree = $AnimationTree

@onready var playback_parameters: AnimationNodeStateMachinePlayback = animation_tree["parameters/playback"]
@onready var playback_attack: AnimationNodeStateMachinePlayback = animation_tree["parameters/Attack_Animations/playback"]
@onready var playback_health: AnimationNodeStateMachinePlayback = animation_tree["parameters/Health_Animations/playback"]


enum {ATTACK_01, ATTACK_02, ATTACK_03, BOOMERANG, DRUCKWELLE, SEELENBOMBE,
	DODGE, DEATH, HEAL, HIT, IDLE, WALK}
	
enum {ATTACK_COUNTER_01, ATTACK_COUNTER_02, ATTACK_COUNTER_03}
var current_Attack_counter : int

var current_Anim : int

###Ob ein zweiter Angriff ausgeführt werden soll
var second_attack : bool = false

var attack_entered : bool = false
var health_entered : bool = false
var applied_anim : int = -1

func _ready() -> void:
	current_Anim = IDLE
	hurt_box.disabled = true
	attack_speed_timer.wait_time = attack_speed

func update_animation_parameters() -> void:
	var in_attack : bool = playback_parameters.get_current_node() == &"Attack_Animations"
	if in_attack:
		attack_entered = true
	elif attack_entered:
		attack_entered = false
		second_attack = false
		if current_Anim == ATTACK_01 or current_Anim == ATTACK_02:
			current_Anim = IDLE
	
	var in_health : bool = playback_parameters.get_current_node() == &"Health_Animations"
	if in_health:
		health_entered = true
	elif health_entered:
		health_entered = false
		if current_Anim == HIT or current_Anim == HEAL:
			current_Anim = IDLE
	
	if current_Anim == applied_anim:
		return
	
	applied_anim = current_Anim
	
	match current_Anim:
		ATTACK_01:
			playback_parameters.travel("Attack_Animations")
			playback_attack.travel("Angriff_01_Hit")
		ATTACK_02:
			playback_parameters.travel("Attack_Animations")
			playback_attack.travel("Angriff_02_Hit")
		ATTACK_03:
			playback_parameters.travel("Attack_Animations")
			playback_attack.travel("Angriff_03_WindUp")
		BOOMERANG:
			playback_parameters.travel("Attack_Animations")
			playback_attack.travel("Boomerang")
		DRUCKWELLE:
			playback_parameters.travel("Attack_Animations")
			playback_attack.travel("Druckwelle")
		SEELENBOMBE:
			playback_parameters.travel("Attack_Animations")
			playback_attack.travel("Seelenbombe")
		DODGE:
			playback_parameters.travel("Dodge")
		DEATH:
			playback_parameters.travel("Health_Animations")
			playback_health.travel("Death")
		HEAL:
			playback_parameters.travel("Health_Animations")
			playback_health.travel("Heal")
		HIT:
			playback_parameters.travel("Health_Animations")
			playback_health.travel("Hit")
		IDLE:
			playback_parameters.travel("Idle")
		WALK:
			playback_parameters.travel("Walk")

func _physics_process(delta):
	update_animation_parameters()
	#print("Parameters: ",playback_parameters.get_current_node())
	#print("Attacks: ",playback_attack.get_current_node())
	#print("Health: ",playback_health.get_current_node())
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
	
	
	if current_Anim == ATTACK_01 or current_Anim == ATTACK_02 or current_Anim == ATTACK_03:
		
		var valide_anim_pos : bool =(
							playback_attack.get_current_play_position() > 0.1
							and playback_attack.get_current_play_position() < 0.4
							and (playback_attack.get_current_node() == "Angriff_01_Hit"
							or playback_attack.get_current_node() == "Angriff_02_Hit"
							or playback_attack.get_current_node() == "Angriff_03_Hit"))
		if valide_anim_pos:
			hurt_box.disabled = false
			var attack_direction = transform.basis.z.normalized()
			velocity = attack_direction * 0.7
			move_and_slide()
		else:
			hurt_box.disabled = true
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
	
	var locked := is_dodgeing or playback_parameters.get_current_node() == &"Attack_Animations"
	
	if not locked:
		if velocity != Vector3.ZERO:
			current_Anim = WALK
			#state_chart.send_event("toRun")
		else:
			current_Anim = IDLE
			#state_chart.send_event("toIdle")
	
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
		pass
	# --- Rotation in Bewegungsrichtung ---
	if velocity.x != 0 or velocity.z != 0:
		var target_angle := atan2(velocity.x, velocity.z)
		rotation.y = lerp_angle(rotation.y, target_angle, smooth * delta)   


func _on_idle_state_state_entered() -> void:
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
	match current_Attack_counter:
		ATTACK_COUNTER_01:
			current_Anim = ATTACK_01
			current_Attack_counter = ATTACK_COUNTER_02
			attack_reset_timer.wait_time = 0.7
			attack_reset_timer.start()
		ATTACK_COUNTER_02:
			current_Anim = ATTACK_02
			current_Attack_counter = ATTACK_COUNTER_03
			attack_reset_timer.wait_time = 0.7
			attack_reset_timer.start()
		ATTACK_COUNTER_03:
			current_Anim = ATTACK_03
			current_Attack_counter = ATTACK_COUNTER_01
	if attack_speed_timer.is_stopped():
		attack_speed_timer.start()

func _on_hit_state_state_entered() -> void:
	current_Anim = HIT
	await playback_health.state_finished


func _on_timer_timeout() -> void:
	current_Attack_counter = ATTACK_COUNTER_01
