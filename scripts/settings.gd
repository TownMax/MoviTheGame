extends Node

const PATH := "user://settings.cfg"

var volumes := {"Master": 1.0, "Music": 1.0, "SFX": 1.0}
var fullscreen := false
var vibration := true

func _ready() -> void:
	apply_ui_scale.call_deferred()
	var config := ConfigFile.new()
	if config.load(PATH) == OK:
		for bus in volumes:
			volumes[bus] = config.get_value("audio", bus, 1.0)
		fullscreen = config.get_value("display", "fullscreen", false)
		vibration = config.get_value("feedback", "vibration", true)
	apply()

func set_volume(bus: String, value: float) -> void:
	volumes[bus] = value
	apply()
	save()

func set_fullscreen(on: bool) -> void:
	fullscreen = on
	apply()
	save()

func can_fullscreen() -> bool:
	return not (OS.has_feature("mobile") or OS.has_feature("web"))

func apply() -> void:
	for bus in volumes:
		var index := AudioServer.get_bus_index(bus)
		AudioServer.set_bus_volume_db(index, linear_to_db(volumes[bus]))
	if can_fullscreen():
		var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		DisplayServer.window_set_mode(mode)

func save() -> void:
	var config := ConfigFile.new()
	for bus in volumes:
		config.set_value("audio", bus, volumes[bus])
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("feedback", "vibration", vibration)
	config.save(PATH)

func set_vibration(on: bool) -> void:
	vibration = on
	save()

# Any touch device: phone/tablet apps AND phone/tablet browsers.
func is_phone() -> bool:
	if device_override != "":
		return device_override != "pc"
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios") \
		or (OS.has_feature("web") and DisplayServer.is_touchscreen_available())

var device_override := ""   # "phone" / "tablet" / "pc" - for testing
var ui_factor := 1.0

# "phone", "tablet" or "pc", from the real screen size.
func device_kind() -> String:
	if device_override != "":
		return device_override
	if not is_phone():
		return "pc"
	var short_side := 0.0   # in phone "dp" units (a phone is < 600)
	if OS.has_feature("web"):
		short_side = float(JavaScriptBridge.eval("Math.min(screen.width, screen.height)", true))
	else:
		var size := DisplayServer.screen_get_size()
		short_side = minf(size.x, size.y) / maxf(DisplayServer.screen_get_dpi(), 1.0) * 160.0
	return "phone" if short_side < 600.0 else "tablet"

# Small screens get everything bigger: world, HUD, buttons, menus.
func apply_ui_scale() -> void:
	ui_factor = {"phone": 1.4, "tablet": 1.18}.get(device_kind(), 1.0)
	get_tree().root.content_scale_factor = ui_factor

# Buzz the phone (does nothing on PC, or if vibration is switched off).
func vibrate(milliseconds: int) -> void:
	if vibration and is_phone():
		Input.vibrate_handheld(milliseconds)
