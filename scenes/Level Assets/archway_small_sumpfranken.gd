extends Node3D

var RoomAkt : Node #speichert aktuellen Raum in dem MeshInstanz steht
var EnemyAkt : Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	RoomAkt = get_parent().get_parent()
	# von akt. Objekt ausgehend: smallArchway = 1 Parent, davon parent Raum
	EnemyAkt = RoomAkt.find_child("enemy*") # returnt graue Node enemy1
	
	# Prüft, ob im AktRaum noch Kinder von Gruppe Enemy existieren 
func LastEnemyDeadOpenDoor(): 
	var SpawnerAkt 
	SpawnerAkt = EnemyAkt.get_children() # speichert Array in SpawnerAkt
	for i in SpawnerAkt:
		var RealEnemyAkt = i.get_children()
		for j in RealEnemyAkt:
			j.get_groups() 
	
	
		RoomAkt.get_nodes_in_group("enemy")
		
		# var GegnerimRaum, Array leer, o returnt, = true
		# if == true/0/empty
			#$CollisionShape3D.disabled = true
			#visible = false
