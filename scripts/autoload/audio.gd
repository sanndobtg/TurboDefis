extends Node
## Lecture des effets sonores et de la musique (singleton « Audio »).
## Les sons sont générés par tools/generate_audio.py.

const SFX_NAMES := [
	"ui_hover", "ui_click", "ui_back", "join", "tick", "countdown", "go", "whistle",
	"challenge_intro", "success", "fail", "eliminated", "victory", "jump", "land",
	"dash", "bump", "steal", "coin", "respawn", "explosion", "impact", "wave",
	"warning", "lava", "fuse", "pad", "wrong",
]

## Réglage fin du volume (en dB) de chaque effet.
const VOLUMES := {
	"ui_hover": -16.0, "ui_click": -8.0, "ui_back": -8.0, "join": -4.0, "tick": -6.0,
	"countdown": -4.0, "go": -3.0, "whistle": -7.0, "challenge_intro": -5.0,
	"success": -7.0, "fail": -7.0, "eliminated": -3.0, "victory": -2.0, "jump": -14.0,
	"land": -16.0, "dash": -12.0, "bump": -8.0, "steal": -7.0, "coin": -6.0,
	"respawn": -12.0, "explosion": -2.0, "impact": -4.0, "wave": -9.0, "warning": -12.0,
	"lava": -9.0, "fuse": -14.0, "pad": -6.0, "wrong": -9.0,
}

const POOL_SIZE := 24
const MUSIC_DIR := "res://assets/audio/%s.wav"

var _streams: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var _music_name := ""
var _last_play_ms: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus("Music")
	_ensure_bus("SFX")
	for sfx_name in SFX_NAMES:
		var path: String = MUSIC_DIR % sfx_name
		if ResourceLoader.exists(path):
			_streams[sfx_name] = load(path)
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_pool.append(player)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	_music.finished.connect(_on_music_finished)
	Settings.changed.connect(apply_volumes)
	apply_volumes()


func apply_volumes() -> void:
	var music_bus := AudioServer.get_bus_index("Music")
	var sfx_bus := AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(music_bus, linear_to_db(maxf(Settings.music_volume, 0.0001)))
	AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(maxf(Settings.sfx_volume, 0.0001)))
	AudioServer.set_bus_mute(0, Settings.muted)


## Joue un effet. Les appels trop rapprochés du même son sont ignorés.
func play(sfx_name: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not _streams.has(sfx_name):
		return
	var now := Time.get_ticks_msec()
	var last: int = int(_last_play_ms.get(sfx_name, -1000))
	if now - last < 40:
		return
	_last_play_ms[sfx_name] = now
	var player := _pool[_next]
	_next = (_next + 1) % POOL_SIZE
	player.stream = _streams[sfx_name]
	player.volume_db = volume_db + float(VOLUMES.get(sfx_name, 0.0))
	player.pitch_scale = pitch
	player.play()


## Variante avec une légère variation de hauteur (évite l'effet « robot »).
func play_varied(sfx_name: String, volume_db: float = 0.0, spread: float = 0.08) -> void:
	play(sfx_name, volume_db, randf_range(1.0 - spread, 1.0 + spread))


func play_music(music_name: String) -> void:
	if _music_name == music_name and _music.playing:
		return
	var path: String = MUSIC_DIR % music_name
	if not ResourceLoader.exists(path):
		return
	_music_name = music_name
	_music.stream = load(path)
	_music.play()


func stop_music() -> void:
	_music_name = ""
	_music.stop()


func _on_music_finished() -> void:
	if _music_name != "":
		_music.play()


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, "Master")
