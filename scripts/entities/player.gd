extends CharacterBody2D
const FX = preload("res://scripts/fx.gd")
## Cyrus, the last knight of Camelot.

enum State { MOVE, ATTACK, DASH, HURT, DEAD }

const DASH_SPEED := 560.0
const DASH_TIME := 0.17
const DASH_COOLDOWN := 0.55
const HIT_FRAME := 3
const ATTACK_REACH := 46.0
const ATTACK_RADIUS := 50.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var camera: Camera2D = $Camera
@onready var interact_area: Area2D = $InteractArea
@onready var light: PointLight2D = $Light
@onready var dust: CPUParticles2D = $Dust

var state := State.MOVE
var facing := Vector2.DOWN
var attack_dir := Vector2.RIGHT
var combo := 0
var attack_queued := false
var hit_done := false
var invuln := 0.0
var dash_cd := 0.0
var dash_t := 0.0
var dash_dir := Vector2.ZERO
var ghost_t := 0.0
var hurt_t := 0.0
var knockback := Vector2.ZERO
var step_t := 0.0
var shake := 0.0
var target = null


func _ready() -> void:
	add_to_group("player")
	Game.player = self
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.play("idle")
	if sprite.material:
		sprite.material = sprite.material.duplicate()


func _exit_tree() -> void:
	if Game.player == self:
		Game.player = null


func face_towards(pos: Vector2) -> void:
	var d := pos - global_position
	if absf(d.x) > 4:
		sprite.flip_h = d.x < 0
	facing = d.normalized()


func is_dead() -> bool:
	return state == State.DEAD


func set_camera_limits(r: Rect2) -> void:
	camera.limit_left = int(r.position.x)
	camera.limit_top = int(r.position.y)
	camera.limit_right = int(r.end.x)
	camera.limit_bottom = int(r.end.y)
	camera.reset_smoothing()


func add_shake(amount: float) -> void:
	shake = maxf(shake, amount)


func _process(delta: float) -> void:
	if shake > 0.0:
		shake = maxf(0.0, shake - delta * 30.0)
		camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
	else:
		camera.offset = Vector2.ZERO


func _physics_process(delta: float) -> void:
	invuln -= delta
	dash_cd -= delta
	if state == State.DEAD:
		velocity = velocity.move_toward(Vector2.ZERO, 900 * delta)
		move_and_slide()
		return
	if Game.is_locked():
		velocity = Vector2.ZERO
		if state != State.ATTACK and sprite.animation != "idle":
			sprite.play("idle")
		dust.emitting = false
		return
	match state:
		State.MOVE:
			_state_move(delta)
		State.ATTACK:
			_state_attack(delta)
		State.DASH:
			_state_dash(delta)
		State.HURT:
			_state_hurt(delta)
	_update_target()
	# blinking while invulnerable after a hit
	if invuln > 0.0 and state != State.DASH:
		sprite.visible = int(invuln * 20) % 2 == 0
	else:
		sprite.visible = true


func _input_dir() -> Vector2:
	return Input.get_vector("move_left", "move_right", "move_up", "move_down")


func _state_move(delta: float) -> void:
	var dir := _input_dir()
	var spd := Game.move_speed()
	if dir != Vector2.ZERO:
		facing = dir.normalized()
		velocity = velocity.move_toward(dir * spd, spd * 12 * delta)
		if absf(dir.x) > 0.1:
			sprite.flip_h = dir.x < 0
		if sprite.animation != "run":
			sprite.play("run")
		step_t -= delta
		if step_t <= 0.0:
			step_t = 0.3
			Audio.sfx("step%d" % (randi() % 3), 1.0, -16.0, 0.12)
		dust.emitting = true
	else:
		velocity = velocity.move_toward(Vector2.ZERO, spd * 14 * delta)
		if sprite.animation != "idle":
			sprite.play("idle")
		dust.emitting = false
	velocity += knockback
	knockback = knockback.move_toward(Vector2.ZERO, 1800 * delta)
	move_and_slide()

	if Input.is_action_just_pressed("attack"):
		_start_attack(false)
	elif Input.is_action_just_pressed("dash") and dash_cd <= 0.0:
		_start_dash()
	elif Input.is_action_just_pressed("interact") and target:
		target.interact(self)
	elif Input.is_action_just_pressed("quick_heal"):
		Game.quick_heal()


func _unhandled_input(event: InputEvent) -> void:
	# mouse attacks aim towards the cursor
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Game.is_locked() or state == State.DEAD:
			return
		var to_mouse := get_global_mouse_position() - global_position
		if to_mouse.length() > 4:
			facing = to_mouse.normalized()
		if state == State.MOVE:
			_start_attack(true)
		elif state == State.ATTACK:
			attack_queued = true


func _start_attack(from_mouse: bool) -> void:
	state = State.ATTACK
	hit_done = false
	attack_queued = false
	dust.emitting = false
	var d := facing
	var anim := ""
	if absf(d.x) >= absf(d.y) * 0.8:
		anim = "attack_side"
		sprite.flip_h = d.x < 0
		attack_dir = Vector2(-1 if d.x < 0 else 1, 0)
	elif d.y > 0:
		anim = "attack_down"
		attack_dir = Vector2.DOWN
	else:
		anim = "attack_up"
		attack_dir = Vector2.UP
	combo = (combo % 2) + 1
	sprite.play("%s_%d" % [anim, combo])
	sprite.speed_scale = 1.0 + Game.get_stat("spd") / 200.0
	velocity = attack_dir * 120.0
	Audio.sfx("swing" if combo == 1 else "swing2", 1.0, -3.0)


func _state_attack(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, 700 * delta)
	velocity += knockback
	knockback = knockback.move_toward(Vector2.ZERO, 1800 * delta)
	move_and_slide()
	if Input.is_action_just_pressed("attack") and sprite.frame >= 2:
		attack_queued = true
	if Input.is_action_just_pressed("dash") and dash_cd <= 0.0 and hit_done:
		sprite.speed_scale = 1.0
		_start_dash()


func _on_frame_changed() -> void:
	if state == State.ATTACK and not hit_done and sprite.frame >= HIT_FRAME:
		hit_done = true
		_do_hit()


func _do_hit() -> void:
	var center := global_position + attack_dir * ATTACK_REACH + Vector2(0, -18)
	var hits := 0
	for n in get_tree().get_nodes_in_group("enemy"):
		var e = n
		if not is_instance_valid(e) or not e.has_method("take_hit") or e.is_dead():
			continue
		var ep: Vector2 = e.global_position + Vector2(0, -18)
		if ep.distance_to(center) <= ATTACK_RADIUS + e.hit_radius:
			var roll := Game.roll_damage()
			e.take_hit(roll.amount, roll.crit, (e.global_position - global_position).normalized())
			hits += 1
	for bn in get_tree().get_nodes_in_group("breakable"):
		var b = bn
		if is_instance_valid(b) and b.global_position.distance_to(center) <= ATTACK_RADIUS + 20:
			b.smash()
	if hits > 0:
		add_shake(5.0 + hits)
		FX.hitstop(self, 0.05, 0.08)


func _on_animation_finished() -> void:
	if state == State.ATTACK:
		sprite.speed_scale = 1.0
		if attack_queued:
			var dir := _input_dir()
			if dir != Vector2.ZERO:
				facing = dir.normalized()
			_start_attack(false)
		else:
			state = State.MOVE
			combo = 0 if combo == 2 else combo
			sprite.play("idle")


func _start_dash() -> void:
	state = State.DASH
	var dir := _input_dir()
	dash_dir = dir.normalized() if dir != Vector2.ZERO else facing
	dash_t = DASH_TIME
	dash_cd = DASH_COOLDOWN
	invuln = maxf(invuln, DASH_TIME + 0.08)
	ghost_t = 0.0
	sprite.play("run")
	Audio.sfx("dash", 1.0, -4.0)
	FX.once(self, FX.DUST_FRAMES, "default", global_position + Vector2(0, -6), 0.8, -1)


func _state_dash(delta: float) -> void:
	dash_t -= delta
	velocity = dash_dir * DASH_SPEED
	move_and_slide()
	ghost_t -= delta
	if ghost_t <= 0.0:
		ghost_t = 0.03
		FX.ghost(sprite)
	if dash_t <= 0.0:
		state = State.MOVE
		velocity = dash_dir * 200.0


func _state_hurt(delta: float) -> void:
	hurt_t -= delta
	velocity = knockback
	knockback = knockback.move_toward(Vector2.ZERO, 2000 * delta)
	move_and_slide()
	if hurt_t <= 0.0:
		state = State.MOVE


func take_hit(raw: int, from_pos: Vector2) -> void:
	if state == State.DEAD or invuln > 0.0:
		return
	var dmg := Game.take_damage(raw)
	FX.popup_text(self, global_position + Vector2(0, -60), str(dmg), Color("ff5d5d"), 24)
	Audio.sfx("hurt")
	add_shake(9.0)
	invuln = 0.75
	knockback = (global_position - from_pos).normalized() * 360.0
	_flash(Color(1, 0.3, 0.3))
	if Game.hp <= 0:
		_die()
		return
	if state != State.DASH:
		state = State.HURT
		hurt_t = 0.16
		sprite.speed_scale = 1.0


func _flash(c: Color) -> void:
	if sprite.material is ShaderMaterial:
		var m: ShaderMaterial = sprite.material
		m.set_shader_parameter("flash_color", c)
		m.set_shader_parameter("flash", 1.0)
		var tw := create_tween()
		tw.tween_method(func(v): m.set_shader_parameter("flash", v), 1.0, 0.0, 0.25)


func show_heal(amount: int) -> void:
	FX.popup_text(self, global_position + Vector2(0, -60), "+%d" % amount, Color("7dff8a"), 22)
	_flash(Color(0.5, 1, 0.5))


func _die() -> void:
	state = State.DEAD
	dust.emitting = false
	velocity = knockback
	Audio.sfx("game_over")
	Audio.stop_music(1.5)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color(1, 0.3, 0.3, 0.0), 0.8)
	FX.once(self, FX.DEAD_FRAMES, "default", global_position + Vector2(0, -20), 1.0, 5)
	await get_tree().create_timer(1.6).timeout
	# last words before the game-over screen (the Warlord gloats if he won)
	var hud = get_tree().get_first_node_in_group("hud")
	if hud:
		var boss_fight := false
		for e in get_tree().get_nodes_in_group("enemy"):
			if e.get("is_boss") and e.get("alerted") and not e.is_dead():
				boss_fight = true
		await hud.start_dialogue("cyrus_defeat_boss" if boss_fight else "cyrus_defeat", null)
	get_tree().call_group("hud", "show_game_over")


func _update_target() -> void:
	var best = null
	var best_d := INF
	for a in interact_area.get_overlapping_areas():
		var owner_node = a.get_parent()
		if owner_node and owner_node.has_method("interact"):
			if owner_node.has_method("can_interact") and not owner_node.can_interact():
				continue
			var d := global_position.distance_to(a.global_position)
			if d < best_d:
				best_d = d
				best = owner_node
	if best != target:
		if target and is_instance_valid(target) and target.has_method("set_highlight"):
			target.set_highlight(false)
		target = best
		if target and target.has_method("set_highlight"):
			target.set_highlight(true)
