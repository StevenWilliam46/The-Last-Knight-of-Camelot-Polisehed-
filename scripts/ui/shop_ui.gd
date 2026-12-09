extends Control
const UIKit = preload("res://scripts/ui/ui_kit.gd")
## Buy / sell window used by the blacksmith, tavern, apothecary, jeweler and outfitter.

signal closed

var _root: PanelContainer
var _title_label: Label
var _gold: Label
var _list: VBoxContainer
var _tab_buy: Button
var _tab_sell: Button
var _d_icon: TextureRect
var _d_name: Label
var _d_type: Label
var _d_stats: RichTextLabel
var _d_desc: RichTextLabel
var _d_price: Label
var _btn: Button

var _shop_id := ""
var _mode := "buy"
var _sel := ""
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
	top.add_theme_constant_override("separation", 8)
	outer.add_child(top)
	var rib := UIKit.ribbon("Shop", 30)
	_title_label = rib.get_child(0)
	top.add_child(rib)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	top.add_child(UIKit.tex(load("res://assets/ui/coin.png"), Vector2(32, 32)))
	_gold = UIKit.hud_label("0", 24, UIKit.GOLD)
	top.add_child(_gold)
	var close := UIKit.button("X", close_ui, "RedButton")
	close.custom_minimum_size = Vector2(52, 48)
	top.add_child(close)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	outer.add_child(tabs)
	var group := ButtonGroup.new()
	_tab_buy = UIKit.button("Buy", func(): _set_mode("buy"))
	_tab_sell = UIKit.button("Sell", func(): _set_mode("sell"))
	for t in [_tab_buy, _tab_sell]:
		t.toggle_mode = true
		t.button_group = group
		t.custom_minimum_size = Vector2(140, 46)
		tabs.add_child(t)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	outer.add_child(h)
	var lp := PanelContainer.new()
	lp.theme_type_variation = "PaperPanel"
	lp.custom_minimum_size = Vector2(520, 420)
	h.add_child(lp)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lp.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 4)
	scroll.add_child(_list)

	var dp := PanelContainer.new()
	dp.theme_type_variation = "PaperPanel"
	dp.custom_minimum_size = Vector2(320, 420)
	h.add_child(dp)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 6)
	dp.add_child(dv)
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
	_d_desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_d_desc.add_theme_font_size_override("normal_font_size", 15)
	_d_desc.add_theme_color_override("default_color", UIKit.INK_SOFT)
	dv.add_child(_d_desc)
	_d_price = UIKit.label("", 20, Color("8a5a00"), "HeaderLabel")
	_d_price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dv.add_child(_d_price)
	_btn = UIKit.button("Buy", _on_trade)
	_btn.custom_minimum_size = Vector2(0, 52)
	dv.add_child(_btn)
	Game.gold_changed.connect(_on_gold)


func _on_gold(g: int) -> void:
	_gold.text = str(g)


func open_shop(shop_id: String) -> void:
	_shop_id = shop_id
	_open = true
	visible = true
	get_tree().paused = true
	Game.lock_ui()
	_title_label.text = Items.shops.get(shop_id, {}).get("title", "Shop")
	_gold.text = str(Game.gold)
	_tab_buy.button_pressed = true
	_set_mode("buy")
	UIKit.pop_in(_root)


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
	if _open and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("inventory")):
		get_viewport().set_input_as_handled()
		close_ui()


func _set_mode(m: String) -> void:
	_mode = m
	_sel = ""
	_rebuild()


func _rebuild() -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	var ids: Array = []
	if _mode == "buy":
		ids = Items.shops.get(_shop_id, {}).get("items", [])
	else:
		ids = Game.inventory.keys()
	if ids.is_empty():
		var l := UIKit.label("Nothing to sell." if _mode == "sell" else "Sold out!", 18, UIKit.INK_SOFT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_list.add_child(l)
	var first: Button = null
	for id in ids:
		var row := _make_row(id)
		_list.add_child(row)
		if first == null:
			first = row
	if _sel == "" and first:
		_select(ids[0])
		first.grab_focus()
	else:
		_select(_sel)


func _make_row(id: String) -> Button:
	var b := Button.new()
	b.theme_type_variation = "RowButton"
	b.custom_minimum_size = Vector2(0, 54)
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 8
	h.offset_right = -10
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var ic := UIKit.tex(Items.icon(id), Vector2(44, 44))
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(ic)
	var nm := UIKit.label(Items.item_name(id), 19, Items.rarity_color(id).darkened(0.25))
	if Items.get_item(id).get("rarity", "common") == "common":
		nm.add_theme_color_override("font_color", UIKit.INK)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(nm)
	if _mode == "sell":
		var q := UIKit.label("x%d" % Game.count(id), 16, UIKit.INK_SOFT)
		q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(q)
	var price: int = int(Items.get_item(id).get("price", 0)) if _mode == "buy" else Items.sell_price(id)
	var pl := UIKit.label("%d g" % price, 19, Color("8a5a00"))
	pl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _mode == "buy" and Game.gold < price:
		pl.add_theme_color_override("font_color", Color("b0342c"))
	h.add_child(pl)
	b.pressed.connect(func():
		Audio.sfx("ui_click")
		_select(id)
	)
	b.focus_entered.connect(func(): _select(id))
	b.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.double_click:
			_select(id)
			_on_trade()
	)
	return b


func _select(id: String) -> void:
	_sel = id
	if id == "" or not Items.has(id) or (_mode == "sell" and Game.count(id) <= 0):
		_d_icon.texture = null
		_d_name.text = ""
		_d_type.text = ""
		_d_stats.text = ""
		_d_desc.text = ""
		_d_price.text = ""
		_btn.disabled = true
		return
	var it := Items.get_item(id)
	_d_icon.texture = Items.icon(id)
	_d_name.text = it.name
	_d_name.add_theme_color_override("font_color", Items.rarity_color(id))
	_d_type.text = "%s  -  %s" % [Items.SLOT_NAMES.get(it.slot, ""), str(it.rarity).capitalize()]
	var cmp := ""
	if Items.is_equipment(id):
		cmp = Game.equipment.get(it.slot, "")
	var stats := Items.stats_text(id, cmp)
	if cmp != "" and cmp != id:
		stats += "\n[color=#6b5240][font_size=14]vs equipped %s[/font_size][/color]" % Items.item_name(cmp)
	_d_stats.text = stats
	var owned := Game.count(id) + (1 if Game.equipment.values().has(id) else 0)
	_d_desc.text = "[i]%s[/i]\n\nOwned: %d" % [it.desc, owned]
	if _mode == "buy":
		_d_price.text = "Price: %d gold" % it.price
		_btn.text = "Buy"
		_btn.disabled = Game.gold < int(it.price)
	else:
		_d_price.text = "Sell for: %d gold" % Items.sell_price(id)
		_btn.text = "Sell"
		_btn.disabled = false


func _on_trade() -> void:
	if _sel == "":
		return
	var it := Items.get_item(_sel)
	if _mode == "buy":
		if Game.spend_gold(int(it.price)):
			Game.add_item(_sel, 1, false)
			Audio.sfx("purchase")
			Game.notify.emit("Bought " + it.name, Items.rarity_color(_sel), Items.icon(_sel))
			_rebuild()
		else:
			Audio.sfx("error")
			Game.notify.emit("Not enough gold!", Color("ff8a6b"), null)
	else:
		if Game.remove_item(_sel, 1):
			Game.add_gold(Items.sell_price(_sel))
			Audio.sfx("coin")
			if Game.count(_sel) <= 0:
				_sel = ""
			_rebuild()
