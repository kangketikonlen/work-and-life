extends Node

# Central SoundManager autoload: crossfading BGM tracks + polyphonic SFX pool + mute toggle.

const BGM_PATHS := {
	"main_menu": "res://assets/audio/bgms/bgm_main_menu.wav",
	"opening": "res://assets/audio/bgms/bgm_opening.wav",
	"gameplay": "res://assets/audio/bgms/bgm_gameplay.wav",
	"darknet": "res://assets/audio/bgms/bgm_darknet.wav",
	"ending_good": "res://assets/audio/bgms/bgm_ending_good.wav",
	"ending_bad": "res://assets/audio/bgms/bgm_ending_bad.wav",
	"hangout_mom_r1": "res://assets/audio/songs/bgm_hangout_mom_r1.ogg",
	"hangout_mom_r2": "res://assets/audio/songs/bgm_hangout_mom_r2.ogg",
	"hangout_mom_r3": "res://assets/audio/songs/bgm_hangout_mom_r3.ogg",
	"hangout_mom_r4": "res://assets/audio/songs/bgm_hangout_mom_r4.ogg",
	"hangout_mom_r5": "res://assets/audio/songs/bgm_hangout_mom_r5.ogg",
	"hangout_raka_r1": "res://assets/audio/songs/bgm_hangout_raka_r1.ogg",
	"hangout_raka_r2": "res://assets/audio/songs/bgm_hangout_raka_r2.ogg",
	"hangout_raka_r3": "res://assets/audio/songs/bgm_hangout_raka_r3.ogg",
	"hangout_raka_r4": "res://assets/audio/songs/bgm_hangout_raka_r4.ogg",
	"hangout_raka_r5": "res://assets/audio/songs/bgm_hangout_raka_r5.ogg",
	"hangout_girlfriend_r1": "res://assets/audio/songs/bgm_hangout_girlfriend_r1.ogg",
	"hangout_girlfriend_r2": "res://assets/audio/songs/bgm_hangout_girlfriend_r2.ogg",
	"hangout_girlfriend_r3": "res://assets/audio/songs/bgm_hangout_girlfriend_r3.ogg",
	"hangout_girlfriend_r4": "res://assets/audio/songs/bgm_hangout_girlfriend_r4.ogg",
	"hangout_girlfriend_r5": "res://assets/audio/songs/bgm_hangout_girlfriend_r5.ogg",
	"hangout_client_r1": "res://assets/audio/songs/bgm_hangout_client_r1.ogg",
	"hangout_client_r2": "res://assets/audio/songs/bgm_hangout_client_r2.ogg",
	"hangout_client_r3": "res://assets/audio/songs/bgm_hangout_client_r3.ogg",
	"hangout_client_r4": "res://assets/audio/songs/bgm_hangout_client_r4.ogg",
	"hangout_client_r5": "res://assets/audio/songs/bgm_hangout_client_r5.ogg",
	"hangout_hacker_r1": "res://assets/audio/songs/bgm_hangout_hacker_r1.ogg",
	"hangout_hacker_r2": "res://assets/audio/songs/bgm_hangout_hacker_r2.ogg",
	"hangout_hacker_r3": "res://assets/audio/songs/bgm_hangout_hacker_r3.ogg",
	"hangout_hacker_r4": "res://assets/audio/songs/bgm_hangout_hacker_r4.ogg",
	"hangout_hacker_r5": "res://assets/audio/songs/bgm_hangout_hacker_r5.ogg"
}

const SFX_PATHS := {
	"key_click": "res://assets/audio/sfxs/sfx_key_click.wav",
	"mech_key_1": "res://assets/audio/sfxs/sfx_mech_key_1.wav",
	"mech_key_2": "res://assets/audio/sfxs/sfx_mech_key_2.wav",
	"mech_key_3": "res://assets/audio/sfxs/sfx_mech_key_3.wav",
	"mech_key_4": "res://assets/audio/sfxs/sfx_mech_key_4.wav",
	"mech_key_5": "res://assets/audio/sfxs/sfx_mech_key_5.wav",
	"mech_space": "res://assets/audio/sfxs/sfx_mech_space.wav",
	"mech_backspace": "res://assets/audio/sfxs/sfx_mech_backspace.wav",
	"key_err": "res://assets/audio/sfxs/sfx_key_err.wav",
	"bug_fix": "res://assets/audio/sfxs/sfx_bug_fix.wav",
	"message_chime": "res://assets/audio/sfxs/sfx_message_chime.wav",
	"ui_click": "res://assets/audio/sfxs/sfx_ui_click.wav",
	"cash": "res://assets/audio/sfxs/sfx_cash.wav",
	"vn_blip": "res://assets/audio/sfxs/sfx_vn_blip.wav",
	"deploy_success": "res://assets/audio/sfxs/sfx_deploy_success.wav",
	"deploy_bug": "res://assets/audio/sfxs/sfx_deploy_bug.wav",
	"phone_ring": "res://assets/audio/sfxs/sfx_phone_ring.wav",
	"glitch_shutdown": "res://assets/audio/sfxs/sfx_glitch_shutdown.wav"
}

const MECH_ALPHA_KEYS := ["mech_key_1", "mech_key_2", "mech_key_3", "mech_key_4", "mech_key_5"]
const BGM_VOLUME_DB := -10.0
const SFX_POOL_SIZE := 14

var is_muted: bool = false
var current_bgm_id: String = ""

var _stream_cache: Dictionary = {}
var _bgm_a: AudioStreamPlayer
var _bgm_b: AudioStreamPlayer
var _active_bgm: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _last_mech_idx: int = -1
var _fade_tween: Tween = null


func _ready() -> void:
	_bgm_a = AudioStreamPlayer.new()
	_bgm_a.name = "BGM_A"
	add_child(_bgm_a)

	_bgm_b = AudioStreamPlayer.new()
	_bgm_b.name = "BGM_B"
	add_child(_bgm_b)
	_active_bgm = _bgm_a

	for i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "SFX_%d" % i
		add_child(p)
		_sfx_pool.append(p)


func _load_audio(res_path: String, loop_enabled: bool) -> AudioStream:
	var cache_key := "%s|%s" % [res_path, str(loop_enabled)]
	if _stream_cache.has(cache_key):
		return _stream_cache[cache_key]

	var stream: AudioStream = null
	if ResourceLoader.exists(res_path):
		var loaded = load(res_path)
		if loaded is AudioStream:
			stream = loaded

	if stream == null:
		var abs_path := ProjectSettings.globalize_path(res_path)
		if FileAccess.file_exists(abs_path):
			if res_path.ends_with(".ogg"):
				var ogg := AudioStreamOggVorbis.load_from_file(abs_path)
				if ogg != null:
					stream = ogg
			else:
				var wav := AudioStreamWAV.load_from_file(abs_path)
				if wav != null:
					stream = wav

	if stream is AudioStreamWAV:
		var wav_stream: AudioStreamWAV = stream.duplicate()
		if loop_enabled:
			wav_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			var bytes_per_sample := 2 if wav_stream.format == AudioStreamWAV.FORMAT_16_BITS else 1
			var channels := 2 if wav_stream.stereo else 1
			wav_stream.loop_begin = 0
			wav_stream.loop_end = int(wav_stream.data.size() / max(1, bytes_per_sample * channels))
		else:
			wav_stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
		stream = wav_stream
	elif stream is AudioStreamOggVorbis:
		var ogg_stream: AudioStreamOggVorbis = stream.duplicate()
		ogg_stream.loop = loop_enabled
		stream = ogg_stream

	if stream != null:
		_stream_cache[cache_key] = stream
	return stream


func get_hangout_track_id(confidant_id: String, rank: int) -> String:
	var clamped_rank := clampi(rank, 1, 5)
	return "hangout_%s_r%d" % [confidant_id, clamped_rank]


func get_bgm_stream(track_id: String, loop_enabled: bool = false) -> AudioStream:
	if not BGM_PATHS.has(track_id):
		push_warning("SoundManager: Unknown BGM track '%s'" % track_id)
		return null
	return _load_audio(BGM_PATHS[track_id], loop_enabled)


func play_bgm(track_id: String, crossfade_s: float = 0.75) -> void:
	if track_id == current_bgm_id and _active_bgm.playing:
		return
	if not BGM_PATHS.has(track_id):
		push_warning("SoundManager: Unknown BGM track '%s'" % track_id)
		return

	var stream := _load_audio(BGM_PATHS[track_id], true)
	if stream == null:
		return

	current_bgm_id = track_id
	var outgoing := _active_bgm
	var incoming := _bgm_b if _active_bgm == _bgm_a else _bgm_a
	_active_bgm = incoming

	incoming.stream = stream
	var target_db := -80.0 if is_muted else BGM_VOLUME_DB
	incoming.volume_db = -45.0 if crossfade_s > 0.0 and not is_muted else target_db
	incoming.play()

	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()

	if crossfade_s > 0.0 and not is_muted:
		_fade_tween = create_tween().set_parallel(true)
		_fade_tween.tween_property(incoming, "volume_db", target_db, crossfade_s)
		if outgoing.playing:
			_fade_tween.tween_property(outgoing, "volume_db", -50.0, crossfade_s)
			_fade_tween.chain().tween_callback(outgoing.stop)
	else:
		outgoing.stop()


func stop_bgm(fade_s: float = 0.4) -> void:
	current_bgm_id = ""
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if fade_s > 0.0 and _active_bgm.playing:
		_fade_tween = create_tween()
		_fade_tween.tween_property(_active_bgm, "volume_db", -50.0, fade_s)
		_fade_tween.tween_callback(_active_bgm.stop)
	else:
		_bgm_a.stop()
		_bgm_b.stop()


func play_sfx(sfx_id: String, volume_db: float = -4.0, pitch_scale: float = 1.0) -> void:
	if is_muted or not SFX_PATHS.has(sfx_id):
		return
	var stream := _load_audio(SFX_PATHS[sfx_id], false)
	if stream == null:
		return

	var player := _sfx_pool[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % _sfx_pool.size()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch_scale
	player.play()


func play_typing_sfx(kind: String = "alpha", volume_db: float = -4.5) -> String:
	var chosen_id := "mech_key_1"
	var pitch := randf_range(0.96, 1.05)
	var vol := volume_db + randf_range(-1.0, 1.0)
	match kind:
		"space":
			chosen_id = "mech_space"
			pitch = randf_range(0.97, 1.03)
		"backspace":
			chosen_id = "mech_backspace"
			pitch = randf_range(0.96, 1.04)
		_:
			var next_idx := randi() % MECH_ALPHA_KEYS.size()
			if next_idx == _last_mech_idx:
				next_idx = (next_idx + 1 + (randi() % (MECH_ALPHA_KEYS.size() - 1))) % MECH_ALPHA_KEYS.size()
			_last_mech_idx = next_idx
			chosen_id = MECH_ALPHA_KEYS[next_idx]
	play_sfx(chosen_id, vol, pitch)
	return chosen_id


func set_muted(muted: bool) -> void:
	is_muted = muted
	if _active_bgm != null and _active_bgm.playing:
		_active_bgm.volume_db = -80.0 if is_muted else BGM_VOLUME_DB


func toggle_mute() -> bool:
	set_muted(not is_muted)
	return is_muted
