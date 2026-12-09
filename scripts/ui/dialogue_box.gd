extends Control
## Polished typewriter dialogue box (scene: res://scenes/ui/dialogue_box.tscn).
##  - portrait in a paper frame, coloured name ribbon per speaker
##  - typewriter with punctuation pauses and per-speaker voice blips
##  - cinematic shade + top bar, camera eases in on the NPC
##  - choice list (mouse, arrows, E / Enter, or number keys 1-4)
## API used by the HUD:  await run(id, npc) -> "|"-joined actions,  `_active`,  signal `closed`.

signal closed(action: String)

const CHARS_PER_SEC := 55.0
const PAUSE_CHARS := {".": 0.22, "!": 0.22, "?": 0.22, ",": 0.09, ";": 0.12, ":": 0.12}
const RIBBONS := {
	"blue": "res://assets/ui/dlg_ribbon_blue.png",
	"red": "res://assets/ui/dlg_ribbon_red.png",
	"yellow": "res://assets/ui/dlg_ribbon_yellow.png",
	"purple": "res://assets/ui/dlg_ribbon_purple.png",
}
## Ribbon colour per speaker key (anything else is yellow).
const SPEAKER_COLOR := {
	"cyrus": "blue",
	"king": "purple",
	"guard": "red", "gate_guard": "red", "captain": "red", "archer": "red", "scout": "red",
	"warlord": "red",
}
## Voice pitch per speaker key (anything else gets a stable pitch from its name).
const SPEAKER_PITCH := {"cyrus": 0.92, "king": 0.74, "narrator": 1.0, "tavern": 1.22, "archer": 1.18, "warlord": 0.6}
const CAMERA_ZOOM_BOOST := 1.18
const TEXT_LEFT_PORTRAIT := 210.0
const TEXT_LEFT_PLAIN := 48.0

@onready var _shade: Control = $Shade
@onready var _top_bar: ColorRect = $TopBar
@onready var _box: Control = $Box
@onready var _text: RichTextLabel = $Box/Text
@onready var _counter: Label = $Box/Footer/Counter
@onready var _continue: Control = $Box/Footer/Continue
@onready var _arrow: TextureRect = $Box/Footer/Continue/Arrow
@onready var _portrait_frame: Control = $Box/PortraitFrame
@onready var _portrait: TextureRect = $Box/PortraitFrame/Portrait
@onready var _ribbon: PanelContainer = $Box/NameRibbon
@onready var _name_label: Label = $Box/NameRibbon/NameLabel
@onready var _choices: PanelContainer = $Choices
@onready var _choice_list: VBoxContainer = $Choices/List
@onready var _choice_template: Button = $ChoiceTemplate

var _active := false
var _lines: Array = []
var _index := 0
var _typing := false
var _chars := 0.0
var _hold := 0.0
var _guard := 0.0
var _t := 0.0
var _blip_t := 0.0
var _speaker := ""
var _pending_actions: Array[String] = []
var _box_rest_y := 0.0
var _arrow_rest_y := 0.0
var _ribbon_styles := {}
var _cam: Camera2D
var _cam_zoom := Vector2.ONE
var _cam_pos := Vector2.ZERO


func _ready() -> void:
	visible = false
	_box_rest_y = _box.offset_top
	_arrow_rest_y = _arrow.position.y
	_choices.visible = false
	_choice_template.visible = false
	_shade.draw.connect(_draw_shade)
	_shade.resized.connect(_shade.queue_redraw)
	# One stylebox per ribbon colour, based on the one set up in the scene.
	var base: StyleBoxTexture = _ribbon.get_theme_stylebox("panel")
	for key in RIBBONS:
		var sb: StyleBoxTexture = base.duplicate()
		sb.texture = load(RIBBONS[key])
		_ribbon_styles[key] = sb


# ------------------------------------------------------------------ public API
func run(id: String, npc: Node = null) -> String:
	## Plays the dialogue and returns the "|"-joined actions to perform afterwards.
	_lines = Dialogue.get_dialogue(id)
	if _lines.is_empty():
		return ""
	_index = 0
	_speaker = ""
	_pending_actions.clear()
	_active = true
	visible = true
	_guard = 0.25
	_open_anim()
	_focus_camera(npc)
	_show_line()
	var result: String = await closed
	return result


# ------------------------------------------------------------------ lines
func _show_line() -> void:
	_clear_choices()
	var line: Dictionary = _lines[_index]
	var who: String = line.get("who", "narrator")
	var pname: String = Dialogue.speaker_name(who)
	var tex: Texture2D = Dialogue.portrait(who)
	var narrator := who == "narrator" or (pname == "" and tex == null)
	var changed := who != _speaker
	_speaker = who

	# portrait + name
	_portrait_frame.visible = tex != null and not narrator
	_ribbon.visible = pname != "" and not narrator
	_text.offset_left = TEXT_LEFT_PORTRAIT if _portrait_frame.visible else TEXT_LEFT_PLAIN
	if _portrait_frame.visible:
		_portrait.texture = tex
	if _ribbon.visible:
		_name_label.text = pname
		_ribbon.add_theme_stylebox_override("panel", _ribbon_styles[SPEAKER_COLOR.get(who, "yellow")])
		_ribbon.reset_size()
		_ribbon.offset_left = TEXT_LEFT_PORTRAIT - 10.0 if _portrait_frame.visible else 26.0
	if changed:
		_speaker_change_anim()

	# text
	var body: String = line.get("text", "")
	if narrator:
		body = "[center][color=#e9dcb8]%s[/color][/center]" % body
	_text.text = body
	_text.visible_characters = 0
	_text.modulate.a = 0.0
	create_tween().tween_property(_text, "modulate:a", 1.0, 0.12)
	_chars = 0.0
	_hold = 0.0
	_typing = true
	_continue.visible = false
	_counter.text = "%d / %d" % [_index + 1, _lines.size()]
	_counter.visible = _lines.size() > 1


func _process(delta: float) -> void:
	if not _active:
		return
	_t += delta
	_guard -= delta
	# bouncing "continue" arrow
	_arrow.position.y = _arrow_rest_y + absf(sin(_t * 5.0)) * 5.0
	# portrait "talks" while text is being typed
	if _portrait_frame.visible:
		var talk := 0.025 * absf(sin(_t * 14.0)) if _typing else 0.0
		_portrait.scale = _portrait.scale.lerp(Vector2(1.0 - talk * 0.5, 1.0 + talk), 0.5)
	if not _typing:
		return
	if _hold > 0.0:
		_hold -= delta
		return
	var total := _text.get_total_character_count()
	var before := _text.visible_characters
	_chars += delta * CHARS_PER_SEC
	var shown := mini(int(_chars), total)
	if shown != before:
		_text.visible_characters = shown
		var parsed := _text.get_parsed_text()
		var last := parsed.substr(shown - 1, 1) if shown > 0 and shown <= parsed.length() else ""
		if PAUSE_CHARS.has(last) and shown < total:
			_hold = PAUSE_CHARS[last]
			_chars = float(shown)
		_blip_t -= delta
		if _blip_t <= 0.0 and last != " " and last != "":
			_blip_t = 0.055
			Audio.sfx("blip", _voice_pitch() + randf() * 0.06, -14.0, 0.0)
	if shown >= total:
		_finish_typing()


func _finish_typing() -> void:
	_typing = false
	_hold = 0.0
	_text.visible_characters = -1
	_portrait.scale = Vector2.ONE
	var line: Dictionary = _lines[_index]
	if line.has("choices"):
		_build_choices(line.choices)
	else:
		_continue.visible = true
		_continue.modulate.a = 0.0
		create_tween().tween_property(_continue, "modulate:a", 1.0, 0.15)


func _advance() -> void:
	if _typing:
		_finish_typing()
		return
	var line: Dictionary = _lines[_index]
	if line.has("action"):
		_pending_actions.append(line.action)
	Audio.sfx("ui_click", 1.1, -12.0)
	_index += 1
	if _index >= _lines.size():
		_close()
	else:
		_show_line()


# ------------------------------------------------------------------ choices
func _build_choices(list: Array) -> void:
	_clear_choices()
	var first: Button = null
	var n := 0
	for ch in list:
		n += 1
		var action: String = ch.get("action", "")
		var b: Button = _choice_template.duplicate()
		b.visible = true
		b.text = "%d   %s" % [n, ch.get("text", "...")]
		b.custom_minimum_size = Vector2(360, 42)
		b.pressed.connect(func(): _choose(action))
		b.mouse_entered.connect(func(): b.grab_focus())
		b.focus_entered.connect(func(): Audio.sfx("ui_hover", 1.0, -12.0))
		_choice_list.add_child(b)
		if first == null:
			first = b
	# size the paper to its rows and stack it just above the box, right-aligned
	_choices.visible = true
	_choices.modulate.a = 0.0
	await get_tree().process_frame
	if not _active:
		return
	var sz := _choices.get_combined_minimum_size()
	_choices.offset_right = _box.offset_right - 14.0
	_choices.offset_left = _choices.offset_right - maxf(sz.x, 400.0)
	_choices.offset_bottom = _box_rest_y - 6.0
	_choices.offset_top = _choices.offset_bottom - sz.y
	_choices.pivot_offset = Vector2(_choices.size.x, _choices.size.y)
	_choices.scale = Vector2(0.9, 0.9)
	_choices.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_choices, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_choices, "modulate:a", 1.0, 0.15)
	# stagger the rows in
	var i := 0
	for b in _choice_list.get_children():
		b.modulate.a = 0.0
		var rt := create_tween()
		rt.tween_interval(0.04 * i)
		rt.tween_property(b, "modulate:a", 1.0, 0.12)
		i += 1
	if first:
		first.grab_focus()


func _clear_choices() -> void:
	for c in _choice_list.get_children():
		_choice_list.remove_child(c)
		c.queue_free()
	_choices.visible = false


func _has_choices() -> bool:
	return _choices.visible and _choice_list.get_child_count() > 0


func _choose(action: String) -> void:
	if not _active:
		return
	if action != "":
		_pending_actions.append(action)
	_close()


# ------------------------------------------------------------------ input
func _input(event: InputEvent) -> void:
	if not _active:
		return
	if _guard > 0.0:
		if event.is_pressed():
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _has_choices():
			_close()  # leave without picking anything
		return
	if _has_choices():
		# number keys pick directly, E confirms the focused row (Enter/arrows are built in)
		if event is InputEventKey and event.pressed and not event.echo:
			var k: int = event.physical_keycode
			if k >= KEY_1 and k <= KEY_9:
				var idx := k - KEY_1
				if idx < _choice_list.get_child_count():
					get_viewport().set_input_as_handled()
					(_choice_list.get_child(idx) as Button).pressed.emit()
				return
		if event.is_action_pressed("interact"):
			var f := get_viewport().gui_get_focus_owner()
			if f is Button and f.get_parent() == _choice_list:
				get_viewport().set_input_as_handled()
				f.pressed.emit()
		return
	var advance: bool = event.is_action_pressed("interact") or event.is_action_pressed("attack") \
		or event.is_action_pressed("ui_accept") \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if advance:
		get_viewport().set_input_as_handled()
		_advance()


# ------------------------------------------------------------------ animation
func _open_anim() -> void:
	_box.offset_top = _box_rest_y + 70.0
	_box.offset_bottom = _box.offset_top + 200.0
	_box.modulate.a = 0.0
	_shade.modulate.a = 0.0
	_top_bar.offset_top = -40.0
	_top_bar.offset_bottom = -6.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_box, "offset_top", _box_rest_y, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_box, "offset_bottom", _box_rest_y + 200.0, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_box, "modulate:a", 1.0, 0.2)
	tw.tween_property(_shade, "modulate:a", 1.0, 0.35)
	tw.tween_property(_top_bar, "offset_top", 0.0, 0.35).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_top_bar, "offset_bottom", 34.0, 0.35).set_trans(Tween.TRANS_SINE)
	Audio.sfx("whoosh", 1.3, -16.0)


func _speaker_change_anim() -> void:
	if _portrait_frame.visible:
		_portrait_frame.scale = Vector2(0.82, 0.82)
		_portrait_frame.rotation = deg_to_rad(-4.0)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(_portrait_frame, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(_portrait_frame, "rotation", 0.0, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _ribbon.visible:
		_ribbon.scale = Vector2(0.6, 1.0)
		_ribbon.modulate.a = 0.0
		var rt := create_tween().set_parallel(true)
		rt.tween_property(_ribbon, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		rt.tween_property(_ribbon, "modulate:a", 1.0, 0.15)


func _close() -> void:
	if not _active:
		return
	_active = false
	_typing = false
	_clear_choices()
	_release_camera()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_box, "offset_top", _box_rest_y + 60.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(_box, "offset_bottom", _box_rest_y + 260.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(_box, "modulate:a", 0.0, 0.18)
	tw.tween_property(_shade, "modulate:a", 0.0, 0.25)
	tw.tween_property(_top_bar, "offset_top", -40.0, 0.25)
	tw.tween_property(_top_bar, "offset_bottom", -6.0, 0.25)
	await tw.finished
	visible = false
	closed.emit("|".join(PackedStringArray(_pending_actions)))


# ------------------------------------------------------------------ camera focus
func _focus_camera(npc: Node) -> void:
	_cam = null
	var p = Game.player
	if p == null or not is_instance_valid(p) or not ("camera" in p):
		return
	_cam = p.camera
	if _cam == null:
		return
	_cam_zoom = _cam.zoom
	_cam_pos = _cam.position
	var target_pos := _cam_pos
	if npc is Node2D:
		target_pos = _cam_pos + ((npc as Node2D).global_position - (p as Node2D).global_position) * 0.5
	var tw := _cam.create_tween().set_parallel(true)
	tw.tween_property(_cam, "zoom", _cam_zoom * CAMERA_ZOOM_BOOST, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(_cam, "position", target_pos, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _release_camera() -> void:
	if _cam == null or not is_instance_valid(_cam):
		return
	var tw := _cam.create_tween().set_parallel(true)
	tw.tween_property(_cam, "zoom", _cam_zoom, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_cam, "position", _cam_pos, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam = null


func _draw_shade() -> void:
	## Vertical gradient behind the box: transparent at the top, dark at the bottom.
	var s := _shade.size
	var clear := Color(0.03, 0.02, 0.05, 0.0)
	var dark := Color(0.03, 0.02, 0.05, 0.8)
	_shade.draw_polygon(
		PackedVector2Array([Vector2.ZERO, Vector2(s.x, 0), s, Vector2(0, s.y)]),
		PackedColorArray([clear, clear, dark, dark]))


func _voice_pitch() -> float:
	if SPEAKER_PITCH.has(_speaker):
		return SPEAKER_PITCH[_speaker]
	return 0.85 + float(absi(_speaker.hash()) % 40) / 100.0
