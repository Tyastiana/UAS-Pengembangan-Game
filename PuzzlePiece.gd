extends TextureRect

var dragging := false
var offset := Vector2.ZERO
var start_parent: Node
var start_position: Vector2

func is_game_locked() -> bool:
	var level = get_tree().current_scene
	return level.game_over_state or level.puzzle_selesai

func _ready():
	start_parent = get_parent()
	start_position = position

func reset_parent():
	start_parent = get_parent()
	start_position = position

func _gui_input(event):
	if is_game_locked():
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			offset = get_global_mouse_position() - global_position
			z_index = 10
		else:
			dragging = false
			z_index = 0
			check_drop()

	elif event is InputEventMouseMotion and dragging:
		global_position = get_global_mouse_position() - offset

func check_drop():
	var level = get_tree().current_scene

	if level.game_over_state or level.puzzle_selesai:
		return

	for slot in level.slot_map.values():
		if get_global_rect().intersects(slot.get_global_rect()):
			if level.slot_map[self] == slot:
				reparent(slot)
				position = Vector2.ZERO

				var snap_sound = level.get_node_or_null("PopSound")
				if snap_sound:
					snap_sound.play()

				level.check_all_pieces()
				return
			else:
				if Global.nyawa > 0:
					Global.nyawa -= 1
					level.update_hud()
					print("Salah! Nyawa:", Global.nyawa)

					if Global.nyawa <= 0:
						level.game_over()
				break

	reparent(start_parent)
	position = start_position

func layout_full_rect():
	anchor_left = 0
	anchor_top = 0
	anchor_right = 1
	anchor_bottom = 1
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0

func is_game_over():
	return get_tree().current_scene.game_over_state
