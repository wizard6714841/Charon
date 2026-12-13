class_name mainMenu
extends Control

@onready var main_buttons: VBoxContainer = $Main
@onready var options: Panel = $Options
@onready var video: Panel = $Video
@onready var audio: Panel = $Audio

# Called when the node enters the scene tree for the first time.
func _ready() :
	options.visible = false
	video.visible = false
	audio.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_start_pressed():
	get_tree().change_scene_to_file("res://starsequenz.tscn")

func _on_button_options_pressed() -> void:
	print("Settings pressed")
	options.visible = true
	audio.visible = true
	$Options/Audio.button_pressed = true # Damit gilt der button als gedrückt und leuchtet gleich in den Einstellungen

func _on_exit_2_pressed():
	get_tree().quit()

func _on_back_options_2_pressed():
	_ready()

func _on_audio_pressed():
	audio.visible = true
	video.visible = false

func _on_video_pressed():
	video.visible = true
	audio.visible = false
