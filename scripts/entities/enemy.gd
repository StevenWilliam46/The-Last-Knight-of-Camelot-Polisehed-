extends CharacterBody2D
const FX = preload("res://scripts/fx.gd")
## Goblin enemy AI (melee torch goblins, ranged dynamite goblins and the Warlord boss).
## Enemies are hand-placed in the dungeon (no waves). Killed enemies stay dead (saved).

enum State { IDLE, CHASE, ATTACK, HURT, DEAD, RETURN }

@export var enemy_id := ""
@export var display_name := "Goblin"
@export var max_hp := 40
@export var damage := 8
@export var move_speed := 95.0
@export var detect_range := 280.0
@export var attack_range := 60.0
@export var attack_cooldown := 1.2
@export var xp_reward := 12
@export var gold_min := 3
@export var gold_max := 9
@export var meat_chance := 0.25
@export var ranged := false
@export var keep_distance := 190.0
@export var is_boss := false
@export var leash_range := 650.0
@export var hit_radius := 18.0
@export var drop_item := ""
@export_range(0.0, 1.0) var drop_chance := 0.0

const DYNAMITE := preload("res://scenes/entities/dynamite.tscn")
const PICKUP := preload("res://scenes/entities/pickup.tscn")

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var bar: ProgressBar = $HealthBar

var state := State.IDLE
var hp := 0
var home := Vector2.ZERO
var wander_target := Vector2.ZERO
var wander_t := 0.0
var cooldown := 0.0
var knockback := Vector2.ZERO
var hurt_t := 0.0
var attack_hit_done := false
var attack_dir := Vector2.RIGHT
var enraged := false
var alerted := false
var bar_t := 0.0
var _intro_playing := false   # boss is talking before the fight


func _ready() -> void:
	if enemy_id != "" and Game.killed.has(enemy_id):
		queue_free()
		return
	add_to_group("enemy")
	hp = max_hp
	home = global_position
	wander_target = home
	wander_t = randf_range(0.5, 2.5)
	if sprite.material:
		sprite.material = sprite.material.duplicate()
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play("idle")
	sprite.frame = randi() % maxi(1, sprite.sprite_frames.get_frame_count("idle"))
	bar.max_value = max_hp
	bar.value = hp
	bar.visible = false
	if has_node("Light"):
		var lvl = owner if owner else get_tree().current_scene
		$Light.enabled = lvl != null and lvl.get("dark") == true


func is_dead() -> bool:
	return state == State.DEAD


func _player():
	return Game.player if is_instance_valid(Game.player) else null


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	cooldown -= delta
	if bar_t > 0.0:
		bar_t -= delta
		if bar_t <= 0.0 and not is_boss:
			bar.visible = false
	var p = _player()
	var to_p := Vector2.ZERO
	var dist := INF
	if p and not p.is_dead():
		to_p = p.global_position - global_position
		dist = to_p.length()
	if Game.is_locked() or _intro_playing:
		velocity = Vector2.ZERO
		_anim("idle")
		if _intro_playing and p:
			_face(to_p.x)
		return

	match state:
		State.IDLE:
			_wander(delta)
			if dist < detect_range:
				_alert()
		State.RETURN:
			var to_home := home - global_position
			if to_home.length() < 12:
				state = State.IDLE
			else:
				_move_dir(to_home.normalized(), move_speed)
			if dist < detect_range * 0.7:
				state = State.CHASE
		State.CHASE:
			if dist == INF or global_position.distance_to(home) > leash_range:
				state = State.RETURN
			elif ranged:
				_ranged_logic(to_p, dist)
			else:
				if dist <= attack_range and cooldown <= 0.0:
					_start_attack(to_p)
				elif dist > attack_range * 0.8:
					_move_dir(to_p.normalized(), move_speed)
				else:
					velocity = velocity.move_toward(Vector2.ZERO, 900 * delta)
					_anim("idle")
					_face(to_p.x)
		State.ATTACK:
			velocity = velocity.move_toward(Vector2.ZERO, 900 * delta)
		State.HURT:
			hurt_t -= delta
			velocity = knockback
			if hurt_t <= 0.0:
				state = State.CHASE
	velocity += knockback * (1.0 if state != State.HURT else 0.0)
	knockback = knockback.move_toward(Vector2.ZERO, 1500 * delta)
	move_and_slide()


func _alert() -> void:
	if not alerted:
		alerted = true
		Audio.sfx("goblin", 1.15 if not is_boss else 0.7, -6.0)
		FX.popup_text(self, global_position + Vector2(0, -70 * scale.y), "!", Color("ffd65c"), 28, 20)
		if is_boss:
			bar.visible = false
			_boss_intro()
			return
	if not _intro_playing:
		state = State.CHASE


func _boss_intro() -> void:
	## The Warlord stops, the camera turns to him and he speaks before the fight starts.
	_intro_playing = true
	velocity = Vector2.ZERO
	Audio.sfx("boss_roar")
	if Game.player:
		Game.player.add_shake(8.0)
	Game.lock_ui()
	await get_tree().create_timer(0.7).timeout
	Game.unlock_ui()
	var id := "warlord_rematch" if Game.has_flag("warlord_met") else "warlord_intro"
	Game.set_flag("warlord_met")
	var hud = get_tree().get_first_node_in_group("hud")
	if hud and is_inside_tree():
		await hud.start_dialogue(id, self)
	if not is_inside_tree() or state == State.DEAD:
		return
	Audio.sfx("boss_roar", 0.9)
	FX.popup_text(self, global_position + Vector2(0, -110), "FIGHT!", Color("ff6b5c"), 34, 30)
	if Game.player:
		Game.player.add_shake(12.0)
	Game.boss_bar.emit(true, display_name, hp, max_hp)
	_intro_playing = false
	cooldown = 0.6
	state = State.CHASE


func _wander(delta: float) -> void:
	wander_t -= delta
	if wander_t <= 0.0:
		wander_t = randf_range(1.5, 3.5)
		wander_target = home + Vector2(randf_range(-70, 70), randf_range(-50, 50))
	var to_t := wander_target - global_position
	if to_t.length() > 8:
		_move_dir(to_t.normalized(), move_speed * 0.4)
	else:
		velocity = Vector2.ZERO
		_anim("idle")


func _move_dir(dir: Vector2, spd: float) -> void:
	velocity = dir * spd * (1.35 if enraged else 1.0)
	_anim("run")
	_face(dir.x)


func _face(x: float) -> void:
	if absf(x) > 2:
		sprite.flip_h = x < 0


func _anim(name: String) -> void:
	if sprite.animation != name and sprite.sprite_frames.has_animation(name):
		sprite.play(name)


func _ranged_logic(to_p: Vector2, dist: float) -> void:
	_face(to_p.x)
	if dist < keep_distance * 0.6:
		_move_dir(-to_p.normalized(), move_speed)
	elif dist > detect_range * 0.95:
		_move_dir(to_p.normalized(), move_speed)
	elif cooldown <= 0.0:
		state = State.ATTACK
		attack_hit_done = false
		velocity = Vector2.ZERO
		sprite.play("throw")
	else:
		velocity = Vector2.ZERO
		_anim("idle")


func _start_attack(to_p: Vector2) -> void:
	state = State.ATTACK
	attack_hit_done = false
	velocity = Vector2.ZERO
	var anim := "attack_side"
	if absf(to_p.y) > absf(to_p.x) * 1.2:
		anim = "attack_down" if to_p.y > 0 else "attack_up"
		attack_dir = Vector2(0, signf(to_p.y))
	else:
		attack_dir = Vector2(signf(to_p.x), 0)
		_face(to_p.x)
	sprite.play(anim)
	sprite.speed_scale = 1.25 if enraged else 1.0
	# telegraph: quick warm flash before the swing lands
	_flash(Color(1, 0.55, 0.2), 0.5, 0.3)


func _on_frame_changed() -> void:
	if state != State.ATTACK or attack_hit_done:
		return
	var p = _player()
	if ranged:
		if sprite.frame >= 4:
			attack_hit_done = true
			if p:
				var d = DYNAMITE.instantiate()
				var target_pos: Vector2 = p.global_position + p.velocity * 0.45
				FX.world_root(self).add_child(d)
				d.launch(global_position + Vector2(0, -30), target_pos, damage)
				Audio.sfx("throw", 1.0, -4.0)
	elif sprite.frame >= 3:
		attack_hit_done = true
		Audio.sfx("swing", 0.8 if is_boss else 1.1, -6.0)
		if p:
			var reach := attack_range + 14.0
			var center := global_position + attack_dir * (attack_range * 0.45)
			if p.global_position.distance_to(center) <= reach * 0.85 or p.global_position.distance_to(global_position) <= reach:
				p.take_hit(damage, global_position)


func _on_animation_finished() -> void:
	if state == State.ATTACK:
		state = State.CHASE
		sprite.speed_scale = 1.0
		cooldown = attack_cooldown * (0.65 if enraged else 1.0) * randf_range(0.85, 1.2)
		_anim("idle")


func take_hit(amount: int, crit: bool, dir: Vector2) -> void:
	if state == State.DEAD:
		return
	hp -= amount
	bar.value = hp
	if not is_boss:
		bar.visible = true
		bar_t = 3.0
	else:
		Game.boss_bar.emit(true, display_name, maxi(hp, 0), max_hp)
	FX.popup_text(self, global_position + Vector2(0, -60 * scale.y), str(amount) + ("!" if crit else ""),
		Color("ffd65c") if crit else Color.WHITE, 30 if crit else 22)
	FX.sparks(self, global_position + Vector2(0, -25 * scale.y) - dir * 6, Color("fff2b0") if not crit else Color("ffb43c"), 14 if crit else 8)
	Audio.sfx("hit", 0.9 if crit else 1.0)
	_flash(Color.WHITE, 1.0, 0.18)
	if not alerted:
		_alert()
	if hp <= 0:
		_die(dir)
		return
	knockback = dir * (120.0 if is_boss else 300.0)
	if not is_boss or randf() < 0.25:
		if state != State.ATTACK or not is_boss:
			state = State.HURT
			hurt_t = 0.14
			sprite.speed_scale = 1.0
	if is_boss and not enraged and hp * 2 <= max_hp:
		_enrage()


func _enrage() -> void:
	enraged = true
	Audio.sfx("boss_roar", 1.1)
	FX.popup_text(self, global_position + Vector2(0, -110), "ENRAGED!", Color("ff5d5d"), 30, 30)
	sprite.self_modulate = Color(1.15, 0.85, 0.85)
	if Game.player:
		Game.player.add_shake(12.0)


func _flash(c: Color, strength := 1.0, time := 0.2) -> void:
	if sprite.material is ShaderMaterial:
		var m: ShaderMaterial = sprite.material
		m.set_shader_parameter("flash_color", c)
		var tw := create_tween()
		tw.tween_method(func(v): m.set_shader_parameter("flash", v), strength, 0.0, time)


func _die(dir: Vector2) -> void:
	state = State.DEAD
	remove_from_group("enemy")
	collision_layer = 0
	collision_mask = 0
	bar.visible = false
	if enemy_id != "":
		Game.killed[enemy_id] = true
	if is_boss:
		await _boss_defeat(dir)
		return
	Audio.sfx("enemy_die", 1.0)
	Game.add_xp(xp_reward)
	FX.popup_text(self, global_position + Vector2(0, -40), "+%d XP" % xp_reward, Color("9fd4ff"), 18, 60)
	_drop_loot()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "position", position + dir * 30.0, 0.25).set_ease(Tween.EASE_OUT)
	tw.tween_property(sprite, "modulate:a", 0.0, 0.35)
	FX.once(self, FX.DEAD_FRAMES, "default", global_position + Vector2(0, -24), 1.0 * scale.x, 4)
	await tw.finished
	queue_free()


func _drop_loot() -> void:
	var root := FX.world_root(self)
	var coins := randi_range(gold_min, gold_max)
	var piles := clampi(int(coins / 6.0) + 1, 1, 6)
	for i in piles:
		var g = PICKUP.instantiate()
		g.kind = "gold"
		g.amount = maxi(1, int(float(coins) / piles))
		root.add_child(g)
		g.global_position = global_position
		g.pop(Vector2(randf_range(-50, 50), randf_range(-30, 30)))
	if randf() < meat_chance:
		var m = PICKUP.instantiate()
		m.kind = "meat"
		root.add_child(m)
		m.global_position = global_position
		m.pop(Vector2(randf_range(-40, 40), randf_range(-30, 30)))
	if drop_item != "" and randf() < drop_chance:
		var it = PICKUP.instantiate()
		it.kind = "item"
		it.item_id = drop_item
		root.add_child(it)
		it.global_position = global_position
		it.pop(Vector2(0, 30))


func _boss_defeat(dir: Vector2) -> void:
	## Slow-motion final blow, the Warlord's last words, then the explosion, loot and the broken seal.
	Game.boss_bar.emit(false, display_name, 0, max_hp)
	Game.set_flag("boss_defeated")
	Game.lock_ui()
	Audio.sfx("boss_roar", 0.75)
	_flash(Color.WHITE, 1.0, 0.6)
	if Game.player:
		Game.player.add_shake(16.0)
	Engine.time_scale = 0.25
	await get_tree().create_timer(0.9, true, false, true).timeout
	Engine.time_scale = 1.0
	# staggering: knocked back, slowed animation, darkened
	var stagger := create_tween().set_parallel(true)
	stagger.tween_property(self, "position", position + dir * 26.0, 0.3).set_ease(Tween.EASE_OUT)
	stagger.tween_property(sprite, "self_modulate", Color(0.62, 0.48, 0.55), 0.4)
	stagger.tween_property(sprite, "rotation", 0.2 * (1.0 if sprite.flip_h else -1.0), 0.35).set_trans(Tween.TRANS_BACK)
	stagger.tween_property(sprite, "position:y", 6.0, 0.35)
	sprite.play("idle")
	sprite.speed_scale = 0.35
	await get_tree().create_timer(0.5).timeout
	Game.unlock_ui()
	var hud = get_tree().get_first_node_in_group("hud")
	if hud:
		await hud.start_dialogue("warlord_defeat", self)
	# the end
	Audio.sfx("explosion", 0.8)
	Audio.sfx("enemy_die", 0.7)
	if Game.player:
		Game.player.add_shake(18.0)
	FX.once(self, FX.EXPLOSION_FRAMES, "default", global_position + Vector2(0, -40), 1.4, 10)
	FX.once(self, FX.DEAD_FRAMES, "default", global_position + Vector2(0, -24), 1.0 * scale.x, 4)
	Game.add_xp(xp_reward)
	FX.popup_text(self, global_position + Vector2(0, -40), "+%d XP" % xp_reward, Color("9fd4ff"), 18, 60)
	_drop_loot()
	Game.set_quest_stage(3)
	get_tree().call_group("royal_chest", "on_unlocked")
	Audio.sfx("quest_complete")
	var tw := create_tween()
	tw.tween_property(sprite, "modulate:a", 0.0, 0.5)
	await tw.finished
	queue_free()
