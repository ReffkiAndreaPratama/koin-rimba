extends Node
## SFX prosedural sederhana - tanpa file audio.

const RATE := 22050

var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _cache := {}


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_cache["catch"] = _seq([[660.0, 0.05], [880.0, 0.06]], "square", 0.16)
	_cache["tusk"] = _seq([[523.0, 0.05], [784.0, 0.05], [1046.0, 0.08]], "square", 0.16)
	_cache["bomb"] = _sweep(180.0, 50.0, 0.3, 0.36, "square", 0.5)
	_cache["over"] = _seq([[400.0, 0.15], [300.0, 0.15], [200.0, 0.35]], "square", 0.22)
	_cache["ui"] = _seq([[520.0, 0.04]], "square", 0.14)
	_cache["heart"] = _seq([[784.0, 0.06], [1046.0, 0.1]], "sine", 0.2)
	_cache["combo"] = _seq([[880.0, 0.04], [1174.0, 0.06]], "square", 0.12)


func play(sfx_name: String, pitch := 1.0) -> void:
	if not _cache.has(sfx_name):
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _cache[sfx_name]
	p.pitch_scale = pitch * randf_range(0.95, 1.05)
	p.play()


func _sweep(f0: float, f1: float, dur: float, vol: float, wave: String, noise := 0.0) -> AudioStreamWAV:
	var count := int(RATE * dur)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	for i in count:
		var t := float(i) / count
		var f := lerpf(f0, f1, t)
		phase += TAU * f / RATE
		var s := _sample(wave, phase)
		if noise > 0.0:
			s = lerpf(s, rng.randf_range(-1.0, 1.0), noise)
		var env := pow(1.0 - t, 1.6)
		data.encode_s16(i * 2, int(clampf(s * env * vol, -1.0, 1.0) * 32767.0))
	return _stream(data)


func _seq(notes: Array, wave := "square", vol := 0.2) -> AudioStreamWAV:
	var all := PackedByteArray()
	for n in notes:
		var freq: float = n[0]
		var dur: float = n[1]
		var count := int(RATE * dur)
		var data := PackedByteArray()
		data.resize(count * 2)
		for i in count:
			var t := float(i) / count
			var phase := TAU * freq * (float(i) / RATE)
			var s := _sample(wave, phase)
			var env := minf(1.0, t * 24.0) * pow(1.0 - t, 1.2)
			data.encode_s16(i * 2, int(clampf(s * env * vol, -1.0, 1.0) * 32767.0))
		all.append_array(data)
	return _stream(all)


func _sample(wave: String, phase: float) -> float:
	match wave:
		"square":
			return 1.0 if sin(phase) >= 0.0 else -1.0
		"saw":
			return fmod(phase / TAU, 1.0) * 2.0 - 1.0
		_:
			return sin(phase)


func _stream(data: PackedByteArray) -> AudioStreamWAV:
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = data
	return s
