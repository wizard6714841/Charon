extends Node3D

@export var time_to_target = 0.5
@export var time_to_die = 2.0
@export var projektil : Node3D
@export var explosion : Node3D
@export var collisionshape : CollisionShape3D

var has_start : bool = false
var target : Vector3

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

func enable_dmg() -> void:
	collisionshape.disabled = false

func _on_tree_entered() -> void:
<<<<<<< Updated upstream
		Signalsglobal.PlayerPositionFrage.emit()


func bewegung(Player_Position : Vector3) -> void:
=======
	target = mouse()
>>>>>>> Stashed changes
	disable_children()
	enable_children(projektil)
	
<<<<<<< Updated upstream
	var target = mouse()
	if(target == Vector3(-1.0,-1.0,-1.0)):
=======
	if(target == Vector3(-1,-1,-1)):
>>>>>>> Stashed changes
		queue_free()
		return
	target.y = 0
	
<<<<<<< Updated upstream
	var start = Player_Position
	
	position = start
	
	print(target)
	
	
	var tween = get_tree().create_tween()
	tween.tween_property(self, "position", target, time_to_target)
	await tween.finished
=======
	get_tree().call_group("player", "_on_start_asked")

func _on_start_recieved(start : Vector3) -> void:
	if has_start:
		return
	position = start
	has_start = true
	
	var twee = self.create_tween()
	twee.tween_property(self,"position",target,time_to_target)
	
	await twee.finished
>>>>>>> Stashed changes
	
	disable_children()
	enable_children(explosion)
	enable_dmg()
	
	await get_tree().create_timer(time_to_die).timeout
	
	queue_free()
