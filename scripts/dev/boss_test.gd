extends Node
## Dev-only: drops Cyrus next to the Goblin Warlord to test the boss dialogues.
## mode "win": the Warlord is finished off right after his intro. mode "lose": Cyrus has 1 HP.
## Safe to delete (scenes/dev + scripts/dev).

@export_enum("win", "lose", "walk") var mode := "win"


func _ready() -> void:
	Game.set_flag("intro_done")
	Game.set_quest_stage(2)
	Game.spawn_id = "from_village"
	add_child(load("res://scenes/world/dungeon.tscn").instantiate())
	await get_tree().create_timer(1.0).timeout
	if mode == "lose":
		Game.hp = 1
		Game.hp_changed.emit(Game.hp, Game.max_hp())
	Game.player.global_position = Vector2(3880, 1312)
	Game.player.camera.reset_smoothing()
	if mode != "win":
		return
	var boss = null
	for e in get_tree().get_nodes_in_group("enemy"):
		if e.is_boss:
			boss = e
	while boss and boss._intro_playing == false and not boss.alerted:
		await get_tree().process_frame
	while boss and is_instance_valid(boss) and boss._intro_playing:
		await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout
	if boss and is_instance_valid(boss):
		boss.take_hit(9999, true, Vector2.RIGHT)
