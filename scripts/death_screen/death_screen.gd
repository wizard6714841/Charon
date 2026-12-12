extends Control

@export var color_rect : ColorRect
var tween = create_tween()

func _draw_death_screen() -> void:
	tween.tween_property(color_rect, "modulate:a", 1.0, 1.0)   

func _on_tree_entered() -> void:
	print("Death Screen")
	_draw_death_screen()
