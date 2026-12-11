extends Node3D

@export var Scene : PackedScene

func _input(event) -> void:
	if(event.is_action_pressed("skill_1")):
		get_tree().root.add_child(Scene.instantiate())
