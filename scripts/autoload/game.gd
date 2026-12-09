extends Node
## Global game state: stats, inventory, equipment, quest flags, save/load.

signal hp_changed(hp: int, max_hp: int)
signal gold_changed(gold: int)
signal xp_changed(xp: int, xp_next: int, level: int)
signal leveled_up(level: int)
signal inventory_changed
signal equipment_changed
signal quest_changed
signal notify(text: String, color: Color, icon: Texture2D)
signal boss_bar(show: bool, name: String, hp: int, max_hp: int)

const SAVE_PATH := "user://camelot_save.json"
const VILLAGE := "res://scenes/world/village.tscn"
const KINGDOM := "res://scenes/world/kingdom.tscn"
const DUNGEON := "res://scenes/world/dungeon.tscn"
const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const PROLOGUE := "res://scenes/story/prologue.tscn"

const QUEST_STAGES := [
	{"title": "The King's Summons", "text": "Thornbury has fallen. Travel north through the village gate and answer King Arthur's summons in Camelot Castle."},
	{"title": "The Goblin Hollow", "text": "Head east from the village and enter the Goblin Hollow."},
	{"title": "The Goblin Warlord", "text": "Fight through the Hollow and defeat the Goblin Warlord."},
	{"title": "Return to Camelot", "text": "Bring news of your victory to King Arthur."},
	{"title": "Knight of the Realm", "text": "Camelot is safe. Explore, shop, and gear up, Sir Cyrus!"},
]

# ---------------------------------------------------------------- state
var player_name := "Cyrus"
var level := 1
var xp := 0
var gold := 0
var hp := 100
var inventory: Dictionary = {}          # item_id -> qty
var equipment: Dictionary = {}          # slot -> item_id
var flags: Dictionary = {}              # string -> value
var opened_chests: Dictionary = {}      # chest_id -> true
var killed: Dictionary = {}             # enemy_id -> true
var quest_stage := 0
var current_scene := VILLAGE
var spawn_id := "start"
var play_time := 0.0

# runtime
var ui_lock := 0                        # >0 when a menu / dialogue is open
var player = null
var _regen_acc := 0.0
var settings := {"music": 0.8, "sfx": 0.9, "fullscreen": false}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_input()
	_load_settings()
	new_game_state()


func _setup_input() -> void:
	var keys := {
		"move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"attack": [KEY_J, KEY_K], "dash": [KEY_SPACE, KEY_SHIFT], "interact": [KEY_E, KEY_F],
		"inventory": [KEY_I, KEY_TAB], "quick_heal": [KEY_Q], "pause": [KEY_ESCAPE, KEY_P],
	}
	var pads := {
		"attack": JOY_BUTTON_X, "dash": JOY_BUTTON_B, "interact": JOY_BUTTON_A,
		"inventory": JOY_BUTTON_Y, "quick_heal": JOY_BUTTON_RIGHT_SHOULDER, "pause": JOY_BUTTON_START,
	}
	var axes := {
		"move_up": [JOY_AXIS_LEFT_Y, -1.0], "move_down": [JOY_AXIS_LEFT_Y, 1.0],
		"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
	}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.25)
		for k in keys[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(action, ev)
		if pads.has(action):
			var jb := InputEventJoypadButton.new()
			jb.button_index = pads[action]
			InputMap.action_add_event(action, jb)
		if axes.has(action):
			var ja := InputEventJoypadMotion.new()
			ja.axis = axes[action][0]
			ja.axis_value = axes[action][1]
			InputMap.action_add_event(action, ja)


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	play_time += delta
	var regen := get_stat("regen")
	if regen > 0 and hp > 0 and hp < max_hp():
		_regen_acc += delta
		if _regen_acc >= 5.0:
			_regen_acc = 0.0
			heal(regen, false)


# ---------------------------------------------------------------- new / save / load
func new_game_state() -> void:
	level = 1
	xp = 0
	gold = 50
	inventory = {"i_health_potion": 2, "i_bread": 1}
	equipment = {"weapon": "w_camelot_sword", "helmet": "", "gloves": "", "pants": "p_cloth_pants", "boots": "", "charm": ""}
	flags = {}
	opened_chests = {}
	killed = {}
	quest_stage = 0
	current_scene = VILLAGE
	spawn_id = "start"
	play_time = 0.0
	hp = max_hp()


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> bool:
	var data := {
		"version": 1, "level": level, "xp": xp, "gold": gold, "hp": hp,
		"inventory": inventory, "equipment": equipment, "flags": flags,
		"opened_chests": opened_chests, "killed": killed, "quest_stage": quest_stage,
		"current_scene": current_scene, "spawn_id": spawn_id, "play_time": play_time,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	return true


func load_game() -> bool:
	if not has_save():
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_DICTIONARY:
		return false
	level = int(data.get("level", 1))
	xp = int(data.get("xp", 0))
	gold = int(data.get("gold", 0))
	inventory = {}
	for k in data.get("inventory", {}):
		inventory[k] = int(data["inventory"][k])
	equipment = data.get("equipment", {})
	for s in Items.SLOTS:
		if not equipment.has(s):
			equipment[s] = ""
	flags = data.get("flags", {})
	opened_chests = data.get("opened_chests", {})
	killed = data.get("killed", {})
	quest_stage = int(data.get("quest_stage", 0))
	current_scene = str(data.get("current_scene", VILLAGE))
	spawn_id = str(data.get("spawn_id", "start"))
	play_time = float(data.get("play_time", 0.0))
	hp = clampi(int(data.get("hp", max_hp())), 1, max_hp())
	return true


func start_new_game() -> void:
	new_game_state()
	Scenes.change_scene(PROLOGUE, "start")


func continue_game() -> void:
	if load_game():
		Scenes.change_scene(current_scene, spawn_id)


# ---------------------------------------------------------------- settings
func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://settings.cfg") == OK:
		settings.music = cfg.get_value("audio", "music", 0.8)
		settings.sfx = cfg.get_value("audio", "sfx", 0.9)
		settings.fullscreen = cfg.get_value("video", "fullscreen", false)
	apply_settings()


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", settings.music)
	cfg.set_value("audio", "sfx", settings.sfx)
	cfg.set_value("video", "fullscreen", settings.fullscreen)
	cfg.save("user://settings.cfg")


func apply_settings() -> void:
	Audio.set_bus_volume("Music", settings.music)
	Audio.set_bus_volume("SFX", settings.sfx)
	if settings.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


# ---------------------------------------------------------------- stats
func base_stat(stat: String) -> int:
	match stat:
		"atk": return 8 + (level - 1) * 2
		"def": return 1 + int((level - 1) * 0.8)
		"hp": return 100 + (level - 1) * 12
		"spd": return 0
		"crit": return 5
		"regen": return 0
	return 0


func equip_bonus(stat: String) -> int:
	var total := 0
	for slot in equipment:
		var id: String = equipment[slot]
		if id != "":
			total += int(Items.get_item(id).get("stats", {}).get(stat, 0))
	return total


func get_stat(stat: String) -> int:
	return base_stat(stat) + equip_bonus(stat)


func max_hp() -> int:
	return get_stat("hp")


func move_speed() -> float:
	return 190.0 * (1.0 + get_stat("spd") / 100.0)


func xp_to_next() -> int:
	return 40 + (level - 1) * 35


# ---------------------------------------------------------------- hp / combat
func roll_damage() -> Dictionary:
	var atk := get_stat("atk")
	var dmg := atk * randf_range(0.85, 1.15)
	var crit := randf() * 100.0 < get_stat("crit")
	if crit:
		dmg *= 1.75
	return {"amount": maxi(1, roundi(dmg)), "crit": crit}


func take_damage(raw: int) -> int:
	var d := get_stat("def")
	var final := maxi(1, roundi(raw * 40.0 / (40.0 + d * 4.0)))
	hp = maxi(0, hp - final)
	hp_changed.emit(hp, max_hp())
	return final


func heal(amount: int, show := true) -> void:
	var before := hp
	hp = mini(max_hp(), hp + amount)
	hp_changed.emit(hp, max_hp())
	if show and player and hp > before:
		player.show_heal(hp - before)


func full_heal() -> void:
	hp = max_hp()
	hp_changed.emit(hp, max_hp())


func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_to_next():
		xp -= xp_to_next()
		level += 1
		hp = max_hp()
		hp_changed.emit(hp, max_hp())
		leveled_up.emit(level)
		Audio.sfx("level_up")
		notify.emit("Level up! Cyrus is now level %d" % level, Color("ffd65c"), null)
	xp_changed.emit(xp, xp_to_next(), level)


# ---------------------------------------------------------------- gold
func add_gold(amount: int) -> void:
	gold += amount
	gold_changed.emit(gold)


func spend_gold(amount: int) -> bool:
	if gold < amount:
		return false
	gold -= amount
	gold_changed.emit(gold)
	return true


# ---------------------------------------------------------------- inventory
func add_item(id: String, qty := 1, announce := true) -> void:
	if not Items.has(id):
		push_warning("Unknown item " + id)
		return
	inventory[id] = int(inventory.get(id, 0)) + qty
	inventory_changed.emit()
	if announce:
		var txt := Items.item_name(id) + ("" if qty == 1 else " x%d" % qty)
		notify.emit("Obtained " + txt, Items.rarity_color(id), Items.icon(id))


func remove_item(id: String, qty := 1) -> bool:
	var have := int(inventory.get(id, 0))
	if have < qty:
		return false
	if have == qty:
		inventory.erase(id)
	else:
		inventory[id] = have - qty
	inventory_changed.emit()
	return true


func count(id: String) -> int:
	return int(inventory.get(id, 0))


func equip(id: String) -> bool:
	if not Items.is_equipment(id) or count(id) <= 0:
		return false
	var slot := Items.slot_of(id)
	var old: String = equipment.get(slot, "")
	remove_item(id)
	if old != "":
		inventory[old] = int(inventory.get(old, 0)) + 1
	equipment[slot] = id
	hp = mini(hp, max_hp())
	inventory_changed.emit()
	equipment_changed.emit()
	hp_changed.emit(hp, max_hp())
	Audio.sfx("equip")
	return true


func unequip(slot: String) -> void:
	var old: String = equipment.get(slot, "")
	if old == "":
		return
	if slot == "weapon":
		notify.emit("A knight never goes without a sword!", Color("ff8a6b"), null)
		Audio.sfx("error")
		return
	equipment[slot] = ""
	inventory[old] = int(inventory.get(old, 0)) + 1
	hp = mini(hp, max_hp())
	inventory_changed.emit()
	equipment_changed.emit()
	hp_changed.emit(hp, max_hp())
	Audio.sfx("equip", 0.85)


func use_item(id: String) -> bool:
	var it := Items.get_item(id)
	if it.get("slot", "") != "consumable" or count(id) <= 0:
		return false
	if hp >= max_hp():
		notify.emit("Already at full health.", Color("c8c8c8"), null)
		return false
	remove_item(id)
	heal(int(it.get("heal", 0)))
	Audio.sfx("heal")
	return true


func quick_heal() -> void:
	for id in ["i_health_potion", "i_greater_potion", "i_roast_meat", "i_bread", "i_ale", "i_elixir"]:
		if count(id) > 0:
			use_item(id)
			return
	notify.emit("No healing items! Buy some at the Apothecary.", Color("ff8a6b"), null)
	Audio.sfx("error")


# ---------------------------------------------------------------- quests / flags
func set_flag(name: String, value = true) -> void:
	flags[name] = value


func has_flag(name: String) -> bool:
	return bool(flags.get(name, false))


func set_quest_stage(stage: int) -> void:
	if stage <= quest_stage:
		return
	quest_stage = stage
	quest_changed.emit()
	Audio.sfx("quest_complete")
	notify.emit("Quest updated: " + QUEST_STAGES[mini(stage, QUEST_STAGES.size() - 1)].title, Color("ffd65c"), null)


func quest_title() -> String:
	return QUEST_STAGES[mini(quest_stage, QUEST_STAGES.size() - 1)].title


func quest_text() -> String:
	return QUEST_STAGES[mini(quest_stage, QUEST_STAGES.size() - 1)].text


# ---------------------------------------------------------------- ui lock
func lock_ui() -> void:
	ui_lock += 1


func unlock_ui() -> void:
	ui_lock = maxi(0, ui_lock - 1)


func is_locked() -> bool:
	return ui_lock > 0
