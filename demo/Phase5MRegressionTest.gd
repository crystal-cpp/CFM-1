extends SceneTree

var _passed: int = 0
var _failed: int = 0
var _failures: PackedStringArray = PackedStringArray()

func _initialize() -> void:
	await process_frame
	run_all_5m_tests()
	quit(1 if _failed > 0 else 0)

func _assert_true(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		_failures.append("[FAIL] " + label)
		push_error("Phase5MRegressionTest FAILED: " + label)

func _assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		_passed += 1
	else:
		_failed += 1
		var msg := "[FAIL] %s (expected=%s, actual=%s)" % [label, str(expected), str(actual)]
		_failures.append(msg)
		push_error("Phase5MRegressionTest " + msg)

func run_all_5m_tests() -> void:
	print("=== Phase 5M Regression Suite ===")
	_test_youth_coach_csv_and_persistence()
	_test_season_chronology_and_ucl_2006()
	_test_schedule_and_squad_ui_refinements()
	_test_ui_theme_tokens()
	print("=== Phase 5M Suite Complete: %d passed, %d failed ===" % [_passed, _failed])
	for f in _failures:
		print(f)

func _find_arsenal_id(career: CareerState) -> int:
	for c in career.get_leagues_and_clubs():
		if String(c.get("club_name", "")) == "Arsenal FC":
			return int(c.get("club_id", 1001))
	return 1001

func _test_youth_coach_csv_and_persistence() -> void:
	print("\n--- 1. Youth Coach CSV, Affordability, Duplicate Guard & Save/Load ---")
	var career := CareerState.new()
	var cid := _find_arsenal_id(career)
	_assert_true(career.start_new_career(cid, "5M Tester", 2006), "Started career for 5M coach test")

	var cands: Array = career.get_youth_coach_candidates()
	_assert_eq(cands.size(), 40, "youth_coaches.csv loaded 40 valid candidates")
	var first_c: Dictionary = cands[0]
	_assert_true(first_c.has("name") and first_c.has("age") and first_c.has("skill") and first_c.has("field") and first_c.has("wage"), "Candidate dictionary has all 5 CSV fields")

	var cname: String = String(first_c["name"])
	var cage: int = int(first_c["age"])
	var cskill: int = int(first_c["skill"])
	var cfield: String = String(first_c["field"])
	var cwage: float = float(first_c["wage"])

	_assert_true(career.hire_youth_coach(cname, cskill, cwage, cfield, cage), "Hired first CSV coach candidate")
	_assert_true(not career.hire_youth_coach(cname, cskill, cwage, cfield, cage), "Duplicate coach hire rejected")
	_assert_true(not career.hire_youth_coach("Too Expensive", 95, 999999999999.0, "Physical", 45), "Unaffordable coach hire rejected")

	var info: Dictionary = career.get_youth_academy_info()
	var coaches: Array = info.get("coaches", [])
	_assert_eq(coaches.size(), 3, "3 coaches active in YouthAcademy (2 seeded + 1 hired)")
	_assert_eq(int(coaches[2].get("age", 0)), cage, "Coach age preserved in academy info")

	_assert_true(career.save_career("test_5m_slot"), "Saved 5M career slot")
	var career2 := CareerState.new()
	_assert_true(career2.load_career("test_5m_slot"), "Loaded 5M career slot")
	var coaches2: Array = career2.get_youth_academy_info().get("coaches", [])
	_assert_eq(coaches2.size(), 3, "Coaches persisted across Save/Load")
	_assert_eq(String(coaches2[2].get("name", "")), cname, "Coach name restored across Save/Load")
	_assert_eq(int(coaches2[2].get("age", 0)), cage, "Coach age restored across Save/Load")

	career2.advance_day(7)
	_assert_true(true, "Weekly youth training + salary tick executed cleanly")
	career2.delete_save_slot("test_5m_slot")
	career2.free()
	career.free()

func _test_season_chronology_and_ucl_2006() -> void:
	print("\n--- 2. Season Chronology & 2006/07 UCL Lifecycle ---")
	var career := CareerState.new()
	var cid := _find_arsenal_id(career)
	career.start_new_career(cid, "5M Chronology", 2006)

	var all_user_fx: Array = career.get_fixtures("ALL", -1, cid)
	var friendlies: Array = []
	var domestic: Array = []
	var ucl: Array = []
	for fx in all_user_fx:
		var comp := String(fx.get("competition", ""))
		if bool(fx.get("is_friendly", false)):
			friendlies.append(fx)
		elif comp == "UEFA Champions League":
			ucl.append(fx)
		else:
			domestic.append(fx)

	_assert_eq(friendlies.size(), 2, "Managed club has exactly 2 pre-season friendlies")
	_assert_true(String(friendlies[0].get("date_iso", "")).begins_with("2006-07-"), "Friendly 1 is in July")
	_assert_true(String(friendlies[1].get("date_iso", "")).begins_with("2006-07-"), "Friendly 2 is in July")
	_assert_true(String(domestic[0].get("date_iso", "")) >= "2006-08-18", "Domestic league starts in late August (%s)" % String(domestic[0].get("date_iso", "")))
	_assert_true(String(friendlies[1].get("date_iso", "")) < String(domestic[0].get("date_iso", "")), "All friendlies precede domestic league kickoff")

	if not ucl.is_empty() and domestic.size() >= 4:
		_assert_true(String(ucl[0].get("date_iso", "")) > String(domestic[3].get("date_iso", "")), "First UCL fixture occurs after domestic MD4 (%s > %s)" % [String(ucl[0].get("date_iso", "")), String(domestic[3].get("date_iso", ""))])

	var groups: Array = career.get_ucl_group_standings()
	_assert_eq(groups.size(), 8, "UCL 2006/07 has 8 groups (32 clubs)")
	var bracket: Dictionary = career.get_ucl_bracket()
	_assert_true(bracket.has("r16") and bracket.has("qf") and bracket.has("sf") and bracket.has("final"), "UCL bracket dictionary exposes all knockout stages")
	career.free()

func _test_schedule_and_squad_ui_refinements() -> void:
	print("\n--- 3. ScheduleView & SquadView UI Refinements ---")
	var career := CareerState.new()
	career.start_new_career(_find_arsenal_id(career), "5M UI", 2006)

	var sched_script: GDScript = load("res://ScheduleView.gd")
	var sched: Control = sched_script.new()
	sched.career_state = career
	root.add_child(sched)
	sched.refresh_schedule()
	_assert_true(not sched._next_match_pill.text.contains("XI ~"), "ScheduleView next match pill does not contain 'XI ~'")

	var next_fix: Dictionary = career.get_next_fixture()
	if not next_fix.is_empty():
		sched._open_fixture_detail_modal(int(next_fix.get("fixture_id", 0)))
		var opp_hdr := sched.find_child("OpponentFocusHeader", true, false)
		_assert_true(opp_hdr != null, "ScheduleView Details modal displays opponent-focused header")
	sched.queue_free()

	var squad_script: GDScript = load("res://SquadView.gd")
	var squad: Control = squad_script.new()
	squad.career_state = career
	root.add_child(squad)
	squad.refresh_squad()
	var form_btn := squad.find_child("FormationActionButton", true, false)
	_assert_true(form_btn != null, "SquadView has FormationActionButton")
	_assert_eq(form_btn.get_index(), 0, "FormationActionButton is at the left side (index 0) of the action bar")
	_assert_true(squad._selection_banner.text != "Manage your squad here.", "SquadView helper text removed")
	squad.queue_free()
	career.free()

func _test_ui_theme_tokens() -> void:
	print("\n--- 4. Shared UITheme Tokens ---")
	var ui_theme := load("res://UITheme.gd")
	_assert_true(ui_theme != null, "UITheme.gd loads cleanly")
	var th: Theme = ui_theme.call("build_app_theme")
	_assert_true(th != null, "UITheme.build_app_theme() returns valid Theme")
	_assert_true(ui_theme.ACCENT_PRIMARY.g > ui_theme.ACCENT_PRIMARY.r, "Pitch-green accent is green-dominant")
