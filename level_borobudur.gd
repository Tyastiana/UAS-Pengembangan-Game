extends Control

# === NODE ===
@onready var timer = $Timer
@onready var popup = $PopupSejarah

@onready var label_timer = $HUD/PanelHud/VBoxContainer/HBoxWaktu/LabelTimer
@onready var label_nyawa = $HUD/PanelHud/VBoxContainer/HBoxNyawa/LabelNyawa
@onready var label_poin  = $HUD/PanelHud/VBoxContainer/HBoxPoin/LabelPoin
@onready var game_over_ui = $GameOverUI
@onready var tutorial_ui = $TutorialUI
@onready var highlight_border = $PuzzleArea/HighlightBorder
@onready var arrow_hint = $TutorialUI/ArrowHint
@onready var puzzle_area = $PuzzleArea

@onready var pieces = [
	$PuzzleArea/Piece1,
	$PuzzleArea/Piece2,
	$PuzzleArea/Piece3,
	$PuzzleArea/Piece4,
	$PuzzleArea/Piece5,
	$PuzzleArea/Piece6
]

@onready var slot_map = {
	$PuzzleArea/Piece1: $PuzzleArea/Board/Grid/Slot1,
	$PuzzleArea/Piece2: $PuzzleArea/Board/Grid/Slot2,
	$PuzzleArea/Piece3: $PuzzleArea/Board/Grid/Slot3,
	$PuzzleArea/Piece4: $PuzzleArea/Board/Grid/Slot4,
	$PuzzleArea/Piece5: $PuzzleArea/Board/Grid/Slot5,
	$PuzzleArea/Piece6: $PuzzleArea/Board/Grid/Slot6
}

# === STATE ===
var time_left := 0
var puzzle_selesai := false
var game_over_state := false

# === READY ===
func _ready():
	timer.wait_time = 1
	timer.one_shot = false
	timer.autostart = false
	timer.timeout.connect(_on_timer_tick)
	
	if not Global.pernah_main_borobudur: 
		tutorial_ui.visible = true
		highlight_border.visible = true
		play_arrow_hint() # ⬅️ PINDAH KE SINI
	else:
		tutorial_ui.visible = false
		highlight_border.visible = false
		start_level()

# === LEVEL START ===
func start_level():
	if Global.nyawa <= 0:
		if boleh_lanjut():
			Global.nyawa = 1
		else:
			game_over()
			return

	time_left = get_level_time()
	puzzle_selesai = false
	game_over_state = false
	acak_puzzle()
	timer.start()
	update_hud()

# === TIMER LOGIC ===
func get_level_time():
	match Global.level:
		1: return 90
		2: return 75
		3: return 60
		4: return 45
		_: return 45

func _on_timer_tick():
	if puzzle_selesai or game_over_state:
		return

	time_left -= 1
	update_hud()

	if time_left <= 0:
		timer.stop()
		kehilangan_nyawa()

# === NYAWA ===
func kehilangan_nyawa():
	Global.nyawa = max(Global.nyawa - 1, 0)
	update_hud()

	if Global.nyawa <= 0:
		Global.next_life_time = Time.get_unix_time_from_system() + 900
		game_over()
	else:
		start_level()

# === GAME OVER ===
func game_over():
	game_over_state = true
	timer.stop()
	update_hud()
	game_over_ui.visible = true
	
	$PuzzleArea.set_process(false)
	$PuzzleArea.set_process_input(false)

	print("GAME OVER")


# === BELI NYAWA ===
func beli_nyawa():
	if Global.poin >= 15:
		Global.poin -= 15
		Global.nyawa = 1
		start_level()
	else:
		print("Poin tidak cukup")

# === CEK WAKTU ===
func boleh_lanjut():
	return Time.get_unix_time_from_system() >= Global.next_life_time

# === PUZZLE ===
func acak_puzzle():
	for p in pieces:
		p.global_position = Vector2(
			randf_range(100, 900),
			randf_range(420, 600)
		)
		p.reset_parent()

func check_all_pieces():
	for p in pieces:
		if p.get_parent() != slot_map[p]:
			return
	puzzle_finish()

func puzzle_finish():
	timer.stop()

	var reward := 0

	# === REWARD PER LEVEL ===
	if Global.level == 1:
		match Global.nyawa:
			3: reward = 15
			2: reward = 10
			1: reward = 5
		Global.stempel.append("Borobudur")

	elif Global.level == 2:
		match Global.nyawa:
			3: reward = 20
			2: reward = 12
			1: reward = 7
		Global.stempel.append("Raja Ampat")

	elif Global.level == 3:
		match Global.nyawa:
			3: reward = 25
			2: reward = 15
			1: reward = 10
		Global.stempel.append("Rumah Adat")

	elif Global.level == 4:
		match Global.nyawa:
			3: reward = 30
			2: reward = 18
			1: reward = 15
		Global.stempel.append("Pantai Kuta")

	# === TAMBAH POIN & NAIK LEVEL ===
	Global.poin += reward
	Global.level += 1

	update_hud()

	# === POPUP EDUKASI ===
	popup.modulate.a = 0
	popup.visible = true
	popup.create_tween().tween_property(popup, "modulate:a", 1.0, 0.3)

	print("PUZZLE SELESAI | Level:", Global.level - 1, "| Poin:", Global.poin)

# === HUD ===
func update_hud():
	label_timer.text = "Waktu: %d" % time_left
	label_nyawa.text = "Nyawa: %d" % Global.nyawa
	label_poin.text = "Poin: %d" % Global.poin

func _on_button_retry_pressed():
	$ClickSound.play()
	game_over_ui.visible = false
	game_over_state = false
	Global.nyawa = 3
	
	$PuzzleArea.set_process(true)
	$PuzzleArea.set_process_input(true)

	start_level()
	update_hud()

	
func _on_button_menu_pressed():
	$ClickSound.play()
	print("MENU DIKLIK")
	get_tree().change_scene_to_file("res://opening.tscn")


#func _on_button_ritry_pressed() -> void:
	#pass # Replace with function body.


#func _on_button_mengerti_pressed() -> void:
	#pass # Replace with function body.

func _on_button_mengerti_pressed():
	$ClickSound.play()
	await get_tree().create_timer(0.1).timeout

	Global.pernah_main_borobudur = true
	tutorial_ui.visible = false
	highlight_border.visible = false
	
	$MusicBorobudur.play()
	start_level()
	
func play_arrow_hint():
	arrow_hint.visible = true

	var start_pos = puzzle_area.global_position + Vector2(
		puzzle_area.size.x / 2,
		-80
	)
	var target_pos = puzzle_area.global_position + puzzle_area.size / 2

	arrow_hint.global_position = start_pos

	var tween = create_tween()
	tween.tween_property(
		arrow_hint,
		"global_position",
		target_pos,
		1.0
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	tween.tween_callback(func():
		arrow_hint.visible = false
)


func _on_button_lanjut_pressed():
	$ClickSound.play()
	await get_tree().create_timer(0.15).timeout

	match Global.level:
		2:
			get_tree().change_scene_to_file("res://level_raja_ampat.tscn")
		3:
			get_tree().change_scene_to_file("res://level_rumah_adat.tscn")
		4:
			get_tree().change_scene_to_file("res://level_pantai_kuta.tscn")
		5:
			get_tree().change_scene_to_file("res://end_screen.tscn")
		_:
			get_tree().change_scene_to_file("res://opening.tscn")
