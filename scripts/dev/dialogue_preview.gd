extends Node
## Dev-only: loads the village and plays a few dialogues back to back so the dialogue UI
## can be checked quickly (portraits, ribbons, choices, narrator). Run this scene with F6.
## Safe to delete (scenes/dev + scripts/dev).

@export var world := "res://scenes/world/village.tscn"
@export var dialogue_ids: Array[String] = ["smith", "king", "intro"]


func _ready() -> void:
	Game.set_flag("intro_done")
	Game.spawn_id = "start"
	add_child(load(world).instantiate())
	await get_tree().create_timer(2.5).timeout
	var hud = get_tree().get_first_node_in_group("hud")
	if hud == null:
		push_error("dialogue_preview: no HUD found")
		return
	for id in dialogue_ids:
		await hud.start_dialogue(id, null)
		# wait until any shop / follow-up UI opened by the dialogue is closed again
		while Game.is_locked():
			await get_tree().process_frame
		await get_tree().create_timer(0.6).timeout
