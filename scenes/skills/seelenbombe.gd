extends Node3D

@export var time_to_target = 1

	## Gibt den Punkt zurück auf den die Maus zeigt, -1 bei keinem Treffer
func shoot_ray() -> Vector3:
	var mouse_pos = get_viewport().get_mouse_position()
	var ray_lenght = 1000
	var from = get_tree().root.get_camera_3d().project_ray_origin(mouse_pos)
	var to = from + get_tree().root.get_camera_3d().project_ray_normal(mouse_pos) * ray_lenght
	var space = get_world_3d().direct_space_state
	var ray_query = PhysicsRayQueryParameters3D.new()
	ray_query.from = from
	ray_query.to = to
	var raycast_results = space.intersect_ray(ray_query)
	if(typeof(raycast_results) == TYPE_INT):
		return Vector3(-1,-1,-1)
	return raycast_results

func _on_tree_entered() -> void:
	
	var target = Vector3(3,3,3)
	
	if(target == Vector3(-1,-1,-1)):
		queue_free()
		return
	
	target.y = 0
	var way_to_target = get_tree().create_tween()
	way_to_target.tween_property($HealthComponent,"auto_translate_mode",target,time_to_target)
	
	
	
	pass
