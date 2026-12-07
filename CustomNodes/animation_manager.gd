extends Node
class_name AnimationManager

enum {IDLE, WALK, ATTACK, DEATH, HIT, SEARCH}

static var anim_tree : AnimationTree
static var skelett : Skeleton3D
static var state_machine : String
static var current_Anim : int

static func update_animation_parameters() -> void:
	match current_Anim:
		ATTACK:
			anim_tree["parameters/conditions/attack"] = true
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = false
		DEATH:
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = true
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = false
		HIT:
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = true
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = false
		IDLE:
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = true
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = false
		SEARCH:
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = true
			anim_tree["parameters/conditions/walking"] = false
		WALK:
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = true
