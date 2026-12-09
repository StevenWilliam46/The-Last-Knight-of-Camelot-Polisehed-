@tool
extends StaticBody2D
const FX = preload("res://scripts/fx.gd")
## Treasure chest. Loot entries: "item_id", "item_id:qty" or "gold:amount".

@export var chest_id := "chest"
@export var loot: Array[String] = ["gold:25"]
@export var royal := false:
	set(v):
		royal = v
		if is_node_ready():
			_apply_look()
## If set, the chest stays sealed until this flag is set (e.g. boss_defeated).
@export var requires_flag := ""

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var key_prompt: Node2D = $KeyPrompt
@onready var sparkle: CPUParticles2D = $Sparkle
@onready var light: PointLight2D = $Light
@onready var seal: Sprite2D = $Seal

var opened := false
var _t := 0.0


func _ready() -> void:
	_apply_look()
	if Engine.is_editor_hint():
		return
	add_to_group("chest")
	if royal:
		add_to_group("royal_chest")
	key_prompt.visible = false
	opened = Game.opened_chests.has(chest_id)
	if opened:
		sprite.play("open")
		sprite.frame = sprite.sprite_frames.get_frame_count("open") - 1
		sprite.pause()
		sparkle.emitting = false
		light.energy = 0.3
	seal.visible = _locked() and not opened


func _apply_look() -> void:
	var path := "res://resources/frames/chest_royal.tres" if royal else "res://resources/frames/chest_wood.tres"
	if ResourceLoader.exists(path):
		$Sprite.sprite_frames = load(path)
		$Sprite.animation = "closed"
	$Light.color = Color("8fd8ff") if royal else Color("ffd27a")
	$Light.texture_scale = 1.6 if royal else 1.0


func _locked() -> bool:
	return requires_flag != "" and not Game.has_flag(requires_flag)


func on_unlocked() -> void:
	if opened:
		return
	seal.visible = true
	var tw := create_tween()
	tw.tween_property(seal, "scale", Vector2(1.6, 1.6), 0.35)
	tw.parallel().tween_property(seal, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func(): seal.visible = false)
	FX.sparks(self, global_position + Vector2(0, -30), Color("8fd8ff"), 24)
	Game.notify.emit("The royal chest's seal has broken!", Color("8fd8ff"), null)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_t += delta
	key_prompt.position.y = -86 + sin(_t * 5.0) * 2.0
	if not opened:
		light.energy = 0.55 + sin(_t * 2.5) * 0.15


func can_interact() -> bool:
	return not opened


func set_highlight(on: bool) -> void:
	key_prompt.visible = on and not opened


func interact(_player) -> void:
	if opened:
		return
	if _locked():
		var hud = get_tree().get_first_node_in_group("hud")
		if hud:
			hud.start_dialogue("locked_chest", null)
		Audio.sfx("error")
		return
	opened = true
	Game.opened_chests[chest_id] = true
	key_prompt.visible = false
	sparkle.emitting = false
	Game.lock_ui()
	sprite.play("shake")
	Audio.sfx("chest_open")
	await sprite.animation_finished
	sprite.play("open")
	await sprite.animation_finished
	Audio.sfx("chest_reward")
	FX.sparks(self, global_position + Vector2(0, -40), Color("fff2b0"), 22)
	var tw := create_tween()
	tw.tween_property(light, "energy", 1.6, 0.15)
	tw.tween_property(light, "energy", 0.3, 0.8)
	var i := 0
	for entry in loot:
		var parts := entry.split(":")
		var id := parts[0]
		var qty := int(parts[1]) if parts.size() > 1 else 1
		_reward_icon(id, i)
		if id == "gold":
			Game.add_gold(qty)
			Game.notify.emit("Found %d gold" % qty, Color("ffd65c"), load("res://assets/ui/coin.png"))
		else:
			Game.add_item(id, qty)
		i += 1
		await get_tree().create_timer(0.25).timeout
	Game.unlock_ui()


func _reward_icon(id: String, index: int) -> void:
	var s := Sprite2D.new()
	s.texture = load("res://assets/ui/coin.png") if id == "gold" else Items.icon(id)
	s.z_index = 30
	add_child(s)
	s.position = Vector2(0, -40)
	s.scale = Vector2(0.4, 0.4)
	var tw := s.create_tween().set_parallel(true)
	tw.tween_property(s, "position", Vector2((index - (loot.size() - 1) / 2.0) * 44.0, -110), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(s, "scale", Vector2(0.9, 0.9), 0.45)
	tw.chain().tween_interval(0.9)
	tw.chain().tween_property(s, "modulate:a", 0.0, 0.4)
	tw.chain().tween_callback(s.queue_free)
