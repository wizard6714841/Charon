extends Node3D

@export var time_to_target = 1
@export var projektil : Node3D
@export var explosion : Node3D

func _ready() -> void:
	Signalsglobal.PlayerPositionAntwort.connect(bewegung)


	## Gibt den Punkt zurück auf den die Maus zeigt, null bei keinem Treffer
func mouse() -> Vector3:
	var camera = get_tree().root.get_camera_3d()
	var mouse_pos := get_viewport().get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse_pos)
	var ray_dir := camera.project_ray_normal(mouse_pos)
	
	var ground := Plane(Vector3.UP, global_position.y)
	var hit = ground.intersects_ray(ray_origin, ray_dir)
	if(typeof(hit) == TYPE_NIL):
		return Vector3(-1.0,-1.0,-1.0)
	return hit

func disable_children() -> void:
	var children = get_children()
	print(children)
	for i in children:
		i.visible = false

func enable_children(parent : Node3D) -> void:
	parent.visible = true
	var children = parent.get_children(true)
	for i in children:
		i.visible = true

func _on_tree_entered() -> void:
		Signalsglobal.PlayerPositionFrage.emit()


func bewegung(Player_Position : Vector3) -> void:
	disable_children()
	
	enable_children(projektil)
	
	var target = mouse()
	if(target == Vector3(-1.0,-1.0,-1.0)):
		queue_free()
		return
	target.y = 0
	
	var start = Player_Position
	
	position = start
	
	print(target)
	
	
	var tween = get_tree().create_tween()
	tween.tween_property(self, "position", target, time_to_target)
	await tween.finished
	
	disable_children()
	enable_children(explosion)
	
	pass
