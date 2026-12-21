extends Node3D

# Kurzerklärung Seelenbombe:
# Sobald Seelenbombe in der Szene instanziert wird setzt sie target auf die Mausposition und ruft sie eine Methode
# im Player Skript, die eine Methode im Seelenbomben Skript aufruft und die SpielerNode übergibt.
# Die Bewegungen des Skills sind durch die Bewegung der ersten Node umgesetzt,
# da dadurch auch alle anderen Nodes verschoben werden.
# Nachdem die Spielerposition übergeben wurde wird der Skill zum Spieler versetzt,
# alles unsichtbar gemacht und hurtboxen aus, das Projektil wird sichbar gemacht,
# die Nodes werden mit einem Tweener verschoben, am Ziel wechseln Projektil und Explosion
# die Sichbatkeit und die Hurtbox der Explosion wird aktiviert.
# nach time_to_die "stirbt" die Seelenbombe

@export var time_to_target = 0.5
@export var time_to_die = 2.0
@export var projektil : Node3D
@export var explosion : Node3D
@export var collisionshape : CollisionShape3D

var height = 3.0
var has_start : bool = false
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
	if has_start:
		return
	has_start = true
	
	position = Player.position
	
	var half_to_target = position + (target - position)/2
	
	var twee = self.create_tween()
	twee.tween_property(self,"position",half_to_target,time_to_target/2)
	twee.parallel().tween_property(self,"position:y",height,time_to_target/2).set_ease(Tween.EASE_OUT)
	twee.tween_property(self,"position",Vector3(target.x,height,target.z),time_to_target/2)
	twee.parallel().tween_property(self,"position:y",0,time_to_target/2).set_ease(Tween.EASE_OUT)
	
	await twee.finished
	
	disable_children()
	enable_children(explosion)
	enable_dmg()
	
	await get_tree().create_timer(time_to_die).timeout
	
	queue_free()
