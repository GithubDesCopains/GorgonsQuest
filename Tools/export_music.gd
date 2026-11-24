extends SceneTree

## Renders every music loop and jingle, prints how loud and how rough each one is, and writes WAV files you can listen to.
##   godot --headless --path . --script res://Tools/export_music.gd
## Files go to Tools/music_preview/ (ignored by git). The numbers are what the tests check; your ears are the real judge.

const OUT_DIR := "res://Tools/music_preview"

func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var sm := SoundManager.new()
	var jobs: Array = []
	for world in range(1, 5):
		jobs.append(["world_%d" % world, func(): return sm.generate_world_music(world)])
	for name in SoundManager.SFX_NAMES:
		if name in ["boss_theme", "level_fanfare", "final_fanfare", "game_over"]:
			jobs.append([name, func(): return sm.generate_sfx(name)])
	print("%-15s %7s %8s %8s %9s %9s %9s" % ["sound", "seconds", "peak dB", "rms dB", "rough", "max jump", "loop seam"])
	for job in jobs:
		var started := Time.get_ticks_msec()
		var stream: AudioStreamWAV = job[1].call()
		var took := Time.get_ticks_msec() - started
		var stats := analyse(stream)
		print("%-15s %7.1f %8.1f %8.1f %9.3f %9.3f %9.3f   (built in %d ms)" % [job[0], stats["seconds"], stats["peak_db"], stats["rms_db"], stats["rough"], stats["max_jump"], stats["seam"], took])
		stream.save_to_wav("%s/%s.wav" % [OUT_DIR, job[0]])
	sm.free()
	quit(0)

static func samples_of(stream: AudioStreamWAV) -> PackedFloat32Array:
	"""Decode to floats in -1..1. 8-bit data in Godot is SIGNED (-128..127)."""
	var out := PackedFloat32Array()
	var data := stream.data
	if stream.format == AudioStreamWAV.FORMAT_8_BITS:
		out.resize(data.size())
		for i in range(data.size()):
			var v := int(data[i])
			out[i] = float(v - 256 if v > 127 else v) / 128.0
	else:
		out.resize(data.size() / 2)
		for i in range(out.size()):
			out[i] = float(data.decode_s16(i * 2)) / 32768.0
	return out

static func analyse(stream: AudioStreamWAV) -> Dictionary:
	"""peak/rms in dB below full scale; 'rough' = average sample-to-sample step relative to loudness (a buzzy, harsh sound
	scores high, a soft sine mix low); 'max jump' = biggest single step; 'seam' = step between the last and the first sample."""
	var s := samples_of(stream)
	var n := s.size()
	var peak := 0.0
	var sum_sq := 0.0
	var sum_step := 0.0
	var max_jump := 0.0
	for i in range(n):
		peak = maxf(peak, absf(s[i]))
		sum_sq += s[i] * s[i]
		if i > 0:
			var step := absf(s[i] - s[i - 1])
			sum_step += step
			max_jump = maxf(max_jump, step)
	var rms := sqrt(sum_sq / maxf(n, 1))
	return {"seconds": float(n) / stream.mix_rate, "peak": peak, "rms": rms,
			"peak_db": 20.0 * log(maxf(peak, 0.00001)) / log(10.0), "rms_db": 20.0 * log(maxf(rms, 0.00001)) / log(10.0),
			"rough": (sum_step / maxf(n - 1, 1)) / maxf(rms, 0.00001), "max_jump": max_jump, "seam": absf(s[0] - s[n - 1]) if n > 1 else 0.0}
