extends MeshInstance3D


# Called when the node enters the scene tree for the first time.
func _on_start_asked() -> void:
	get_tree().call_group("skill","_on_start_recieved", position)
