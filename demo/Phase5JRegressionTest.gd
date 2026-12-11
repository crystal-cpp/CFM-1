extends SceneTree

var _passed: int = 0
var _failed: int = 0
var _failures: PackedStringArray = PackedStringArray()

func _init() -> void:
	run_all_5j_tests()
	quit(1 if _failed > 0 else 0)

func _assert_true(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		_failures.append("[FAIL] " + label)
		push_error("Phase5JRegressionTest FAILED: " + label)

func _assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		_passed += 1
	else:
		_failed += 1
		var msg := "[FAIL] %s (expected=%s, actual=%s)" % [label, str(expected), str(actual)]
		_failures.append(msg)
		push_error("Phase5JRegressionTest " + msg)

func run_all_5j_tests() -> void:
	print("=== Phase 5J Youth Academy, Visibility Gate, Captain, Wage & Contract Suite ===")
	_test_youth_academy_integrity()
	_test_nhha72528_visibility_gate()
	_test_default_captain_and_override()
	_test_wage_contract_sync_and_payroll()
	_test_squad_view_blank_deselection()
	print("=== Phase 5J Suite Complete: %d passed, %d failed ===" % [_passed, _failed])
	for f in _failures:
		print(f)

func _test_youth_academy_integrity() -> void:
	print("\n--- 1. Youth Academy Data Integrity & Top-up ---")
	var career := CareerState.new()
	var clubs: Array = career.get_leagues_and_clubs()
	var eng_cid: int = 1001
	for c in clubs:
		if String(c.get("country", "")) == "England" and not bool(c.get("is_locked", false)):
			eng_cid = int(c.get("club_id", 1001))
			break

	var ok: bool = career.start_new_career(eng_cid, "5J Tester", 2006)
	_assert_true(ok, "Started career for English club %d" % eng_cid)

	var prospects: Array = career.get_youth_prospects()
	_assert_true(prospects.size() >= 9, "Youth academy topped up to at least 9 prospects (got %d)" % prospects.size())

	var banned := {
		"Nguyen Van Son": true,
		"Doan Van Tuan": true,
		"Tran Hoang Long": true,
		"Pham Duc Huy": true,
		"Le Minh Quang": true,
		"Nguyen Tien Phat": true
	}
	var seen_ids := {}
	var has_banned := false
	var has_vn_for_eng := false
	for p in prospects:
		var pname := String(p.get("name", ""))
		var pid := int(p.get("id", -1))
		var ovr := int(p.get("ovr", p.get("overall", 0)))
		var nat := String(p.get("nationality", ""))
		if banned.has(pname):
			has_banned = true
		_assert_true(pid > 0 and not seen_ids.has(pid), "Prospect %s has unique valid ID (%d)" % [pname, pid])
		seen_ids[pid] = true
		_assert_true(ovr >= 45 and ovr <= 70, "Prospect %s OVR in valid youth bounds (%d)" % [pname, ovr])
		if nat == "Vietnam" or banned.has(pname):
			has_vn_for_eng = true

	_assert_true(not has_banned, "Six hardcoded Vietnamese youth seeds are removed")
	_assert_true(not has_vn_for_eng, "English club academy does not receive unsynchronized Vietnamese-only additions")

	var initial_count := prospects.size()
	career.advance_day(7)
	_assert_eq(career.get_youth_prospects().size(), initial_count, "7-day progression does not duplicate youth prospects")

	_assert_true(career.save_career("test_5j_youth"), "Saved career for youth reload check")
	var loaded := CareerState.new()
	_assert_true(loaded.load_career("test_5j_youth"), "Loaded career for youth reload check")
	_assert_eq(loaded.get_youth_prospects().size(), initial_count, "Save/Load does not duplicate youth prospects")
	loaded.free()
	career.free()

func _test_nhha72528_visibility_gate() -> void:
	print("\n--- 2. NHHA72528 Visibility Gate ---")
	var career := CareerState.new()
	var pl_cid: int = -1
	for c in career.get_leagues_and_clubs():
		if String(c.get("league", "")) == "Premier League" and int(c.get("club_id", 0)) != 1098:
			pl_cid = int(c.get("club_id", -1))
			break
	_assert_true(pl_cid > 0, "Found non-11A7 Premier League club (%d)" % pl_cid)
	_assert_true(career.start_new_career(pl_cid, "Gate Tester", 2006), "Started Premier League career")

	if not career.is_tuesday_league_unlocked():
		_assert_true(career.is_club_locked(1098), "Club 11A7 (1098) is locked before NHHA72528")
		var browsable_locked: Array = career.get_browsable_clubs()
		var found_11a7 := false
		for bc in browsable_locked:
			if int(bc.get("club_id", 0)) == 1098:
				found_11a7 = true
		_assert_true(not found_11a7, "get_browsable_clubs() hides 11A7 before NHHA72528")

		var search_locked: Array = career.search_players("11A7", "", 0, 50)
		_assert_eq(search_locked.size(), 0, "search_players('11A7') returns 0 players before NHHA72528")
		var search_player_locked: Array = career.search_players("Hoang Anh Pham", "", 0, 50)
		_assert_eq(search_player_locked.size(), 0, "search_players('Hoang Anh Pham') returns 0 before NHHA72528")

	# Domestic league participation must NOT be blocked
	var standings: Array = career.get_league_standings()
	var in_standings := false
	for row in standings:
		if int(row.get("club_id", 0)) == 1098:
			in_standings = true
	_assert_true(in_standings, "11A7 still participates in Premier League standings while locked")

	var res: Dictionary = career.redeem_promo_code("NHHA72528")
	_assert_true(bool(res.get("ok", false)), "Redeeming NHHA72528 succeeds")
	_assert_true(not career.is_club_locked(1098), "Club 11A7 (1098) is unlocked after NHHA72528")
	var search_unlocked: Array = career.search_players("11A7", "", 0, 50)
	_assert_true(search_unlocked.size() > 0, "search_players('11A7') returns players after NHHA72528 (got %d)" % search_unlocked.size())
	career.free()

func _find_major_club_id(career: CareerState) -> int:
	for c in career.get_leagues_and_clubs():
		if String(c.get("club_name", "")) == "Arsenal FC":
			return int(c.get("club_id", 1001))
	for c in career.get_leagues_and_clubs():
		if String(c.get("league", "")) == "Premier League" and not bool(c.get("is_locked", false)):
			return int(c.get("club_id", 1001))
	return 1001

func _test_default_captain_and_override() -> void:
	print("\n--- 3. Highest-OVR Default Captain & Manual Override ---")
	var career := CareerState.new()
	var cid := _find_major_club_id(career)
	_assert_true(career.start_new_career(cid, "Captain Tester", 2006), "Started career for captain test")
	var squad: Array = career.get_club_squad(cid)
	var max_xi_ovr := -1
	for i in range(mini(11, squad.size())):
		max_xi_ovr = maxi(max_xi_ovr, int(squad[i].get("ovr", squad[i].get("overall", 0))))

	var cap_id: int = career.get_club_captain(cid)
	var cap_prof: Dictionary = career.get_player_profile(cap_id)
	_assert_eq(int(cap_prof.get("ovr", cap_prof.get("overall", -1))), max_xi_ovr, "Default captain has highest OVR in Starting XI (%d)" % max_xi_ovr)

	var alt_pid: int = int(squad[1].get("id", -1))
	if alt_pid == cap_id and squad.size() > 2:
		alt_pid = int(squad[2].get("id", -1))
	_assert_true(career.set_club_captain(cid, alt_pid), "Manually set captain to player %d" % alt_pid)

	# Swap two bench/XI players (or set_starting_xi) and confirm manual captain persists
	var xi_ids := PackedInt32Array()
	for i in range(mini(11, squad.size())):
		xi_ids.append(int(squad[i].get("id", -1)))
	career.set_starting_xi(cid, xi_ids)
	_assert_eq(career.get_club_captain(cid), alt_pid, "Manual captain preserved after set_starting_xi()")

	_assert_true(career.save_career("test_5j_cap"), "Saved career for captain check")
	var loaded := CareerState.new()
	_assert_true(loaded.load_career("test_5j_cap"), "Loaded career for captain check")
	_assert_eq(loaded.get_club_captain(cid), alt_pid, "Manual captain preserved across Save/Load")
	loaded.free()
	career.free()

func _test_wage_contract_sync_and_payroll() -> void:
	print("\n--- 4. Contract CSV Sync, Age-37 Cap & Weekly Payroll ---")
	var career := CareerState.new()
	var cid := _find_major_club_id(career)
	_assert_true(career.start_new_career(cid, "Finance Tester", 2006), "Started career for wage/contract test")
	var squad: Array = career.get_club_squad(cid)
	var distinct_contracts := {}
	for p in squad:
		distinct_contracts[int(p.get("contract_years", 0))] = true
	_assert_true(distinct_contracts.size() > 1, "Contract years loaded from CSV (not all hardcoded to 3)")

	# Test contract update & age-37 cap
	var older_pid: int = -1
	var younger_pid: int = -1
	for p in squad:
		var age := int(p.get("age", 25))
		if age >= 35 and older_pid < 0:
			older_pid = int(p.get("id", -1))
		if age <= 28 and younger_pid < 0:
			younger_pid = int(p.get("id", -1))

	if younger_pid > 0:
		_assert_true(career.update_player_contract(younger_pid, 5, 42000), "Updated younger player contract to 5y / $42k")
		var prof_y: Dictionary = career.get_player_profile(younger_pid)
		_assert_eq(int(prof_y.get("contract_years", 0)), 5, "Contract write-back persisted 5 years")
		_assert_eq(int(prof_y.get("wage", 0)), 42000, "Wage write-back persisted $42,000")

	if older_pid > 0:
		var prof_o_before: Dictionary = career.get_player_profile(older_pid)
		var age_o := int(prof_o_before.get("age", 35))
		var expected_max := maxi(1, 37 - age_o)
		career.update_player_contract(older_pid, 5, -1)
		var prof_o_after: Dictionary = career.get_player_profile(older_pid)
		_assert_true(int(prof_o_after.get("contract_years", 99)) <= expected_max, "Age-37 cap enforced for age %d (got %dy)" % [age_o, int(prof_o_after.get("contract_years", 99))])

	var fin_before: Dictionary = career.get_finances()
	var bal_before: int = int(fin_before.get("total_balance", 0))
	var wage_bill: int = int(fin_before.get("weekly_wage_bill", 0))
	_assert_true(wage_bill > 0, "Weekly wage bill > 0 (%d)" % wage_bill)
	career.advance_day(7)
	var fin_after: Dictionary = career.get_finances()
	var bal_after: int = int(fin_after.get("total_balance", 0))
	_assert_true(bal_after < bal_before, "Weekly payroll deducted from total_balance after 7 days")
	career.free()

func _test_squad_view_blank_deselection() -> void:
	print("\n--- 5. SquadView Blank-Space Deselection ---")
	var sv_script: GDScript = load("res://SquadView.gd")
	var sv: Control = sv_script.new()
	root.add_child(sv)
	var career := CareerState.new()
	career.start_new_career(1001, "UI Tester", 2006)
	sv.career_state = career
	sv.refresh_squad()
	var squad: Array = career.get_club_squad(1001)
	var pid: int = int(squad[1].get("id", -1))
	sv._on_player_clicked(pid)
	_assert_eq(sv._selected_player_id, pid, "Player selected in SquadView")
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	sv._on_blank_area_gui_input(ev)
	_assert_eq(sv._selected_player_id, -1, "Blank-space click clears SquadView selection")
	sv.queue_free()
	career.free()
