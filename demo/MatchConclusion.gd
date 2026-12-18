class_name MatchConclusion
extends Control

signal continue_pressed(summary: Dictionary)

var _ui_built: bool = false
var _last_summary: Dictionary = {}
var _continue_dispatched: bool = false

var _comp_lbl: Label
var _score_lbl: Label
var _extra_lbl: Label
var _potm_title_lbl: Label
var _potm_basis_lbl: Label
var _events_vbox: VBoxContainer
var _cards_vbox: VBoxContainer
var _injuries_vbox: VBoxContainer
var _stats_lbl: Label
var _continue_btn: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ensure_ui_built()

func _ensure_ui_built() -> void:
	if _ui_built:
		return
	_ui_built = true

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.024, 0.035, 0.055, 0.98)
	add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 28.0
	scroll.offset_top = 20.0
	scroll.offset_right = -28.0
	scroll.offset_bottom = -20.0
	add_child(scroll)

	var root_vb := VBoxContainer.new()
	root_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.add_theme_constant_override("separation", 14)
	scroll.add_child(root_vb)

	# 1. Scoreboard Header Card
	var hdr_card := _make_card(Color(0.043, 0.063, 0.106, 0.98), Color(0.063, 0.675, 0.518, 0.85))
	root_vb.add_child(hdr_card)
	var hdr_vb := VBoxContainer.new()
	hdr_vb.add_theme_constant_override("separation", 6)
	hdr_card.add_child(hdr_vb)

	_comp_lbl = Label.new()
	_comp_lbl.name = "ConclusionCompetitionLabel"
	_comp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_comp_lbl.add_theme_color_override("font_color", Color(0.114, 0.820, 0.631))
	_comp_lbl.add_theme_font_size_override("font_size", 13)
	hdr_vb.add_child(_comp_lbl)

	_score_lbl = Label.new()
	_score_lbl.name = "ConclusionScoreLabel"
	_score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score_lbl.add_theme_color_override("font_color", Color.WHITE)
	_score_lbl.add_theme_font_size_override("font_size", 26)
	hdr_vb.add_child(_score_lbl)

	_extra_lbl = Label.new()
	_extra_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_extra_lbl.add_theme_color_override("font_color", Color(0.898, 0.690, 0.255))
	_extra_lbl.add_theme_font_size_override("font_size", 12)
	_extra_lbl.visible = false
	hdr_vb.add_child(_extra_lbl)

	# 2. Player of the Match Card
	var potm_card := _make_card(Color(0.055, 0.088, 0.145, 0.96), Color(0.898, 0.690, 0.255, 0.80))
	root_vb.add_child(potm_card)
	var potm_vb := VBoxContainer.new()
	potm_vb.add_theme_constant_override("separation", 4)
	potm_card.add_child(potm_vb)

	var potm_hdr := Label.new()
	potm_hdr.text = "PLAYER OF THE MATCH"
	potm_hdr.add_theme_color_override("font_color", Color(0.898, 0.690, 0.255))
	potm_hdr.add_theme_font_size_override("font_size", 12)
	potm_vb.add_child(potm_hdr)

	_potm_title_lbl = Label.new()
	_potm_title_lbl.name = "ConclusionPotmLabel"
	_potm_title_lbl.add_theme_color_override("font_color", Color.WHITE)
	_potm_title_lbl.add_theme_font_size_override("font_size", 16)
	potm_vb.add_child(_potm_title_lbl)

	_potm_basis_lbl = Label.new()
	_potm_basis_lbl.name = "ConclusionPotmBasisLabel"
	_potm_basis_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_potm_basis_lbl.add_theme_color_override("font_color", Color(0.75, 0.84, 0.95))
	_potm_basis_lbl.add_theme_font_size_override("font_size", 12)
	potm_vb.add_child(_potm_basis_lbl)

	# 3. Columns: Goals & Timeline | Discipline & Injuries
	var mid_grid := HBoxContainer.new()
	mid_grid.add_theme_constant_override("separation", 14)
	root_vb.add_child(mid_grid)

	var goals_card := _make_card()
	goals_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_grid.add_child(goals_card)
	var g_vb := VBoxContainer.new()
	g_vb.add_theme_constant_override("separation", 6)
	goals_card.add_child(g_vb)
	var g_hdr := Label.new()
	g_hdr.text = "GOAL SCORERS"
	g_hdr.add_theme_color_override("font_color", Color(0.114, 0.820, 0.631))
	g_hdr.add_theme_font_size_override("font_size", 13)
	g_vb.add_child(g_hdr)
	_events_vbox = VBoxContainer.new()
	_events_vbox.add_theme_constant_override("separation", 4)
	g_vb.add_child(_events_vbox)

	var disc_card := _make_card()
	disc_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_grid.add_child(disc_card)
	var d_vb := VBoxContainer.new()
	d_vb.add_theme_constant_override("separation", 6)
	disc_card.add_child(d_vb)
	var d_hdr := Label.new()
	d_hdr.text = "CARDS & INJURIES"
	d_hdr.add_theme_color_override("font_color", Color(0.898, 0.690, 0.255))
	d_hdr.add_theme_font_size_override("font_size", 13)
	d_vb.add_child(d_hdr)
	_cards_vbox = VBoxContainer.new()
	_cards_vbox.add_theme_constant_override("separation", 4)
	d_vb.add_child(_cards_vbox)
	_injuries_vbox = VBoxContainer.new()
	_injuries_vbox.add_theme_constant_override("separation", 4)
	d_vb.add_child(_injuries_vbox)

	# 4. Match Stats Card
	var stats_card := _make_card()
	root_vb.add_child(stats_card)
	var s_vb := VBoxContainer.new()
	s_vb.add_theme_constant_override("separation", 6)
	stats_card.add_child(s_vb)
	var s_hdr := Label.new()
	s_hdr.text = "MATCH STATISTICS"
	s_hdr.add_theme_color_override("font_color", Color(0.45, 0.78, 1.0))
	s_hdr.add_theme_font_size_override("font_size", 13)
	s_vb.add_child(s_hdr)
	_stats_lbl = Label.new()
	_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stats_lbl.add_theme_color_override("font_color", Color(0.86, 0.92, 0.98))
	_stats_lbl.add_theme_font_size_override("font_size", 12)
	s_vb.add_child(_stats_lbl)

	# 5. Primary Action: Continue to Main Management View
	_continue_btn = Button.new()
	_continue_btn.name = "ContinueToCareerButton"
	_continue_btn.text = "Continue to Main Management View"
	_continue_btn.custom_minimum_size = Vector2(280, 44)
	_continue_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_continue_btn.focus_mode = Control.FOCUS_NONE
	_style_btn(_continue_btn, Color(0.063, 0.45, 0.34, 0.96), Color(0.114, 0.820, 0.631, 0.95))
	_continue_btn.pressed.connect(_on_continue_pressed)
	root_vb.add_child(_continue_btn)

func show_conclusion(summary: Dictionary) -> void:
	_ensure_ui_built()
	_last_summary = summary.duplicate(true)
	_continue_dispatched = false
	if _continue_btn != null:
		_continue_btn.disabled = false

	var home_name: String = String(summary.get("home_club", "Home"))
	var away_name: String = String(summary.get("away_club", "Away"))
	var hg: int = int(summary.get("home_goals", 0))
	var ag: int = int(summary.get("away_goals", 0))
	var comp: String = String(summary.get("competition", "Full Time"))

	_comp_lbl.text = "%s — FULL TIME" % comp.to_upper()
	_score_lbl.text = "%s   %d  -  %d   %s" % [home_name, hg, ag, away_name]

	var went_et: bool = bool(summary.get("went_to_extra_time", false))
	var went_pk: bool = bool(summary.get("went_to_penalties", false))
	if went_pk:
		_extra_lbl.text = "After Extra Time & Penalties (%d - %d)" % [int(summary.get("home_penalty_score", 0)), int(summary.get("away_penalty_score", 0))]
		_extra_lbl.visible = true
	elif went_et:
		_extra_lbl.text = "After Extra Time"
		_extra_lbl.visible = true
	else:
		_extra_lbl.visible = false

	var potm: Dictionary = summary.get("potm", {})
	if potm.is_empty():
		_potm_title_lbl.text = "Not Awarded"
		_potm_basis_lbl.text = ""
	else:
		_potm_title_lbl.text = "%s (%s · %s) — Rating %.1f" % [
			String(potm.get("name", "Player")),
			String(potm.get("position", "")),
			String(potm.get("club_name", "")),
			float(potm.get("rating", 7.0))
		]
		_potm_basis_lbl.text = String(potm.get("basis", ""))

	for ch in _events_vbox.get_children():
		ch.queue_free()
	for ch in _cards_vbox.get_children():
		ch.queue_free()
	for ch in _injuries_vbox.get_children():
		ch.queue_free()

	var events: Array = summary.get("events", [])
	var goal_count: int = 0
	var card_count: int = 0
	for ev_v in events:
		if not ev_v is Dictionary:
			continue
		var ev: Dictionary = ev_v
		var ev_type: String = String(ev.get("type", "")).to_lower()
		var minute: int = int(ev.get("minute", 1))
		var is_home: bool = bool(ev.get("is_home", true))
		var club: String = home_name if is_home else away_name
		var pname: String = String(ev.get("player_name", "Player"))

		if ev_type == "goal":
			goal_count += 1
			var assist: String = String(ev.get("assist_name", ""))
			var ast_str: String = (" (ast. %s)" % assist) if not assist.is_empty() else ""
			var lbl := Label.new()
			lbl.text = "%d'  %s (%s)%s" % [minute, pname, club, ast_str]
			lbl.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
			lbl.add_theme_font_size_override("font_size", 12)
			_events_vbox.add_child(lbl)
		elif ev_type == "yellow_card" or ev_type == "red_card":
			card_count += 1
			var tag := "[YC]" if ev_type == "yellow_card" else "[RC]"
			var lbl := Label.new()
			lbl.text = "%d'  %s %s (%s)" % [minute, tag, pname, club]
			lbl.add_theme_color_override("font_color", Color(0.95, 0.80, 0.35) if ev_type == "yellow_card" else Color(0.95, 0.40, 0.42))
			lbl.add_theme_font_size_override("font_size", 12)
			_cards_vbox.add_child(lbl)

	if goal_count == 0:
		var none_g := Label.new()
		none_g.text = "No goals scored (0 - 0 Draw)."
		none_g.add_theme_color_override("font_color", Color(0.65, 0.74, 0.85))
		none_g.add_theme_font_size_override("font_size", 12)
		_events_vbox.add_child(none_g)

	if card_count == 0:
		var none_c := Label.new()
		none_c.text = "No yellow or red cards issued."
		none_c.add_theme_color_override("font_color", Color(0.65, 0.74, 0.85))
		none_c.add_theme_font_size_override("font_size", 12)
		_cards_vbox.add_child(none_c)

	var injuries: Array = summary.get("new_injuries", [])
	for inj_v in injuries:
		if not inj_v is Dictionary:
			continue
		var inj: Dictionary = inj_v
		var ilbl := Label.new()
		ilbl.text = "%d'  INJURY: %s — %s (%d days)" % [
			int(inj.get("minute", 0)),
			String(inj.get("name", "Player")),
			String(inj.get("injury", "Injury")),
			int(inj.get("days", 0))
		]
		ilbl.add_theme_color_override("font_color", Color(0.95, 0.48, 0.48))
		ilbl.add_theme_font_size_override("font_size", 12)
		_injuries_vbox.add_child(ilbl)

	var st: Dictionary = summary.get("stats", {})
	_stats_lbl.text = (
		"Possession: %d%% - %d%%   |   Shots (On Target): %d (%d) - %d (%d)\n" +
		"Expected Goals (xG): %.2f - %.2f   |   Passes: %d/%d - %d/%d\n" +
		"Saves: %d - %d   |   Tackles: %d - %d"
	) % [
		int(st.get("home_possession", 50)), int(st.get("away_possession", 50)),
		int(st.get("home_shots", 0)), int(st.get("home_shots_on_target", 0)),
		int(st.get("away_shots", 0)), int(st.get("away_shots_on_target", 0)),
		float(st.get("home_xg", 0.0)), float(st.get("away_xg", 0.0)),
		int(st.get("home_passes_completed", 0)), int(st.get("home_passes", 0)),
		int(st.get("away_passes_completed", 0)), int(st.get("away_passes", 0)),
		int(st.get("home_saves", 0)), int(st.get("away_saves", 0)),
		int(st.get("home_tackles", 0)), int(st.get("away_tackles", 0))
	]
	visible = true

func _on_continue_pressed() -> void:
	if _continue_dispatched:
		return
	_continue_dispatched = true
	if _continue_btn != null:
		_continue_btn.disabled = true
	visible = false
	continue_pressed.emit(_last_summary)

func _make_card(bg: Color = Color(0.043, 0.063, 0.106, 0.96), border: Color = Color(0.141, 0.208, 0.314, 0.85)) -> PanelContainer:
	var pc := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(1)
	st.set_corner_radius_all(8)
	st.set_content_margin_all(12)
	pc.add_theme_stylebox_override("panel", st)
	return pc

func _style_btn(btn: Button, bg: Color, border: Color) -> void:
	var n := StyleBoxFlat.new()
	n.bg_color = bg
	n.border_color = border
	n.set_border_width_all(1)
	n.set_corner_radius_all(6)
	n.content_margin_left = 14
	n.content_margin_right = 14
	n.content_margin_top = 8
	n.content_margin_bottom = 8
	var h := n.duplicate()
	h.bg_color = bg.lightened(0.08)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_color_override("font_color", Color.WHITE)
