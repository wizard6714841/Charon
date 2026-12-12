class_name Behavior_Update
extends BaseEnemy

@export var follow_speed : float = 3.0
@export var search_range_size : float = 2.5
@export var search_amount : int = 1
@export var hurt_box : CollisionShape3D

@onready var nav_agent : NavigationAgent3D = $NavigationAgent3D
@onready var state_chart : StateChart = $StateChart
@onready var attack_timer : Timer = $attack_timer
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var search_timer : Timer = $AnimationTree/Timer
@onready var animation_tree: AnimationTree = $AnimationTree

@onready var playback_parameters: AnimationNodeStateMachinePlayback = animation_tree["parameters/playback"]


enum {IDLE, WALK, ATTACK, DEATH, HIT, SEARCH}

var current_Anim : int

var search_range : Vector3
var searched : int = 0

var player_in_sight : bool = false

##Wie schnell sich der Character drehen soll
const smooth := 10.0

var target : Node3D
var last_known_position : Vector3

var spawn_position : Vector3

func _ready() -> void:
	super._ready()
	
	target = get_tree().get_first_node_in_group("player")
	
	nav_agent.velocity_computed.connect(_on_velocity_computed)
	
	spawn_position = global_position
	
	hurt_box.disabled = true

func update_animation_parameters() -> void:
	match current_Anim:
		ATTACK:
			playback_parameters.travel("Attack")
			
			#animation_tree["parameters/conditions/attack"] = true
			#animation_tree["parameters/conditions/death"] = false
			#animation_tree["parameters/conditions/hit"] = false
			#animation_tree["parameters/conditions/idle"] = false
			#animation_tree["parameters/conditions/searching"] = false
			#animation_tree["parameters/conditions/walking"] = false
		DEATH:
			playback_parameters.travel("Death")
			
			#animation_tree["parameters/conditions/attack"] = false
			#animation_tree["parameters/conditions/death"] = true
			#animation_tree["parameters/conditions/hit"] = false
			#animation_tree["parameters/conditions/idle"] = false
			#animation_tree["parameters/conditions/searching"] = false
			#animation_tree["parameters/conditions/walking"] = false
		HIT:
			playback_parameters.travel("Hit")
			
			#animation_tree["parameters/conditions/attack"] = false
			#animation_tree["parameters/conditions/death"] = false
			#animation_tree["parameters/conditions/hit"] = true
			#animation_tree["parameters/conditions/idle"] = false
			#animation_tree["parameters/conditions/searching"] = false
			#animation_tree["parameters/conditions/walking"] = false
		IDLE:
			playback_parameters.travel("Idle")
			
			#animation_tree["parameters/conditions/attack"] = false
			#animation_tree["parameters/conditions/death"] = false
			#animation_tree["parameters/conditions/hit"] = false
			#animation_tree["parameters/conditions/idle"] = true
			#animation_tree["parameters/conditions/searching"] = false
			#animation_tree["parameters/conditions/walking"] = false
		SEARCH:
			playback_parameters.travel("Search")
			#animation_tree["parameters/conditions/attack"] = false
			#animation_tree["parameters/conditions/death"] = false
			#animation_tree["parameters/conditions/hit"] = false
			#animation_tree["parameters/conditions/idle"] = false
			#animation_tree["parameters/conditions/searching"] = true
			#animation_tree["parameters/conditions/walking"] = false
		WALK:
			playback_parameters.travel("Walk")
			#animation_tree["parameters/conditions/attack"] = false
			#animation_tree["parameters/conditions/death"] = false
			#animation_tree["parameters/conditions/hit"] = false
			#animation_tree["parameters/conditions/idle"] = false
			#animation_tree["parameters/conditions/searching"] = false
			#animation_tree["parameters/conditions/walking"] = true

func _physics_process(delta: float) -> void:
	update_animation_parameters()
	#print(current_Anim)
	
	if not player_in_sight:
		if current_Anim == 5:
			if search_timer.is_stopped():
				search_timer.start()
				if searched > search_amount:
					searched = 0
				else:
					searched += 1
			return
	
	if hurt_box.disabled == false:
		current_Anim = ATTACK
	elif velocity != Vector3.ZERO:
		current_Anim = WALK
	else:
		current_Anim = IDLE

	#Apply gravity
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	
	move_and_slide()

func _on_timer_timeout() -> void:
	current_Anim = WALK

func on_trigger() -> void:
	state_chart.send_event("toFollow")

func _on_velocity_computed(safe_velocity : Vector3) -> void:
	velocity.x = safe_velocity.x
	velocity.z = safe_velocity.z

func _on_follow_state_state_physics_processing(delta: float) -> void:
	if not target:
		return
	
	player_in_sight = true
	move_to_target(target.global_position, delta)

func _on_sight_range_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		on_trigger()

func _on_sight_range_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_sight = false
		state_chart.send_event("toSearching")

func _on_search_state_state_physics_processing(delta: float) -> void:
	if nav_agent.velocity == Vector3.ZERO:
		current_Anim = SEARCH
	
	if nav_agent.target_position != Vector3.INF:
		if last_known_position != nav_agent.get_final_position():
			nav_agent.target_position = last_known_position

			if nav_agent.is_navigation_finished() or global_position.distance_to(nav_agent.get_final_position()) < 0.01:
				nav_agent.velocity = Vector3.ZERO
				nav_agent.target_position = Vector3.INF
				return

			var next_pos = nav_agent.get_next_path_position()
			var direction = (next_pos - global_position).normalized()
			nav_agent.velocity = direction * follow_speed * 0.5  # slower during search

			var target_rotation = atan2(direction.x, direction.z)
			rotation.y = lerp_angle(rotation.y, target_rotation, smooth * delta)
		else:
			nav_agent.velocity = Vector3.ZERO
			nav_agent.target_position = Vector3.INF
	else:
		current_Anim = SEARCH
		
		if searched >= search_amount:
			state_chart.send_event("toBackToSpawn")
		
		var random_pos_search = random_pos_in_search_range()
		
		nav_agent.velocity = Vector3.ZERO
		nav_agent.target_position = Vector3.INF
		
		nav_agent.target_position = random_pos_search
		last_known_position = random_pos_search

func random_pos_in_search_range() -> Vector3:
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	var rand_pos_x = rng.randf_range(
		-search_range_size, search_range_size
		) + global_position.x
	var rand_pos_y = rng.randf_range(
		-search_range_size, search_range_size
		) + global_position.y
	
	if (Vector3(rand_pos_x, 0, rand_pos_y) - global_position).length() > Vector3(2,0,2).length():
		return Vector3(rand_pos_x, 0, rand_pos_y)
	else:
		return random_pos_in_search_range()

func move_to_target(target_pos : Vector3, delta : float) -> void:
	nav_agent.target_position = target_pos
	last_known_position = target_pos
	search_range = last_known_position
	
	if nav_agent.is_navigation_finished():
		nav_agent.velocity = Vector3.ZERO
		return
	
	var next_pos = nav_agent.get_next_path_position()
	var direction = (next_pos - global_position).normalized()
	
	# Fangen an zu laufen
	nav_agent.velocity = direction * follow_speed
	
	if direction.length() > 0.01:
		var target_rotation = atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_rotation, smooth * delta)

func _on_back_to_spawn_state_physics_processing(delta: float) -> void:
	nav_agent.target_position = spawn_position
	
	if nav_agent.is_navigation_finished() or global_position.distance_to(spawn_position) == 0.0:
		nav_agent.velocity = Vector3.ZERO
		nav_agent.target_position = Vector3.INF
		state_chart.send_event("toIdle")
		return
	
	var next_pos = nav_agent.get_next_path_position()
	var direction = (next_pos - global_position).normalized()
	
	# Fangen an zu laufen
	nav_agent.velocity = direction * follow_speed
	
	if direction.length() > 0.01:
		var target_rotation = atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_rotation, smooth * delta)

func _on_attack_timer_timeout() -> void:
	hurt_box.disabled = true

func _on_attack_range_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		hurt_box.disabled = false
		if attack_timer.is_stopped():
			attack_timer.start()
