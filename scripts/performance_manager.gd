extends Node

## Runtime graphics and frame-rate manager.
## Rendering FPS can exceed the fixed 60 Hz physics tick rate.

const SETTINGS_PATH := "user://settings.cfg"
const PRESETS := {
	"Низкая": {"scale": 0.70, "lod": 2.0, "shadow_atlas": 512, "msaa": Viewport.MSAA_DISABLED},
	"Средняя": {"scale": 0.85, "lod": 1.3, "shadow_atlas": 1024, "msaa": Viewport.MSAA_DISABLED},
	"Высокая": {"scale": 1.0, "lod": 1.0, "shadow_atlas": 2048, "msaa": Viewport.MSAA_2X}
}

var graphics_preset: String = "Низкая"
## -1 = match display refresh rate, 0 = uncapped.
var fps_limit: int = -1
var adaptive_enabled: bool = true

var _quality_pressure: float = 0.0
var _auto_fps_cap_override: int = 0
var _sample_timer: float = 0.0
var _slow_samples: int = 0
var _good_samples: int = 0

func _ready() -> void:
	_load_settings()
	_apply_all()

func _process(delta: float) -> void:
	if not adaptive_enabled:
		return

	_sample_timer += delta
	if _sample_timer < 2.0:
		return
	_sample_timer = 0.0

	var measured_fps := float(Performance.get_monitor(Performance.TIME_FPS))
	if measured_fps <= 0.0:
		return

	var target_fps := float(_effective_fps_cap())
	if target_fps <= 0.0:
		target_fps = _display_refresh_rate()

	if measured_fps < target_fps * 0.82:
		_slow_samples += 1
		_good_samples = 0
	elif measured_fps > target_fps * 0.94:
		_good_samples += 1
		_slow_samples = 0
	else:
		_slow_samples = 0
		_good_samples = 0

	# Reduce rendering cost only after multiple slow samples.
	if _slow_samples >= 2:
		if _quality_pressure < 0.18:
			_quality_pressure = minf(_quality_pressure + 0.05, 0.18)
			_apply_viewport_quality()
		elif fps_limit == -1:
			# Lower the Auto cap only after quality reductions were applied.
			_auto_fps_cap_override = _next_lower_auto_cap(target_fps)
			_apply_fps_limit()
		_slow_samples = 0
	elif _good_samples >= 6:
		# Restore quality gradually to avoid oscillation.
		_quality_pressure = maxf(_quality_pressure - 0.025, 0.0)
		_good_samples = 0
		_apply_viewport_quality()

func set_graphics_preset(preset_name: String) -> void:
	if not PRESETS.has(preset_name):
		return
	graphics_preset = preset_name
	_quality_pressure = 0.0
	_auto_fps_cap_override = 0
	_apply_viewport_quality()
	_save_settings()

func set_fps_limit(limit_value: int) -> void:
	if limit_value != -1 and limit_value != 0 and limit_value not in [30, 50, 60, 90, 120, 144, 165, 240]:
		return
	fps_limit = limit_value
	_auto_fps_cap_override = 0
	_apply_fps_limit()
	_save_settings()

func set_adaptive_enabled(enabled: bool) -> void:
	adaptive_enabled = enabled
	_slow_samples = 0
	_good_samples = 0
	if not enabled:
		_quality_pressure = 0.0
		_auto_fps_cap_override = 0
		_apply_viewport_quality()
		_apply_fps_limit()
	_save_settings()

func get_effective_fps_cap() -> int:
	return _effective_fps_cap()

func get_status_text() -> String:
	var cap := _effective_fps_cap()
	var cap_text := "без ограничения" if cap == 0 else str(cap) + " FPS"
	return "Лимит: " + cap_text + "  |  Адаптация: " + ("вкл." if adaptive_enabled else "выкл.")

func _effective_fps_cap() -> int:
	if fps_limit == -1:
		if _auto_fps_cap_override > 0:
			return _auto_fps_cap_override
		return clampi(roundi(_display_refresh_rate()), 30, 240)
	return fps_limit

func _next_lower_auto_cap(current_cap: float) -> int:
	for cap in [240, 165, 144, 120, 90, 60, 50]:
		if float(cap) < current_cap:
			return cap
	return 50

func _display_refresh_rate() -> float:
	var refresh_rate := DisplayServer.screen_get_refresh_rate()
	if refresh_rate < 0.0:
		return 60.0
	return clampf(refresh_rate, 30.0, 240.0)

func _apply_all() -> void:
	_apply_fps_limit()
	_apply_viewport_quality()

func _apply_fps_limit() -> void:
	Engine.max_fps = _effective_fps_cap()

func _uses_compatibility_renderer() -> bool:
	var setting_path := "rendering/renderer/rendering_method"
	if OS.get_name() == "Android":
		setting_path = "rendering/renderer/rendering_method.mobile"
	var method := str(ProjectSettings.get_setting(setting_path, "gl_compatibility"))
	return method == "gl_compatibility" or method == "compatibility"

func _apply_viewport_quality() -> void:
	var viewport := get_viewport()
	if viewport == null:
		return

	var preset: Dictionary = PRESETS[graphics_preset]
	var pressure := _quality_pressure

	viewport.msaa_3d = Viewport.MSAA_DISABLED if pressure >= 0.05 else int(preset["msaa"])
	viewport.positional_shadow_atlas_size = 512 if pressure >= 0.10 else int(preset["shadow_atlas"])
	viewport.mesh_lod_threshold = float(preset["lod"]) + pressure * 4.0

	# The GL Compatibility renderer does not use the same separate 3D buffer
	# scaling path as Forward+/Mobile. Use LOD and shadow budgets there instead.
	if not _uses_compatibility_renderer():
		viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		viewport.scaling_3d_scale = clampf(float(preset["scale"]) - pressure, 0.52, 1.0)

	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	viewport.use_occlusion_culling = graphics_preset == "Низкая" or pressure >= 0.10

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return

	var saved_preset := str(config.get_value("graphics", "preset", graphics_preset))
	if PRESETS.has(saved_preset):
		graphics_preset = saved_preset

	fps_limit = int(config.get_value("performance", "fps_limit", fps_limit))
	if fps_limit != -1 and fps_limit != 0 and fps_limit not in [30, 50, 60, 90, 120, 144, 165, 240]:
		fps_limit = -1

	adaptive_enabled = bool(config.get_value("performance", "adaptive", adaptive_enabled))

func _save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("graphics", "preset", graphics_preset)
	config.set_value("performance", "fps_limit", fps_limit)
	config.set_value("performance", "adaptive", adaptive_enabled)
	config.save(SETTINGS_PATH)
