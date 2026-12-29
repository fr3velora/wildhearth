# ==========================================
# ui_theme.gd
# Tema UI Wildbound Fantasy Pixel Art terpusat
# Menggunakan aset res://assets/ui/wildbound/
# ==========================================
extends RefCounted
class_name UITheme

const WB := "res://assets/ui/wildbound/"

const PANELS := {
	"carved":    WB + "panel/ui_Panel_CarvedWood.png",
	"walnut":    WB + "panel/ui_Panel_Walnut.png",
	"oak":       WB + "panel/ui_Panel_Oak.png",
	"mossstone": WB + "panel/ui_Panel_Mossstone.png",
	"mahogany":  WB + "panel/ui_Panel_Mahogany.png",
	"ebony":     WB + "panel/ui_Panel_Ebony.png",
	"avatar":    WB + "panel/ui_Avatar_Frame.png",
	"header":    WB + "header/ui_Blank_Header_176.png",
	"book":      WB + "book_page/ui_Book_Open.png",
	"banner":    WB + "banner/ui_Banner_Warden.png",
}

const ICONS := {
	"clock":    WB + "extra_icon/ui_Extra_Clock.png",
	"calendar": WB + "extra_icon/ui_Extra_Calendar.png",
	"timer":    WB + "icon/ui_Timer_Glass.png",
	"heart":    WB + "icon/book_IconHeart01a.png",
	"energy":   WB + "icon/book_IconEnergy01a.png",
	"gear":     WB + "icon/book_IconGear01a.png",
	"pause":    WB + "icon/book_IconPause01a.png",
	"play":     WB + "icon/book_IconPlay01a.png",
	"home":     WB + "icon/book_IconHome01a.png",
	"coin":     WB + "icon/book_IconCoin01a.png",
	"star":     WB + "icon/book_IconStar01a.png",
	"cross":    WB + "icon/book_IconCross01a.png",
	"tick":     WB + "icon/book_IconTick01a.png",
	"arrow":    WB + "icon/book_IconArrow01a.png",
	"restart":  WB + "icon/book_IconRestart01a.png",
	"quest":    WB + "extra_icon/ui_Extra_Quest.png",
	"info":     WB + "extra_icon/ui_Extra_Info.png",
	"chat":     WB + "extra_icon/ui_Extra_Chat.png",
	"menu":     WB + "extra_icon/ui_Extra_Menu.png",
	"music":    WB + "extra_icon/ui_Extra_Music.png",
	"sound":    WB + "extra_icon/ui_Extra_SoundOn.png",
	"bell":     WB + "extra_icon/ui_Extra_Bell.png",
	"heal":     WB + "extra_icon/ui_Extra_Heal.png",
	"mail":     WB + "extra_icon/ui_Extra_Mail.png",
	"search":   WB + "utility_icon/ui_Icon_Search_1.png",
	"lock":     WB + "utility_icon/ui_Icon_Lock_1.png",
	"unlock":   WB + "utility_icon/ui_Icon_Unlock_1.png",
	"crest":    WB + "fantasy_decoration/ui_Wood_Crest.png",
	"stone_crest": WB + "fantasy_decoration/ui_Stone_Crest.png",
	"divider":  WB + "separator/ui_Divider.png",
	"badge_1":  WB + "fantasy_decoration/fantasy_Guild_Badge_01.png",
	"badge_2":  WB + "fantasy_decoration/fantasy_Guild_Badge_02.png",
}

const COL_GOLD := Color(0.98, 0.87, 0.52)
const COL_CREAM := Color(0.95, 0.90, 0.78)
const COL_MUTED := Color(0.76, 0.70, 0.58)
const COL_INK := Color(0.20, 0.14, 0.08)

static var _tex_cache: Dictionary = {}

static func tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path]
	if ResourceLoader.exists(path):
		var t: Texture2D = load(path)
		_tex_cache[path] = t
		return t
	return null

static func icon(name: String) -> Texture2D:
	return tex(ICONS.get(name, ""))

static func make_icon_rect(name: String, sz: Vector2 = Vector2(20, 20)) -> TextureRect:
	var r := TextureRect.new()
	r.texture = icon(name)
	r.custom_minimum_size = sz
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func _sb_tex(path: String, m_l: float, m_t: float, m_r: float, m_b: float, c_h: float = 8.0, c_v: float = 6.0) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	var t := tex(path)
	if t:
		sb.texture = t
	sb.texture_margin_left = m_l
	sb.texture_margin_top = m_t
	sb.texture_margin_right = m_r
	sb.texture_margin_bottom = m_b
	sb.content_margin_left = c_h
	sb.content_margin_right = c_h
	sb.content_margin_top = c_v
	sb.content_margin_bottom = c_v
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	return sb

static func panel_style(variant: String = "walnut") -> StyleBoxTexture:
	var path: String = PANELS.get(variant, PANELS["walnut"])
	match variant:
		"carved":
			return _sb_tex(path, 18, 18, 18, 18, 14, 12)
		"mossstone":
			return _sb_tex(path, 14, 14, 14, 14, 12, 10)
		"header":
			return _sb_tex(path, 18, 6, 18, 6, 14, 4)
		"avatar":
			return _sb_tex(path, 16, 16, 16, 16, 6, 6)
		"book":
			var sb := _sb_tex(path, 22, 18, 22, 18, 20, 16)
			sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
			sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
			return sb
		_:
			return _sb_tex(path, 12, 12, 12, 12, 10, 8)

static func slot_style(selected: bool = false, size_px: int = 48) -> StyleBoxTexture:
	var suffix := "Selected" if selected else "Empty"
	var p := WB + "item_slot/ui_Slot_%d_%s.png" % [size_px, suffix]
	var sb := _sb_tex(p, 6, 6, 6, 6, 2, 2)
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	return sb

static func style_panel(panel: Panel, variant: String = "walnut") -> void:
	if not panel:
		return
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_theme_stylebox_override("panel", panel_style(variant))

static func style_button(btn: Button, parchment: bool = false) -> void:
	if not btn:
		return
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if parchment:
		var pn := _sb_tex(WB + "button/ui_Parchment_Button.png", 10, 6, 10, 6, 10, 5)
		var ph := pn.duplicate()
		ph.modulate_color = Color(1.08, 1.05, 0.96)
		var pp := pn.duplicate()
		pp.modulate_color = Color(0.88, 0.84, 0.78)
		btn.add_theme_stylebox_override("normal", pn)
		btn.add_theme_stylebox_override("hover", ph)
		btn.add_theme_stylebox_override("pressed", pp)
		btn.add_theme_stylebox_override("focus", ph)
		btn.add_theme_color_override("font_color", COL_INK)
		btn.add_theme_color_override("font_hover_color", Color(0.12, 0.08, 0.04))
		btn.add_theme_color_override("font_pressed_color", Color(0.12, 0.08, 0.04))
	else:
		btn.add_theme_stylebox_override("normal",   _sb_tex(WB + "button/ui_Button_Normal.png",   10, 8, 10, 8, 10, 5))
		btn.add_theme_stylebox_override("hover",    _sb_tex(WB + "button/ui_Button_Hover.png",    10, 8, 10, 8, 10, 5))
		btn.add_theme_stylebox_override("pressed",  _sb_tex(WB + "button/ui_Button_Pressed.png",  10, 8, 10, 8, 10, 5))
		btn.add_theme_stylebox_override("disabled", _sb_tex(WB + "button/ui_Button_Disabled.png", 10, 8, 10, 8, 10, 5))
		btn.add_theme_stylebox_override("focus",    _sb_tex(WB + "button/ui_Button_Active.png",   10, 8, 10, 8, 10, 5))
		btn.add_theme_color_override("font_color", COL_CREAM)
		btn.add_theme_color_override("font_hover_color", COL_GOLD)
		btn.add_theme_color_override("font_pressed_color", COL_GOLD)
		btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.52, 0.46))

static func style_bar(bar: ProgressBar, kind: String = "hp") -> void:
	if not bar:
		return
	bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var bg_path := WB + "progress/ui_Health_Track.png"
	var fill_path := WB + "progress/ui_Health_Full.png"
	var tint := Color.WHITE
	match kind:
		"hp":
			bg_path = WB + "progress/ui_Health_Track.png"
			fill_path = WB + "progress/ui_Health_Full.png"
		"energy":
			bg_path = WB + "progress/ui_Mana_Track.png"
			fill_path = WB + "progress/ui_Mana_Full.png"
		"stamina":
			bg_path = WB + "progress/ui_Health_Track.png"
			fill_path = WB + "progress/ui_Gauge_Stamina_224_100.png"
		"hunger":
			bg_path = WB + "progress/ui_Health_Track.png"
			fill_path = WB + "progress/ui_Health_Full.png"
			tint = Color(1.0, 0.85, 0.35)
	var bg_sb := _sb_tex(bg_path, 6, 4, 6, 4, 0, 0)
	bg_sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	bg_sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	var fill_sb := _sb_tex(fill_path, 6, 4, 6, 4, 0, 0)
	fill_sb.modulate_color = tint
	fill_sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	fill_sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	bar.add_theme_stylebox_override("background", bg_sb)
	bar.add_theme_stylebox_override("fill", fill_sb)

static func style_slider(sl: HSlider) -> void:
	if not sl:
		return
	sl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tr := _sb_tex(WB + "slider/ui_Slider_Track.png", 6, 4, 6, 4, 0, 0)
	var fl := _sb_tex(WB + "fill/ui_Slider_Fill.png", 2, 2, 2, 2, 0, 0)
	sl.add_theme_stylebox_override("slider", tr)
	sl.add_theme_stylebox_override("grabber_area", fl)
	sl.add_theme_stylebox_override("grabber_area_highlight", fl)
	var thumb := tex(WB + "handle/ui_Slider_Thumb.png")
	if thumb:
		sl.add_theme_icon_override("grabber", thumb)
		sl.add_theme_icon_override("grabber_highlight", thumb)

static func style_checkbox(cb: CheckButton) -> void:
	if not cb:
		return
	cb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var t_off := tex(WB + "checkbox/ui_Checkbox_Empty.png")
	var t_on := tex(WB + "checkbox/ui_Checkbox_Checked.png")
	if t_off:
		cb.add_theme_icon_override("unchecked", t_off)
		cb.add_theme_icon_override("unchecked_disabled", t_off)
	if t_on:
		cb.add_theme_icon_override("checked", t_on)
		cb.add_theme_icon_override("checked_disabled", t_on)

static func make_header_label(text: String, font_size: int = 16) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", COL_GOLD)
	lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	return lbl

static func make_divider() -> TextureRect:
	var d := TextureRect.new()
	d.texture = icon("divider")
	d.custom_minimum_size = Vector2(0, 8)
	d.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	d.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	d.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return d

static func style_all_buttons(root: Node, parchment: bool = false) -> void:
	for c in root.get_children():
		if c is Button:
			style_button(c, parchment)
		style_all_buttons(c, parchment)
