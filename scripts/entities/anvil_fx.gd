extends Node2D
## Sparks + clang when the smith's hammer hits the anvil.

@export var smith_path: NodePath
## Animation frame of the smith's idle loop on which the hammer lands.
@export var hit_frame := 2
## Play the clang every N hits (the sparks fly on every hit).
@export var sound_every := 2

@onready var _sparks: CPUParticles2D = $Sparks
@onready var _clang: AudioStreamPlayer2D = $Clang

var _sprite: AnimatedSprite2D
var _hits := 0


func _ready() -> void:
	var smith := get_node_or_null(smith_path)
	if smith:
		_sprite = smith.get_node_or_null("Sprite")
	if _sprite:
		_sprite.frame_changed.connect(_on_frame)


func _on_frame() -> void:
	if _sprite.frame != hit_frame or _sprite.animation != "idle":
		return
	_hits += 1
	_sparks.restart()
	_sparks.emitting = true
	if _hits % sound_every == 0 and not Game.is_locked():
		_clang.pitch_scale = randf_range(0.94, 1.06)
		_clang.play()
