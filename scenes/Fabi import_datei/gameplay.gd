extends Control
@onready var menuBox: Control = $"Control/Menü Kasten"
@onready var options: Panel = $Control/Options
@onready var video: Panel = $Control/Video
@onready var audio: Panel = $Control/Audio
@onready var skillWindow: Panel = $"Control/Skill-Fenster"

@onready var skill_buttons: Array[TextureButton] = [$"Control/Skill-Fenster/Skill 1",$"Control/Skill-Fenster/Skill 2", $"Control/Skill-Fenster/Skill 3"]
@onready var preview: TextureRect = $"Control/Skill-Fenster/TextureRect"
@onready var skill_description: Label = $"Control/Skill-Fenster/Label"

# Daten zu den drei Fähigkeiten (Reihenfolge wie die Buttons oben)
var skills := [
	{"name": "Blitzschlag:", "text": "Schlägt blitzschnell zu und betäubt den Gegner."},
	{"name": "Feuerstoß:", "text": "Verursacht Feuerschaden in einem Bereich."},
	{"name": "Dunkler Strudel:", "text": "Zieht Gegner an und verlangsamt sie."}
]

var selected_index := -1     # Mekr sich welche fähigkeit angeklickt wurde: -1 = noch nichts ausgewählt

#läuft über alle drei Buttons und jeder Buttons schicken signale 
# mouse_entered: die Maus fährt auf den Button
# mouse_exited: die Maus verlässt ihn
# pressed: wird angelickt
# .connect() sagt, welche Funktion aufgerufen werden soll
# bind(i) hängt die Nummer des Buttons als Argument an. So weiß die Funktion welcher button das signal ausgelöst hat 
# _show_skill(-1) zeigt leeren Startzustand

func _ready():
	
	menuBox.visible = false
	options.visible = false
	video.visible = false
	audio.visible = false
	skillWindow.visible = false
	
	for i in skill_buttons.size():
		var btn := skill_buttons[i]
		btn.mouse_entered.connect(_on_skill_hovered.bind(i))
		btn.mouse_exited.connect(_on_skill_unhovered)
		btn.pressed.connect(_on_skill_pressed.bind(i))
	_show_skill(-1)

#Maus über Button index: zeig diese Fähigkeit an.
func _on_skill_hovered(index: int) -> void:
	_show_skill(index)               # Vorschau der Fähigkeit unter der Maus

#Maus weg: zeig die ausgewählte Fähigkeit wieder an, oder den leeren Zustand, wenn noch keine gewählt ist (-1)
func _on_skill_unhovered() -> void:
	_show_skill(selected_index)      # zurück zur ausgewählten (oder leer)

#Klick: merke dir die Nummer, zeig die Fähigkeit an und hebe den Button optisch hervor.
func _on_skill_pressed(index: int) -> void:
	selected_index = index
	_show_skill(index)
	_update_highlight()

#Bei index < 0 (nichts ausgewählt) wird das Bild gelöscht und ein Hinweistext angezeigt. return beendet die Funktion dann sofort.
#Sonst bekommt das TextureRect das Bild des Buttons (texture_normal ist das normale Bild eines TextureButtons), und das Label zeigt Name und Beschreibung. "\n" ist ein Zeilenumbruch.
func _show_skill(index: int) -> void:
	if index < 0:
		preview.texture = null
		skill_description.text = "Fahre über eine Fähigkeit, um sie anzusehen."
		return
	preview.texture = skill_buttons[index].texture_normal   # gleiches Bild wie der Button
	skill_description.text = skills[index]["name"] + "\n" + skills[index]["text"]

#Die Schleife geht alle Buttons durch. modulate färbt einen Knoten ein. 
#Color.WHITE lässt das Bild unverändert, Color(0.6, 0.6, 0.6) macht es dunkler. Der ausgewählte Button bleibt also hell, die anderen werden abgedunkelt. Die kurze Schreibweise A if Bedingung else B ist ein Einzeiler für "wenn ... dann A, sonst B".
func _update_highlight() -> void:
	for i in skill_buttons.size():
		# ausgewählter Button hell, die anderen etwas abgedunkelt
		skill_buttons[i].modulate = Color.WHITE if i == selected_index else Color(0.451, 0.362, 0.346, 1.0)


func _on_continue_pressed() -> void:
	menuBox.visible = false

func _on_options_pressed() -> void:
	print("Settings pressed")
	options.visible = true
	audio.visible = true
	menuBox.visible = false
	$Control/Options/Audio.button_pressed = true # Damit gilt der button als gedrückt und leuchtet gleich in den Einstellungen

func _on_main_menu_pressed():
	get_tree().change_scene_to_file("res://main_menü.tscn")

func _on_exit_pressed():
	get_tree().quit()

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
			menuBox.visible = not menuBox.visible
			options.visible = false
			audio.visible = false
			video.visible = false
			skillWindow.visible = false
 
func _input(event: InputEvent):
	if event.is_action_pressed("skill_window"):
		skillWindow.visible = not skillWindow.visible

func _on_back_pressed() -> void:
	menuBox.visible = true
	options.visible = false
	audio.visible = false
	video.visible = false


func _on_video_pressed() -> void:
	video.visible = true
	audio.visible = false

func _on_audio_pressed() -> void:
	audio.visible = true
	video.visible = false
