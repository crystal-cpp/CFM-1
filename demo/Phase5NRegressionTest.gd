extends SceneTree

var _passed: int = 0
var _failed: int = 0
var _failures: PackedStringArray = PackedStringArray()

func _initialize() -> void:
	await process_frame
	run_all_5n_tests()
	quit(1 if _failed > 0 else 0)

func _assert_true(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		_failures.append("[FAIL] " + label)
		push_error("Phase5NRegressionTest FAILED: " + label)

func _assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		_passed += 1
	else:
		_failed += 1
		var msg := "[FAIL] %s (expected=%s, actual=%s)" % [label, str(expected), str(actual)]
		_failures.append(msg)
		push_error("Phase5NRegressionTest " + msg)

func run_all_5n_tests() -> void:
	print("=== Phase 5N MatchConclusion & Result Accounting Suite ===")
	_test_authoritative_events_and_potm()
	_test_friendly_history_only_and_league_accounting()
	_test_match_conclusion_ui()
	print("=== Phase 5N Suite Complete: %d passed, %d failed ===" % [_passed, _failed])
	for f in _failures:
		print(f)

func _find_arsenal_id(career: CareerState) -> int:
	for c in career.get_leagues_and_clubs():
		if String(c.get("club_name", "")) == "Arsenal FC":
			return int(c.get("club_id", 1001))
	return 1001

func _test_authoritative_events_and_potm() -> void:
	print("\n--- 1. Authoritative MatchEngine Events & POTM ---")
	var eng := MatchEngine.new()
	root.add_child(eng)
	eng.start_match()
	eng.resume_from_goal_kickoff()
	eng.trigger_wide_range_chance(true)
	eng.resolve_manual_scenario(true, true)

	var evs: Array = eng.get_match_events()
	var has_goal: bool = false
	for ev in evs:
		if String(ev.get("type", "")) == "goal":
			has_goal = true
			break
	_assert_true(has_goal, "MatchEngine.get_match_events() recorded authoritative goal event")

	var potm: Dictionary = eng.get_player_of_the_match()
	_assert_true(not String(potm.get("name", "")).is_empty(), "POTM has player name")
	_assert_true(not String(potm.get("basis", "")).is_empty(), "POTM has transparent contribution basis")
	eng.queue_free()

func _test_friendly_history_only_and_league_accounting() -> void:
	print("\n--- 2. Friendly History-Only & Domestic League Accounting ---")
	var career := CareerState.new()
	var cid := _find_arsenal_id(career)
	_assert_true(career.start_new_career(cid, "5N Tester", 2006), "Started career for 5N accounting test")

	# 1. Play July friendly
	var next_fix: Dictionary = career.get_next_fixture()
	_assert_true(bool(next_fix.get("is_friendly", false)), "First fixture is a pre-season friendly")
	var friendly_id: int = int(next_fix.get("fixture_id", -1))

	var eng := MatchEngine.new()
	root.add_child(eng)
	_assert_true(career.prepare_next_match_payload(eng), "Prepared friendly payload")
	eng.start_match()
	eng.resume_from_goal_kickoff()
	eng.trigger_wide_range_chance(true)
	eng.resolve_manual_scenario(true, true)
	_assert_true(career.commit_match_result(eng, friendly_id), "Committed friendly result")
	_assert_true(not career.commit_match_result(eng, friendly_id), "Duplicate commit for friendly rejected")

	# Verify league standings remain 0 played after friendly
	var standings: Array = career.get_league_standings()
	var user_played: int = -1
	for row in standings:
		if int(row.get("club_id", 0)) == cid:
			user_played = int(row.get("played", -1))
			break
	_assert_eq(user_played, 0, "Friendly does not increment domestic league played count")

	var f_det: Dictionary = career.get_fixture_details(friendly_id)
	_assert_true(bool(f_det.get("played", false)), "Friendly recorded as played in fixture archive")
	_assert_true((f_det.get("events", []) as Array).size() >= 1, "Authoritative goal event stored on fixture")

	# 2. Advance to first competitive league fixture and commit result
	var league_fix: Dictionary = {}
	for _step in range(10):
		career.advance_to_next_matchday()
		var nf: Dictionary = career.get_next_fixture()
		if nf.is_empty():
			break
		if not bool(nf.get("is_friendly", false)):
			league_fix = nf
			break
		# Commit second friendly too
		var e2 := MatchEngine.new()
		root.add_child(e2)
		career.prepare_next_match_payload(e2)
		e2.start_match()
		career.commit_match_result(e2, int(nf.get("fixture_id", -1)))
		e2.queue_free()

	_assert_true(not league_fix.is_empty(), "Reached competitive domestic league fixture")
	var lg_id: int = int(league_fix.get("fixture_id", -1))
	var e_lg := MatchEngine.new()
	root.add_child(e_lg)
	_assert_true(career.prepare_next_match_payload(e_lg), "Prepared league match payload")
	e_lg.start_match()
	e_lg.resume_from_goal_kickoff()
	e_lg.trigger_wide_range_chance(true)
	e_lg.resolve_manual_scenario(true, true)
	_assert_true(career.commit_match_result(e_lg, lg_id), "Committed league match result")
	_assert_true(not career.commit_match_result(e_lg, lg_id), "Duplicate league commit rejected")

	var standings_after: Array = career.get_league_standings()
	var u_row: Dictionary = {}
	for row in standings_after:
		if int(row.get("club_id", 0)) == cid:
			u_row = row
			break
	_assert_eq(int(u_row.get("played", 0)), 1, "League match increments played to 1")
	var expected_pts: int = 3 if int(u_row.get("won", 0)) == 1 else (1 if int(u_row.get("drawn", 0)) == 1 else 0)
	_assert_eq(int(u_row.get("points", -1)), expected_pts, "League points match 3/1/0 rule")

	# Save/Load round-trip
	_assert_true(career.save_career("test_5n_slot"), "Saved 5N career slot")
	var career2 := CareerState.new()
	_assert_true(career2.load_career("test_5n_slot"), "Loaded 5N career slot")
	var det2: Dictionary = career2.get_fixture_details(lg_id)
	_assert_true(bool(det2.get("played", false)), "League fixture played state persisted across Save/Load")
	career2.delete_save_slot("test_5n_slot")

	e_lg.queue_free()
	eng.queue_free()
	career2.free()
	career.free()

func _test_match_conclusion_ui() -> void:
	print("\n--- 3. Dedicated MatchConclusion UI ---")
	var mc_script: GDScript = load("res://MatchConclusion.gd")
	var mc: Control = mc_script.new()
	root.add_child(mc)

	var fired_count: Array[int] = [0]
	mc.connect("continue_pressed", func(_s: Dictionary) -> void: fired_count[0] += 1)

	mc.call("show_conclusion", {
		"competition": "Premier League",
		"home_club": "Arsenal FC",
		"away_club": "Chelsea FC",
		"home_goals": 2,
		"away_goals": 1,
		"potm": { "name": "Thierry Henry", "position": "ST", "club_name": "Arsenal FC", "rating": 9.2, "basis": "Goals: 2, Assists: 0" },
		"events": [
			{ "minute": 14, "type": "goal", "is_home": true, "player_name": "Thierry Henry", "assist_name": "Cesc Fabregas" },
			{ "minute": 67, "type": "yellow_card", "is_home": false, "player_name": "John Terry" }
		],
		"stats": { "home_possession": 56, "away_possession": 44 }
	})

	var score_lbl := mc.find_child("ConclusionScoreLabel", true, false) as Label
	_assert_true(score_lbl != null and score_lbl.text.contains("Arsenal FC") and score_lbl.text.contains("2  -  1"), "MatchConclusion displays final scoreline")
	var potm_lbl := mc.find_child("ConclusionPotmLabel", true, false) as Label
	_assert_true(potm_lbl != null and potm_lbl.text.contains("Thierry Henry"), "MatchConclusion displays POTM")

	var cont_btn := mc.find_child("ContinueToCareerButton", true, false) as Button
	_assert_true(cont_btn != null, "ContinueToCareerButton exists")
	cont_btn.emit_signal("pressed")
	cont_btn.emit_signal("pressed")
	_assert_eq(fired_count[0], 1, "Continue button emits continue_pressed exactly once (double-click guarded)")
	mc.queue_free()
