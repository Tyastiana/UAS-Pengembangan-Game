extends Control

@onready var start_button = $VBoxContainer/Button

func _ready():
	start_button.pressed.connect(_on_start_pressed)

func _on_start_pressed():
	$ClickSound.play()
	get_tree().change_scene_to_file("res://level_borobudur.tscn")


func _on_button_pressed() -> void:
	pass # Replace with function body.
