extends RefCounted
class_name AncientMusic

## Soft music in the spirit of ancient Greece, synthesised from scratch (no samples, nothing copied).
##  - a lyre (plucked string: a few partials that die away at different speeds) plays a slow arpeggio under the tune;
##  - an aulos-like flute (breathy sine, slow attack, light vibrato) doubles the long notes of the tune;
##  - a very quiet drone (root and fifth) holds each piece together;
##  - every world has its own Greek mode, root, tempo and tune; a light echo gives the room.
## Everything is 16-bit, loops without a click (notes and echo wrap around the end) and is scaled to a fixed low level.

const RATE := 11025          # soft instruments need no more; it keeps building a theme quick
const BEATS_PER_BAR := 4
const TARGET_PEAK := 0.30    # about -10 dB: music sits under the effects, which peak near -3 dB

# Greek modes as semitone steps from the tonic (the names are the ancient ones, the notes are the modern church modes).
const MODES := {
	"dorian": [0, 2, 3, 5, 7, 9, 10], "phrygian": [0, 1, 3, 5, 7, 8, 10], "lydian": [0, 2, 4, 6, 7, 9, 11],
	"mixolydian": [0, 2, 4, 5, 7, 9, 10], "aeolian": [0, 2, 3, 5, 7, 8, 10],
}

# World 1 Aegean isles (Dorian, calm), 2 Hades (Phrygian, slow and low), 3 Olympus (Lydian, bright and airy), 4 labyrinth (Mixolydian).
# "chords": scale degree of the arpeggio for each of the 8 bars.
const WORLD_PROFILES := {
	1: {"mode": "dorian", "root": 146.83, "bpm": 72.0, "chords": [0, 3, 6, 0, 2, 3, 4, 0], "drone": 0.05},
	2: {"mode": "phrygian", "root": 82.41, "bpm": 56.0, "chords": [0, 1, 0, 6, 0, 1, 3, 0], "drone": 0.07},
	3: {"mode": "lydian", "root": 196.0, "bpm": 76.0, "chords": [0, 1, 4, 0, 5, 1, 4, 0], "drone": 0.04},
	4: {"mode": "mixolydian", "root": 130.81, "bpm": 64.0, "chords": [0, 6, 3, 0, 0, 6, 4, 0], "drone": 0.05},
}
# The tune: per bar, [beat, scale degree (7 = one octave up), length in beats].
const WORLD_MELODIES := {
	1: [[[0, 7, 2], [2, 9, 1], [3, 8, 1]], [[0, 10, 2], [2, 9, 2]], [[0, 8, 2], [2, 7, 1], [3, 6, 1]], [[0, 7, 4]],
		[[0, 9, 2], [2, 10, 1], [3, 11, 1]], [[0, 12, 2], [2, 10, 2]], [[0, 9, 1], [1, 8, 1], [2, 7, 2]], [[0, 7, 4]]],
	2: [[[0, 7, 3], [3, 8, 1]], [[0, 9, 2], [2, 8, 2]], [[0, 7, 2], [2, 6, 2]], [[0, 7, 4]],
		[[0, 10, 2], [2, 9, 1], [3, 8, 1]], [[0, 8, 2], [2, 7, 2]], [[0, 6, 2], [2, 8, 2]], [[0, 7, 4]]],
	3: [[[0, 7, 1], [1, 8, 1], [2, 9, 2]], [[0, 10, 2], [2, 9, 1], [3, 8, 1]], [[0, 11, 2], [2, 9, 2]], [[0, 7, 4]],
		[[0, 9, 1], [1, 10, 1], [2, 12, 2]], [[0, 11, 2], [2, 10, 2]], [[0, 9, 2], [2, 8, 1], [3, 7, 1]], [[0, 7, 4]]],
	4: [[[0, 9, 2], [2, 7, 1], [3, 9, 1]], [[0, 8, 2], [2, 7, 1], [3, 6, 1]], [[0, 10, 2], [2, 9, 2]], [[0, 7, 4]],
		[[0, 9, 1], [1, 10, 1], [2, 11, 2]], [[0, 8, 2], [2, 9, 2]], [[0, 11, 2], [2, 10, 1], [3, 9, 1]], [[0, 7, 4]]],
}
# Boss: the same instruments, a little more tension (Phrygian, lower, eighth-note arpeggio, a soft frame drum).
const BOSS_PROFILE := {"mode": "phrygian", "root": 110.0, "bpm": 84.0, "chords": [0, 1, 0, 6, 0, 1, 3, 0], "drone": 0.06, "eighths": true, "drum": 0.30}
const BOSS_MELODY := [[[0, 7, 2], [2, 8, 2]], [[0, 9, 2], [2, 8, 1], [3, 7, 1]], [[0, 7, 2], [2, 6, 2]], [[0, 7, 4]],
		[[0, 10, 2], [2, 9, 2]], [[0, 8, 2], [2, 7, 2]], [[0, 6, 2], [2, 7, 1], [3, 8, 1]], [[0, 7, 4]]]

static func degree_freq(profile: Dictionary, degree: int) -> float:
	var steps: Array = MODES[profile["mode"]]
	var semitones: int = int(steps[posmod(degree, 7)]) + 12 * floori(degree / 7.0)
	return float(profile["root"]) * pow(2.0, float(semitones) / 12.0)

static func render_world(world: int) -> AudioStreamWAV:
	var key := clampi(world, 1, 4)
	return _render(WORLD_PROFILES[key], WORLD_MELODIES[key])

static func render_boss() -> AudioStreamWAV:
	return _render(BOSS_PROFILE, BOSS_MELODY)

# Short pieces that play once (not loops): victory, final victory, game over. Same instruments as the themes, so a fanfare
# no longer jumps out of the music. Each note is [scale degree, start in seconds, length in seconds].
const JINGLES := {
	"level_fanfare": {"profile": {"mode": "lydian", "root": 196.0}, "seconds": 5.0,
		"lyre": [[0, 0.0, 2.2], [2, 0.2, 2.2], [4, 0.4, 2.2], [7, 0.6, 2.4], [9, 0.9, 2.4], [4, 1.5, 2.6], [7, 1.5, 2.6], [11, 1.5, 2.6]],
		"flute": [[7, 0.6, 0.5], [9, 1.1, 0.5], [11, 1.6, 2.2]]},
	"final_fanfare": {"profile": {"mode": "lydian", "root": 196.0}, "seconds": 11.0,
		"lyre": [[0, 0.0, 2.0], [2, 0.25, 2.0], [4, 0.5, 2.0], [7, 0.75, 2.0], [9, 1.0, 2.2], [11, 1.5, 2.4], [14, 2.0, 2.6],
			[0, 3.2, 3.0], [4, 3.2, 3.0], [7, 3.2, 3.0], [9, 4.6, 3.2], [11, 4.6, 3.2], [14, 4.6, 3.2], [4, 6.2, 4.0], [7, 6.2, 4.0], [11, 6.2, 4.0], [14, 6.2, 4.0]],
		"flute": [[7, 1.0, 0.7], [9, 1.7, 0.7], [11, 2.4, 1.4], [14, 3.9, 0.9], [12, 4.9, 0.9], [11, 5.9, 0.6], [14, 6.5, 3.6]]},
	"game_over": {"profile": {"mode": "phrygian", "root": 110.0}, "seconds": 7.0,
		"lyre": [[9, 0.0, 2.6], [8, 0.9, 2.6], [7, 1.8, 2.6], [5, 2.7, 3.0], [0, 3.6, 3.4], [4, 3.6, 3.4]],
		"flute": [[9, 0.0, 1.0], [8, 0.9, 1.0], [7, 1.8, 1.0], [5, 2.7, 1.2], [4, 3.7, 3.0]]},
}

static func render_jingle(sfx_name: String) -> AudioStreamWAV:
	if not JINGLES.has(sfx_name):
		return null
	var jingle: Dictionary = JINGLES[sfx_name]
	var profile: Dictionary = jingle["profile"]
	var buf := PackedFloat32Array()
	buf.resize(int(float(jingle["seconds"]) * RATE))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(sfx_name)
	for note in jingle["lyre"]:
		_add_lyre(buf, float(note[1]), float(note[2]), degree_freq(profile, int(note[0]) + 7), 0.20)
	for note in jingle["flute"]:
		_add_flute(buf, rng, float(note[1]), float(note[2]), degree_freq(profile, int(note[0]) + 7), 0.16)
	_echo(buf, 0.35, 0.28)
	return _finish(buf, false)


# --- instruments ---------------------------------------------------------------------------------------

static func _add_lyre(buf: PackedFloat32Array, start: float, duration: float, freq: float, amp: float) -> void:
	"""A plucked string: a soft pluck, then partials that die away at different speeds (the high ones first).
	Notes wrap around the end of the buffer, so a loop never cuts a ringing string."""
	var n := buf.size()
	var first := int(start * RATE)
	var count := int(duration * RATE)
	for i in range(count):
		var t := float(i) / RATE
		var pluck := minf(1.0, float(i) / 90.0)                       # 8 ms fade-in: no click
		var body := sin(TAU * freq * t) * exp(-t * 2.2)
		body += 0.38 * sin(TAU * freq * 2.0 * t) * exp(-t * 3.6)
		body += 0.14 * sin(TAU * freq * 3.0 * t) * exp(-t * 5.5)
		var tail := minf(1.0, float(count - i) / 400.0)               # and out: no click
		buf[(first + i) % n] += body * amp * pluck * tail

static func _add_flute(buf: PackedFloat32Array, rng: RandomNumberGenerator, start: float, duration: float, freq: float, amp: float) -> void:
	"""An aulos-like pipe: a sine with a touch of the octave, a slow breath attack and release, a light vibrato that grows
	with the note, and a little low-passed breath noise."""
	var n := buf.size()
	var first := int(start * RATE)
	var count := int(duration * RATE)
	var phase := 0.0
	var breath := 0.0
	for i in range(count):
		var t := float(i) / RATE
		var vibrato := 1.0 + 0.0045 * sin(TAU * 4.8 * t) * minf(1.0, t / 0.5)
		phase = fposmod(phase + freq * vibrato / RATE, 1.0)
		var attack := minf(1.0, t / 0.16)
		var release := minf(1.0, float(count - i) / (0.22 * RATE))
		breath = lerpf(breath, rng.randf_range(-1.0, 1.0), 0.08)
		var tone := sin(TAU * phase) + 0.22 * sin(TAU * phase * 2.0)
		buf[(first + i) % n] += (tone + breath * 0.10) * amp * attack * release

static func _add_drone(buf: PackedFloat32Array, freq: float, amp: float) -> void:
	"""Root and fifth, a slow swell over the whole loop (it starts and ends at zero, so the loop is seamless)."""
	var n := buf.size()
	for i in range(n):
		var t := float(i) / RATE
		var swell := 0.55 + 0.45 * sin(TAU * float(i) / float(n) * 2.0 - PI * 0.5)   # whole number of swells per loop
		buf[i] += (sin(TAU * freq * t) + 0.6 * sin(TAU * freq * 1.5 * t)) * amp * swell * 0.5

static func _add_frame_drum(buf: PackedFloat32Array, rng: RandomNumberGenerator, start: float, amp: float) -> void:
	"""A soft, low, round thud (a frame drum played with the palm), not a kick."""
	var n := buf.size()
	var first := int(start * RATE)
	var count := int(0.22 * RATE)
	var phase := 0.0
	var smooth := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		phase = fposmod(phase + lerpf(110.0, 62.0, t) / RATE, 1.0)
		smooth = lerpf(smooth, rng.randf_range(-1.0, 1.0), 0.06)
		var hit := minf(1.0, float(i) / 60.0)
		buf[(first + i) % n] += (sin(TAU * phase) * 0.9 + smooth * 0.25) * amp * hit * pow(1.0 - t, 2.6)

# --- the piece -----------------------------------------------------------------------------------------

static func _render(profile: Dictionary, melody: Array) -> AudioStreamWAV:
	var beat := 60.0 / float(profile["bpm"])
	var bars: int = melody.size()
	var length := beat * BEATS_PER_BAR * bars
	var buf := PackedFloat32Array()
	buf.resize(int(length * RATE))
	var rng := RandomNumberGenerator.new()
	rng.seed = 2024 + int(float(profile["root"]))
	var chords: Array = profile["chords"]
	var per_bar: int = 8 if profile.get("eighths", false) else 4
	for bar in range(bars):
		var bar_start := bar * BEATS_PER_BAR * beat
		var base_degree: int = int(chords[bar % chords.size()])
		# Lyre: root, third, fifth, then back through the third (an Alberti-style rocking arpeggio), one octave above the drone.
		var shape := [0, 2, 4, 2, 7, 4, 2, 4]
		for k in range(per_bar):
			var step_beat := float(k) * (BEATS_PER_BAR / float(per_bar))
			var degree: int = base_degree + int(shape[k % shape.size()]) + 7
			_add_lyre(buf, bar_start + step_beat * beat, beat * 2.2, degree_freq(profile, degree), 0.20)
		# Flute: the tune, sustained.
		for note in melody[bar]:
			var note_start: float = bar_start + float(note[0]) * beat
			var note_len: float = float(note[2]) * beat
			_add_flute(buf, rng, note_start, note_len * 0.96, degree_freq(profile, int(note[1])), 0.16)
		if profile.has("drum") and bar % 2 == 0:
			_add_frame_drum(buf, rng, bar_start, float(profile["drum"]))
			_add_frame_drum(buf, rng, bar_start + 2.0 * beat, float(profile["drum"]) * 0.7)
	_add_drone(buf, float(profile["root"]) * 0.5, float(profile["drone"]))
	_echo(buf, beat * 0.75, 0.30)
	_echo(buf, beat * 1.5, 0.18)
	return _finish(buf)

static func _echo(buf: PackedFloat32Array, delay_seconds: float, gain: float) -> void:
	"""A soft room: a delayed, quieter copy, wrapped around the loop so it carries over the seam."""
	var n := buf.size()
	var delay := int(delay_seconds * RATE)
	var copy := buf.duplicate()
	for i in range(n):
		buf[(i + delay) % n] += copy[i] * gain

static func _finish(buf: PackedFloat32Array, loop: bool = true) -> AudioStreamWAV:
	"""Scale to a fixed low peak (so every theme has the same loudness), round the very top, write 16-bit."""
	var peak := 0.0001
	for v in buf:
		peak = maxf(peak, absf(v))
	# tanh rounds the top: at this drive it squeezes the peak by about a fifth, so aim a little above the target and
	# measure the real peak afterwards (the test checks it, not this estimate).
	var scale := TARGET_PEAK / peak
	var shaped := PackedFloat32Array()
	shaped.resize(buf.size())
	var shaped_peak := 0.0001
	for i in range(buf.size()):
		shaped[i] = tanh(buf[i] * scale * 1.2)
		shaped_peak = maxf(shaped_peak, absf(shaped[i]))
	var data := PackedByteArray()
	data.resize(buf.size() * 2)
	for i in range(buf.size()):
		data.encode_s16(i * 2, int(clampf(shaped[i] / shaped_peak * TARGET_PEAK, -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = buf.size()
	return wav

