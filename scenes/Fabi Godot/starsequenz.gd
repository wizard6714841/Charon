extends Control

@onready var videoplayer: VideoStreamPlayer = $VideoStreamPlayer
@onready var skipper: Label = $Label
@onready var dialog: VideoStreamPlayer = $VideoStreamPlayer2

var _is_skipped := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	dialog.visible = false
	fade_rect.visible = false

func _input(event: InputEvent):
	if event.is_action_pressed("skip_video"):
		_is_skipped = true
		videoplayer.stop()
		skipper.visible = false
		videoplayer.visible = false
		dialog.visible = true

@onready var fade_rect: ColorRect = $FadeRect

func toggle_node_via_black(target_node: CanvasItem, show_target: bool, duration: float = 0.25) -> void:
	fade_rect.visible = true
	fade_rect.modulate.a = 0.0

	var tween := create_tween()
	# 1. Weich in Schwarz einblenden
	tween.tween_property(fade_rect, "modulate:a", 1.0, duration)
	# 2. Im schwarzen Moment die Node umschalten
	tween.tween_callback(func() -> void:
		target_node.visible = show_target
	)
	# 3. Aus Schwarz wieder ausblenden
	tween.tween_property(fade_rect, "modulate:a", 0.0, duration)
	# 4. Overlay wieder verstecken
	tween.tween_callback(func() -> void:
		fade_rect.visible = false
	)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
