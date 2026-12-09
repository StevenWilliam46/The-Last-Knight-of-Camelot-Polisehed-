extends Node2D
## Building door / room exit.
## Walk into it (in `enter_dir`) or press E while standing next to it to travel.
## Used outside (enter a building) and inside (leave a room).

@export_file("*.tscn") var target_scene := ""
@export var target_spawn := "start"
## Name shown in the prompt and on the loading fade (e.g. "The Rusty Tankard").
@export var place_name := ""
## Verb shown before the name in the prompt ("Enter", "Leave").
@export var prompt := "Enter"
## Direction the player walks to go through the door (UP for buildings, DOWN for room exits).
@export var enter_dir := Vector2.UP
@export var show_arrow := false
@export var glow_color := Color(1.0, 0.85, 0.55, 0.35)

@onready var _glow: Sprite2D = $Glow
@onready var _prompt: Node2D = $Prompt
@onready var _label: Label = $Prompt/Label
@onready var _arrow: Node2D = $Arrow
@onready var _trigger: Area2D = $Trigger

var _t := 0.0
var _used := false
var _highlight := false
var _player_inside: Node2D = null


func _ready() -> void:
	add_to_group("door")
	_glow.modulate = glow_color
	_label.text = "%s  %s" % [prompt, place_name] if place_name != "" else prompt
	_prompt.modulate.a = 0.0
	_arrow.visible = show_arrow
	_arrow.rotation = enter_dir.angle() + PI / 2
	_trigger.body_entered.connect(_on_body_entered)
	_trigger.body_exited.connect(_on_body_exited)
	_t = randf() * TAU


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_player_inside = body


func _on_body_exited(body: Node) -> void:
	if body == _player_inside:
		_player_inside = null


func _process(delta: float) -> void:
	_t += delta
	_glow.modulate.a = glow_color.a * (0.75 + sin(_t * 2.2) * 0.25) + (0.25 if _highlight else 0.0)
	_glow.scale = Vector2.ONE * (1.0 + sin(_t * 1.7) * 0.04)
	if _arrow.visible:
		_arrow.position = enter_dir * (sin(_t * 4.0) * 5.0) + Vector2(0, -38)
		_arrow.modulate.a = 0.6 + sin(_t * 3.0) * 0.3
	_prompt.position.y = -86 + sin(_t * 3.0) * 2.0
	# walking through the doorway
	# (uses the input direction: velocity drops to zero while pushing against the wall)
	if _player_inside and not _used and not Game.is_locked() and Scenes.busy == false:
		var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if dir.length() > 0.3 and dir.normalized().dot(enter_dir) > 0.6:
			_go()


# ---- interaction API used by the player (see player.gd _update_target)
func can_interact() -> bool:
	return not _used and target_scene != ""


func set_highlight(on: bool) -> void:
	_highlight = on
	var tw := create_tween()
	tw.tween_property(_prompt, "modulate:a", 1.0 if on else 0.0, 0.15)


func interact(_player) -> void:
	_go()


func _go() -> void:
	if _used or target_scene == "":
		return
	_used = true
	Audio.sfx("door", 1.0, -3.0, 0.05)
	Scenes.change_scene(target_scene, target_spawn, place_name)
