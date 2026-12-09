extends Node
## Item database for The Last Knight of Camelot.
## Every item has: name, slot, rarity, price, stats, desc.
## Slots: weapon, helmet, gloves, pants, boots, charm, consumable.
## Stats: atk, def, hp (max hp), spd (% move speed), crit (% crit chance), regen (hp per 5s)

const SLOTS := ["weapon", "helmet", "gloves", "pants", "boots", "charm"]
const SLOT_NAMES := {
	"weapon": "Weapon", "helmet": "Helmet", "gloves": "Gloves",
	"pants": "Pants", "boots": "Boots", "charm": "Charm", "consumable": "Consumable",
}
const STAT_NAMES := {
	"atk": "Attack", "def": "Defense", "hp": "Max HP", "spd": "Speed", "crit": "Crit", "regen": "Regen",
}
const RARITY_COLORS := {
	"common": Color("e8e1cf"),
	"uncommon": Color("7fd66b"),
	"rare": Color("5fb4ff"),
	"epic": Color("c27bff"),
	"legendary": Color("ffb43c"),
}

var items := {
	# ---------------- weapons
	"w_camelot_sword": {"name": "Camelot Longsword", "slot": "weapon", "rarity": "common", "price": 60,
		"stats": {"atk": 6}, "desc": "The blade entrusted to Cyrus by the Round Table. Plain, but true."},
	"w_iron_sword": {"name": "Iron Broadsword", "slot": "weapon", "rarity": "uncommon", "price": 140,
		"stats": {"atk": 10}, "desc": "Heavy iron, forged in the village smithy."},
	"w_goblin_cleaver": {"name": "Goblin Cleaver", "slot": "weapon", "rarity": "uncommon", "price": 160,
		"stats": {"atk": 12, "spd": -5, "crit": 3}, "desc": "Crude and jagged. Hits hard, swings slow."},
	"w_knight_blade": {"name": "Knight's Blade", "slot": "weapon", "rarity": "rare", "price": 360,
		"stats": {"atk": 15, "crit": 5}, "desc": "Balanced steel worthy of a sworn knight."},
	"w_flamebrand": {"name": "Flamebrand", "slot": "weapon", "rarity": "epic", "price": 700,
		"stats": {"atk": 20, "crit": 8}, "desc": "A blade that never cools. Found deep in the Hollow."},
	"w_excalibur": {"name": "Excalibur", "slot": "weapon", "rarity": "legendary", "price": 2000,
		"stats": {"atk": 30, "crit": 12, "hp": 20}, "desc": "The sword of kings, stolen by goblins and reclaimed by the last knight."},
	# ---------------- helmets
	"h_leather_cap": {"name": "Leather Cap", "slot": "helmet", "rarity": "common", "price": 40,
		"stats": {"def": 2}, "desc": "Better than nothing."},
	"h_iron_helm": {"name": "Iron Helm", "slot": "helmet", "rarity": "uncommon", "price": 150,
		"stats": {"def": 5, "hp": 5}, "desc": "Solid iron, slightly dented."},
	"h_knight_helm": {"name": "Knight's Helm", "slot": "helmet", "rarity": "rare", "price": 320,
		"stats": {"def": 8, "hp": 15}, "desc": "Plumed helm of Camelot's honour guard."},
	"h_crown_helm": {"name": "Crown of Valor", "slot": "helmet", "rarity": "legendary", "price": 1500,
		"stats": {"def": 12, "hp": 30, "crit": 5}, "desc": "Worn by those who saved the realm."},
	# ---------------- gloves
	"g_leather_gloves": {"name": "Leather Gloves", "slot": "gloves", "rarity": "common", "price": 35,
		"stats": {"def": 1, "crit": 2}, "desc": "A firm grip on your sword."},
	"g_iron_gauntlets": {"name": "Iron Gauntlets", "slot": "gloves", "rarity": "uncommon", "price": 130,
		"stats": {"def": 3, "atk": 2}, "desc": "Punch through goblin hide."},
	"g_goblin_grips": {"name": "Goblin Grips", "slot": "gloves", "rarity": "rare", "price": 260,
		"stats": {"atk": 4, "crit": 6}, "desc": "Sticky, smelly, surprisingly effective."},
	# ---------------- pants
	"p_cloth_pants": {"name": "Cloth Trousers", "slot": "pants", "rarity": "common", "price": 30,
		"stats": {"def": 1, "hp": 5}, "desc": "Comfortable travelling trousers."},
	"p_chain_leggings": {"name": "Chain Leggings", "slot": "pants", "rarity": "uncommon", "price": 140,
		"stats": {"def": 4, "hp": 10}, "desc": "Rings of steel that jingle as you walk."},
	"p_royal_greaves": {"name": "Royal Greaves", "slot": "pants", "rarity": "epic", "price": 480,
		"stats": {"def": 7, "hp": 25}, "desc": "Blue-enamelled greaves of the royal house."},
	# ---------------- boots
	"b_leather_boots": {"name": "Leather Boots", "slot": "boots", "rarity": "common", "price": 35,
		"stats": {"def": 1, "spd": 5}, "desc": "Light and quiet."},
	"b_iron_boots": {"name": "Iron Sabatons", "slot": "boots", "rarity": "uncommon", "price": 120,
		"stats": {"def": 3}, "desc": "Heavy, but your toes are safe."},
	"b_swift_boots": {"name": "Winged Boots", "slot": "boots", "rarity": "epic", "price": 450,
		"stats": {"def": 2, "spd": 20}, "desc": "You feel lighter than air."},
	# ---------------- charms
	"c_lucky_clover": {"name": "Lucky Clover", "slot": "charm", "rarity": "uncommon", "price": 90,
		"stats": {"crit": 6}, "desc": "Four leaves, four times the luck."},
	"c_ruby_amulet": {"name": "Ruby Amulet", "slot": "charm", "rarity": "rare", "price": 220,
		"stats": {"hp": 30}, "desc": "Warm to the touch. Your heart beats stronger."},
	"c_wolf_fang": {"name": "Wolf Fang Charm", "slot": "charm", "rarity": "rare", "price": 260,
		"stats": {"atk": 5, "crit": 3}, "desc": "Taken from a beast the goblins worshipped."},
	"c_holy_relic": {"name": "Holy Relic", "slot": "charm", "rarity": "epic", "price": 500,
		"stats": {"hp": 20, "def": 3, "regen": 3}, "desc": "Blessed by the monks of Camelot. Mends wounds over time."},
	"c_heart_of_camelot": {"name": "Heart of Camelot", "slot": "charm", "rarity": "legendary", "price": 2500,
		"stats": {"hp": 40, "atk": 6, "def": 4, "regen": 4}, "desc": "The King's own gift to the saviour of the realm."},
	# ---------------- consumables (heal = hp restored)
	"i_ale": {"name": "Mug of Ale", "slot": "consumable", "rarity": "common", "price": 6, "heal": 15,
		"stats": {}, "desc": "Restores 15 HP. Tastes of victory."},
	"i_bread": {"name": "Fresh Bread", "slot": "consumable", "rarity": "common", "price": 10, "heal": 25,
		"stats": {}, "desc": "Restores 25 HP."},
	"i_roast_meat": {"name": "Roast Meat", "slot": "consumable", "rarity": "common", "price": 18, "heal": 40,
		"stats": {}, "desc": "Restores 40 HP. Dropped by goblins, sold at the tavern."},
	"i_health_potion": {"name": "Health Potion", "slot": "consumable", "rarity": "uncommon", "price": 35, "heal": 60,
		"stats": {}, "desc": "Restores 60 HP. Press Q to drink one quickly."},
	"i_greater_potion": {"name": "Greater Potion", "slot": "consumable", "rarity": "rare", "price": 80, "heal": 140,
		"stats": {}, "desc": "Restores 140 HP."},
	"i_elixir": {"name": "Elixir of Avalon", "slot": "consumable", "rarity": "epic", "price": 200, "heal": 9999,
		"stats": {}, "desc": "Fully restores HP."},
}

## Shop inventories (item ids). Prices come from the item.
var shops := {
	"blacksmith": {"title": "Gareth's Forge", "items": ["w_camelot_sword", "w_iron_sword", "w_goblin_cleaver", "w_knight_blade"]},
	"armorsmith": {"title": "Brienne's Armory", "items": ["h_iron_helm", "h_knight_helm", "g_iron_gauntlets", "p_chain_leggings", "p_royal_greaves", "b_iron_boots"]},
	"outfitter": {"title": "Travelling Outfitter", "items": ["h_leather_cap", "g_leather_gloves", "p_cloth_pants", "b_leather_boots", "i_bread"]},
	"apothecary": {"title": "Aldric's Apothecary", "items": ["i_health_potion", "i_greater_potion", "i_elixir"]},
	"tavern": {"title": "The Rusty Tankard", "items": ["i_ale", "i_bread", "i_roast_meat", "i_health_potion"]},
	"jeweler": {"title": "Elric's Curios", "items": ["c_lucky_clover", "c_ruby_amulet", "c_holy_relic"]},
}


func has(id: String) -> bool:
	return items.has(id)


func get_item(id: String) -> Dictionary:
	return items.get(id, {})


func item_name(id: String) -> String:
	return items.get(id, {}).get("name", id)


func slot_of(id: String) -> String:
	return items.get(id, {}).get("slot", "")


func is_equipment(id: String) -> bool:
	return SLOTS.has(slot_of(id))


func rarity_color(id: String) -> Color:
	return RARITY_COLORS.get(items.get(id, {}).get("rarity", "common"), Color.WHITE)


func icon(id: String) -> Texture2D:
	var p := "res://assets/items/%s.png" % id
	if ResourceLoader.exists(p):
		return load(p)
	return null


func sell_price(id: String) -> int:
	return int(items.get(id, {}).get("price", 0) * 0.4)


func stats_text(id: String, compare_id: String = "") -> String:
	## BBCode summary of an item's stats, with optional comparison to an equipped item.
	var it := get_item(id)
	if it.is_empty():
		return ""
	var lines: Array[String] = []
	if it.get("heal", 0) > 0:
		lines.append("[color=#ff7b7b]+%s HP[/color]" % ("Full" if int(it["heal"]) >= 9999 else str(it["heal"])))
	var st: Dictionary = it.get("stats", {})
	var cmp: Dictionary = get_item(compare_id).get("stats", {}) if compare_id != "" else {}
	var keys := []
	for k in st.keys():
		keys.append(k)
	for k in cmp.keys():
		if not keys.has(k):
			keys.append(k)
	for k in keys:
		var v: int = st.get(k, 0)
		var suffix := "%" if k in ["spd", "crit"] else ""
		var line := "%s %s%d%s" % [STAT_NAMES.get(k, k), "+" if v >= 0 else "", v, suffix]
		if compare_id != "" and compare_id != id:
			var diff: int = v - int(cmp.get(k, 0))
			if diff > 0:
				line += "  [color=#7fd66b](+%d)[/color]" % diff
			elif diff < 0:
				line += "  [color=#ff6b6b](%d)[/color]" % diff
		lines.append(line)
	return "\n".join(lines)
