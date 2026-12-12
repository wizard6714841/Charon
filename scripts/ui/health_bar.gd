extends Sprite3D

@onready var progress_bar: ProgressBar = $SubViewport/Panel/ProgressBar

func set_max_value(value : float) -> void:
	progress_bar.max_value = value
	update_value(progress_bar.max_value)

func set_min_value(value : float) -> void:
	progress_bar.min_value = value

func update_value(value : float) -> void:
	progress_bar.value = value
