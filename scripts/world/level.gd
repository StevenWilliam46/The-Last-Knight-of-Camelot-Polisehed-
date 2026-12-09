extends Node2D
## Base script for every world scene (village, kingdom, dungeon).
## Spawns the player at the right marker, sets music, camera limits, HUD and lighting.

@export var level_name := "Avalon Vale"
@export var music := "village"
@export var ambient := "birds"
@export var dark := false
@export var map_size := Vector2i(48, 32)
@export var intro_dialogue := ""
@export var intro_flag := ""
## Quest stage reached by entering this level (e.g. 2 for the Goblin Hollow). -1 = none.
@export var quest_on_enter := -1

const PLAYER := preload("res://scenes/entities/player.tscn")
const HUD := preload("res://scenes/ui/hud.tscn")

var player


func _ready() -> void:
	Engine.time_scale = 1.0
	var hud = HUD.instantiate()
	add_child(hud)
	player = PLAYER.instantiate()
	var spawn := _find_spawn(Game.spawn_id)
	$YSort.add_child(player)
	player.global_position = spawn
	player.set_camera_limits(Rect2(Vector2.ZERO, Vector2(map_size) * 64.0))
	player.get_node("Light").enabled = dark
	Audio.play_music(music)
	Audio.play_ambient(ambient)
	Game.current_scene = scene_file_path
	await get_tree().create_timer(0.35).timeout
	hud.show_location(level_name)
	if quest_on_enter >= 0 and Game.quest_stage == quest_on_enter - 1:
		Game.set_quest_stage(quest_on_enter)
	if intro_dialogue != "" and (intro_flag == "" or not Game.has_flag(intro_flag)):
		await get_tree().create_timer(1.0).timeout
		hud.start_dialogue(intro_dialogue, null)


func _find_spawn(id: String) -> Vector2:
	var fallback := Vector2(map_size) * 32.0
	for n in get_tree().get_nodes_in_group("spawn"):
		var m = n
		if str(m.name) == id:
			return m.global_position
		if str(m.name) == "start":
			fallback = m.global_position
	return fallback
