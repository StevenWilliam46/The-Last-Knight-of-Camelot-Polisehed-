extends Control
const UIKit = preload("res://scripts/ui/ui_kit.gd")
## Esc menu: resume, inventory, save, settings, main menu, quit.

signal request_inventory

var _main: PanelContainer
var _settings: PanelContainer
var _center: CenterContainer
var _open := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	add_child(UIKit.dim(0.55))
	_center = CenterContainer.new()
	_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_center)
	_main = PanelContainer.new()
	_main.custom_minimum_size = Vector2(380, 0)
	_center.add_child(_main)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_main.add_child(v)
	var t := UIKit.label("Paused", 46, UIKit.INK, "TitleLabel")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var q := UIKit.label("", 15, UIKit.INK_SOFT)
	q.name = "Quest"
	q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	q.custom_minimum_size = Vector2(320, 0)
	v.add_child(q)
	for entry in [["Resume", close_menu, ""], ["Inventory", _on_inventory, ""], ["Save Game", _on_save, ""],
			["Settings", _on_settings, ""], ["Main Menu", _on_main_menu, "RedButton"], ["Quit Game", _on_quit, "RedButton"]]:
		var b := UIKit.button(entry[0], entry[1], entry[2])
		b.custom_minimum_size = Vector2(300, 52)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(b)
	_settings = UIKit.settings_box(_back_from_settings)
	_settings.visible = false
	_center.add_child(_settings)


func open_menu() -> void:
	_open = true
	visible = true
	_main.visible = true
	_settings.visible = false
	get_tree().paused = true
	Game.lock_ui()
	var q: Label = _main.find_child("Quest", true, false)
	q.text = "Quest: %s\n%s" % [Game.quest_title(), Game.quest_text()]
	UIKit.pop_in(_main)
	(_main.get_child(0).get_child(2) as Button).grab_focus()


func close_menu() -> void:
	if not _open:
		return
	_open = false
	visible = false
	get_tree().paused = false
	Game.unlock_ui()


func is_open() -> bool:
	return _open


func _unhandled_input(event: InputEvent) -> void:
	if _open and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		if _settings.visible:
			_back_from_settings()
		else:
			close_menu()


func _on_inventory() -> void:
	close_menu()
	request_inventory.emit()


func _on_save() -> void:
	if Game.save_game():
		Game.notify.emit("Game saved.", Color("7fd66b"), null)
	else:
		Game.notify.emit("Could not save the game!", Color("ff6b6b"), null)
	close_menu()


func _on_settings() -> void:
	_main.visible = false
	_settings.visible = true
	UIKit.pop_in(_settings)


func _back_from_settings() -> void:
	_settings.visible = false
	_main.visible = true


func _on_main_menu() -> void:
	close_menu()
	Game.save_game()
	Scenes.change_scene(Game.MAIN_MENU, "start")


func _on_quit() -> void:
	Game.save_game()
	get_tree().quit()
