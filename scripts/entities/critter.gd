extends Node2D
## Sheep that wander around their pasture, graze and hop away when the knight gets close.

@export var radius := 90.0
@export var speed := 40.0

@onready var sprite: AnimatedSprite2D = $Sprite

var _home := Vector2.ZERO
var _target := Vector2.ZERO
var _wait := 0.0
var _mode := "idle"


func _ready() -> void:
	_home = position
	_target = position
	_wait = randf_range(0.5, 3.0)
	sprite.play("idle")
	sprite.frame = randi() % 4
	sprite.animation_finished.connect(_on_done)


func _process(delta: float) -> void:
	var p = Game.player
	if p and is_instance_valid(p):
		var away: Vector2 = global_position - p.global_position
		if away.length() < 70.0 and _mode != "flee":
			_mode = "flee"
			_target = position + away.normalized() * 70.0
			_target = _home + (_target - _home).limit_length(radius)
	if _mode == "flee" or _mode == "walk":
		var to_t := _target - position
		if to_t.length() < 3.0:
			_mode = "idle"
			_wait = randf_range(1.5, 4.0)
			sprite.play("idle")
		else:
			var spd := speed * (3.0 if _mode == "flee" else 1.0)
			position += to_t.normalized() * minf(spd * delta, to_t.length())
			sprite.flip_h = to_t.x < 0
			if sprite.animation != "move":
				sprite.play("move")
		return
	if _mode == "graze":
		return
	_wait -= delta
	if _wait <= 0.0:
		if randf() < 0.4:
			_mode = "graze"
			sprite.play("graze")
		else:
			_mode = "walk"
			_target = _home + Vector2(randf_range(-radius, radius), randf_range(-radius * 0.5, radius * 0.5))


func _on_done() -> void:
	if _mode == "graze":
		_mode = "idle"
		_wait = randf_range(1.0, 3.0)
		sprite.play("idle")
