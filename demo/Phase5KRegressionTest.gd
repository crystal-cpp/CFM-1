extends SceneTree

var _passed: int = 0
var _failed: int = 0
var _failures: PackedStringArray = PackedStringArray()

func _initialize() -> void:
	await process_frame
	await run_all_5k_tests()
	quit(1 if _failed > 0 else 0)

func _assert_true(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		_failures.append("[FAIL] " + label)
		push_error("Phase5KRegressionTest FAILED: " + label)

func _assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		_passed += 1
	else:
		_failed += 1
		var msg := "[FAIL] %s (expected=%s, actual=%s)" % [label, str(expected), str(actual)]
		_failures.append(msg)
		push_error("Phase5KRegressionTest " + msg)

func run_all_5k_tests() -> void:
	print("=== Phase 5K Audio, Stadium Atmosphere, Commentary & Goal Celebration Suite ===")
	_test_audio_manager_buses_and_controls()
	_test_match_importance_handoff()
	await _test_goal_celebration_touchline_run()
	_test_commentary_token_resolution()
	_test_cup_importance_and_ui_controls()
	print("=== Phase 5K Suite Complete: %d passed, %d failed ===" % [_passed, _failed])
	for f in _failures:
		print(f)

func _test_audio_manager_buses_and_controls() -> void:
	print("\n--- 1. AudioManager Buses, Music & Atmosphere Scaling ---")
	var am := root.get_node_or_null("AudioManager")
	_assert_true(am != null, "AudioManager autoload is registered and active")
	if am == null:
		return
	for bus_name in ["Master", "Music", "Atmosphere", "SFX", "Commentary"]:
		_assert_true(AudioServer.get_bus_index(bus_name) >= 0, "AudioServer bus '%s' exists" % bus_name)

	am.call("play_menu_music")
	var snap: Dictionary = am.call("get_state_snapshot")
	_assert_eq(String(snap.get("current_music_track", "")), "menu_music.wav", "Menu music track active")

	am.call("play_career_music")
	snap = am.call("get_state_snapshot")
	_assert_eq(String(snap.get("current_music_track", "")), "career_music.wav", "Career music track active")

	am.call("start_match_atmosphere", "CUP_FINAL")
	snap = am.call("get_state_snapshot")
	_assert_true(bool(snap.get("match_atmosphere_active", false)), "Match atmosphere active")
	_assert_eq(String(snap.get("current_importance", "")), "CUP_FINAL", "Match importance tier set to CUP_FINAL")

	am.call("update_match_atmosphere", 0.5, false, false)
	snap = am.call("get_state_snapshot")
	var mid_gain: float = float(snap.get("last_atmosphere_gain", 0.0))
	am.call("update_match_atmosphere", 0.90, true, true)
	snap = am.call("get_state_snapshot")
	var peak_gain: float = float(snap.get("last_atmosphere_gain", 0.0))
	_assert_true(peak_gain >= mid_gain, "Dynamic atmosphere gain scales up in final-third danger/late stage")

	am.call("play_goal_reaction", true)
	snap = am.call("get_state_snapshot")
	_assert_eq(String(snap.get("last_reaction_tag", "")), "HOME_GOAL", "Home goal triggers HOME_GOAL reaction")
	_assert_eq(String(snap.get("last_crowd_reaction", "")), "HOME_ROAR", "Home goal triggers HOME_ROAR crowd reaction")

	am.call("play_goal_reaction", false)
	snap = am.call("get_state_snapshot")
	_assert_eq(String(snap.get("last_reaction_tag", "")), "AWAY_GOAL", "Away goal triggers distinct AWAY_GOAL reaction")
	_assert_eq(String(snap.get("last_crowd_reaction", "")), "AWAY_CHEER_HOME_GROAN", "Away goal triggers AWAY_CHEER_HOME_GROAN crowd reaction")

	am.call("play_fulltime_reaction", 2, 1, true)
	snap = am.call("get_state_snapshot")
	_assert_eq(String(snap.get("last_reaction_tag", "")), "FULLTIME_USER_WIN", "Managed home team win triggers victory reaction")

	am.call("play_fulltime_reaction", 1, 2, true)
	snap = am.call("get_state_snapshot")
	_assert_eq(String(snap.get("last_reaction_tag", "")), "FULLTIME_USER_LOSS", "Managed home team loss triggers defeat reaction")

	am.call("play_fulltime_reaction", 1, 2, false)
	snap = am.call("get_state_snapshot")
	_assert_eq(String(snap.get("last_reaction_tag", "")), "FULLTIME_USER_WIN", "Managed away team win triggers victory reaction")

	am.call("play_fulltime_reaction", 2, 1, false)
	snap = am.call("get_state_snapshot")
	_assert_eq(String(snap.get("last_reaction_tag", "")), "FULLTIME_USER_LOSS", "Managed away team loss triggers defeat reaction")

	am.call("play_fulltime_reaction", 1, 1, false)
	snap = am.call("get_state_snapshot")
	_assert_eq(String(snap.get("last_reaction_tag", "")), "FULLTIME_DRAW", "Fulltime draw reaction is side-independent")

	for ev in ["SAVE", "FOUL", "YELLOW_CARD", "RED_CARD", "SUBSTITUTION", "PENALTY", "OFFSIDE", "INJURY"]:
		am.call("play_commentary_cue", ev)
		snap = am.call("get_state_snapshot")
		_assert_eq(String(snap.get("last_commentary_event", "")), ev, "Commentary cue recorded for %s" % ev)

	am.call("stop_match_atmosphere")
	am.call("set_bus_volume", "Music", 0.5)
	_assert_true(absf(float(am.call("get_bus_volume", "Music")) - 0.5) < 0.01, "Music bus volume getter/setter works")

func _test_match_importance_handoff() -> void:
	print("\n--- 2. CareerState -> MatchEngine Match Importance Handoff ---")
	var career := CareerState.new()
	var pl_cid: int = 1001
	for c in career.get_leagues_and_clubs():
		if String(c.get("club_name", "")) == "Arsenal FC":
			pl_cid = int(c.get("club_id", 1001))
			break
	_assert_true(career.start_new_career(pl_cid, "5K Tester", 2006), "Started career for importance test")
	var eng := MatchEngine.new()
	root.add_child(eng)
	_assert_true(career.prepare_next_match_payload(eng), "prepare_next_match_payload() succeeded")
	_assert_true(not eng.get_match_importance().is_empty(), "MatchEngine received match_importance (%s)" % eng.get_match_importance())
	eng.set_match_importance("RIVALRY_DERBY")
	_assert_eq(eng.get_match_importance(), "RIVALRY_DERBY", "MatchEngine stores RIVALRY_DERBY importance")
	eng.queue_free()
	career.free()

func _test_goal_celebration_touchline_run() -> void:
	print("\n--- 3. MatchEngine GOAL_CELEBRATION 3.0-5.0s Touchline Run ---")
	var eng := MatchEngine.new()
	root.add_child(eng)
	eng.set_goal_celebration_duration(3.5)
	_assert_true(absf(eng.get_goal_celebration_duration() - 3.5) < 0.01, "Celebration duration set to 3.5s")
	eng.set_goal_celebration_duration(1.0)
	_assert_true(eng.get_goal_celebration_duration() >= 3.0, "Celebration duration clamped >= 3.0s")
	eng.set_goal_celebration_duration(9.0)
	_assert_true(eng.get_goal_celebration_duration() <= 5.0, "Celebration duration clamped <= 5.0s")
	eng.set_goal_celebration_duration(3.0)

	eng.start_match()
	eng.resume_from_goal_kickoff()
	# Trigger an attack chance and resolve a goal
	eng.trigger_wide_range_chance(true)
	eng.resolve_manual_scenario(true, true)
	_assert_true(eng.is_in_goal_celebration(), "Scoring a goal enters GOAL_CELEBRATION state")
	_assert_true(eng.get_celebration_timer() >= 2.9, "Celebration timer starts >= 3.0s")
	var scorer_idx: int = eng.get_celebrating_scorer_index()
	_assert_true(scorer_idx >= 0 and scorer_idx < 22, "Celebrating scorer index is valid (%d)" % scorer_idx)
	var start_pos: Vector2 = Vector2(eng.get_player_positions()[scorer_idx])
	var target_pos: Vector2 = eng.get_celebration_target()

	# Advance ~0.8s via real physics frames and verify scorer moves toward touchline target
	for _i in range(48):
		await physics_frame
	var mid_pos: Vector2 = Vector2(eng.get_player_positions()[scorer_idx])
	_assert_true(mid_pos.distance_to(target_pos) < start_pos.distance_to(target_pos), "Goalscorer sprints toward touchline/corner flag")
	_assert_true(eng.is_in_goal_celebration(), "Still celebrating mid-window")

	# Advance remaining celebration time (or skip_goal_celebration after verifying timer decreased)
	_assert_true(eng.get_celebration_timer() < 2.9, "Celebration timer ticks down during celebration")
	eng.skip_goal_celebration()
	_assert_true(not eng.is_in_goal_celebration(), "Celebration completes cleanly")
	_assert_true(eng.is_waiting_for_kickoff_resume(), "Engine resets to kickoff wait after celebration ends")
	eng.queue_free()

func _test_commentary_token_resolution() -> void:
	print("\n--- 4. MatchHUD Commentary [HOME]/[AWAY] Token Resolution ---")
	var hud_script: GDScript = load("res://MatchHUD.gd")
	var hud: Control = hud_script.new()
	root.add_child(hud)
	hud.set_team_names("Arsenal FC", "Chelsea FC")
	hud._on_match_event_logged(23, "GOAL", true, "Thierry Henry", "[HOME] strike through Thierry Henry!")
	var last_line: String = String(hud._commentary_history[hud._commentary_history.size() - 1])
	_assert_true(not last_line.contains("[HOME]") and not last_line.contains("[AWAY]"), "No raw [HOME]/[AWAY] placeholders in commentary: %s" % last_line)
	_assert_true(last_line.contains("Arsenal FC"), "Commentary resolves home club name: %s" % last_line)
	hud._on_goal_scored(1, 0, true)
	_assert_true(hud._top_bar_style != null, "MatchHUD top bar style initialized for scoreboard pulse")
	hud.queue_free()

func _test_cup_importance_and_ui_controls() -> void:
	print("\n--- 5. Cup Importance Classifier & CareerShell Per-Bus Controls ---")
	var career := CareerState.new()
	var pl_cid: int = 1001
	for c in career.get_leagues_and_clubs():
		if String(c.get("club_name", "")) == "Arsenal FC":
			pl_cid = int(c.get("club_id", 1001))
			break
	career.start_new_career(pl_cid, "5K Classifier Tester", 2006)
	var eng := MatchEngine.new()
	root.add_child(eng)
	# Verify ordinary cup round is not CUP_FINAL if fixtures exist, and verify CareerState helper
	var cs_script: GDScript = load("res://CareerState.gd")
	if cs_script != null:
		var cs_gd: Variant = cs_script.new()
		var cup_r3: Dictionary = cs_gd.call("get_match_importance", { "competition": "FA Cup Round 3", "matchday": 1 })
		_assert_true(String(cup_r3.get("tier", "")) != "CUP_FINAL", "Ordinary cup round not misclassified as CUP_FINAL")
	eng.queue_free()
	career.free()

	var shell_script: GDScript = load("res://CareerShell.gd")
	var shell: Control = shell_script.new()
	root.add_child(shell)
	for bname in ["Master", "Music", "Atmosphere", "SFX", "Commentary"]:
		var slider := shell.find_child("BusSlider_" + bname, true, false)
		_assert_true(slider != null, "CareerShell Manager modal has %s volume slider" % bname)
	_assert_true(shell.find_child("ModalMuteCheck", true, false) != null, "CareerShell Manager modal has Mute All checkbox")
	shell.queue_free()
