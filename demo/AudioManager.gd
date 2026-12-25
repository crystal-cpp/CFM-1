extends Node

const AUDIO_DIR := "res://assets/audio/"
const SETTINGS_PATH := "user://audio_settings.json"

const BUS_MASTER := "Master"
const BUS_MUSIC := "Music"
const BUS_ATMOSPHERE := "Atmosphere"
const BUS_SFX := "SFX"
const BUS_COMMENTARY := "Commentary"

const IMPORTANCE_LEVELS := {
	"FRIENDLY": 0.30,
	"STANDARD": 0.45,
	"TOP_CLASH": 0.68,
	"RIVALRY_DERBY": 0.75,
	"TITLE_DECIDER": 0.88,
	"CUP_FINAL": 0.96
}

var _music_player_a: AudioStreamPlayer
var _music_player_b: AudioStreamPlayer
var _active_music_slot: int = 0
var _current_music_track: String = ""
var _music_tween: Tween

var _atmosphere_player: AudioStreamPlayer
var _crowd_reaction_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _commentary_player: AudioStreamPlayer

var _bus_volumes: Dictionary = {
	BUS_MASTER: 0.85,
	BUS_MUSIC: 0.65,
	BUS_ATMOSPHERE: 0.75,
	BUS_SFX: 0.85,
	BUS_COMMENTARY: 0.85
}
var _is_muted: bool = false
var _match_atmosphere_active: bool = false
var _current_importance: String = "STANDARD"
var _last_reaction_tag: String = ""
var _last_crowd_reaction: String = ""
var _last_commentary_event: String = ""
var _last_atmosphere_gain: float = 0.0
var _stream_cache: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_buses()
	_create_players()
	load_audio_settings()
	_apply_bus_volumes()

func _ensure_buses() -> void:
	for bus_name in [BUS_MUSIC, BUS_ATMOSPHERE, BUS_SFX, BUS_COMMENTARY]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, BUS_MASTER)

func _create_players() -> void:
	_music_player_a = AudioStreamPlayer.new()
	_music_player_a.bus = BUS_MUSIC
	add_child(_music_player_a)

	_music_player_b = AudioStreamPlayer.new()
	_music_player_b.bus = BUS_MUSIC
	add_child(_music_player_b)

	_atmosphere_player = AudioStreamPlayer.new()
	_atmosphere_player.bus = BUS_ATMOSPHERE
	add_child(_atmosphere_player)

	_crowd_reaction_player = AudioStreamPlayer.new()
	_crowd_reaction_player.bus = BUS_ATMOSPHERE
	add_child(_crowd_reaction_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.bus = BUS_SFX
	add_child(_sfx_player)

	_commentary_player = AudioStreamPlayer.new()
	_commentary_player.bus = BUS_COMMENTARY
	add_child(_commentary_player)

func _load_wav_stream(file_name: String, loop_enabled: bool = false) -> AudioStream:
	var cache_key := "%s|%s" % [file_name, str(loop_enabled)]
	if _stream_cache.has(cache_key):
		return _stream_cache[cache_key]
	var full_path := AUDIO_DIR + file_name
	if not FileAccess.file_exists(full_path):
		return null
	var f := FileAccess.open(full_path, FileAccess.READ)
	if f == null:
		return null
	var bytes := f.get_buffer(f.get_length())
	f.close()
	if bytes.size() < 44:
		return null
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.stereo = false
	stream.mix_rate = 22050
	stream.data = bytes.slice(44)
	if loop_enabled:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.data.size() / 2)
	_stream_cache[cache_key] = stream
	return stream

func _apply_bus_volumes() -> void:
	var master_idx := AudioServer.get_bus_index(BUS_MASTER)
	if master_idx >= 0:
		AudioServer.set_bus_mute(master_idx, _is_muted)
	for bus_name in _bus_volumes.keys():
		var idx := AudioServer.get_bus_index(bus_name)
		if idx >= 0:
			var lin := clampf(float(_bus_volumes[bus_name]), 0.0, 1.0)
			AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(lin, 0.0001)))
			AudioServer.set_bus_mute(idx, _is_muted or lin <= 0.001)

func set_bus_volume(bus_name: String, linear_vol: float) -> void:
	_bus_volumes[bus_name] = clampf(linear_vol, 0.0, 1.0)
	_apply_bus_volumes()
	save_audio_settings()

func get_bus_volume(bus_name: String) -> float:
	return float(_bus_volumes.get(bus_name, 0.8))

func set_muted(muted: bool) -> void:
	_is_muted = muted
	_apply_bus_volumes()
	save_audio_settings()

func is_muted() -> bool:
	return _is_muted

func save_audio_settings() -> void:
	var payload := {
		"muted": _is_muted,
		"volumes": _bus_volumes
	}
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload))
		f.close()

func load_audio_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		_is_muted = bool(parsed.get("muted", false))
		var vols: Variant = parsed.get("volumes", {})
		if vols is Dictionary:
			for k in vols.keys():
				_bus_volumes[String(k)] = clampf(float(vols[k]), 0.0, 1.0)

func play_menu_music() -> void:
	_crossfade_music("menu_music.wav")

func play_career_music() -> void:
	_crossfade_music("career_music.wav")

func fade_out_music(duration: float = 0.6) -> void:
	_current_music_track = ""
	if _music_tween and _music_tween.is_running():
		_music_tween.kill()
	_music_tween = create_tween()
	_music_tween.set_parallel(true)
	if _music_player_a.playing:
		_music_tween.tween_property(_music_player_a, "volume_db", -60.0, duration)
	if _music_player_b.playing:
		_music_tween.tween_property(_music_player_b, "volume_db", -60.0, duration)
	_music_tween.set_parallel(false)
	_music_tween.tween_callback(func() -> void:
		_music_player_a.stop()
		_music_player_b.stop()
	)

func _crossfade_music(file_name: String, duration: float = 0.75) -> void:
	if _current_music_track == file_name and (_music_player_a.playing or _music_player_b.playing):
		return
	var stream := _load_wav_stream(file_name, true)
	if stream == null:
		return
	_current_music_track = file_name
	var incoming := _music_player_b if _active_music_slot == 0 else _music_player_a
	var outgoing := _music_player_a if _active_music_slot == 0 else _music_player_b
	_active_music_slot = 1 - _active_music_slot

	incoming.stream = stream
	incoming.volume_db = -40.0
	incoming.play()

	if _music_tween and _music_tween.is_running():
		_music_tween.kill()
	_music_tween = create_tween()
	_music_tween.set_parallel(true)
	_music_tween.tween_property(incoming, "volume_db", 0.0, duration)
	if outgoing.playing:
		_music_tween.tween_property(outgoing, "volume_db", -60.0, duration)
	_music_tween.set_parallel(false)
	_music_tween.tween_callback(func() -> void:
		if outgoing != incoming:
			outgoing.stop()
	)

func start_match_atmosphere(importance_tier: String = "STANDARD") -> void:
	_current_importance = importance_tier.strip_edges().to_upper()
	if not IMPORTANCE_LEVELS.has(_current_importance):
		_current_importance = "STANDARD"
	_match_atmosphere_active = true
	fade_out_music(0.5)
	var bed := _load_wav_stream("crowd_bed.wav", true)
	if bed != null:
		_atmosphere_player.stream = bed
		var base_gain: float = float(IMPORTANCE_LEVELS[_current_importance])
		_atmosphere_player.volume_db = linear_to_db(base_gain)
		_atmosphere_player.play()
	play_whistle(false)

func update_match_atmosphere(ball_x_norm: float, is_danger: bool = false, is_late_stage: bool = false) -> void:
	if not _match_atmosphere_active or not _atmosphere_player.playing:
		return
	var base_gain: float = float(IMPORTANCE_LEVELS.get(_current_importance, 0.45))
	var final_third: bool = (ball_x_norm <= 0.25 or ball_x_norm >= 0.75)
	var boost: float = 0.0
	if final_third:
		boost += 0.14
	if is_danger:
		boost += 0.22
	if is_late_stage:
		boost += 0.10
	var target_gain: float = clampf(base_gain + boost, 0.15, 1.0)
	_last_atmosphere_gain = target_gain
	_atmosphere_player.volume_db = linear_to_db(target_gain)

func stop_match_atmosphere() -> void:
	_match_atmosphere_active = false
	if _atmosphere_player.playing:
		_atmosphere_player.stop()

func play_whistle(is_fulltime: bool = false) -> void:
	var sfx := _load_wav_stream("whistle_fulltime.wav" if is_fulltime else "whistle_short.wav", false)
	if sfx != null:
		_sfx_player.stream = sfx
		_sfx_player.play()

func play_goal_reaction(is_home_goal: bool) -> void:
	_last_reaction_tag = "HOME_GOAL" if is_home_goal else "AWAY_GOAL"
	_last_crowd_reaction = "HOME_ROAR" if is_home_goal else "AWAY_CHEER_HOME_GROAN"
	var wav_name := "goal_horn_home.wav" if is_home_goal else "goal_away_cheer.wav"
	var sfx := _load_wav_stream(wav_name, false)
	if sfx != null:
		_sfx_player.stream = sfx
		_sfx_player.play()
	if _crowd_reaction_player != null:
		var reaction_wav := "fulltime_win.wav" if is_home_goal else "crowd_foul.wav"
		var reaction_stream := _load_wav_stream(reaction_wav, false)
		if reaction_stream != null:
			_crowd_reaction_player.stream = reaction_stream
			_crowd_reaction_player.volume_db = 0.0 if is_home_goal else -6.0
			_crowd_reaction_player.play()
	play_commentary_cue("GOAL")
	if _match_atmosphere_active and _atmosphere_player.playing:
		var peak := 1.0 if is_home_goal else 0.38
		_last_atmosphere_gain = peak
		_atmosphere_player.volume_db = linear_to_db(peak)

func play_commentary_cue(event_type: String) -> void:
	var upper := event_type.strip_edges().to_upper()
	_last_commentary_event = upper
	var cue := _load_wav_stream("commentary_cue.wav", false)
	if cue != null:
		_commentary_player.stream = cue
		_commentary_player.play()
	if upper == "SAVE" or upper == "CHANCE_SAVED":
		var save_sfx := _load_wav_stream("crowd_save.wav", false)
		if save_sfx != null:
			_sfx_player.stream = save_sfx
			_sfx_player.play()
	elif upper in ["FOUL", "YELLOW_CARD", "RED_CARD", "DISMISSAL", "PENALTY", "INJURY"]:
		var foul_sfx := _load_wav_stream("crowd_foul.wav", false)
		if foul_sfx != null:
			_sfx_player.stream = foul_sfx
			_sfx_player.play()

func play_fulltime_reaction(home_goals: int, away_goals: int, user_is_home: bool = true) -> void:
	play_whistle(true)
	var user_goals: int = home_goals if user_is_home else away_goals
	var opponent_goals: int = away_goals if user_is_home else home_goals
	var wav_name := "fulltime_draw.wav"
	if user_goals > opponent_goals:
		wav_name = "fulltime_win.wav"
		_last_reaction_tag = "FULLTIME_USER_WIN"
	elif user_goals < opponent_goals:
		wav_name = "fulltime_loss.wav"
		_last_reaction_tag = "FULLTIME_USER_LOSS"
	else:
		_last_reaction_tag = "FULLTIME_DRAW"
	var reaction := _load_wav_stream(wav_name, false)
	if reaction != null and _atmosphere_player != null:
		_atmosphere_player.stream = reaction
		_atmosphere_player.volume_db = linear_to_db(float(IMPORTANCE_LEVELS.get(_current_importance, 0.55)))
		_atmosphere_player.play()

func get_state_snapshot() -> Dictionary:
	return {
		"buses": [BUS_MASTER, BUS_MUSIC, BUS_ATMOSPHERE, BUS_SFX, BUS_COMMENTARY],
		"muted": _is_muted,
		"current_music_track": _current_music_track,
		"match_atmosphere_active": _match_atmosphere_active,
		"current_importance": _current_importance,
		"last_reaction_tag": _last_reaction_tag,
		"last_crowd_reaction": _last_crowd_reaction,
		"last_commentary_event": _last_commentary_event,
		"last_atmosphere_gain": _last_atmosphere_gain
	}
