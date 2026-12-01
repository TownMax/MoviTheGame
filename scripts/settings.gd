extends Node

const PATH := "user://settings.cfg"

var volumes := {"Master": 1.0, "Music": 1.0, "SFX": 1.0}
var fullscreen := false

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(PATH) == OK:
		for bus in volumes:
			volumes[bus] = config.get_value("audio", bus, 1.0)
		fullscreen = config.get_value("display", "fullscreen", false)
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
	config.save(PATH)
