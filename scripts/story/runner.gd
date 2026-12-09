extends AnimatedSprite2D
## Cutscene extra that runs from `from` to `to` (fleeing villagers, goblins, the rider).

@export var from := Vector2.ZERO
@export var to := Vector2.ZERO
@export var speed := 150.0
@export var delay := 0.0
@export var loop := true
@export var active := true

var _t := 0.0


func _ready() -> void:
	position = from
	flip_h = to.x < from.x
	play("run")
	visible = delay <= 0.0 or not loop
	_t = -delay


func _process(delta: float) -> void:
	if not active:
		return
	_t += delta
	if _t < 0.0:
		return
	visible = true
	var dist := from.distance_to(to)
	var d := _t * speed
	if d >= dist:
		if loop:
			_t = 0.0
			position = from
		else:
			position = to
			active = false
			if sprite_frames.has_animation("idle"):
				play("idle")
			else:
				stop()
		return
	position = from.lerp(to, d / dist)
