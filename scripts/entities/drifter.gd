extends Sprite2D
## Clouds drifting slowly across the map, wrapping around at the edges.

@export var speed := 12.0
@export var min_x := -600.0
@export var max_x := 4000.0
@export var bob := 4.0

var _t := 0.0
var _y := 0.0


func _ready() -> void:
	_t = randf() * TAU
	_y = position.y


func _process(delta: float) -> void:
	_t += delta
	position.x += speed * delta
	position.y = _y + sin(_t * 0.5) * bob
	if position.x > max_x:
		position.x = min_x
