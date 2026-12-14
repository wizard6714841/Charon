extends Node3D

@export var overlay_duration: float = 2.0
@onready var mesh: MeshInstance3D = $"Archway Sumpfflanzen Small"
var overlay_material : Material
var overlay_timer : Timer

var RoomAkt : Node #speichert aktuellen Raum in dem MeshInstanz steht
var EnemyAkt : Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	overlay_material = mesh.material_overlay
	mesh.material_overlay = null
	
	overlay_timer = Timer.new() #baut Timer einmal
	overlay_timer.one_shot = true #läuft 1x, stops after reaching the end
	overlay_timer.timeout.connect(hide_object) #signal timeout = timer ends, then call hide_object
	add_child(overlay_timer) #Timer in Szenenbaum
	
	RoomAkt = get_parent().get_parent()
	# von akt. Objekt ausgehend: smallArchway = 1 Parent, davon parent: Raum
	EnemyAkt = RoomAkt.find_child("enemy*") # returnt graue Node enemy1
	
func hide_object():
	mesh.material_overlay = null
	$CollisionShape3D.disabled = true
	visible = false
		
func show_fire(): #upon event: show material overlay
	mesh.material_overlay = overlay_material 
	overlay_timer.start(overlay_duration)
	
# Prüft, ob im AktRaum noch Kinder von Gruppe Enemy existieren 
func Check_LastEnemyDead(): 
	var SpawnerAkt 
	SpawnerAkt = EnemyAkt.get_children() #speichert Array in SpawnerAkt
	
	for i in SpawnerAkt:
		var RealEnemyAkt = i.get_children() #Kinder von Spawner -> Richtige Enemy-Objekte
		for j in RealEnemyAkt:
			j.get_groups()
			
			RoomAkt.get_nodes_in_group("enemy")
	#if ... == 0/empty: #enemy Array
		#return true
	#else: 
		#return false

func UponLastEnemyDeadOpenDoor(): 
	if Check_LastEnemyDead() == true: 
		show_fire() # = start timer
			
