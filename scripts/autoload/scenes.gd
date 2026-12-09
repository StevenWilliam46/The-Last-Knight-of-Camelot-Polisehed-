extends CanvasLayer
## Scene transitions with a fade (and a small loading title).

signal transition_finished

var _rect: ColorRect
var _label: Label
var busy := false


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.color = Color(0.06, 0.05, 0.09, 1.0)
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.modulate.a = 0.0
	add_child(_rect)
	_label = Label.new()
	_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 28)
	_label.add_theme_color_override("font_color", Color("f3e3c0"))
	_rect.add_child(_label)


func change_scene(path: String, spawn := "start", title := "") -> void:
	if busy:
		return
	busy = true
	Game.spawn_id = spawn
	if path != Game.MAIN_MENU:
		Game.current_scene = path
	_label.text = title
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.tween_property(_rect, "modulate:a", 1.0, 0.45)
	await tw.finished
	get_tree().paused = false
	Game.ui_lock = 0
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	var tw2 := create_tween()
	tw2.tween_property(_rect, "modulate:a", 0.0, 0.55)
	await tw2.finished
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
	transition_finished.emit()


func flash(color := Color(1, 1, 1, 0.6), time := 0.25) -> void:
	_rect.color = color
	_rect.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(_rect, "modulate:a", 0.0, time)
	await tw.finished
	_rect.color = Color(0.06, 0.05, 0.09, 1.0)
