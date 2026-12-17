@tool
extends Node3D
class_name HealthComponent

## Referenz zur Hit Box
@export var hit_box : Area3D
## Referenz zur Hurt Box
@export var hurt_box : Area3D

## Maximale Leben
@export var max_health : float = 100:
	set(value):
		max_health = value
		update_configuration_warnings()
## Leben
@export var health : float = 100:
	set(value):
		health = value
		update_configuration_warnings()

## Schadens Wert
@export var damage : float = 0:
	set(value):
		damage = value
		update_configuration_warnings()

#@onready var state_chart : StateChart = $"../StateChart"

@onready var health_bar: Sprite3D = $"../health_bar"

func _ready() -> void:
	health_bar.set_max_value(get_max_health())

func _physics_process(_delta: float) -> void:
	if get_parent().position.y <= -5.0:
		_death()

## Warnung ausgeben falls @export nicht gesetzt wird oder falsch gesetzt wird
func _get_configuration_warnings() -> PackedStringArray:
	## Warnung das die Area3D Fehlen
	if (hit_box == null) or (hurt_box == null):
		return ["hit_box oder hurt_box ist nicht gesetzt!"]
	
	## Warnung für falsche Namen
	if (hit_box.name != "HitBox"):
		return ["die Area3D hat nicht den namen HitBox"]
	if (hurt_box.name != "HurtBox"):
		return ["die Area3D hat nicht den namen HurtBox"]
	
	## Warnung für nicht verbundene Signale
	if hit_box.get_signal_connection_list("body_entered") == []:
		return ["das signal 'body_entered' von HitBox hat keine Verbindung!"]
	if hurt_box.get_signal_connection_list("body_entered") == []:
		return ["das signal 'body_entered' von HurtBox hat keine Verbindung!"]
	
	## Warnung für falsch verbundenes Signal
	if hit_box.get_signal_connection_list("body_entered")[0]["callable"].get_object() != self:
		return ["das signal 'body_entered' von HitBox ist nicht mit 'HealthComponent' verbunden"]
	if hurt_box.get_signal_connection_list("body_entered")[0]["callable"].get_object() != self:
		return ["das signal 'body_entered' von HurtBox ist nicht mit 'HealthComponent' verbunden"]
	
	## Warnung für falsche Werte
	if max_health < 1:
		return ["max health darf nicht kleiner 1 sein!"]
	if health > max_health:
		return ["die health kann nicht größer die wie max_health sein"]
	if damage < 0:
		return ["damage darf nicht negativ sein!"]
	return []

# Setter
## Setzte Leben
func _set_max_health(value : float) -> void:
	if value < 1:
		print("ERROR, max_health muss größer 0 sein!")
	else:
		max_health = value
## Setzte Leben
func _set_health(value : float) -> void:
	if value <= 0:
		print("ERROR, health muss größer 0 sein!")
		health_bar.update_value(0.0)
		_death()
	else:
		health = value
		health_bar.update_value(get_health())
## Setzte Schaden
func _set_damage(value : float) -> void:
	if value < 0:
		print("ERROR, damage muss größer 0 sein!")
	else:
		damage = value

# Getter
## Hole Maximales Leben
func get_max_health() -> float:
	return max_health
## Hole Leben
func get_health() -> float:
	return health
## Hole Schaden
func get_damage() -> float:
	return damage

## Schaden machen
func _deal_damage() -> float:
	return get_damage()

## Schaden bekommen
func _receive_damage(value : float) -> void:
	_set_health(get_health() - value)
	get_parent().current_Anim = get_parent().HIT
	#if get_parent().is_in_group("player")


func _death() -> void:
	if get_parent().is_in_group("player"):
		Sceneloading.LoadScene("uid://ce5wu25pvcrcb")
	else:
		get_parent().queue_free()

func _on_hit_box_body_entered(_body: Node3D) -> void:
	pass
	#if (body.is_in_group("player") or body.is_in_group("enemy")):
	#	return
	#else:
	#	if not body.find_child("HurtBox").find_child().is_in_group("weapon"):
	#		return
	#	else:
	#		var health_component = body.find_child("HealthComponent")
	#		if (get_health() - health_component.get_damage()) > 0:
	#			_receive_damage(health_component.get_damage())

func _on_hurt_box_body_entered(body: Node3D) -> void:
	if not (body.is_in_group("player") or body.is_in_group("enemy")):
		return
	else:
		if body.is_in_group("player")and get_parent().is_in_group("player"):
			return
		if body.is_in_group("enemy")and get_parent().is_in_group("enemy"):
			return
		if body.is_in_group("player"):
			if body.is_imortal:
				return
		
		if not body.find_child("HitBox").get_child(0).is_in_group("hitbox"):
			return
		else:
			print(body.find_child("HealthComponent"))
			body.find_child("HealthComponent")._receive_damage(self._deal_damage())
