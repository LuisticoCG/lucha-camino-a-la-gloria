extends Node
## Música y efectos de sonido (autoload "AudioManager").
## Presiona M en cualquier momento para silenciar o reactivar el audio.

const MUSIC := {
	"menu": preload("res://assets/audio/music/menu.wav"),
	"combat": preload("res://assets/audio/music/combat.wav"),
	"victory": preload("res://assets/audio/music/victory.wav"),
	"defeat": preload("res://assets/audio/music/defeat.wav"),
}

const SFX := {
	"hit": preload("res://assets/audio/sfx/hit.wav"),
	"heavy_hit": preload("res://assets/audio/sfx/heavy_hit.wav"),
	"swing": preload("res://assets/audio/sfx/swing.wav"),
	"bell": preload("res://assets/audio/sfx/bell.wav"),
	"count": preload("res://assets/audio/sfx/count.wav"),
	"cheer": preload("res://assets/audio/sfx/cheer.wav"),
	"boo": preload("res://assets/audio/sfx/boo.wav"),
	"finisher": preload("res://assets/audio/sfx/finisher.wav"),
	"crash": preload("res://assets/audio/sfx/crash.wav"),
	"click": preload("res://assets/audio/sfx/click.wav"),
	"rest": preload("res://assets/audio/sfx/rest.wav"),
}

const SFX_VOICES := 8
const MUSIC_VOLUME_DB := -10.0

var muted: bool = false

var _music: AudioStreamPlayer
var _current_music: String = ""
var _voices: Array[AudioStreamPlayer] = []
var _next_voice: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music = AudioStreamPlayer.new()
	_music.volume_db = MUSIC_VOLUME_DB
	add_child(_music)
	for i in SFX_VOICES:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		_voices.append(voice)
	# Todos los botones del juego hacen "clic" sin tener que conectarlos uno por uno.
	get_tree().node_added.connect(_on_node_added)


func play_music(track: String) -> void:
	if track == _current_music and _music.playing:
		return
	_current_music = track
	_music.stream = MUSIC[track]
	_music.play()


func stop_music() -> void:
	_current_music = ""
	_music.stop()


func play_sfx(sound: String, pitch_variation: float = 0.08, volume_db: float = 0.0) -> void:
	if not SFX.has(sound):
		return
	var voice := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % _voices.size()
	voice.stream = SFX[sound]
	voice.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	voice.volume_db = volume_db
	voice.play()


func toggle_mute() -> void:
	muted = not muted
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), muted)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		toggle_mute()


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		node.pressed.connect(play_sfx.bind("click", 0.0, -6.0))
