extends Node2D
const UIKit = preload("res://scripts/ui/ui_kit.gd")
## Title screen with a living Tiny Swords diorama behind the menu.

@onready var cam: Camera2D = $Camera

var _ui: Control
var _menu: VBoxContainer
var _settings: PanelContainer
var _credits: PanelContainer
var _title_box: Control
var _t := 0.0
var _cam_start := Vector2.ZERO


func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	Game.ui_lock = 0
	Audio.play_music("menu")
	Audio.play_ambient("birds")
	_cam_start = cam.position
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	_ui = Control.new()
	_ui.theme = UIKit.theme()
	_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_ui)

	var vig := TextureRect.new()
	vig.texture = load("res://assets/fx/vignette.png")
	vig.set_anchors_preset(Control.PRESET_FULL_RECT)
	vig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vig.stretch_mode = TextureRect.STRETCH_SCALE
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vig.modulate.a = 0.7
	_ui.add_child(vig)

	# ---------------- title
	_title_box = VBoxContainer.new()
	_title_box.anchor_left = 0.5
	_title_box.anchor_right = 0.5
	_title_box.offset_left = -420
	_title_box.offset_right = 420
	_title_box.offset_top = 46
	_title_box.add_theme_constant_override("separation", -18)
	_title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_title_box)
	var t1 := UIKit.label("THE LAST KNIGHT", 92, Color("ffe8a8"), "TitleLabel")
	var t2 := UIKit.label("of  CAMELOT", 60, Color("8fd8ff"), "TitleLabel")
	for t in [t1, t2]:
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.add_theme_color_override("font_outline_color", Color("1e1520"))
		t.add_theme_constant_override("outline_size", 14)
		t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
		t.add_theme_constant_override("shadow_offset_y", 6)
		_title_box.add_child(t)

	# ---------------- buttons
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = -190
	panel.offset_right = 190
	panel.offset_top = -380
	panel.offset_bottom = -40
	_ui.add_child(panel)
	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 10)
	_menu.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(_menu)
	var cont := UIKit.button("Continue", _on_continue)
	cont.disabled = not Game.has_save()
	var buttons := [UIKit.button("New Game", _on_new_game), cont, UIKit.button("Settings", _on_settings),
		UIKit.button("Credits", _on_credits), UIKit.button("Quit", func(): get_tree().quit(), "RedButton")]
	for b in buttons:
		b.custom_minimum_size = Vector2(300, 52)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_menu.add_child(b)
	(buttons[1] if not cont.disabled else buttons[0]).grab_focus()

	var ver := UIKit.hud_label("v1.0  -  Godot 4.7", 14, Color(1, 1, 1, 0.6))
	ver.anchor_top = 1.0
	ver.anchor_bottom = 1.0
	ver.offset_left = 14
	ver.offset_top = -34
	_ui.add_child(ver)

	# ---------------- settings & credits panels
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(center)
	_settings = UIKit.settings_box(_close_panels)
	_settings.visible = false
	center.add_child(_settings)
	_credits = PanelContainer.new()
	_credits.custom_minimum_size = Vector2(560, 0)
	_credits.visible = false
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 10)
	_credits.add_child(cv)
	var ct := UIKit.label("Credits", 40, UIKit.INK, "TitleLabel")
	ct.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cv.add_child(ct)
	var body := RichTextLabel.new()
	body.bbcode_enabled = true
	body.fit_content = true
	body.scroll_active = false
	body.text = "[center][b]The Last Knight of Camelot[/b]\nA game by LordSaga99\n\nArt: Tiny Swords by Pixel Frog\nFonts: Pixelify Sans & Jersey 10 (SIL OFL)\nMusic: RPG Village & RPG Battle themes,\nplus original menu & castle themes\nEngine: Godot 4[/center]"
	cv.add_child(body)
	var back := UIKit.button("Back", _close_panels)
	back.custom_minimum_size = Vector2(180, 50)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cv.add_child(back)
	center.add_child(_credits)

	# intro animation
	_title_box.modulate.a = 0.0
	panel.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_title_box, "modulate:a", 1.0, 1.0).set_delay(0.3)
	tw.parallel().tween_property(_title_box, "offset_top", 46.0, 1.0).from(10.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.3)
	tw.tween_property(panel, "modulate:a", 1.0, 0.6)


func _process(delta: float) -> void:
	_t += delta
	cam.position = _cam_start + Vector2(sin(_t * 0.08) * 220.0, sin(_t * 0.11) * 40.0)
	_title_box.rotation = sin(_t * 0.9) * 0.006


func _on_new_game() -> void:
	if Game.has_save():
		Game.new_game_state()
	Audio.sfx("whoosh")
	Game.start_new_game()


func _on_continue() -> void:
	Audio.sfx("whoosh")
	Game.continue_game()


func _on_settings() -> void:
	_menu.get_parent().visible = false
	_settings.visible = true
	UIKit.pop_in(_settings)


func _on_credits() -> void:
	_menu.get_parent().visible = false
	_credits.visible = true
	UIKit.pop_in(_credits)


func _close_panels() -> void:
	_settings.visible = false
	_credits.visible = false
	_menu.get_parent().visible = true
	(_menu.get_child(0) as Button).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and (_settings.visible or _credits.visible):
		_close_panels()
