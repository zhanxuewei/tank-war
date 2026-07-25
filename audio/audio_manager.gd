extends Node

var bgm_player: AudioStreamPlayer = null
var sfx_pool: Array = []
var max_sfx: int = 16

func _ready():
	bgm_player = $BGMPlayer
	for i in range(max_sfx):
		var player = AudioStreamPlayer.new()
		player.name = "SFXPlayer" + str(i)
		add_child(player)
		sfx_pool.append(player)

func play_shoot(is_player: bool = true):
	var player = get_free_player()
	if not player:
		return
	
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = 44100
	player.stream = stream
	player.volume_db = -8.0
	player.play()
	
	var generator = player.get_stream_playback()
	var duration = 0.1
	var frames = int(duration * 44100)
	var data = PackedVector2Array()
	
	for i in range(frames):
		var t = float(i) / frames
		var freq = 1200.0 - t * 600.0
		if not is_player:
			freq = 800.0 - t * 400.0
		var osc = sin(t * freq * 2.0 * PI * 44100.0 / 44100.0)
		var envelope = exp(-t * 15.0)
		var sample = osc * envelope * 0.4
		data.append(Vector2(sample, sample))
	
	generator.push_buffer(data)

func play_explosion():
	var player = get_free_player()
	if not player:
		return
	
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = 44100
	player.stream = stream
	player.volume_db = -5.0
	player.play()
	
	var generator = player.get_stream_playback()
	var duration = 0.4
	var frames = int(duration * 44100)
	var data = PackedVector2Array()
	
	for i in range(frames):
		var t = float(i) / frames
		var noise = (randf() - 0.5) * 2.0
		var freq = 150.0 * pow(0.5, t * 3.0)
		var osc = sin(t * freq * 2.0 * PI * 44100.0 / 44100.0)
		var envelope = exp(-t * 6.0)
		var sample = (noise * 0.6 + osc * 0.2) * envelope * 0.6
		data.append(Vector2(sample, sample))
	
	generator.push_buffer(data)

func play_power_up():
	var player = get_free_player()
	if not player:
		return
	
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = 44100
	player.stream = stream
	player.volume_db = -6.0
	player.play()
	
	var generator = player.get_stream_playback()
	var duration = 0.4
	var frames = int(duration * 44100)
	var data = PackedVector2Array()
	var notes = [523.25, 659.25, 783.99, 1046.50]
	
	for i in range(frames):
		var t = float(i) / frames
		var note_index = min(int(t * len(notes)), len(notes) - 1)
		var note = notes[note_index]
		var osc = sin(t * note * 8.0 * PI * 44100.0 / 44100.0)
		var envelope = exp(-t * 5.0)
		var sample = osc * envelope * 0.5
		data.append(Vector2(sample, sample))
	
	generator.push_buffer(data)

func play_hit():
	var player = get_free_player()
	if not player:
		return
	
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = 44100
	player.stream = stream
	player.volume_db = -12.0
	player.play()
	
	var generator = player.get_stream_playback()
	var duration = 0.15
	var frames = int(duration * 44100)
	var data = PackedVector2Array()
	
	for i in range(frames):
		var t = float(i) / frames
		var noise = (randf() - 0.5) * 2.0
		var envelope = exp(-t * 10.0)
		var sample = noise * envelope * 0.5
		data.append(Vector2(sample, sample))
	
	generator.push_buffer(data)

func play_move():
	var player = get_free_player()
	if not player:
		return
	
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = 44100
	player.stream = stream
	player.volume_db = -20.0
	player.play()
	
	var generator = player.get_stream_playback()
	var duration = 0.1
	var frames = int(duration * 44100)
	var data = PackedVector2Array()
	
	for i in range(frames):
		var t = float(i) / frames
		var noise = (randf() - 0.5) * 2.0
		var freq = 200.0 + noise * 50.0
		var osc = sin(t * freq * 2.0 * PI * 44100.0 / 44100.0)
		var envelope = exp(-t * 8.0)
		var sample = (noise * 0.4 + osc * 0.2) * envelope * 0.3
		data.append(Vector2(sample, sample))
	
	generator.push_buffer(data)

func get_free_player() -> AudioStreamPlayer:
	for player in sfx_pool:
		if not player.playing:
			return player
	return sfx_pool[0]

func play_bgm():
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = 44100
	stream.buffer_length = 0.25
	bgm_player.stream = stream
	bgm_player.volume_db = -20.0
	bgm_player.play()
	
	var generator = bgm_player.get_stream_playback()
	var notes = [261.63, 293.66, 329.63, 349.23, 392.00, 440.00, 493.88, 523.25]
	var rhythm = [1, 1, 2, 1, 1, 2, 1, 1, 1, 1, 2]
	var note_index = 0
	var rhythm_index = 0
	var note_time = 0.0
	var bpm = 100.0
	var beat_duration = 60.0 / bpm
	
	while bgm_player.playing:
		var frames_available = generator.get_frames_available()
		if frames_available > 0:
			var data = PackedVector2Array()
			for i in range(frames_available):
				note_time += 1.0 / 44100.0
				if note_time >= beat_duration * rhythm[rhythm_index]:
					note_time = 0.0
					rhythm_index = (rhythm_index + 1) % len(rhythm)
					note_index = (note_index + 1) % len(notes)
				
				var note = notes[note_index]
				var t = note_time / (beat_duration * rhythm[rhythm_index])
				var envelope = sin(t * PI) * exp(-t * 2.0)
				var sample = sin(note_time * note * 2.0 * PI) * envelope * 0.15
				data.append(Vector2(sample, sample))
			
			generator.push_buffer(data)
		await get_tree().process_frame

func stop_all():
	bgm_player.stop()
	for player in sfx_pool:
		player.stop()
