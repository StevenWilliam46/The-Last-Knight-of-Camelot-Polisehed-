extends Node2D
const FX = preload("res://scripts/fx.gd")
## Dynamite stick thrown in an arc by TNT goblins. Explodes on landing.

const RADIUS := 72.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var marker: Sprite2D = $Marker

var _damage := 12
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _t := 0.0
var _dur := 0.8
var _flying := false


func launch(from: Vector2, to: Vector2, dmg: int) -> void:
	_damage = dmg
	_from = from
	_to = to
	global_position = from
	_dur = clampf(from.distance_to(to) / 380.0, 0.45, 0.95)
	_flying = true
	sprite.play("default")
	# landing marker on the ground
	marker.top_level = true
	marker.global_position = to
	marker.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(marker, "modulate:a", 0.8, 0.2)


func _process(delta: float) -> void:
	if not _flying:
		return
	_t += delta / _dur
	var t := minf(_t, 1.0)
	var p := _from.lerp(_to, t)
	p.y -= sin(t * PI) * 110.0
	global_position = p
	sprite.rotation += delta * 12.0
	marker.scale = Vector2.ONE * (0.6 + t * 0.6)
	if _t >= 1.0:
		_flying = false
		_explode()


func _explode() -> void:
	marker.queue_free()
	sprite.visible = false
	Audio.sfx("explosion", 1.0, -2.0)
	FX.once(self, FX.EXPLOSION_FRAMES, "default", global_position + Vector2(0, -20), 1.0, 10)
	FX.sparks(self, global_position, Color("ffb43c"), 16)
	var p = Game.player
	if p and is_instance_valid(p):
		var d: float = p.global_position.distance_to(global_position)
		if d < RADIUS:
			p.take_hit(_damage, global_position)
		if d < 400:
			p.add_shake(8.0 * (1.0 - d / 400.0) + 2.0)
	for n in get_tree().get_nodes_in_group("breakable"):
		var b = n
		if is_instance_valid(b) and b.global_position.distance_to(global_position) < RADIUS:
			b.smash()
	await get_tree().create_timer(0.1).timeout
	queue_free()
