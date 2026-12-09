extends Node
## Music (with crossfade), ambient loops and pooled sound effects.

const MUSIC := {
	"menu": "res://assets/audio/music/menu_theme.ogg",
	"village": "res://assets/audio/music/village_theme.ogg",
	"kingdom": "res://assets/audio/music/kingdom_theme.ogg",
	"battle": "res://assets/audio/music/battle_theme.ogg",
	"castle": "res://assets/audio/music/castle_theme.ogg",
	"tavern": "res://assets/audio/music/tavern_theme.ogg",
	"shop": "res://assets/audio/music/shop_theme.ogg",
	"chapel": "res://assets/audio/music/chapel_theme.ogg",
}
const AMBIENT := {
	"birds": "res://assets/audio/sfx/ambient_birds.ogg",
	"dungeon": "res://assets/audio/sfx/ambient_dungeon.ogg",
	"fire": "res://assets/audio/sfx/ambient_fire.ogg",
}

var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _active: AudioStreamPlayer
var _ambient: AudioStreamPlayer
var _current_music := ""
var _current_ambient := ""
var _pool: Array[AudioStreamPlayer] = []
var _cache := {}
var _last_play := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus("Music")
	_ensure_bus("SFX")
	_music_a = _make_player("Music")
	_music_b = _make_player("Music")
	_ambient = _make_player("SFX")
	_active = _music_a
	for i in 16:
		_pool.append(_make_player("SFX"))


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) == -1:
		AudioServer.add_bus()
		var idx := AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, "Master")


func _make_player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


func set_bus_volume(bus_name: String, linear: float) -> void:
	_ensure_bus(bus_name)
	var idx := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(linear, 0.0001)))
	AudioServer.set_bus_mute(idx, linear <= 0.001)


func _load(path: String) -> AudioStream:
	if _cache.has(path):
		return _cache[path]
	if not ResourceLoader.exists(path):
		return null
	var s: AudioStream = load(path)
	_cache[path] = s
	return s


func play_music(key: String, fade := 1.2) -> void:
	if key == _current_music:
		return
	_current_music = key
	var stream: AudioStream = null
	if key != "" and MUSIC.has(key):
		stream = _load(MUSIC[key])
		if stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = true
	var old := _active
	var nxt := _music_b if _active == _music_a else _music_a
	_active = nxt
	if old.playing:
		var tw := create_tween()
		tw.tween_property(old, "volume_db", -40.0, fade)
		tw.tween_callback(old.stop)
	if stream:
		nxt.stream = stream
		nxt.volume_db = -40.0
		nxt.play()
		var tw2 := create_tween()
		tw2.tween_property(nxt, "volume_db", -4.0, fade)


func stop_music(fade := 1.0) -> void:
	play_music("", fade)


func play_ambient(key: String) -> void:
	if key == _current_ambient:
		return
	_current_ambient = key
	if key == "" or not AMBIENT.has(key):
		_ambient.stop()
		return
	var s := _load(AMBIENT[key])
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	_ambient.stream = s
	_ambient.volume_db = -14.0
	_ambient.play()


func sfx(name: String, pitch := 1.0, volume_db := 0.0, pitch_random := 0.06) -> void:
	# prevent the same sound stacking in a single frame
	var now := Time.get_ticks_msec()
	if _last_play.get(name, -1000) > now - 30:
		return
	_last_play[name] = now
	var stream := _load("res://assets/audio/sfx/%s.ogg" % name)
	if stream == null:
		return
	var p: AudioStreamPlayer = null
	for q in _pool:
		if not q.playing:
			p = q
			break
	if p == null:
		p = _pool[0]
	p.stream = stream
	p.pitch_scale = pitch * randf_range(1.0 - pitch_random, 1.0 + pitch_random)
	p.volume_db = volume_db
	p.play()
