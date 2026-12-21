extends Node3D

# Ein Bauplan für Skills
# Mach eine Szene, kopiere den Inhalt dieser Szene (ohne die Node SkillBlueprint),
# dubliziere das Skript skill_blueprint.gd und gib deiner ersten Node in der Szenen das neue Skript
# der Code für das, was der Skill machen soll kommt in _on_start_recieved
# Es gibt ein paar Funktionen, die bereitgestellt werden

# An der verwendung der Skills durch den Spieler arbeite ich noch
# node_3d.tscn war mein Test für die Funktion des Skills, kann gerne verwendet werden

@export var time_to_target = 0.5
@export var time_to_die = 2.0
@export var projektil : Node3D
@export var explosion : Node3D
@export var collisionshape : CollisionShape3D

# has_start überprüft, ob der Skill schon ausgeführt wird
var has_started : bool = false
var target : Vector3

## Gibt den Punkt zurück auf den die Maus zeigt, null bei keinem Treffer
func mouse() -> Vector3:
	var camera = get_tree().root.get_camera_3d()
	var mouse_pos := get_viewport().get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse_pos)
	var ray_dir := camera.project_ray_normal(mouse_pos)
	
	var ground := Plane(Vector3.UP, global_position.y)
	var hit = ground.intersects_ray(ray_origin, ray_dir)
	if(typeof(hit) == TYPE_NIL):
		return Vector3(-1,-1,-1)
	return hit

## turns children invisible
func disable_children() -> void:
	var children = get_children(true)
	for i in children:
		i.visible = false

## turns children visible
func enable_children(parent : Node3D) -> void:
	var children = parent.get_children(true)
	for i in children:
		i.visible = true

func enable_dmg() -> void:
	collisionshape.disabled = false

func disable_dmg() -> void:
	collisionshape.disabled = true

func _on_tree_entered() -> void:
	
	target = mouse()
	if(target == Vector3(-1,-1,-1)):
		queue_free()
		return
	target.y = 0
	
	disable_children()
	enable_children(projektil)
	disable_dmg()
	
	get_tree().call_group("player","_on_start_asked")


func _on_start_recieved(Player : Node) -> void:
	if has_started:
		return
	has_started = true
	
	position = Player.position
	
	var twee = self.create_tween()

	twee.tween_property(self,"position",target,time_to_target)
	
	await twee.finished
	
	disable_children()
	enable_children(explosion)
	enable_dmg()
	
	await get_tree().create_timer(time_to_die).timeout
	
	queue_free()
