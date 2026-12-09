extends RefCounted
## Shared theme + small builders for code-built UI (Tiny Swords style).

const FONT := "res://assets/fonts/PixelifySans-Regular.ttf"
const FONT_BOLD := "res://assets/fonts/PixelifySans-Bold.ttf"
const FONT_TITLE := "res://assets/fonts/Jersey10-Regular.ttf"
const INK := Color("3d2b1f")
const INK_SOFT := Color("6b5240")
const LIGHT := Color("f6ecd6")
const GOLD := Color("ffd65c")

static var _theme: Theme


static func tex_box(path: String, margin: float, content := Vector4(16, 10, 16, 12), modulate := Color.WHITE) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load(path)
	sb.texture_margin_left = margin
	sb.texture_margin_right = margin
	sb.texture_margin_top = margin
	sb.texture_margin_bottom = margin
	sb.content_margin_left = content.x
	sb.content_margin_top = content.y
	sb.content_margin_right = content.z
	sb.content_margin_bottom = content.w
	sb.modulate_color = modulate
	return sb


static func flat(bg: Color, radius := 6, border := 0, border_color := Color.BLACK, pad := 6.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(border)
	sb.border_color = border_color
	sb.set_content_margin_all(pad)
	return sb


static func theme() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	var font: FontFile = load(FONT)
	var bold: FontFile = load(FONT_BOLD)
	t.default_font = font
	t.default_font_size = 18
	# Buttons
	t.set_stylebox("normal", "Button", tex_box("res://assets/ui/btn_u_blue.png", 18, Vector4(20, 8, 20, 13)))
	t.set_stylebox("hover", "Button", tex_box("res://assets/ui/btn_u_hover.png", 18, Vector4(20, 8, 20, 13)))
	t.set_stylebox("pressed", "Button", tex_box("res://assets/ui/btn_u_blue_pressed.png", 18, Vector4(20, 10, 20, 11)))
	t.set_stylebox("disabled", "Button", tex_box("res://assets/ui/btn_u_blue.png", 18, Vector4(20, 8, 20, 13), Color(0.55, 0.55, 0.6, 0.8)))
	var focus := flat(Color(0, 0, 0, 0), 8, 2, GOLD, 0)
	focus.draw_center = false
	t.set_stylebox("focus", "Button", focus)
	t.set_font("font", "Button", bold)
	t.set_font_size("font_size", "Button", 19)
	t.set_color("font_color", "Button", LIGHT)
	t.set_color("font_hover_color", "Button", Color("3d2b1f"))
	t.set_color("font_pressed_color", "Button", Color("e8f6ff"))
	t.set_color("font_focus_color", "Button", LIGHT)
	t.set_color("font_disabled_color", "Button", Color(0.85, 0.85, 0.85, 0.6))
	t.set_color("font_outline_color", "Button", Color("1e2a3a"))
	t.set_constant("outline_size", "Button", 4)
	# Red button variation
	t.set_type_variation("RedButton", "Button")
	t.set_stylebox("normal", "RedButton", tex_box("res://assets/ui/btn_u_red.png", 18, Vector4(20, 8, 20, 13)))
	t.set_stylebox("pressed", "RedButton", tex_box("res://assets/ui/btn_u_red.png", 18, Vector4(20, 10, 20, 11), Color(0.8, 0.8, 0.8)))
	t.set_color("font_outline_color", "RedButton", Color("3a1e1e"))
	# Slot buttons (inventory squares)
	t.set_type_variation("SlotButton", "Button")
	t.set_stylebox("normal", "SlotButton", tex_box("res://assets/ui/slot.png", 10, Vector4(6, 6, 6, 6)))
	t.set_stylebox("hover", "SlotButton", tex_box("res://assets/ui/slot.png", 10, Vector4(6, 6, 6, 6), Color(1.3, 1.2, 1.0)))
	t.set_stylebox("pressed", "SlotButton", tex_box("res://assets/ui/slot.png", 10, Vector4(6, 6, 6, 6), Color(0.8, 0.8, 0.8)))
	t.set_stylebox("disabled", "SlotButton", tex_box("res://assets/ui/slot.png", 10, Vector4(6, 6, 6, 6), Color(0.7, 0.7, 0.7)))
	t.set_stylebox("focus", "SlotButton", tex_box("res://assets/ui/slot_select.png", 10, Vector4(6, 6, 6, 6)))
	# Row buttons (shop list)
	t.set_type_variation("RowButton", "Button")
	t.set_stylebox("normal", "RowButton", flat(Color(0.36, 0.25, 0.18, 0.12), 6, 0, Color.BLACK, 6))
	t.set_stylebox("hover", "RowButton", flat(Color(1.0, 0.85, 0.45, 0.35), 6, 0, Color.BLACK, 6))
	t.set_stylebox("pressed", "RowButton", flat(Color(1.0, 0.8, 0.35, 0.55), 6, 0, Color.BLACK, 6))
	t.set_stylebox("focus", "RowButton", flat(Color(1.0, 0.8, 0.35, 0.45), 6, 2, Color("b8862b"), 6))
	t.set_color("font_color", "RowButton", INK)
	t.set_color("font_hover_color", "RowButton", INK)
	t.set_color("font_focus_color", "RowButton", INK)
	t.set_color("font_pressed_color", "RowButton", INK)
	t.set_constant("outline_size", "RowButton", 0)
	t.set_font("font", "RowButton", font)
	# Panels
	var parchment := tex_box("res://assets/ui/carved.png", 22, Vector4(22, 20, 22, 22))
	t.set_stylebox("panel", "PanelContainer", parchment)
	t.set_stylebox("panel", "Panel", parchment)
	t.set_type_variation("PaperPanel", "PanelContainer")
	t.set_stylebox("panel", "PaperPanel", tex_box("res://assets/ui/paper.png", 20, Vector4(20, 16, 20, 18)))
	t.set_type_variation("WoodPanel", "PanelContainer")
	var wood := StyleBoxTexture.new()
	wood.texture = load("res://assets/ui/wood_table.png")
	wood.texture_margin_left = 40
	wood.texture_margin_right = 40
	wood.texture_margin_top = 40
	wood.texture_margin_bottom = 48
	wood.content_margin_left = 34
	wood.content_margin_right = 34
	wood.content_margin_top = 34
	wood.content_margin_bottom = 40
	t.set_stylebox("panel", "WoodPanel", wood)
	t.set_type_variation("DarkPanel", "PanelContainer")
	t.set_stylebox("panel", "DarkPanel", flat(Color(0.08, 0.06, 0.1, 0.72), 10, 2, Color(0.95, 0.85, 0.6, 0.35), 12))
	# Labels
	t.set_color("font_color", "Label", INK)
	t.set_type_variation("HudLabel", "Label")
	t.set_color("font_color", "HudLabel", LIGHT)
	t.set_color("font_outline_color", "HudLabel", Color("1e1520"))
	t.set_constant("outline_size", "HudLabel", 6)
	t.set_type_variation("TitleLabel", "Label")
	t.set_font("font", "TitleLabel", load(FONT_TITLE))
	t.set_font_size("font_size", "TitleLabel", 40)
	t.set_color("font_color", "TitleLabel", INK)
	t.set_type_variation("HeaderLabel", "Label")
	t.set_font("font", "HeaderLabel", bold)
	t.set_font_size("font_size", "HeaderLabel", 22)
	t.set_color("font_color", "HeaderLabel", INK)
	# Rich text
	t.set_color("default_color", "RichTextLabel", INK)
	t.set_font("normal_font", "RichTextLabel", font)
	t.set_font("bold_font", "RichTextLabel", bold)
	t.set_font_size("normal_font_size", "RichTextLabel", 18)
	t.set_font_size("bold_font_size", "RichTextLabel", 18)
	# Sliders & scrollbars
	t.set_stylebox("slider", "HSlider", flat(Color("6b5240"), 4, 0, Color.BLACK, 3))
	t.set_stylebox("grabber_area", "HSlider", flat(Color("d8a24a"), 4, 0, Color.BLACK, 3))
	t.set_stylebox("grabber_area_highlight", "HSlider", flat(Color("f0c060"), 4, 0, Color.BLACK, 3))
	t.set_stylebox("scroll", "VScrollBar", flat(Color(0.3, 0.2, 0.15, 0.25), 4, 0, Color.BLACK, 2))
	t.set_stylebox("grabber", "VScrollBar", flat(Color("8a6a4a"), 4, 0, Color.BLACK, 2))
	t.set_stylebox("grabber_highlight", "VScrollBar", flat(Color("a8845c"), 4, 0, Color.BLACK, 2))
	t.set_stylebox("grabber_pressed", "VScrollBar", flat(Color("c89a64"), 4, 0, Color.BLACK, 2))
	t.set_color("font_color", "CheckBox", INK)
	t.set_color("font_hover_color", "CheckBox", INK_SOFT)
	t.set_color("font_pressed_color", "CheckBox", INK)
	t.set_color("font_hover_pressed_color", "CheckBox", INK_SOFT)
	t.set_color("font_focus_color", "CheckBox", INK)
	t.set_stylebox("tooltip", "TooltipPanel", flat(Color(0.1, 0.07, 0.1, 0.95), 6, 1, Color("d8a24a"), 8))
	t.set_color("font_color", "TooltipLabel", LIGHT)
	_theme = t
	return t


# ------------------------------------------------------------------ builders
static func label(text: String, size := 18, color := Color(-1, 0, 0), variation := "") -> Label:
	var l := Label.new()
	l.text = text
	if variation != "":
		l.theme_type_variation = variation
	l.add_theme_font_size_override("font_size", size)
	if color.r >= 0:
		l.add_theme_color_override("font_color", color)
	return l


static func hud_label(text: String, size := 18, color := LIGHT) -> Label:
	var l := label(text, size, color, "HudLabel")
	return l


static func button(text: String, cb: Callable, variation := "") -> Button:
	var b := Button.new()
	b.text = text
	if variation != "":
		b.theme_type_variation = variation
	b.pressed.connect(func(): Audio.sfx("ui_click"))
	b.pressed.connect(cb)
	b.mouse_entered.connect(func(): Audio.sfx("ui_hover", 1.0, -10.0))
	b.focus_entered.connect(func(): Audio.sfx("ui_hover", 1.0, -12.0))
	return b


static func tex(t: Texture2D, size := Vector2(48, 48)) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.custom_minimum_size = size
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return r


static func dim(alpha := 0.55) -> ColorRect:
	var c := ColorRect.new()
	c.color = Color(0.04, 0.03, 0.06, alpha)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	return c


static func ribbon(text: String, size := 26) -> Control:
	## Yellow ribbon banner with a title.
	var p := PanelContainer.new()
	var sb := StyleBoxTexture.new()
	sb.texture = load("res://assets/ui/ribbon_yellow.png")
	sb.texture_margin_left = 46
	sb.texture_margin_right = 46
	sb.texture_margin_top = 10
	sb.texture_margin_bottom = 18
	sb.content_margin_left = 54
	sb.content_margin_right = 54
	sb.content_margin_top = 8
	sb.content_margin_bottom = 20
	p.add_theme_stylebox_override("panel", sb)
	var l := label(text, size, INK, "TitleLabel")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


static func pop_in(c: Control, time := 0.22) -> void:
	c.pivot_offset = c.size / 2.0
	c.scale = Vector2(0.85, 0.85)
	c.modulate.a = 0.0
	var tw := c.create_tween().set_parallel(true)
	tw.tween_property(c, "scale", Vector2.ONE, time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "modulate:a", 1.0, time * 0.8)


static func settings_box(on_close: Callable) -> PanelContainer:
	## Volume sliders + fullscreen toggle, shared by main menu and pause menu.
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	var title := label("Settings", 34, INK, "TitleLabel")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	for key in ["music", "sfx"]:
		var row := HBoxContainer.new()
		var l := label("Music" if key == "music" else "Sound FX", 18)
		l.custom_minimum_size = Vector2(130, 0)
		row.add_child(l)
		var s := HSlider.new()
		s.min_value = 0.0
		s.max_value = 1.0
		s.step = 0.05
		s.value = Game.settings[key]
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.custom_minimum_size = Vector2(220, 24)
		var k: String = key
		s.value_changed.connect(func(val):
			Game.settings[k] = val
			Game.apply_settings()
			if k == "sfx":
				Audio.sfx("ui_click")
		)
		row.add_child(s)
		v.add_child(row)
	var fs := CheckBox.new()
	fs.text = "Fullscreen"
	fs.button_pressed = Game.settings.fullscreen
	fs.toggled.connect(func(on):
		Game.settings.fullscreen = on
		Game.apply_settings()
	)
	v.add_child(fs)
	var controls := RichTextLabel.new()
	controls.bbcode_enabled = true
	controls.fit_content = true
	controls.scroll_active = false
	controls.add_theme_font_size_override("normal_font_size", 15)
	controls.text = "[b]Controls[/b]\nMove: WASD / Arrows    Attack: J / Left Click\nDash: Space    Talk / Open: E\nInventory: I    Potion: Q    Pause: Esc"
	v.add_child(controls)
	var close := button("Back", func():
		Game.save_settings()
		on_close.call()
	)
	close.custom_minimum_size = Vector2(180, 52)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(close)
	return panel
