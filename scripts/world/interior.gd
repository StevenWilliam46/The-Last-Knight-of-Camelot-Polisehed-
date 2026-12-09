extends "res://scripts/world/level.gd"
## Indoor rooms (throne room, tavern, shops, chapel).
## Same as a world level, but the camera is centred when the room is smaller than the screen.


func _ready() -> void:
	super._ready()
	_fit_camera()


func _fit_camera() -> void:
	if player == null:
		return
	var cam: Camera2D = player.get_node("Camera")
	var room := Vector2(map_size) * 64.0
	var view := get_viewport_rect().size / cam.zoom
	var pad := Vector2(maxf(0.0, (view.x - room.x) * 0.5), maxf(0.0, (view.y - room.y) * 0.5)) + Vector2(0, 48)
	cam.limit_left = int(-pad.x)
	cam.limit_right = int(room.x + pad.x)
	cam.limit_top = int(-pad.y)
	cam.limit_bottom = int(room.y + pad.y)
	cam.reset_smoothing()
