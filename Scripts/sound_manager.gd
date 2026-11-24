extends Node
class_name SoundManager

const AUDIO_BUS_SETUP = preload("res://Scripts/audio_bus_setup.gd")

## Sound Manager - procedural sound effects and jingles; the music is made by AncientMusic

var audio_player: AudioStreamPlayer
var music_player: AudioStreamPlayer
var current_music_world: int = 0
var boss_music_active: bool = false
var _sfx_cache: Dictionary = {}
var _music_cache: Dictionary = {}

# Soft ancient-Greece themes (lyre, flute, drone, see AncientMusic) are quiet enough to stay on; the Options slider still sets the volume.
const MUSIC_ENABLED := true
const SFX_SAMPLE_RATE := 22050
func _ready():
	audio_player = AudioStreamPlayer.new()
	audio_player.name = "AudioPlayer"
	audio_player.bus = "SFX"
	AUDIO_BUS_SETUP.ensure_buses()
	add_child(audio_player)
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.bus = "Music"
	add_child(music_player)

func play_shoot():
	"""Petrify gaze: mythic breath rising into a shimmering hum (TASK-9.3)"""
	_play_sfx("gaze")

func play_petrify():
	"""Enemy petrified / freeze sound (high tone blip)"""
	var stream = generate_tone(600, 900, 0.15, "square")
	play_stream(stream)

func play_push():
	"""Push / slide sound (low thud)"""
	var stream = generate_tone(180, 120, 0.1, "triangle")
	play_stream(stream)

func play_squash():
	"""Enemy crushed by a heavy sliding block: deep thud, stone crack and rumble (TASK-9.3)"""
	_play_sfx("crush")

func play_shatter():
	"""Stone statue shattered: marble clinks over crumbling grit (TASK-9.3)"""
	_play_sfx("marble")

func play_bridge():
	"""Statue sinks in water: splash with bubbles (TASK-9.3)"""
	_play_sfx("splash")

func play_collect():
	"""Soul urn collected sound (arpeggio chime)"""
	var stream = generate_arpeggio([523, 659, 784, 1046], 0.04, "square")
	play_stream(stream)

func play_death():
	"""Player death sound (falling sadness pitch)"""
	var stream = generate_tone(400, 100, 0.5, "sawtooth")
	play_stream(stream)

func play_hammer():
	"""Hammer head finishing its swing: heavy stone knock (TASK-10.2)"""
	_play_sfx("hammer")

func play_victory(final: bool = false):
	"""Level-clear fanfare; the longer one when the campaign is won (TASK-9.2)"""
	_play_sfx("final_fanfare" if final else "level_fanfare")

func play_game_over():
	"""Game over jingle: slow descending minor line (TASK-9.2)"""
	_play_sfx("game_over")

func play_boss_music() -> void:
	"""Switch to the intense boss loop; no-op while it already plays (TASK-9.2)"""
	if not MUSIC_ENABLED or music_player == null:
		return
	if boss_music_active and music_player.playing:
		return
	boss_music_active = true
	current_music_world = 0
	music_player.stream = _cached_music("boss")
	music_player.play()

func end_boss_music(world: int) -> void:
	"""Boss beaten: hand the music back to the world theme."""
	if not boss_music_active:
		return
	boss_music_active = false
	play_world_music(world, true)

func play_stream(stream: AudioStreamWAV):
	if stream and audio_player:
		audio_player.stream = stream
		audio_player.play()

func play_world_music(world: int, force_restart: bool = false) -> void:
	"""Start or keep the original procedural ambient theme for selected world."""
	if not MUSIC_ENABLED:
		return
	var normalized_world := clampi(world, 1, 4)
	if current_music_world == normalized_world and music_player.playing and not force_restart:
		return
	boss_music_active = false   # a world theme always replaces the boss loop
	current_music_world = normalized_world
	var stream := _cached_music("world_%d" % normalized_world)
	if not stream:
		return
	music_player.stream = stream
	music_player.play()

func stop_world_music() -> void:
	if music_player:
		music_player.stop()
	current_music_world = 0
	boss_music_active = false

func is_world_music_playing(world: int) -> bool:
	return music_player != null and music_player.playing and current_music_world == clampi(world, 1, 4)

func generate_world_music(world: int) -> AudioStreamWAV:
	"""The soft ancient-Greece theme of this world (lyre, flute, drone): see AncientMusic."""
	return AncientMusic.render_world(world)

func _wave_sample(time: float, frequency: float, waveform: String) -> float:
	return _shape(fposmod(time * frequency, 1.0), waveform)

func _shape(phase: float, waveform: String) -> float:
	match waveform:
		"square": return 1.0 if phase < 0.5 else -1.0
		"triangle": return 1.0 - 4.0 * absf(phase - 0.5)
		"sawtooth": return phase * 2.0 - 1.0
		_: return sin(phase * TAU)

# --- TASK-9.2 / 9.3: layered procedural SFX, jingles and boss theme (16-bit, mixed from float buffers) ---

const SFX_NAMES := ["gaze", "crush", "marble", "splash", "hammer", "level_fanfare", "final_fanfare", "game_over", "boss_theme"]

func _play_sfx(sfx_name: String) -> void:
	play_stream(_cached(sfx_name))

func _cached_music(key: String) -> AudioStreamWAV:
	"""A theme takes a moment to render, so each is built once and kept."""
	if not _music_cache.has(key):
		_music_cache[key] = AncientMusic.render_boss() if key == "boss" else generate_world_music(int(key.trim_prefix("world_")))
	return _music_cache[key]

func _cached(sfx_name: String) -> AudioStreamWAV:
	if not _sfx_cache.has(sfx_name):
		_sfx_cache[sfx_name] = generate_sfx(sfx_name)
	return _sfx_cache[sfx_name]

func generate_sfx(sfx_name: String) -> AudioStreamWAV:
	"""Build one named effect, jingle or loop. Deterministic: noise uses a fixed seed."""
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(sfx_name)
	var buf: PackedFloat32Array
	match sfx_name:
		"gaze":
			buf = _new_buffer(0.32)
			_add_noise(buf, rng, 0.0, 0.2, 0.35, 0.25, 1.5)       # breath
			_add_tone(buf, 0.0, 0.3, 260.0, 880.0, "sine", 0.4, 1.2)  # rising hum
			_add_tone(buf, 0.04, 0.26, 523.0, 1318.0, "triangle", 0.18, 1.6)  # shimmer
		"crush":
			buf = _new_buffer(0.42)
			_add_tone(buf, 0.0, 0.3, 120.0, 38.0, "sine", 0.9, 2.0)   # deep thud
			_add_noise(buf, rng, 0.0, 0.4, 0.5, 0.08, 2.5)             # rumble
			_add_noise(buf, rng, 0.015, 0.05, 0.5, 0.6, 3.0)           # stone crack
		"marble":
			buf = _new_buffer(0.45)
			for hit in [[0.0, 2400.0], [0.045, 3150.0], [0.1, 1850.0], [0.17, 2750.0]]:
				_add_tone(buf, hit[0], 0.12, hit[1], hit[1] * 0.96, "sine", 0.28, 4.0)   # clinking shards
			_add_noise(buf, rng, 0.0, 0.3, 0.3, 0.4, 2.5)              # crumbling grit
		"splash":
			buf = _new_buffer(0.5)
			_add_noise(buf, rng, 0.0, 0.34, 0.6, 0.18, 2.0)            # water body
			_add_noise(buf, rng, 0.0, 0.1, 0.35, 0.7, 3.0)             # spray
			for bubble in [0.12, 0.2, 0.28, 0.36]:
				_add_tone(buf, bubble, 0.07, 380.0 + bubble * 900.0, 900.0 + bubble * 1200.0, "sine", 0.22, 3.0)
		"hammer":
			buf = _new_buffer(0.38)
			_add_tone(buf, 0.0, 0.16, 190.0, 70.0, "sine", 0.85, 2.2)    # wooden knock
			_add_tone(buf, 0.0, 0.1, 880.0, 520.0, "triangle", 0.2, 3.5)  # stone ring
			_add_noise(buf, rng, 0.0, 0.2, 0.4, 0.3, 3.0)                  # impact grit
		"level_fanfare", "final_fanfare", "game_over":
			return AncientMusic.render_jingle(sfx_name)   # lyre and flute, like the music (they were loud square waves)
		"boss_theme":
			return AncientMusic.render_boss()
		_:
			return null
	return _to_wav(buf, false)

func _new_buffer(seconds: float) -> PackedFloat32Array:
	var buf := PackedFloat32Array()
	buf.resize(int(SFX_SAMPLE_RATE * seconds))
	return buf

func _add_tone(buf: PackedFloat32Array, start: float, duration: float, f0: float, f1: float, waveform: String, amp: float, decay: float) -> void:
	"""Mix a pitch-sweeping tone into buf. 'decay' shapes the fade: higher = faster."""
	var first := int(start * SFX_SAMPLE_RATE)
	var count := mini(int(duration * SFX_SAMPLE_RATE), buf.size() - first)
	var phase := 0.0
	for i in range(maxi(count, 0)):
		var t := float(i) / float(maxi(count, 1))
		phase = fposmod(phase + lerpf(f0, f1, t) / SFX_SAMPLE_RATE, 1.0)
		var attack := minf(1.0, float(i) / 40.0)     # tiny fade-in avoids clicks
		buf[first + i] += _shape(phase, waveform) * amp * attack * pow(1.0 - t, decay)

func _add_noise(buf: PackedFloat32Array, rng: RandomNumberGenerator, start: float, duration: float, amp: float, brightness: float, decay: float) -> void:
	"""Mix low-passed noise into buf. brightness 0..1: low = rumble, high = hiss."""
	var first := int(start * SFX_SAMPLE_RATE)
	var count := mini(int(duration * SFX_SAMPLE_RATE), buf.size() - first)
	var smooth := 0.0
	for i in range(maxi(count, 0)):
		var t := float(i) / float(maxi(count, 1))
		smooth = lerpf(smooth, rng.randf_range(-1.0, 1.0), clampf(brightness, 0.02, 1.0))
		buf[first + i] += smooth * amp * pow(1.0 - t, decay)

func _to_wav(buf: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(buf.size() * 2)
	for i in range(buf.size()):
		data.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 30000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SFX_SAMPLE_RATE
	wav.data = data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = buf.size()
	return wav

func generate_tone(start_freq: float, end_freq: float, duration: float, waveform: String) -> AudioStreamWAV:
	var sample_rate = 22050
	var num_samples = int(sample_rate * duration)
	var data = PackedByteArray()
	data.resize(num_samples)
	
	var phase = 0.0
	for i in range(num_samples):
		var t = float(i) / float(num_samples)
		var current_freq = lerp(start_freq, end_freq, t)
		phase += (current_freq / sample_rate) * TAU
		
		# Envelope (fade out at the end)
		var envelope = 1.0 - t
		
		var sample_val = 0.0
		match waveform:
			"square":
				sample_val = 1.0 if sin(phase) >= 0.0 else -1.0
			"triangle":
				sample_val = (abs(fmod(phase / PI, 2.0) - 1.0) - 0.5) * 2.0
			"sawtooth":
				sample_val = (fmod(phase / TAU, 1.0) - 0.5) * 2.0
			"sine", _:
				sample_val = sin(phase)
		
		# 8-bit unsigned PCM: range 0 to 255 (128 is silence)
		var byte_val = int(clamp((sample_val * envelope * 0.4 + 1.0) * 127.5, 0, 255))
		data[i] = byte_val
	
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = sample_rate
	wav.data = data
	return wav

func generate_arpeggio(notes: Array, note_duration: float, waveform: String) -> AudioStreamWAV:
	var sample_rate = 22050
	var total_duration = note_duration * notes.size()
	var num_samples = int(sample_rate * total_duration)
	var data = PackedByteArray()
	data.resize(num_samples)
	
	var samples_per_note = int(sample_rate * note_duration)
	
	for n_idx in range(notes.size()):
		var freq = notes[n_idx]
		var phase = 0.0
		for i in range(samples_per_note):
			var global_i = n_idx * samples_per_note + i
			if global_i >= num_samples:
				break
			
			phase += (freq / sample_rate) * TAU
			var t_note = float(i) / float(samples_per_note)
			var envelope = 1.0 - t_note * 0.5
			
			var sample_val = 1.0 if sin(phase) >= 0.0 else -1.0
			if waveform == "sawtooth":
				sample_val = (fmod(phase / TAU, 1.0) - 0.5) * 2.0
			
			var byte_val = int(clamp((sample_val * envelope * 0.4 + 1.0) * 127.5, 0, 255))
			data[global_i] = byte_val
	
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = sample_rate
	wav.data = data
	return wav
