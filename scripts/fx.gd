extends RefCounted
## Small static helpers for juicy effects: damage numbers, one-shot sprite effects, ghosts.

const FONT_BOLD := "res://assets/fonts/PixelifySans-Bold.ttf"
const DEAD_FRAMES := "res://resources/frames/fx_dead.tres"
const EXPLOSION_FRAMES := "res://resources/frames/fx_explosion.tres"
const DUST_FRAMES := "res://resources/frames/fx_dust.tres"


static func world_root(from: Node) -> Node:
	var lvl := from.get_tree().current_scene
	if lvl and lvl.has_node("YSort"):
		return lvl.get_node("YSort")
	return lvl


static func popup_text(from: Node, pos: Vector2, text: String, color: Color, size := 22, rise := 46.0) -> void:
	var root := from.get_tree().current_scene
	if root == null:
		return
	var lbl := Label.new()
	lbl.text = text
	lbl.z_index = 100
	lbl.add_theme_font_override("font", load(FONT_BOLD))
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.1, 0.06, 0.08))
	lbl.add_theme_constant_override("outline_size", 6)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.size = Vector2(160, 30)
	lbl.position = pos - Vector2(80, 30) + Vector2(randf_range(-10, 10), 0)
	lbl.pivot_offset = Vector2(80, 15)
	lbl.scale = Vector2(0.4, 0.4)
	root.add_child(lbl)
	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "scale", Vector2(1.15, 1.15), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "position:y", lbl.position.y - rise, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(lbl, "modulate:a", 0.0, 0.25)
	tw.chain().tween_callback(lbl.queue_free)


static func once(from: Node, frames_path: String, anim: String, pos: Vector2, scale := 1.0, z := 5, offset := Vector2.ZERO) -> AnimatedSprite2D:
	var root := world_root(from)
	if root == null or not ResourceLoader.exists(frames_path):
		return null
	var s := AnimatedSprite2D.new()
	s.sprite_frames = load(frames_path)
	s.global_position = pos
	s.offset = offset
	s.scale = Vector2(scale, scale)
	s.z_index = z
	root.add_child(s)
	s.global_position = pos
	s.play(anim)
	s.animation_finished.connect(s.queue_free)
	return s


static func ghost(sprite: AnimatedSprite2D, color := Color(0.5, 0.8, 1.0, 0.55)) -> void:
	## afterimage for dashes
	var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if tex == null:
		return
	var g := Sprite2D.new()
	g.texture = tex
	g.flip_h = sprite.flip_h
	g.offset = sprite.offset
	g.modulate = color
	g.z_index = -1
	var root := world_root(sprite)
	if root == null:
		return
	root.add_child(g)
	g.global_position = sprite.global_position
	g.global_scale = sprite.global_scale
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, 0.3)
	tw.tween_callback(g.queue_free)


static func hitstop(from: Node, duration := 0.06, scale := 0.05) -> void:
	Engine.time_scale = scale
	await from.get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0


static func sparks(from: Node, pos: Vector2, color := Color(1, 0.95, 0.7), amount := 10) -> void:
	var root := world_root(from)
	if root == null:
		return
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = amount
	p.lifetime = 0.35
	p.explosiveness = 1.0
	p.spread = 180.0
	p.initial_velocity_min = 90.0
	p.initial_velocity_max = 220.0
	p.gravity = Vector2(0, 300)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	p.color = color
	p.z_index = 20
	root.add_child(p)
	p.global_position = pos
	p.emitting = true
	p.finished.connect(p.queue_free)
