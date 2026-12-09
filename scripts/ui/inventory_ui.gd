extends Control
const UIKit = preload("res://scripts/ui/ui_kit.gd")
## Inventory + equipment screen (weapon, helmet, gloves, pants, boots, charm).

signal closed

const CYRUS_AVATAR := "res://Asset/Tiny Swords Godot 2/Tiny Swords (Free Pack)/UI Elements/UI Elements/Human Avatars/Avatars_01.png"
const SLOT_LAYOUT := {
	"left": ["helmet", "gloves", "pants"],
	"right": ["weapon", "charm", "boots"],
}
const SLOT_HINT := {
	"weapon": "res://assets/items/w_iron_sword.png", "helmet": "res://assets/items/h_iron_helm.png",
	"gloves": "res://assets/items/g_leather_gloves.png", "pants": "res://assets/items/p_cloth_pants.png",
	"boots": "res://assets/items/b_leather_boots.png", "charm": "res://assets/items/c_ruby_amulet.png",
}

var _root: PanelContainer
var _slot_buttons := {}
var _grid: GridContainer
var _stats: RichTextLabel
var _gold: Label
var _d_icon: TextureRect
var _d_name: Label
var _d_type: Label
var _d_stats: RichTextLabel
var _d_desc: RichTextLabel
var _btn_main: Button
var _btn_alt: Button
var _sel := {}   # {"from": "bag"/"equip", "id": String, "slot": String}
var _open := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	add_child(UIKit.dim(0.6))

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_root = PanelContainer.new()
	_root.theme_type_variation = "WoodPanel"
	center.add_child(_root)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	_root.add_child(outer)
	var top := HBoxContainer.new()
	outer.add_child(top)
	var title := UIKit.ribbon("Inventory", 30)
	top.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	_gold = UIKit.hud_label("0", 24, UIKit.GOLD)
	var coin := UIKit.tex(load("res://assets/ui/coin.png"), Vector2(32, 32))
	top.add_child(coin)
	top.add_child(_gold)
	var close := UIKit.button("X", close_ui, "RedButton")
	close.custom_minimum_size = Vector2(52, 48)
	top.add_child(close)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	outer.add_child(h)

	# ---------------- equipment column
	var eq := PanelContainer.new()
	eq.theme_type_variation = "PaperPanel"
	eq.custom_minimum_size = Vector2(330, 470)
	h.add_child(eq)
	var eqv := VBoxContainer.new()
	eqv.add_theme_constant_override("separation", 8)
	eq.add_child(eqv)
	var eh := UIKit.label("Equipment", 22, UIKit.INK, "HeaderLabel")
	eh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eqv.add_child(eh)
	var eqh := HBoxContainer.new()
	eqh.alignment = BoxContainer.ALIGNMENT_CENTER
	eqh.add_theme_constant_override("separation", 10)
	eqv.add_child(eqh)
	var left := VBoxContainer.new()
	var mid := VBoxContainer.new()
	var right := VBoxContainer.new()
	for col in [left, mid, right]:
		col.add_theme_constant_override("separation", 6)
		eqh.add_child(col)
	for s in SLOT_LAYOUT.left:
		left.add_child(_make_equip_slot(s))
	for s in SLOT_LAYOUT.right:
		right.add_child(_make_equip_slot(s))
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	var portrait := UIKit.tex(load(CYRUS_AVATAR), Vector2(118, 118))
	mid.add_child(portrait)
	var nm := UIKit.label("Sir Cyrus", 20, UIKit.INK, "HeaderLabel")
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mid.add_child(nm)
	_stats = RichTextLabel.new()
	_stats.bbcode_enabled = true
	_stats.fit_content = true
	_stats.scroll_active = false
	_stats.add_theme_font_size_override("normal_font_size", 16)
	_stats.add_theme_font_size_override("bold_font_size", 16)
	eqv.add_child(_stats)

	# ---------------- bag column
	var bag := PanelContainer.new()
	bag.theme_type_variation = "PaperPanel"
	bag.custom_minimum_size = Vector2(392, 470)
	h.add_child(bag)
	var bv := VBoxContainer.new()
	bag.add_child(bv)
	var bh := UIKit.label("Bag", 22, UIKit.INK, "HeaderLabel")
	bh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(bh)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	bv.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(_grid)
	var hint := UIKit.label("Click to inspect. Right-click to equip / use.", 14, UIKit.INK_SOFT)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(hint)

	# ---------------- details column
	var det := PanelContainer.new()
	det.theme_type_variation = "PaperPanel"
	det.custom_minimum_size = Vector2(300, 470)
	h.add_child(det)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 6)
	det.add_child(dv)
	_d_icon = UIKit.tex(null, Vector2(80, 80))
	dv.add_child(_d_icon)
	_d_name = UIKit.label("", 22, UIKit.INK, "HeaderLabel")
	_d_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_d_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_d_name.add_theme_color_override("font_outline_color", Color("3d2b1f"))
	_d_name.add_theme_constant_override("outline_size", 5)
	dv.add_child(_d_name)
	_d_type = UIKit.label("", 15, UIKit.INK_SOFT)
	_d_type.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dv.add_child(_d_type)
	_d_stats = RichTextLabel.new()
	_d_stats.bbcode_enabled = true
	_d_stats.fit_content = true
	_d_stats.scroll_active = false
	dv.add_child(_d_stats)
	_d_desc = RichTextLabel.new()
	_d_desc.bbcode_enabled = true
	_d_desc.fit_content = true
	_d_desc.scroll_active = false
	_d_desc.add_theme_font_size_override("normal_font_size", 15)
	_d_desc.add_theme_color_override("default_color", UIKit.INK_SOFT)
	_d_desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dv.add_child(_d_desc)
	_btn_main = UIKit.button("Equip", _on_main)
	_btn_main.custom_minimum_size = Vector2(0, 50)
	dv.add_child(_btn_main)
	_btn_alt = UIKit.button("Unequip", _on_alt, "RedButton")
	_btn_alt.custom_minimum_size = Vector2(0, 46)
	dv.add_child(_btn_alt)

	Game.inventory_changed.connect(_refresh)
	Game.equipment_changed.connect(_refresh)
	Game.gold_changed.connect(_on_gold)


func _on_gold(_g: int) -> void:
	_refresh()


func _make_equip_slot(slot: String) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	var b := Button.new()
	b.theme_type_variation = "SlotButton"
	b.custom_minimum_size = Vector2(66, 66)
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.pressed.connect(func():
		Audio.sfx("ui_click")
		_select({"from": "equip", "id": Game.equipment.get(slot, ""), "slot": slot})
	)
	b.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT:
			Game.unequip(slot)
	)
	b.mouse_entered.connect(func(): _preview({"from": "equip", "id": Game.equipment.get(slot, ""), "slot": slot}))
	b.mouse_exited.connect(func(): _show_details())
	v.add_child(b)
	var l := UIKit.label(Items.SLOT_NAMES[slot], 13, UIKit.INK_SOFT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	_slot_buttons[slot] = b
	return v


func open_ui() -> void:
	if _open:
		return
	_open = true
	visible = true
	get_tree().paused = true
	Game.lock_ui()
	_sel = {}
	_refresh()
	UIKit.pop_in(_root)
	Audio.sfx("ui_click", 0.8)
	if _grid.get_child_count() > 0:
		(_grid.get_child(0) as Control).grab_focus()


func close_ui() -> void:
	if not _open:
		return
	_open = false
	visible = false
	get_tree().paused = false
	Game.unlock_ui()
	closed.emit()


func is_open() -> bool:
	return _open


func _unhandled_input(event: InputEvent) -> void:
	if not _open:
		return
	if event.is_action_pressed("inventory") or event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_ui()


func _refresh() -> void:
	if not is_inside_tree():
		return
	_gold.text = str(Game.gold)
	for slot in _slot_buttons:
		var b: Button = _slot_buttons[slot]
		var id: String = Game.equipment.get(slot, "")
		if id != "":
			b.icon = Items.icon(id)
			b.modulate = Color.WHITE
			b.tooltip_text = Items.item_name(id)
		else:
			b.icon = load(SLOT_HINT[slot])
			b.modulate = Color(1, 1, 1, 0.35)
			b.tooltip_text = "Empty " + Items.SLOT_NAMES[slot]
	for c in _grid.get_children():
		_grid.remove_child(c)
		c.queue_free()
	var ids := Game.inventory.keys()
	ids.sort_custom(func(a, b): return _sort_key(a) < _sort_key(b))
	for id in ids:
		_grid.add_child(_make_bag_slot(id, Game.count(id)))
	for i in maxi(0, 25 - ids.size()):
		var e := Button.new()
		e.theme_type_variation = "SlotButton"
		e.custom_minimum_size = Vector2(66, 66)
		e.disabled = true
		e.focus_mode = Control.FOCUS_NONE
		_grid.add_child(e)
	_stats.text = _stats_text()
	if _sel.has("id"):
		if _sel.from == "bag" and Game.count(_sel.id) <= 0:
			_sel = {}
		elif _sel.from == "equip":
			_sel.id = Game.equipment.get(_sel.slot, "")
	_show_details()


func _sort_key(id: String) -> String:
	var order := ["weapon", "helmet", "gloves", "pants", "boots", "charm", "consumable"]
	return "%d_%s" % [order.find(Items.slot_of(id)), id]


func _make_bag_slot(id: String, qty: int) -> Button:
	var b := Button.new()
	b.theme_type_variation = "SlotButton"
	b.custom_minimum_size = Vector2(66, 66)
	b.icon = Items.icon(id)
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.tooltip_text = Items.item_name(id)
	b.self_modulate = Color.WHITE.lerp(Items.rarity_color(id), 0.25)
	if qty > 1:
		var q := UIKit.hud_label(str(qty), 15)
		q.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		q.offset_left = -26
		q.offset_top = -24
		q.offset_right = -6
		q.offset_bottom = -2
		q.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(q)
	b.pressed.connect(func():
		Audio.sfx("ui_click")
		_select({"from": "bag", "id": id, "slot": Items.slot_of(id)})
	)
	b.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT:
			_quick_use(id)
	)
	b.focus_entered.connect(func(): _select({"from": "bag", "id": id, "slot": Items.slot_of(id)}))
	b.mouse_entered.connect(func(): _preview({"from": "bag", "id": id, "slot": Items.slot_of(id)}))
	b.mouse_exited.connect(func(): _show_details())
	return b


func _quick_use(id: String) -> void:
	if Items.is_equipment(id):
		Game.equip(id)
	else:
		Game.use_item(id)


func _select(sel: Dictionary) -> void:
	_sel = sel
	_show_details()


func _preview(sel: Dictionary) -> void:
	_fill_details(sel)


func _show_details() -> void:
	_fill_details(_sel)


func _fill_details(sel: Dictionary) -> void:
	var id: String = sel.get("id", "")
	if id == "":
		_d_icon.texture = null
		_d_name.text = "Empty slot" if sel.get("from", "") == "equip" else "Select an item"
		_d_name.add_theme_color_override("font_color", UIKit.INK)
		_d_name.add_theme_constant_override("outline_size", 0)
		_d_type.text = ""
		_d_stats.text = ""
		_d_desc.text = "Items you equip raise Cyrus's stats. Potions and food restore health." if sel.is_empty() else ""
		_btn_main.visible = false
		_btn_alt.visible = false
		return
	var it := Items.get_item(id)
	_d_icon.texture = Items.icon(id)
	_d_name.text = it.name
	_d_name.add_theme_color_override("font_color", Items.rarity_color(id))
	_d_name.add_theme_constant_override("outline_size", 5)
	_d_type.text = "%s  -  %s" % [Items.SLOT_NAMES.get(it.slot, ""), str(it.rarity).capitalize()]
	var cmp := ""
	if Items.is_equipment(id) and sel.from == "bag":
		cmp = Game.equipment.get(it.slot, "")
	_d_stats.text = Items.stats_text(id, cmp)
	_d_desc.text = "[i]%s[/i]\n\nSells for %d gold" % [it.desc, Items.sell_price(id)]
	_btn_main.visible = sel.from == "bag"
	_btn_main.text = "Equip" if Items.is_equipment(id) else "Use"
	_btn_alt.visible = sel.from == "equip" and sel.get("slot", "") != "weapon"


func _on_main() -> void:
	if not _sel.has("id"):
		return
	_quick_use(_sel.id)


func _on_alt() -> void:
	if _sel.get("from", "") == "equip":
		Game.unequip(_sel.slot)


func _stats_text() -> String:
	var lines := []
	lines.append("[b]Level %d[/b]   XP %d / %d" % [Game.level, Game.xp, Game.xp_to_next()])
	lines.append("[color=#b0342c]HP[/color]  %d / %d" % [Game.hp, Game.max_hp()])
	for s in ["atk", "def", "crit", "spd", "regen"]:
		var base := Game.base_stat(s)
		var bonus := Game.equip_bonus(s)
		var suffix := "%" if s in ["crit", "spd"] else ""
		var txt := "%s  %d%s" % [Items.STAT_NAMES[s], base + bonus, suffix]
		if bonus != 0:
			txt += "  [color=#3f8a2e](%s%d)[/color]" % ["+" if bonus > 0 else "", bonus]
		lines.append(txt)
	return "\n".join(PackedStringArray(lines))
