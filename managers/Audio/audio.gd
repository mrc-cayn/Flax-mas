extends Node
@onready var music: AudioStreamPlayer2D = $music

func play_music(music_path : String):
	var new_music := load(music_path)
	music.stream = new_music
	music.play()

func music_fade(audio_player: AudioStreamPlayer,
	 final_volume_db: float = 0.0,
	 fade_time: float = 1.0):
	audio_player.volume_db = -80.0
	var tween = create_tween()
	tween.tween_property(audio_player,
	 "volume_db", final_volume_db, fade_time)
	tween.set_ease(Tween.EASE_OUT)
	pass

func play_sfx(stream: AudioStream, volume_db: float = 0.0, pitch: float = 1.0, pitch_random: float = 0.0, fade_in: float = 0.0, fade_out: float = 0.0) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream

	var final_pitch := pitch
	if pitch_random > 0.0:
		final_pitch += randf_range(-pitch_random, pitch_random)
	player.pitch_scale = final_pitch

	if fade_in > 0.0:
		player.volume_db = -80.0
	else:
		player.volume_db = volume_db

	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

	if fade_in > 0.0 or fade_out > 0.0:
		var tween := player.create_tween()
		if fade_in > 0.0:
			tween.tween_property(player, "volume_db", volume_db, fade_in)
		if fade_out > 0.0:
			var delay := (stream.get_length() / final_pitch) - fade_in - fade_out
			if delay < 0.0:
				delay = 0.0
			tween.tween_interval(delay)
			tween.tween_property(player, "volume_db", -80.0, fade_out)
