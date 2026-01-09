extends Control

@onready var label_skor = $CenterContainer/Panel/VBoxContainer/LabelSkor

func _ready():
	label_skor.text = "Skor Akhir: " + str(Global.poin)

func _on_button_menu_pressed():
	$ClickSound.play()
	get_tree().change_scene_to_file("res://opening.tscn")
