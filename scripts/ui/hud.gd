extends CanvasLayer
const UIKit = preload("res://scripts/ui/ui_kit.gd")
const DialogueBoxScene = preload("res://scenes/ui/dialogue_box.tscn")
const InventoryScript = preload("res://scripts/ui/inventory_ui.gd")
const ShopScript = preload("res://scripts/ui/shop_ui.gd")
const PauseScript = preload("res://scripts/ui/pause_menu.gd")
## In-game HUD: health / xp bars, gold, quest tracker, quick potion, toasts, boss bar,
## location banner. Also owns the dialogue box, inventory, shop, pause and game-over screens.

const CYRUS_AVATAR := "res://Asset/Tiny Swords Godot 2/Tiny Swords (Free Pack)/UI Elements/UI Elements/Human Avatars/Avatars_01.png"

var _root: Control
var _hp_bar: ProgressBar
var _hp_label: Label
var _xp_bar: ProgressBar
var _lvl_label: Label
var _gold_label: Label
var _gold_shown := 0.0
var _quest_title: Label
var _quest_text: Label
var _potion_icon: TextureRect
var _potion_count: Label
var _toasts: VBoxContainer
var _location: Control
var _location_label: Label
var _boss_box: VBoxContainer
var _boss_bar: ProgressBar
var _boss_name: Label
var _vignette: TextureRect
var _low_hp_t := 0.0
var _widgets: Array[Control] = []   # faded out while a dialogue is playing

var dialogue
var inventory
var shop
var pause
var _game_over: Control


func _ready() -> void:
	layer = 10
	add_to_group("hud")
	_root = Control.new()
	_root.theme = UIKit.theme()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_root)

	_vignette = TextureRect.new()
	_vignette.texture = load("res://assets/fx/vignette.png")
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vignette.stretch_mode = TextureRect.STRETCH_SCALE
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.modulate = Color(1, 1, 1, 0.55)
	_root.add_child(_vignette)

	_build_status()
	_build_gold_and_quest()
	_build_potion()
	_build_boss_bar()
	_build_location()

	dialogue = DialogueBoxScene.instantiate()
	_root.add_child(dialogue)
	inventory = InventoryScript.new()
	_root.add_child(inventory)
	shop = ShopScript.new()
	_root.add_child(shop)
	pause = PauseScript.new()
	pause.request_inventory.connect(func(): inventory.open_ui())
	_root.add_child(pause)

	_toasts = VBoxContainer.new()
	_toasts.anchor_left = 0.5
	_toasts.anchor_right = 0.5
	_toasts.offset_left = -260
	_toasts.offset_right = 260
	_toasts.offset_top = 120
	_toasts.alignment = BoxContainer.ALIGNMENT_BEGIN
	_toasts.add_theme_constant_override("separation", 6)
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_toasts)

	Game.hp_changed.connect(_on_hp)
	Game.gold_changed.connect(_on_gold)
	Game.xp_changed.connect(_on_xp)
	Game.inventory_changed.connect(_on_inventory)
	Game.quest_changed.connect(_on_quest)
	Game.notify.connect(_on_notify)
	Game.boss_bar.connect(_on_boss_bar)
	Game.equipment_changed.connect(_on_equipment)
	_gold_shown = Game.gold
	_on_hp(Game.hp, Game.max_hp())
	_on_xp(Game.xp, Game.xp_to_next(), Game.level)
	_on_inventory()
	_on_quest()
	_gold_label.text = str(Game.gold)


# ------------------------------------------------------------------ builders
func _build_status() -> void:
	var box := PanelContainer.new()
	box.theme_type_variation = "DarkPanel"
	box.position = Vector2(16, 14)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(box)
	_widgets.append(box)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	box.add_child(h)
	var av := UIKit.tex(load(CYRUS_AVATAR), Vector2(64, 64))
	h.add_child(av)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	h.add_child(v)
	var top := HBoxContainer.new()
	v.add_child(top)
	var n := UIKit.hud_label("Cyrus", 20)
	top.add_child(n)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	_lvl_label = UIKit.hud_label("Lv 1", 18, UIKit.GOLD)
	top.add_child(_lvl_label)
	_hp_bar = _make_bar(Color("d8433a"), Color("ff7a5c"), Vector2(230, 22))
	v.add_child(_hp_bar)
	_hp_label = UIKit.hud_label("100 / 100", 15)
	_hp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hp_bar.add_child(_hp_label)
	_xp_bar = _make_bar(Color("3c8fd8"), Color("8fd0ff"), Vector2(230, 9))
	v.add_child(_xp_bar)


func _make_bar(fill: Color, fill_hi: Color, size: Vector2) -> ProgressBar:
	var b := ProgressBar.new()
	b.custom_minimum_size = size
	b.show_percentage = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := UIKit.flat(Color(0.1, 0.07, 0.09, 0.9), 5, 2, Color(0.95, 0.85, 0.6, 0.6), 0)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill
	fg.set_corner_radius_all(4)
	fg.border_width_top = int(size.y * 0.3)
	fg.border_color = fill_hi
	fg.set_content_margin_all(0)
	fg.expand_margin_top = 0
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fg)
	return b


func _build_gold_and_quest() -> void:
	var v := VBoxContainer.new()
	v.anchor_left = 1.0
	v.anchor_right = 1.0
	v.offset_left = -330
	v.offset_right = -16
	v.offset_top = 14
	v.add_theme_constant_override("separation", 8)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(v)
	_widgets.append(v)
	var gp := PanelContainer.new()
	gp.theme_type_variation = "DarkPanel"
	gp.size_flags_horizontal = Control.SIZE_SHRINK_END
	v.add_child(gp)
	var gh := HBoxContainer.new()
	gh.add_theme_constant_override("separation", 8)
	gp.add_child(gh)
	gh.add_child(UIKit.tex(load("res://assets/ui/coin.png"), Vector2(30, 30)))
	_gold_label = UIKit.hud_label("0", 24, UIKit.GOLD)
	_gold_label.custom_minimum_size = Vector2(70, 0)
	_gold_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	gh.add_child(_gold_label)
	var qp := PanelContainer.new()
	qp.theme_type_variation = "DarkPanel"
	v.add_child(qp)
	var qv := VBoxContainer.new()
	qp.add_child(qv)
	var qh := HBoxContainer.new()
	qv.add_child(qh)
	qh.add_child(UIKit.tex(load("res://assets/ui/bubble_quest.png"), Vector2(22, 24)))
	_quest_title = UIKit.hud_label("Quest", 18, UIKit.GOLD)
	qh.add_child(_quest_title)
	_quest_text = UIKit.hud_label("", 15)
	_quest_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_text.custom_minimum_size = Vector2(290, 0)
	qv.add_child(_quest_text)


func _build_potion() -> void:
	var p := PanelContainer.new()
	p.theme_type_variation = "DarkPanel"
	p.anchor_top = 1.0
	p.anchor_bottom = 1.0
	p.offset_left = 16
	p.offset_top = -96
	p.offset_bottom = -16
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(p)
	_widgets.append(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	_potion_icon = UIKit.tex(load("res://assets/items/i_health_potion.png"), Vector2(52, 52))
	h.add_child(_potion_icon)
	var v := VBoxContainer.new()
	h.add_child(v)
	_potion_count = UIKit.hud_label("x0", 20)
	v.add_child(_potion_count)
	v.add_child(UIKit.hud_label("[Q] Heal", 14, Color("c8bca4")))
	var help := UIKit.hud_label("I  Inventory     Esc  Menu", 15, Color(0.95, 0.9, 0.8, 0.75))
	help.anchor_left = 1.0
	help.anchor_right = 1.0
	help.anchor_top = 1.0
	help.anchor_bottom = 1.0
	help.offset_left = -300
	help.offset_right = -18
	help.offset_top = -40
	help.offset_bottom = -14
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_root.add_child(help)
	_widgets.append(help)


func _build_boss_bar() -> void:
	_boss_box = VBoxContainer.new()
	_boss_box.anchor_left = 0.5
	_boss_box.anchor_right = 0.5
	_boss_box.anchor_top = 1.0
	_boss_box.anchor_bottom = 1.0
	_boss_box.offset_left = -300
	_boss_box.offset_right = 300
	_boss_box.offset_top = -86
	_boss_box.offset_bottom = -30
	_boss_box.visible = false
	_boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_boss_box)
	_boss_name = UIKit.hud_label("Boss", 24, Color("ff9a7b"))
	_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_box.add_child(_boss_name)
	_boss_bar = _make_bar(Color("9b2fc2"), Color("d48cff"), Vector2(600, 22))
	_boss_box.add_child(_boss_bar)


func _build_location() -> void:
	_location = UIKit.ribbon("Location", 38)
	_location_label = _location.get_child(0)
	_location.anchor_left = 0.5
	_location.anchor_right = 0.5
	_location.offset_top = 40
	_location.modulate.a = 0.0
	_location.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_location)


# ------------------------------------------------------------------ public API
func show_location(loc_name: String) -> void:
	_location_label.text = loc_name
	await get_tree().process_frame
	_location.offset_left = -_location.size.x / 2.0
	_location.offset_right = _location.size.x / 2.0
	var tw := create_tween()
	tw.tween_property(_location, "modulate:a", 1.0, 0.5)
	tw.parallel().tween_property(_location, "offset_top", 60.0, 0.5).from(30.0)
	tw.tween_interval(2.2)
	tw.tween_property(_location, "modulate:a", 0.0, 0.8)


func start_dialogue(id: String, npc: Node) -> void:
	if dialogue._active:
		return
	Game.lock_ui()
	_fade_widgets(0.0)
	var actions: String = await dialogue.run(id, npc)
	_fade_widgets(1.0)
	Game.unlock_ui()
	if actions != "":
		await _run_actions(actions, npc)


func _fade_widgets(alpha: float) -> void:
	for w in _widgets + [_boss_box]:
		if is_instance_valid(w):
			w.create_tween().tween_property(w, "modulate:a", alpha, 0.25)


func _run_actions(actions: String, npc: Node) -> void:
	for a in actions.split("|"):
		var parts := a.split(":")
		match parts[0]:
			"shop":
				shop.open_shop(parts[1])
				await shop.closed
			"heal":
				Game.full_heal()
				Audio.sfx("heal")
				Game.notify.emit("You feel restored.", Color("7dff8a"), null)
			"rest":
				var cost := int(parts[1])
				if Game.spend_gold(cost):
					Scenes.flash(Color(0.05, 0.04, 0.08, 1.0), 1.2)
					Game.full_heal()
					Audio.sfx("heal")
					Game.notify.emit("You rest by the fire. HP fully restored.", Color("7dff8a"), null)
				else:
					Audio.sfx("error")
					Game.notify.emit("You need %d gold to rest." % cost, Color("ff8a6b"), null)
			"quest":
				Game.set_quest_stage(int(parts[1]))
			"give":
				Game.add_item(parts[1], int(parts[2]) if parts.size() > 2 else 1)
			"gold":
				Game.add_gold(int(parts[1]))
				Audio.sfx("coin")
				Game.notify.emit("Received %s gold" % parts[1], Color("ffd65c"), load("res://assets/ui/coin.png"))
			"flag":
				Game.set_flag(parts[1])
			"talk":
				await start_dialogue(parts[1], npc)


func show_game_over() -> void:
	if _game_over:
		return
	Game.lock_ui()
	_game_over = Control.new()
	_game_over.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game_over.process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := UIKit.dim(0.0)
	bg.color = Color(0.25, 0.02, 0.04, 0.0)
	_game_over.add_child(bg)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game_over.add_child(c)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_child(v)
	var t := UIKit.label("YOU HAVE FALLEN", 72, Color("ff6b5c"), "TitleLabel")
	t.add_theme_color_override("font_outline_color", Color("1a0606"))
	t.add_theme_constant_override("outline_size", 10)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var s := UIKit.hud_label("Camelot still needs its last knight...", 22)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	var lost := int(Game.gold * 0.2)
	var s2 := UIKit.hud_label("Rising again in the village costs %d gold." % lost, 17, Color("e8c8b0"))
	s2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s2)
	var b1 := UIKit.button("Rise Again", func():
		Game.spend_gold(lost)
		Game.full_heal()
		Scenes.change_scene(Game.VILLAGE, "start", "Avalon Vale")
	)
	b1.custom_minimum_size = Vector2(280, 56)
	b1.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b1)
	var b2 := UIKit.button("Main Menu", func(): Scenes.change_scene(Game.MAIN_MENU, "start"), "RedButton")
	b2.custom_minimum_size = Vector2(280, 52)
	b2.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b2)
	_root.add_child(_game_over)
	v.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(bg, "color:a", 0.75, 1.0)
	tw.tween_property(v, "modulate:a", 1.0, 0.6)
	b1.grab_focus()


# ------------------------------------------------------------------ input
func _unhandled_input(event: InputEvent) -> void:
	if _game_over or Scenes.busy:
		return
	if event.is_action_pressed("pause"):
		if inventory.is_open() or shop.is_open() or pause.is_open() or dialogue._active:
			return
		get_viewport().set_input_as_handled()
		pause.open_menu()
	elif event.is_action_pressed("inventory"):
		if shop.is_open() or pause.is_open() or dialogue._active or inventory.is_open():
			return
		if Game.is_locked():
			return
		get_viewport().set_input_as_handled()
		inventory.open_ui()


# ------------------------------------------------------------------ signal handlers
func _process(delta: float) -> void:
	if absf(_gold_shown - Game.gold) > 0.5:
		_gold_shown = move_toward(_gold_shown, Game.gold, maxf(1.0, absf(Game.gold - _gold_shown)) * delta * 6.0)
		_gold_label.text = str(int(round(_gold_shown)))
	# low health pulse
	var ratio := float(Game.hp) / float(maxi(1, Game.max_hp()))
	if ratio < 0.3 and Game.hp > 0:
		_low_hp_t += delta * 4.0
		_vignette.modulate = Color(1.0, 0.25, 0.25, 0.6 + sin(_low_hp_t) * 0.25)
	else:
		var dark: bool = get_tree().current_scene and get_tree().current_scene.get("dark") == true
		_vignette.modulate = Color(1, 1, 1, 0.85 if dark else 0.5)


func _on_hp(hp: int, mx: int) -> void:
	_hp_bar.max_value = mx
	var tw := create_tween()
	tw.tween_property(_hp_bar, "value", float(hp), 0.25)
	_hp_label.text = "%d / %d" % [hp, mx]


func _on_xp(xp: int, nxt: int, lvl: int) -> void:
	_xp_bar.max_value = nxt
	_xp_bar.value = xp
	_lvl_label.text = "Lv %d" % lvl


func _on_gold(_g: int) -> void:
	var tw := create_tween()
	_gold_label.pivot_offset = _gold_label.size / 2
	tw.tween_property(_gold_label, "scale", Vector2(1.25, 1.25), 0.08)
	tw.tween_property(_gold_label, "scale", Vector2.ONE, 0.12)


func _on_inventory() -> void:
	var potions := Game.count("i_health_potion") + Game.count("i_greater_potion") + Game.count("i_elixir")
	var food := Game.count("i_roast_meat") + Game.count("i_bread") + Game.count("i_ale")
	_potion_count.text = "x%d" % (potions + food)
	_potion_icon.texture = Items.icon("i_health_potion" if potions > 0 or food == 0 else "i_roast_meat")
	_potion_icon.modulate.a = 1.0 if potions + food > 0 else 0.35


func _on_equipment() -> void:
	_on_hp(Game.hp, Game.max_hp())


func _on_quest() -> void:
	_quest_title.text = Game.quest_title()
	_quest_text.text = Game.quest_text()


func _on_notify(text: String, color: Color, icon: Texture2D) -> void:
	var p := PanelContainer.new()
	p.theme_type_variation = "DarkPanel"
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	if icon:
		h.add_child(UIKit.tex(icon, Vector2(32, 32)))
	var l := UIKit.hud_label(text, 18, color)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(l)
	_toasts.add_child(p)
	if _toasts.get_child_count() > 5:
		_toasts.get_child(0).queue_free()
	p.modulate.a = 0.0
	var tw := p.create_tween()
	tw.tween_property(p, "modulate:a", 1.0, 0.2)
	tw.tween_interval(2.6)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)


func _on_boss_bar(on: bool, bname: String, hp: int, mx: int) -> void:
	_boss_box.visible = on
	_boss_name.text = bname
	_boss_bar.max_value = mx
	var tw := create_tween()
	tw.tween_property(_boss_bar, "value", float(hp), 0.2)
