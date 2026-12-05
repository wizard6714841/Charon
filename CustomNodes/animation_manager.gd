extends Node
class_name AnimationManager

static var anim_tree: AnimationTree

static var blend_speed : float = 15.0

enum {IDLE, WALK, ATTACK, DEATH, HIT, SEARCH}
static var current_Anim = IDLE

static var walk_val : float = 0.0
static var attack_val : float = 0.0
static var death_val : float = 0.0
static var hit_val : float = 0.0
static var search_val : float = 0.0

static func hadle_animations(delta : float) -> void:
	match current_Anim:
		IDLE:
			print("Idle")
			walk_val = lerpf(walk_val, 0, blend_speed * delta)
			attack_val = lerpf(attack_val, 0, blend_speed * delta)
			death_val = lerpf(death_val, 0, blend_speed * delta)
			hit_val = lerpf(hit_val, 0, blend_speed * delta)
			search_val = lerpf(search_val, 0, blend_speed * delta)
		WALK:
			print("Walk")
			walk_val = lerpf(walk_val, 1, blend_speed * delta)
			attack_val = lerpf(attack_val, 0, blend_speed * delta)
			death_val = lerpf(death_val, 0, blend_speed * delta)
			hit_val = lerpf(hit_val, 0, blend_speed * delta)
			search_val = lerpf(search_val, 0, blend_speed * delta)
		ATTACK:
			print("Attack")
			walk_val = lerpf(walk_val, 0, blend_speed * delta)
			attack_val = lerpf(attack_val, 1, blend_speed * delta)
			death_val = lerpf(death_val, 0, blend_speed * delta)
			hit_val = lerpf(hit_val, 0, blend_speed * delta)
			search_val = lerpf(search_val, 0, blend_speed * delta)
		DEATH:
			print("Death")
			walk_val = lerpf(walk_val, 0, blend_speed * delta)
			attack_val = lerpf(attack_val, 0, blend_speed * delta)
			death_val = lerpf(death_val, 1, blend_speed * delta)
			hit_val = lerpf(hit_val, 0, blend_speed * delta)
			search_val = lerpf(search_val, 0, blend_speed * delta)
		HIT:
			print("Hit")
			walk_val = lerpf(walk_val, 0, blend_speed * delta)
			attack_val = lerpf(attack_val, 0, blend_speed * delta)
			death_val = lerpf(death_val, 0, blend_speed * delta)
			hit_val = lerpf(hit_val, 1, blend_speed * delta)
			search_val = lerpf(search_val, 0, blend_speed * delta)
		SEARCH:
			print("Search")
			walk_val = lerpf(walk_val, 0, blend_speed * delta)
			attack_val = lerpf(attack_val, 0, blend_speed * delta)
			death_val = lerpf(death_val, 0, blend_speed * delta)
			hit_val = lerpf(hit_val, 0, blend_speed * delta)
			search_val = lerpf(search_val, 1, blend_speed * delta)

static func update_tree() -> void:
	anim_tree["parameters/Walk/blend_amount"] = walk_val
	anim_tree["parameters/Attack/blend_amount"] = attack_val
	anim_tree["parameters/Death/blend_amount"] = death_val
	anim_tree["parameters/Hit/blend_amount"] = hit_val
	anim_tree["parameters/Search/blend_amount"] = search_val
