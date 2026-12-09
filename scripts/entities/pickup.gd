extends Area2D
const FX = preload("res://scripts/fx.gd")
## Gold coins, meat and item drops. They pop out, bob, and get pulled toward the player.

@export var kind := "gold"  # gold, meat, item
@export var amount := 5
@export var item_id := ""

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var icon: Sprite2D = $Icon
@onready var shadow: Sprite2D = $Shadow

var _ready_t := 0.45
var _collected := false
var _bob := randf() * TAU


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	match kind:
		"gold":
			sprite.play("gold_spawn")
			icon.visible = false
		"meat":
			sprite.play("meat_spawn")
			icon.visible = false
		"item":
			sprite.visible = false
			icon.texture = Items.icon(item_id)
			icon.visible = true
	sprite.animation_finished.connect(_on_anim_done)


func _on_anim_done() -> void:
	if sprite.animation == "gold_spawn":
		sprite.play("gold_idle")
	elif sprite.animation == "meat_spawn":
		sprite.play("meat_idle")


var _pop_start := Vector2.ZERO
var _pop_end := Vector2.ZERO


func pop(offset: Vector2) -> void:
	_pop_start = position
	_pop_end = position + offset
	var tw := create_tween()
	tw.tween_method(_pop_step, 0.0, 1.0, 0.45)


func _pop_step(t: float) -> void:
	position = _pop_start.lerp(_pop_end, t) - Vector2(0, sin(t * PI) * 40.0)


func _physics_process(delta: float) -> void:
	_ready_t -= delta
	_bob += delta * 4.0
	var b := sin(_bob) * 3.0
	sprite.position.y = -16 + b
	icon.position.y = -22 + b
	if _ready_t > 0.0 or _collected:
		return
	var p = Game.player
	if p and is_instance_valid(p) and not p.is_dead():
		var d: Vector2 = p.global_position - global_position
		if d.length() < 110.0:
			global_position += d.normalized() * minf(d.length(), (520.0 - d.length() * 2.5) * delta)
		if d.length() < 18.0:
			_collect()


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player") and _ready_t <= 0.0:
		_collect()


func _collect() -> void:
	if _collected:
		return
	_collected = true
	match kind:
		"gold":
			Game.add_gold(amount)
			Audio.sfx("coin", 1.0 + randf() * 0.15, -4.0)
			FX.popup_text(self, global_position + Vector2(0, -30), "+%d" % amount, Color("ffd65c"), 18, 30)
		"meat":
			Game.add_item("i_roast_meat", 1, false)
			Audio.sfx("coin", 0.7, -4.0)
			FX.popup_text(self, global_position + Vector2(0, -30), "Roast Meat", Color("ff9a7b"), 16, 30)
		"item":
			Game.add_item(item_id, 1)
			Audio.sfx("chest_reward", 1.0, -4.0)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.6, 1.6), 0.15)
	tw.tween_property(self, "modulate:a", 0.0, 0.15)
	tw.chain().tween_callback(queue_free)
