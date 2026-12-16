extends MeshInstance3D

func _on_start_asked() -> void:
	get_tree().call_group("skill","_on_start_recieved", position)
