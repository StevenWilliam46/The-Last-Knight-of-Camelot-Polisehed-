extends StaticBody2D
const FX = preload("res://scripts/fx.gd")
## Crates and barrels that break when struck and sometimes drop gold.

@export var gold_chance := 0.6
@export var break_id := ""

const PICKUP := preload("res://scenes/entities/pickup.tscn")

var _broken := false


func _ready() -> void:
	if break_id != "" and Game.killed.has(break_id):
		queue_free()
		return
	add_to_group("breakable")


func smash() -> void:
	if _broken:
		return
	_broken = true
	remove_from_group("breakable")
	if break_id != "":
		Game.killed[break_id] = true
	Audio.sfx("hit", 0.6, -2.0)
	FX.sparks(self, global_position + Vector2(0, -16), Color("c89a64"), 14)
	FX.once(self, FX.DUST_FRAMES, "default", global_position + Vector2(0, -12), 1.0, 2)
	if randf() < gold_chance:
		var g = PICKUP.instantiate()
		g.kind = "gold"
		g.amount = randi_range(2, 7)
		FX.world_root(self).add_child(g)
		g.global_position = global_position
		g.pop(Vector2(randf_range(-30, 30), 20))
	collision_layer = 0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.3, 0.4), 0.15)
	tw.tween_property(self, "modulate:a", 0.0, 0.2)
	tw.chain().tween_callback(queue_free)
