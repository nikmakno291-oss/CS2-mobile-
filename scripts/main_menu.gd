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
	column.add_theme_constant_override("separation", 14)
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
	spacer.custom_minimum_size.y = 12
	column.add_child(spacer)

	var play_button := _make_button("ИГРАТЬ С БОТАМИ", Color("#1d7880"))
	play_button.pressed.connect(_start_match)
	column.add_child(play_button)

	var online_button := _make_button("ОНЛАЙН — СКОРО", Color("#343b42"))
	online_button.disabled = true
	online_button.modulate = Color(0.55, 0.58, 0.60, 0.72)
	online_button.tooltip_text = "Онлайн будет добавлен позже. Сейчас доступна игра с ботами."
	column.add_child(online_button)

	var settings_button := _make_button("НАСТРОЙКИ ГРАФИКИ", Color("#40515c"))
	settings_button.pressed.connect(_open_settings)
	column.add_child(settings_button)

	var note := Label.new()
	note.text = "Одиночный режим с ботами • настройки сохраняются"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", Color("#9aaeb2"))
	note.add_theme_font_size_override("font_size", 14)
	column.add_child(note)

func _make_button(caption: String, tint: Color) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(420, 58)
	button.add_theme_font_size_override("font_size", 19)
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

func _open_settings() -> void:
	if _busy:
		return

	var overlay := ColorRect.new()
	overlay.name = "SettingsOverlay"
	overlay.color = Color(0.015, 0.025, 0.035, 0.88)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 440)
	center.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)

	var heading := Label.new()
	heading.text = "НАСТРОЙКИ ПРОИЗВОДИТЕЛЬНОСТИ"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 22)
	column.add_child(heading)

	_add_setting_label(column, "Качество графики")
	var preset_option := OptionButton.new()
	preset_option.add_item("Низкая")
	preset_option.add_item("Средняя")
	preset_option.add_item("Высокая")
	preset_option.select(["Низкая", "Средняя", "Высокая"].find(PerformanceManager.graphics_preset))
	preset_option.item_selected.connect(func(index: int) -> void:
		PerformanceManager.set_graphics_preset(preset_option.get_item_text(index))
	)
	column.add_child(preset_option)

	_add_setting_label(column, "Ограничение кадров")
	var fps_option := OptionButton.new()
	var fps_items := [
		["Авто (частота экрана)", 1000, -1],
		["30 FPS", 30, 30],
		["50 FPS", 50, 50],
		["60 FPS", 60, 60],
		["90 FPS", 90, 90],
		["120 FPS", 120, 120],
		["144 FPS", 144, 144],
		["165 FPS", 165, 165],
		["240 FPS", 240, 240],
		["Без ограничения", 0, 0]
	]
	var selected_index := 0
	for item in fps_items:
		fps_option.add_item(str(item[0]), int(item[1]))
		if int(item[2]) == PerformanceManager.fps_limit:
			selected_index = fps_option.item_count - 1
	fps_option.select(selected_index)
	fps_option.item_selected.connect(func(index: int) -> void:
		var selected_id := fps_option.get_item_id(index)
		PerformanceManager.set_fps_limit(-1 if selected_id == 1000 else selected_id)
	)
	column.add_child(fps_option)

	var adaptive_check := CheckButton.new()
	adaptive_check.text = "Автоматически снижать 3D-нагрузку при просадках"
	adaptive_check.button_pressed = PerformanceManager.adaptive_enabled
	adaptive_check.toggled.connect(PerformanceManager.set_adaptive_enabled)
	column.add_child(adaptive_check)

	var info := Label.new()
	info.text = "Авто следует частоте экрана, а при длительных просадках снижает графику и лимит до 50 FPS."
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_font_size_override("font_size", 13)
	info.add_theme_color_override("font_color", Color("#9aaeb2"))
	column.add_child(info)

	var status := Label.new()
	status.text = PerformanceManager.get_status_text()
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 13)
	column.add_child(status)

	var close_button := _make_button("ГОТОВО", Color("#1d7880"))
	close_button.pressed.connect(func() -> void:
		overlay.queue_free()
	)
	column.add_child(close_button)

func _add_setting_label(parent: VBoxContainer, caption: String) -> void:
	var label := Label.new()
	label.text = caption
	label.add_theme_font_size_override("font_size", 16)
	parent.add_child(label)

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
