extends CanvasItem
## Gently pulses this node's alpha (light shafts, glows).

@export var speed := 0.8
@export var amount := 0.2

var _base := 1.0
var _t := 0.0


func _ready() -> void:
	_base = modulate.a
	_t = randf() * TAU


func _process(delta: float) -> void:
	_t += delta * speed
	modulate.a = clampf(_base * (1.0 + sin(_t) * amount + sin(_t * 2.7) * amount * 0.4), 0.0, 1.0)
