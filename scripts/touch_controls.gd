extends CanvasLayer
# Shows the on-screen buttons only on phones and tablets
# (including phone browsers), never on a PC.

@export var show_on_pc := false  # tick this to test the buttons on your PC

func _ready() -> void:
	visible = show_on_pc or OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
