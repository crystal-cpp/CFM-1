class_name UITheme
extends RefCounted

# Restrained, natural football-management palette (Phase 5M)
const BG_BASE := Color(0.024, 0.035, 0.055, 1.0)         # #06090E
const BG_SURFACE := Color(0.043, 0.063, 0.106, 0.96)     # #0B101B
const BG_ELEVATED := Color(0.067, 0.098, 0.157, 0.96)    # #111928
const BORDER_SUBTLE := Color(0.141, 0.208, 0.314, 0.85)  # #243550
const BORDER_ACCENT := Color(0.063, 0.675, 0.518, 0.85)  # #10AC84

const TEXT_PRIMARY := Color(0.918, 0.945, 0.980, 1.0)    # #EAF1FA
const TEXT_SECONDARY := Color(0.690, 0.765, 0.859, 1.0)  # #B0C3DB
const TEXT_MUTED := Color(0.478, 0.553, 0.659, 1.0)      # #7A8DA8

const ACCENT_PRIMARY := Color(0.063, 0.675, 0.518, 1.0)  # #10AC84 (restrained pitch-green)
const ACCENT_SECONDARY := Color(0.220, 0.486, 0.769, 1.0)# #387CC4
const STATE_SUCCESS := Color(0.114, 0.820, 0.631, 1.0)   # #1DD1A1
const STATE_WARNING := Color(0.898, 0.690, 0.255, 1.0)   # #E5B041
const STATE_ERROR := Color(0.863, 0.329, 0.345, 1.0)     # #DC5458

static func make_card_style(elevated: bool = false) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = BG_ELEVATED if elevated else BG_SURFACE
	st.border_color = BORDER_SUBTLE
	st.set_border_width_all(1)
	st.set_corner_radius_all(8)
	st.set_content_margin_all(12)
	return st

static func style_button(btn: Button, bg: Color = BG_ELEVATED, border: Color = BORDER_SUBTLE, fg: Color = TEXT_PRIMARY) -> void:
	var n := StyleBoxFlat.new()
	n.bg_color = bg
	n.border_color = border
	n.set_border_width_all(1)
	n.set_corner_radius_all(6)
	n.content_margin_left = 10
	n.content_margin_right = 10
	n.content_margin_top = 5
	n.content_margin_bottom = 5
	var h := n.duplicate()
	h.bg_color = bg.lightened(0.08)
	var d := n.duplicate()
	d.bg_color = Color(0.04, 0.06, 0.10, 0.60)
	d.border_color = Color(0.12, 0.16, 0.24, 0.45)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_stylebox_override("disabled", d)
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_disabled_color", TEXT_MUTED)

static func build_app_theme() -> Theme:
	var t := Theme.new()
	t.set_color("font_color", "Label", TEXT_PRIMARY)
	t.set_color("font_color", "Button", TEXT_PRIMARY)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", TEXT_MUTED)
	t.set_stylebox("panel", "PanelContainer", make_card_style(false))
	return t
