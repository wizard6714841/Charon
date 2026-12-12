extends Camera3D

@export var player : CharacterBody3D

@onready var death_screen : PackedScene = preload("uid://d4gfhiwj4u1vq")

func death() -> void:
	add_child(death_screen.instantiate())

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	position.x = player.position.x - 2
	position.z = player.position.z + 2
