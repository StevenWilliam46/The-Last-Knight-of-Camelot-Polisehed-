@tool
extends AnimatedSprite2D
## Looping environment animation (trees swaying, bushes, foam, fire, flags...)
## Starts on a random frame with slightly random speed so props don't move in sync.

@export var autostart_anim := "default"
@export var speed_variance := 0.15


func _ready() -> void:
	if sprite_frames == null or not sprite_frames.has_animation(autostart_anim):
		return
	play(autostart_anim)
	if Engine.is_editor_hint():
		return
	frame = randi() % maxi(1, sprite_frames.get_frame_count(autostart_anim))
	speed_scale = randf_range(1.0 - speed_variance, 1.0 + speed_variance)
