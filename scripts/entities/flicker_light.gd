extends PointLight2D
## Flickering firelight.

@export var base_energy := 1.0
@export var flicker := 0.18
@export var base_scale := 1.0

var _t := 0.0
var _seed := 0.0


func _ready() -> void:
	_seed = randf() * 100.0


func _process(delta: float) -> void:
	_t += delta
	var n := sin(_t * 7.0 + _seed) * 0.5 + sin(_t * 13.3 + _seed * 2.0) * 0.3 + sin(_t * 23.1) * 0.2
	energy = base_energy + n * flicker
	texture_scale = base_scale * (1.0 + n * 0.04)
