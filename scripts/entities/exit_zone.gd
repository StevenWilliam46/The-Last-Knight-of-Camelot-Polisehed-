extends Area2D
## Walk into this zone to travel to another scene.

@export_file("*.tscn") var target_scene := ""
@export var target_spawn := "start"
@export var destination_name := ""
@export var arrow_dir := Vector2.UP

@onready var label: Label = $Label
@onready var arrow: Node2D = $Arrow

var _t := 0.0
var _used := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	label.text = destination_name
	arrow.rotation = arrow_dir.angle() + PI / 2


func _process(delta: float) -> void:
	_t += delta
	arrow.position = arrow_dir * (sin(_t * 4.0) * 6.0)
	arrow.modulate.a = 0.65 + sin(_t * 3.0) * 0.3


func _on_body_entered(body: Node) -> void:
	if _used or not body.is_in_group("player") or target_scene == "":
		return
	_used = true
	Audio.sfx("whoosh", 1.0, -4.0)
	Scenes.change_scene(target_scene, target_spawn, destination_name)
