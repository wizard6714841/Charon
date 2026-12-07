extends Node
class_name AnimationManager

static var anim_tree : AnimationTree
<<<<<<< Updated upstream
static var skelett : Skeleton3D
=======
static var skelett :  Skeleton3D
>>>>>>> Stashed changes

enum {IDLE, WALK, ATTACK, DEATH, HIT, SEARCH}
static var current_Anim = IDLE

static func update_animation_parameters() -> void:
	match current_Anim:
		ATTACK:
<<<<<<< Updated upstream
			skelett.rotation_degrees = Vector3(90.0,0.0,0.0)
=======
>>>>>>> Stashed changes
			anim_tree["parameters/conditions/attack"] = true
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = false
			#skelett.rotation_degrees = Vector3(90.0,0.0,0.0)
		DEATH:
<<<<<<< Updated upstream
			skelett.rotation_degrees = Vector3(-90.0,0.0,0.0)
=======
>>>>>>> Stashed changes
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = true
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = false
			#skelett.rotation_degrees = Vector3(-90.0,0.0,0.0)
		HIT:
<<<<<<< Updated upstream
			skelett.rotation_degrees = Vector3(-90.0,0.0,0.0)
=======
>>>>>>> Stashed changes
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = true
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = false
			#skelett.rotation_degrees = Vector3(-90.0,0.0,0.0)
		IDLE:
<<<<<<< Updated upstream
			skelett.rotation_degrees = Vector3(-90.0,0.0,0.0)
=======
>>>>>>> Stashed changes
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = true
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = false
			#skelett.rotation_degrees = Vector3(-90.0,0.0,0.0)
		SEARCH:
<<<<<<< Updated upstream
			skelett.rotation_degrees = Vector3(-90.0,0.0,0.0)
=======
>>>>>>> Stashed changes
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = true
			anim_tree["parameters/conditions/walking"] = false
			#skelett.rotation_degrees = Vector3(90.0,0.0,0.0)
		WALK:
<<<<<<< Updated upstream
			skelett.rotation_degrees = Vector3(90.0,0.0,0.0)
=======
			
>>>>>>> Stashed changes
			anim_tree["parameters/conditions/attack"] = false
			anim_tree["parameters/conditions/death"] = false
			anim_tree["parameters/conditions/hit"] = false
			anim_tree["parameters/conditions/idle"] = false
			anim_tree["parameters/conditions/searching"] = false
			anim_tree["parameters/conditions/walking"] = true
			#skelett.rotation_degrees = Vector3(90.0,0.0,0.0)
