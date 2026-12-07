extends Node
# Put this under a menu panel: if the screen is too small (big UI scale on phones),
# the panel shrinks just enough to fit, around its centre. Followers scale with it.
@export var margin := 10.0
@export var followers: Array[NodePath] = []

func _ready() -> void:
	get_viewport().size_changed.connect(_fit)
	_fit.call_deferred()

func _fit() -> void:
	var c := get_parent() as Control
	if c == null:
		return
	c.scale = Vector2.ONE
	for f in followers:
		(get_node(f) as Control).scale = Vector2.ONE
	await get_tree().process_frame
	var avail := c.get_viewport_rect().size - Vector2(margin, margin) * 2.0
	var box := c.get_global_rect()
	for f in followers:
		box = box.merge((get_node(f) as Control).get_global_rect())
	var k := minf(1.0, minf(avail.x / box.size.x, avail.y / box.size.y))
	var centre := box.get_center()
	for n in [c] + followers.map(func(p: NodePath) -> Node: return get_node(p)):
		var ctl := n as Control
		ctl.pivot_offset = centre - ctl.global_position
		ctl.scale = Vector2(k, k)
