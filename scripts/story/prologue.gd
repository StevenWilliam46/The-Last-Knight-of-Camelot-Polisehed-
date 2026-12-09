extends Node2D
## Opening cinematic (played on New Game):
##   1. Thornbury burns - the Goblin Warlord attacks a town under Camelot's protection.
##   2. A rider reaches Camelot - King Arthur summons Sir Cyrus.
##   3. Fade to Avalon Vale, where the game begins (the village intro shows the King's letter).
## Hold Esc (pause) to skip.

const THRONE_Y := 3000.0
const TOWN_TINT := Color(0.42, 0.34, 0.52)
const THRONE_TINT := Color(0.84, 0.82, 0.9)
const SKIP_HOLD := 0.9

@onready var cam: Camera2D = $Camera
@onready var tint: CanvasModulate = $Tint
@onready var dialogue = $UI/Dialogue
@onready var fade: ColorRect = $UI/Fade
@onready var title_box: Control = $UI/Title
@onready var title_big: Label = $UI/Title/Big
@onready var title_small: Label = $UI/Title/Small
@onready var skip_bar: ProgressBar = $UI/Skip/Bar
@onready var skip_box: Control = $UI/Skip
@onready var rider: AnimatedSprite2D = $Town/YSort/Rider
@onready var messenger: AnimatedSprite2D = $Throne/YSort/Messenger

var _skip_t := 0.0
var _done := false


func _ready() -> void:
	Engine.time_scale = 1.0
	fade.modulate.a = 1.0
	skip_box.modulate.a = 0.0
	Audio.play_music("battle", 2.0)
	Audio.play_ambient("fire")
	_play()


func _process(delta: float) -> void:
	if _done:
		return
	if Input.is_action_pressed("pause") or Input.is_action_pressed("ui_cancel"):
		_skip_t += delta
		skip_box.modulate.a = 1.0
		if _skip_t >= SKIP_HOLD:
			_finish()
	else:
		_skip_t = maxf(0.0, _skip_t - delta * 2.0)
		skip_box.modulate.a = move_toward(skip_box.modulate.a, 0.55, delta * 2.0)
	skip_bar.value = _skip_t / SKIP_HOLD


# ------------------------------------------------------------------ the story
func _play() -> void:
	# --- 1. Thornbury burns
	cam.position = Vector2(1750, 840)
	cam.zoom = Vector2(0.8, 0.8)
	_tween_cam(Vector2(1080, 830), Vector2(0.9, 0.9), 7.0)
	await _fade_to(0.0, 1.8)
	if _done: return
	await _title("Thornbury", "A border town under the protection of Camelot")
	if _done: return
	await _say("prologue_1")
	if _done: return
	await _tween_cam(Vector2(1070, 840), Vector2(1.5, 1.5), 1.2)
	Audio.sfx("boss_roar", 0.85)
	cam_shake(10.0)
	await _say("prologue_warlord")
	if _done: return
	await _tween_cam(Vector2(470, 860), Vector2(1.45, 1.45), 1.4)
	await _say("prologue_guard")
	if _done: return
	# the rider breaks away towards Camelot
	rider.play("run")
	rider.flip_h = true
	var rt := create_tween()
	rt.tween_property(rider, "position", Vector2(-260, 640), 2.6)
	Audio.sfx("dash", 0.9, -4.0)
	_tween_cam(Vector2(520, 860), Vector2(1.3, 1.3), 2.2)
	await _wait(1.6)
	if _done: return
	await _tween_cam(Vector2(1070, 850), Vector2(1.6, 1.6), 1.2)
	await _say("prologue_warlord2")
	if _done: return
	await _fade_to(1.0, 1.2)
	if _done: return

	# --- 2. Camelot throne room
	Audio.play_music("castle", 1.5)
	Audio.play_ambient("")
	tint.color = THRONE_TINT
	cam.position = Vector2(640, THRONE_Y + 420)
	cam.zoom = Vector2(1.25, 1.25)
	messenger.position = Vector2(640, 1000)
	await _wait(0.4)
	_fade_to(0.0, 1.4)
	await _title("Camelot Castle", "Dawn breaks over the realm")
	if _done: return
	messenger.play("run")
	var mt := create_tween()
	mt.tween_property(messenger, "position", Vector2(640, 420), 2.4)
	_tween_cam(Vector2(640, THRONE_Y + 330), Vector2(1.45, 1.45), 2.4)
	await mt.finished
	messenger.play("idle")
	await _wait(0.3)
	await _say("prologue_throne")
	if _done: return
	await _fade_to(1.0, 1.4)
	if _done: return
	await _title("Avalon Vale", "Home of Sir Cyrus, the last knight", true)
	_finish()


# ------------------------------------------------------------------ helpers
func _say(id: String) -> void:
	if _done:
		return
	await dialogue.run(id)


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _fade_to(alpha: float, time: float) -> void:
	var tw := create_tween()
	tw.tween_property(fade, "modulate:a", alpha, time)
	await tw.finished


func _tween_cam(pos: Vector2, zoom: Vector2, time: float) -> void:
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(cam, "position", pos, time)
	tw.tween_property(cam, "zoom", zoom, time)
	await tw.finished


func cam_shake(amount: float) -> void:
	var tw := create_tween()
	for i in 8:
		tw.tween_property(cam, "offset", Vector2(randf_range(-1, 1), randf_range(-1, 1)) * amount * (1.0 - i / 8.0), 0.04)
	tw.tween_property(cam, "offset", Vector2.ZERO, 0.05)


func _title(big: String, small: String, keep_dark := false) -> void:
	if _done:
		return
	title_big.text = big
	title_small.text = small
	title_box.modulate.a = 0.0
	title_box.position.y = 12.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(title_box, "modulate:a", 1.0, 0.9)
	tw.tween_property(title_box, "position:y", 0.0, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	await tw.finished
	await _wait(1.8)
	var tw2 := create_tween()
	tw2.tween_property(title_box, "modulate:a", 0.0, 0.8)
	await tw2.finished


func _finish() -> void:
	if _done:
		return
	_done = true
	skip_box.visible = false
	Audio.play_ambient("")
	Scenes.change_scene(Game.VILLAGE, "start", "Avalon Vale")
