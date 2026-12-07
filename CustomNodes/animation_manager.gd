extends Node
class_name AnimationManager

static var anim_tree : AnimationTree
static var armature : Node3D 

enum {IDLE, WALK, ATTACK, DEATH, HIT, SEARCH}
static var current_Anim = IDLE

static func update_animation_parameters() -> void:
	match current_Anim:
		ATTACK:
			armature.rotation_degrees = Vector3(90.0,0.0,0.0)
			#armature.rotation = Vector3(90.0,0.0,0.0)
			anim_tree["parameters/conditions/attack"] = true
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = false
		DEATH:
			armature.rotation_degrees = Vector3(-90.0,0.0,0.0)
			#armature.rotation = Vector3(-90.0,0.0,0.0)
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = true
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = false
		HIT:
			armature.rotation_degrees = Vector3(-90.0,0.0,0.0)
			#armature.rotation = Vector3(-90.0,0.0,0.0)
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = true
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = false
		IDLE:
			armature.rotation_degrees = Vector3(-90.0,0.0,0.0)
			#armature.rotation = Vector3(-90.0,0.0,0.0)
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = true
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = false
		SEARCH:
			armature.rotation_degrees = Vector3(-90.0,0.0,0.0)
			#armature.rotation = Vector3(-90.0,0.0,0.0)
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = true
			anim_tree["parameters/conditions/walking"] = false
		WALK:
			armature.rotation_degrees = Vector3(90.0,0.0,0.0)
			#armature.rotation = Vector3(90.0,0.0,0.0)
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = true
