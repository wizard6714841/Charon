extends Node3D

@export var LoadingScene : PackedScene = preload("uid://02cv2ru28njq")

func _input(event) -> void:
	if(event.is_action_pressed("attack")):
		get_tree().root.add_child(LoadingScene.instantiate())
