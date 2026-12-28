extends Node
## All sound: 8 shared effect voices + one music voice. Everything is original (tools/make_audio.py).
const NAMES := ["pop","notice","alarm","gong","jump","big_jump","land","coin","stomp","hurt","ko","power","chest","heart","checkpoint","angklung","ready","splash","roar","slam","boss_hurt","boing","click","win","lose","chicken","monkey","goose","cat","bat","crab","fire","rattle","burst","fanfare","shoo","tide","bubble","geyser"]
const QUIET := {"notice": -8.0, "alarm": -6.0, "gong": -3.0, "land": -12.0, "coin": -7.0, "jump": -9.0, "click": -8.0, "chicken": -12.0, "monkey": -10.0, "goose": -12.0, "cat": -10.0, "bat": -13.0, "crab": -9.0, "fire": -9.0, "shoo": -9.0, "tide": -6.0, "bubble": -9.0, "geyser": -7.0, "ready": -12.0, "rattle": -7.0, "burst": -3.0, "fanfare": -4.0}
var streams := {}
var voices: Array[AudioStreamPlayer] = []
var next := 0
var music: AudioStreamPlayer
var tune := ""
var air: AudioStreamPlayer                     # sea or volcano behind the music

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in ["Music", "SFX"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for n in NAMES: streams[n] = load("res://assets/audio/%s.wav" % n)
	for i in 8:
		var v := AudioStreamPlayer.new()
		v.bus = "SFX"; add_child(v); voices.append(v)
	music = AudioStreamPlayer.new()
	music.bus = "Music"; add_child(music)
	air = AudioStreamPlayer.new(); air.bus = "SFX"; add_child(air)
	apply()

func apply() -> void:
	for pair in [["Music", Save.data.settings.music], ["SFX", Save.data.settings.sfx]]:
		var i := AudioServer.get_bus_index(pair[0])
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, pair[1])))
		AudioServer.set_bus_mute(i, pair[1] < 0.01)

func play(sound: String, pitch := 1.0) -> void:
	if leaving: return
	var v := voices[next]
	next = (next + 1) % voices.size()
	v.stream = streams[sound]; v.pitch_scale = pitch; v.volume_db = QUIET.get(sound, -5.0)
	v.play()

func duck(on: bool) -> void: if is_instance_valid(music): create_tween().tween_property(music, "volume_db", -20.0 if on else -8.0, 0.3)      # quieter music behind a big moment
func song(id: String) -> void:
	if leaving: return
	if tune == id: return
	tune = id
	music.stop()
	if id == "": return
	var s: AudioStreamOggVorbis = load("res://assets/audio/music_%s.ogg" % id)
	s.loop = true
	music.stream = s; music.volume_db = -8.0
	music.play()

func ambience(id: String) -> void:                       # "" = none
	if leaving: return
	air.stop(); air.stream = null
	if id == "": return
	var s: AudioStreamWAV = load("res://assets/audio/amb_%s.wav" % id); s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate)
	air.stream = s; air.volume_db = -17.0; air.pitch_scale = 1.0; air.play()

var leaving := false
func silence() -> void:
	leaving = true
	tune = ""; music.stop(); music.stream = null; air.stop(); air.stream = null
	for v in voices: v.stop(); v.stream = null
