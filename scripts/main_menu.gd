extends Control

const ARENA_SCENE := "res://scenes/arena.tscn"

var _busy := false
var _background: ColorRect
var _title: Label

func _ready() -> void:
	_build_menu()
	_play_intro()

func _build_menu() -> void:
	_background = ColorRect.new()
	_background.color = Color("#101820")
	_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_background)

	var glow := ColorRect.new()
	glow.color = Color(0.08, 0.20, 0.25, 0.35)
	glow.position = Vector2(0, 390)
	glow.size = Vector2(1280, 330)
	_background.add_child(glow)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(420, 0)
	column.add_theme_constant_override("separation", 18)
	center.add_child(column)

	_title = Label.new()
	_title.text = "TACTICAL STRIKE"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 48)
	_title.add_theme_color_override("font_color", Color("#e9f2f4"))
	column.add_child(_title)

	var subtitle := Label.new()
	subtitle.text = "MOBILE  •  OFFLINE TEST BUILD"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color("#7fa6ad"))
	column.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 24
	column.add_child(spacer)

	var play_button := _make_button("ИГРАТЬ С БОТАМИ", Color("#1d7880"))
	play_button.pressed.connect(_start_match)
	column.add_child(play_button)

	var online_button := _make_button("ОНЛАЙН — СКОРО", Color("#343b42"))
	online_button.disabled = true
	online_button.modulate = Color(0.55, 0.58, 0.60, 0.72)
	online_button.tooltip_text = "Онлайн будет добавлен позже. Сейчас доступна игра с ботами."
	column.add_child(online_button)

	var note := Label.new()
	note.text = "Сейчас доступен только одиночный режим с ботами"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", Color("#9aaeb2"))
	note.add_theme_font_size_override("font_size", 14)
	column.add_child(note)

func _make_button(caption: String, tint: Color) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(420, 62)
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color.WHITE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = tint
	normal.corner_radius_top_left = 8
	normal.corner_radius_top_right = 8
	normal.corner_radius_bottom_left = 8
	normal.corner_radius_bottom_right = 8
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = tint.lightened(0.13)
	button.add_theme_stylebox_override("hover", hover)
	return button

func _play_intro() -> void:
	_title.scale = Vector2(0.82, 0.82)
	_title.modulate.a = 0.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(_title, "scale", Vector2.ONE, 0.65).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_title, "modulate:a", 1.0, 0.55)

func _start_match() -> void:
	if _busy:
		return
	_busy = true
	var overlay := ColorRect.new()
	overlay.color = Color("#080e13")
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)

	var loading := VBoxContainer.new()
	loading.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	loading.position = Vector2(-210, -55)
	loading.custom_minimum_size = Vector2(420, 110)
	overlay.add_child(loading)

	var label := Label.new()
	label.text = "ЗАГРУЗКА МАТЧА С БОТАМИ"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color("#e9f2f4"))
	label.add_theme_font_size_override("font_size", 22)
	loading.add_child(label)

	var progress := ProgressBar.new()
	progress.custom_minimum_size = Vector2(420, 18)
	progress.min_value = 0
	progress.max_value = 100
	progress.value = 0
	loading.add_child(progress)

	var percent := Label.new()
	percent.text = "0%"
	percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	percent.add_theme_color_override("font_color", Color("#8fb5ba"))
	loading.add_child(percent)

	var tween := create_tween()
	tween.tween_method(func(value: float) -> void:
		progress.value = value
		percent.text = str(int(value)) + "%"
	, 0.0, 100.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(func() -> void:
		get_tree().change_scene_to_file(ARENA_SCENE)
	)
