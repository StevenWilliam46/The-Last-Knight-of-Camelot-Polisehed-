@tool
extends CharacterBody2D
## Talkable NPC. Set the SpriteFrames, dialogue id and (optionally) wandering.

@export var npc_name := "Villager":
	set(v):
		npc_name = v
		if is_node_ready():
			$NameLabel.text = v
@export var dialogue_id := "villager1"
@export var frames: SpriteFrames:
	set(v):
		frames = v
		if is_node_ready():
			_apply_frames()
@export var idle_anim := "idle"
@export var face_left := false
@export_enum("talk", "shop", "quest", "none") var bubble := "talk"
## Quest stages during which the "!" bubble is shown instead.
@export var quest_stages: Array[int] = []
@export var wander_radius := 0.0
@export var crown := false
@export var sprite_scale := 1.0

const BUBBLES := {
	"talk": "res://assets/ui/bubble_talk.png",
	"shop": "res://assets/ui/bubble_shop.png",
	"quest": "res://assets/ui/bubble_quest.png",
}

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var bubble_sprite: Sprite2D = $Bubble
@onready var key_prompt: Node2D = $KeyPrompt
@onready var name_label: Label = $NameLabel
@onready var crown_sprite: Sprite2D = $Crown

var _home := Vector2.ZERO
var _target := Vector2.ZERO
var _wait := 0.0
var _talking := false
var _t := 0.0


func _ready() -> void:
	_apply_frames()
	name_label.text = npc_name
	crown_sprite.visible = crown
	sprite.scale = Vector2(sprite_scale, sprite_scale)
	sprite.flip_h = face_left
	if Engine.is_editor_hint():
		return
	add_to_group("npc")
	_home = global_position
	_target = _home
	_wait = randf_range(1.0, 3.0)
	key_prompt.visible = false
	name_label.visible = false
	_t = randf() * TAU
	_refresh_bubble()
	Game.quest_changed.connect(_refresh_bubble)


func _apply_frames() -> void:
	if not is_node_ready() or frames == null:
		return
	sprite.sprite_frames = frames
	if frames.has_animation(idle_anim):
		sprite.play(idle_anim)
		if not Engine.is_editor_hint():
			sprite.frame = randi() % maxi(1, frames.get_frame_count(idle_anim))


func _refresh_bubble() -> void:
	var key := bubble
	if quest_stages.has(Game.quest_stage):
		key = "quest"
	if BUBBLES.has(key):
		bubble_sprite.texture = load(BUBBLES[key])
		bubble_sprite.visible = true
	else:
		bubble_sprite.visible = false


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_t += delta
	bubble_sprite.position.y = -92 * sprite_scale + sin(_t * 3.0) * 3.0
	key_prompt.position.y = -60 * sprite_scale + sin(_t * 5.0) * 2.0
	if wander_radius <= 0.0 or _talking or Game.is_locked():
		velocity = Vector2.ZERO
		if sprite.animation != idle_anim and frames and frames.has_animation(idle_anim):
			sprite.play(idle_anim)
		return
	if _wait > 0.0:
		_wait -= delta
		if sprite.animation != idle_anim:
			sprite.play(idle_anim)
		return
	var to_t := _target - global_position
	if to_t.length() < 6.0:
		_wait = randf_range(1.5, 4.0)
		_target = _home + Vector2(randf_range(-wander_radius, wander_radius), randf_range(-wander_radius * 0.6, wander_radius * 0.6))
		velocity = Vector2.ZERO
		return
	velocity = to_t.normalized() * 55.0
	sprite.flip_h = velocity.x < 0
	if frames.has_animation("run") and sprite.animation != "run":
		sprite.play("run")
	var before := global_position
	move_and_slide()
	if global_position.distance_to(before) < 0.2:
		_target = global_position  # blocked, pick a new spot


func can_interact() -> bool:
	return not _talking


func set_highlight(on: bool) -> void:
	key_prompt.visible = on
	name_label.visible = on
	bubble_sprite.modulate.a = 0.0 if on else 1.0


func interact(player) -> void:
	_talking = true
	velocity = Vector2.ZERO
	if frames and frames.has_animation(idle_anim):
		sprite.play(idle_anim)
	sprite.flip_h = player.global_position.x < global_position.x
	if player.has_method("face_towards"):
		player.face_towards(global_position)
	var hud = get_tree().get_first_node_in_group("hud")
	if hud:
		await hud.start_dialogue(dialogue_id, self)
	_talking = false
	sprite.flip_h = face_left if wander_radius <= 0.0 else sprite.flip_h
	_refresh_bubble()
