# ==========================================
# settings_ui.gd
# Halaman Pengaturan bergaya Wildbound Fantasy Pixel-Art (2 kolom rapi)
# Kategori: Grafis, Audio, Gameplay, Kontrol, Bahasa, Tentang
# ==========================================
extends CanvasLayer
class_name SettingsUI

const TAB_DEFS := [
	{"id": "graphics", "label": "Grafis",   "icon": "res://assets/ui/wildbound/icon/book_IconStar01a.png",      "desc": "Atur kualitas visual dan performa game."},
	{"id": "audio",    "label": "Audio",    "icon": "res://assets/ui/wildbound/extra_icon/ui_Extra_SoundOn.png", "desc": "Sesuaikan volume musik dan efek suara."},
	{"id": "gameplay", "label": "Gameplay", "icon": "res://assets/ui/wildbound/icon/book_IconGear01a.png",       "desc": "Preferensi waktu, kesulitan, dan auto-save."},
	{"id": "controls", "label": "Kontrol",  "icon": "res://assets/ui/touch/icon_action.png",                     "desc": "Transparansi tombol dan panduan kontrol layar."},
	{"id": "language", "label": "Bahasa",   "icon": "res://assets/ui/wildbound/extra_icon/ui_Extra_Chat.png",    "desc": "Pilih bahasa tampilan permainan."},
	{"id": "about",    "label": "Tentang",  "icon": "res://assets/ui/wildbound/extra_icon/ui_Extra_Info.png",    "desc": "Informasi versi dan kredit pengembang."},
]

var backdrop: ColorRect
var panel: Panel
var tab_buttons: Dictionary = {}
var section_title: Label
var section_desc: Label
var content: VBoxContainer
var status_label: Label
var current_tab: String = "graphics"
var _status_tween: Tween

func _ready() -> void:
	layer = 28
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("game_ui_panel")
	add_to_group("settings_ui")
	_build()

func _make_card_style(highlight: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.16, 0.13, 0.10, 0.84) if not highlight else Color(0.24, 0.19, 0.13, 0.92)
	sb.border_color = Color(0.78, 0.67, 0.45, 0.42) if not highlight else Color(0.95, 0.82, 0.50, 0.85)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb

func _make_inset_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.08, 0.06, 0.62)
	sb.border_color = Color(0.62, 0.54, 0.37, 0.55)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb

func _build() -> void:
	# Latar gelap tipis agar panel pengaturan fokus & nyaman dibaca
	backdrop = ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.04, 0.03, 0.02, 0.65)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(backdrop)

	# Panel utama tengah (CarvedWood Wildbound)
	panel = Panel.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -460
	panel.offset_right = 460
	panel.offset_top = -280
	panel.offset_bottom = 280
	UITheme.style_panel(panel, "carved")
	add_child(panel)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 26
	root.offset_top = 20
	root.offset_right = -26
	root.offset_bottom = -20
	root.add_theme_constant_override("separation", 10)
	panel.add_child(root)

	# Header atas: ikon gear + judul + tombol X
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 10)
	root.add_child(header_row)

	header_row.add_child(UITheme.make_icon_rect("gear", Vector2(28, 28)))

	var title_lbl := UITheme.make_header_label("Pengaturan — Wildhearth", 22)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(title_lbl)

	var btn_x := Button.new()
	btn_x.icon = UITheme.icon("cross")
	btn_x.expand_icon = true
	btn_x.tooltip_text = "Tutup"
	btn_x.custom_minimum_size = Vector2(38, 38)
	UITheme.style_button(btn_x)
	btn_x.pressed.connect(close)
	header_row.add_child(btn_x)

	root.add_child(UITheme.make_divider())

	# Area 2 kolom: Sidebar tab kiri + Konten kanan
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	root.add_child(body)

	# Sidebar kategori (kiri)
	var sidebar_panel := PanelContainer.new()
	sidebar_panel.custom_minimum_size = Vector2(188, 0)
	sidebar_panel.add_theme_stylebox_override("panel", _make_inset_style())
	body.add_child(sidebar_panel)

	var side_vbox := VBoxContainer.new()
	side_vbox.add_theme_constant_override("separation", 6)
	sidebar_panel.add_child(side_vbox)

	tab_buttons.clear()
	for td in TAB_DEFS:
		var tab_id: String = td.id
		var b := Button.new()
		b.text = "  " + td.label
		b.icon = UITheme.tex(td.icon)
		b.expand_icon = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 42)
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b.pressed.connect(func():
			current_tab = tab_id
			_update_tab_styles()
			_refresh_content()
		)
		side_vbox.add_child(b)
		tab_buttons[tab_id] = b

	var side_spacer := Control.new()
	side_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_vbox.add_child(side_spacer)

	var side_brand := Label.new()
	side_brand.text = "© fr3velora"
	side_brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side_brand.add_theme_font_size_override("font_size", 11)
	side_brand.add_theme_color_override("font_color", UITheme.COL_MUTED)
	side_vbox.add_child(side_brand)

	# Panel isi pengaturan (kanan)
	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_panel.add_theme_stylebox_override("panel", _make_inset_style())
	body.add_child(right_panel)

	var right_vbox := VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 6)
	right_panel.add_child(right_vbox)

	section_title = UITheme.make_header_label("Grafis", 18)
	section_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	right_vbox.add_child(section_title)

	section_desc = Label.new()
	section_desc.add_theme_font_size_override("font_size", 11)
	section_desc.add_theme_color_override("font_color", UITheme.COL_MUTED)
	right_vbox.add_child(section_desc)

	right_vbox.add_child(UITheme.make_divider())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_vbox.add_child(scroll)

	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 7)
	scroll.add_child(content)

	# Bar bawah: status simpan + tombol Simpan & Tutup
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 10)
	root.add_child(bottom)

	status_label = Label.new()
	status_label.text = ""
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 12)
	status_label.add_theme_color_override("font_color", Color(0.55, 0.92, 0.52))
	bottom.add_child(status_label)

	var save_btn := Button.new()
	save_btn.text = "Simpan Pengaturan"
	save_btn.icon = UITheme.icon("tick")
	save_btn.expand_icon = true
	save_btn.custom_minimum_size = Vector2(180, 42)
	UITheme.style_button(save_btn)
	save_btn.pressed.connect(func():
		if GameSettings:
			GameSettings.save_settings()
			_apply_runtime()
			_show_status("Pengaturan tersimpan!")
	)
	bottom.add_child(save_btn)

	var close_btn := Button.new()
	close_btn.text = "Tutup"
	close_btn.custom_minimum_size = Vector2(110, 42)
	UITheme.style_button(close_btn, true)
	close_btn.pressed.connect(close)
	bottom.add_child(close_btn)

	_update_tab_styles()

func _update_tab_styles() -> void:
	for tab_id in tab_buttons.keys():
		var b: Button = tab_buttons[tab_id]
		var active: bool = (tab_id == current_tab)
		UITheme.style_button(b, active)
		b.add_theme_font_size_override("font_size", 13)
		if active:
			b.modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			b.modulate = Color(0.88, 0.85, 0.80, 0.95)

func _show_status(msg: String) -> void:
	if not status_label:
		return
	status_label.text = msg
	status_label.modulate.a = 1.0
	if _status_tween and _status_tween.is_valid():
		_status_tween.kill()
	_status_tween = create_tween()
	_status_tween.tween_interval(1.6)
	_status_tween.tween_property(status_label, "modulate:a", 0.0, 0.8)

func toggle() -> void:
	if visible:
		close()
	else:
		open()

func open() -> void:
	visible = true
	_update_tab_styles()
	_refresh_content()

func close() -> void:
	visible = false

func _clear_content() -> void:
	for c in content.get_children():
		c.queue_free()

func _refresh_content() -> void:
	_clear_content()
	if not GameSettings:
		return

	for td in TAB_DEFS:
		if td.id == current_tab:
			if section_title:
				section_title.text = td.label
			if section_desc:
				section_desc.text = td.desc
			break

	match current_tab:
		"graphics":
			_add_option("Kualitas Tekstur", [
				{"v": "low", "t": "Rendah"},
				{"v": "medium", "t": "Sedang"},
				{"v": "high", "t": "Tinggi"},
			], GameSettings.texture_quality, func(v): GameSettings.texture_quality = v, "Pilih Rendah jika HP terasa berat")
			_add_slider("Radius Chunk", 2, 5, GameSettings.chunk_radius, " chunk", func(v): GameSettings.chunk_radius = int(v), "Jumlah area dunia yang dimuat")
			_add_slider("Jarak Pandang", 1, 3, GameSettings.view_distance, "x", func(v): GameSettings.view_distance = int(v), "Jarak tampilan objek di sekitar pemain")
			_add_option("Batas FPS", [
				{"v": "30", "t": "30 FPS"},
				{"v": "60", "t": "60 FPS"},
				{"v": "0", "t": "Tanpa Batas"},
			], str(GameSettings.fps_limit), func(v): GameSettings.fps_limit = int(v), "60 FPS disarankan untuk keseimbangan")
			_add_toggle("VSync", GameSettings.vsync, func(v): GameSettings.vsync = v, "Kurangi layar robek (screen tearing)")
			_add_toggle("Partikel Efek", GameSettings.particles_enabled, func(v): GameSettings.particles_enabled = v, "Debu, percikan air, dan efek cuaca")
			_add_option("Animasi Dunia", [
				{"v": "on", "t": "Aktif"},
				{"v": "low", "t": "Ringan"},
				{"v": "off", "t": "Nonaktif"},
			], GameSettings.world_animation, func(v): GameSettings.world_animation = v, "Gerakan air, pohon, dan rumput")

		"audio":
			_add_slider("Volume Utama", 0, 100, GameSettings.master_volume * 100.0, "%", func(v): GameSettings.master_volume = v / 100.0, "Mengatur seluruh volume suara game")
			_add_slider("Musik (BGM)", 0, 100, GameSettings.music_volume * 100.0, "%", func(v): GameSettings.music_volume = v / 100.0, "Musik siang, malam, menu, dan bos")
			_add_slider("Efek Suara (SFX)", 0, 100, GameSettings.sfx_volume * 100.0, "%", func(v): GameSettings.sfx_volume = v / 100.0, "Langkah, tebang, tambang, dan tombol")
			_add_slider("Suara Alam", 0, 100, GameSettings.ambient_volume * 100.0, "%", func(v): GameSettings.ambient_volume = v / 100.0, "Hujan, hewan, dan suasana dunia")

		"gameplay":
			_add_option("Mode Waktu", [
				{"v": "realtime", "t": "Real-time"},
				{"v": "scaled", "t": "Cepat (Scaled)"},
				{"v": "manual", "t": "Manual"},
			], GameSettings.time_mode, func(v): GameSettings.time_mode = v, "Sinkronisasi siang dan malam di dunia")
			_add_slider("Auto-save", 0, 30, GameSettings.auto_save_interval, " mnt", func(v): GameSettings.auto_save_interval = int(v), "0 mnt berarti auto-save dimatikan")
			_add_option("Tingkat Kesulitan", [
				{"v": "easy", "t": "Mudah"},
				{"v": "normal", "t": "Normal"},
				{"v": "hard", "t": "Sulit"},
			], GameSettings.difficulty, func(v): GameSettings.difficulty = v, "Memengaruhi tantangan bertahan hidup")
			_add_toggle("HUD Quest", GameSettings.quest_hud, func(v): GameSettings.quest_hud = v, "Tampilkan progres misi di layar")
			_add_toggle("Tutorial Awal", GameSettings.tutorial_enabled, func(v): GameSettings.tutorial_enabled = v, "Tampilkan panduan langkah untuk pemula")
			_add_toggle("Proteksi Offline", GameSettings.offline_protection, func(v): GameSettings.offline_protection = v, "Jaga status karakter saat game ditutup")

		"controls":
			_add_slider("Transparansi Tombol", 35, 100, GameSettings.controls_opacity * 100.0, "%", func(v):
				GameSettings.controls_opacity = clampf(v / 100.0, 0.35, 1.0)
				_apply_runtime()
			, "Atur kejelasan joystick dan tombol aksi di layar")

			var grid := GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 8)
			grid.add_theme_constant_override("v_separation", 8)
			grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			content.add_child(grid)

			for item in [
				["res://assets/ui/touch/joystick_knob.png", "Joystick (Kiri Bawah)", "Gerakkan karakter 360°"],
				["res://assets/ui/touch/icon_action.png",   "Tombol Aksi",           "Bicara, tambang, serang, bertani"],
				["res://assets/ui/touch/icon_sprint.png",   "Tombol Lari",           "Aktif / matikan lari cepat"],
				["res://assets/ui/touch/icon_eat.png",      "Tombol Makan",          "Konsumsi makanan di hotbar"],
				["res://assets/ui/touch/icon_fish.png",     "Tombol Ikan",           "Mulai memancing di dekat air"],
				["res://assets/ui/touch/icon_bag.png",      "Tombol Tas (Kanan Hotbar)", "Buka / tutup inventori item"],
				["res://assets/ui/touch/icon_craft.png",    "Craft (Kanan Atas)",    "Buka menu resep crafting"],
				["res://assets/ui/touch/icon_build.png",    "Bangun (Kanan Atas)",   "Masuk / keluar mode bangun"],
				["res://assets/ui/touch/icon_map.png",      "Peta / Minimap Bulat",  "Buka peta dunia penuh"],
				["res://assets/ui/touch/icon_pause.png",    "Pause (Kanan Atas)",    "Jeda, simpan, dan muat save"],
			]:
				_add_legend_card(grid, item[0], item[1], item[2])

		"language":
			_add_option("Bahasa Tampilan", [
				{"v": "id", "t": "Bahasa Indonesia"},
				{"v": "en", "t": "English"},
			], GameSettings.language, func(v): GameSettings.language = v, "Beberapa teks berubah setelah membuka ulang menu")

		"about":
			var card := PanelContainer.new()
			card.add_theme_stylebox_override("panel", _make_card_style(true))
			content.add_child(card)

			var av := VBoxContainer.new()
			av.alignment = BoxContainer.ALIGNMENT_CENTER
			av.add_theme_constant_override("separation", 6)
			card.add_child(av)

			var badge := TextureRect.new()
			badge.texture = UITheme.icon("badge_1")
			badge.custom_minimum_size = Vector2(56, 56)
			badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			av.add_child(badge)

			av.add_child(UITheme.make_header_label("WILDHEARTH", 26))

			var ver := str(ProjectSettings.get_setting("application/config/version", "1.0.1"))
			var sub := Label.new()
			sub.text = "Survival-Mining Pixel Art  ·  Versi %s" % ver
			sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sub.add_theme_font_size_override("font_size", 12)
			sub.add_theme_color_override("font_color", UITheme.COL_CREAM)
			av.add_child(sub)

			var cr := Label.new()
			cr.text = "Created by © fr3velora"
			cr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cr.add_theme_font_size_override("font_size", 11)
			cr.add_theme_color_override("font_color", UITheme.COL_MUTED)
			av.add_child(cr)

			_add_info_row("Engine", "Godot 4.3 (Mobile Renderer)")
			_add_info_row("Target Perangkat", "Android Landscape (Snapdragon 660+)")
			_add_info_row("Sistem Kontrol", "Virtual Joystick & Multi-Touch HUD")

			var reset_row := _make_row_card("Layar Selamat Datang", "Tampilkan ulang layar orientasi saat buka game")
			var btn_reset := Button.new()
			btn_reset.text = "Reset"
			btn_reset.custom_minimum_size = Vector2(120, 34)
			UITheme.style_button(btn_reset, true)
			btn_reset.pressed.connect(func():
				if GameSettings:
					GameSettings.reset_first_launch()
					_show_status("Layar selamat datang di-reset")
			)
			reset_row.add_child(btn_reset)

func _make_row_card(label: String, hint: String = "") -> HBoxContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _make_card_style(false))
	content.add_child(card)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(row)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 1)
	row.add_child(text_col)

	var l := Label.new()
	l.text = label
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", UITheme.COL_CREAM)
	text_col.add_child(l)

	if hint != "":
		var h := Label.new()
		h.text = hint
		h.add_theme_font_size_override("font_size", 10)
		h.add_theme_color_override("font_color", UITheme.COL_MUTED)
		h.autowrap_mode = TextServer.AUTOWRAP_WORD
		text_col.add_child(h)

	return row

func _add_info_row(label: String, value: String) -> void:
	var row := _make_row_card(label)
	var v := Label.new()
	v.text = value
	v.add_theme_font_size_override("font_size", 12)
	v.add_theme_color_override("font_color", UITheme.COL_GOLD)
	row.add_child(v)

func _add_legend_card(parent: GridContainer, icon_path: String, title: String, desc: String) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _make_card_style(false))
	parent.add_child(card)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(h)

	var ic := TextureRect.new()
	ic.texture = UITheme.tex(icon_path)
	ic.custom_minimum_size = Vector2(28, 28)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	h.add_child(ic)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 1)
	h.add_child(v)

	var tl := Label.new()
	tl.text = title
	tl.add_theme_font_size_override("font_size", 12)
	tl.add_theme_color_override("font_color", UITheme.COL_GOLD)
	v.add_child(tl)

	var dl := Label.new()
	dl.text = desc
	dl.add_theme_font_size_override("font_size", 10)
	dl.add_theme_color_override("font_color", UITheme.COL_MUTED)
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD
	v.add_child(dl)

func _add_toggle(label: String, value: bool, on_change: Callable, hint: String = "") -> void:
	var row := _make_row_card(label, hint)
	var cb := CheckButton.new()
	cb.button_pressed = value
	cb.text = "ON" if value else "OFF"
	cb.custom_minimum_size = Vector2(96, 32)
	cb.add_theme_color_override("font_color", Color(0.55, 0.92, 0.52) if value else UITheme.COL_MUTED)
	UITheme.style_checkbox(cb)
	cb.toggled.connect(func(v):
		cb.text = "ON" if v else "OFF"
		cb.add_theme_color_override("font_color", Color(0.55, 0.92, 0.52) if v else UITheme.COL_MUTED)
		on_change.call(v)
	)
	row.add_child(cb)

func _add_slider(label: String, mn: float, mx: float, value: float, suffix: String, on_change: Callable, hint: String = "") -> void:
	var row := _make_row_card(label, hint)
	var sl := HSlider.new()
	sl.min_value = mn
	sl.max_value = mx
	sl.value = value
	sl.custom_minimum_size = Vector2(180, 26)
	UITheme.style_slider(sl)
	row.add_child(sl)

	var val_l := Label.new()
	val_l.text = "%d%s" % [int(round(value)), suffix]
	val_l.custom_minimum_size = Vector2(62, 0)
	val_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_l.add_theme_font_size_override("font_size", 12)
	val_l.add_theme_color_override("font_color", UITheme.COL_GOLD)
	sl.value_changed.connect(func(v):
		val_l.text = "%d%s" % [int(round(v)), suffix]
		on_change.call(v)
	)
	row.add_child(val_l)

func _add_option(label: String, options: Array, current: String, on_change: Callable, hint: String = "") -> void:
	var row := _make_row_card(label, hint)
	var opt := OptionButton.new()
	opt.custom_minimum_size = Vector2(184, 34)
	UITheme.style_button(opt)
	var values: Array = []
	var sel := 0
	for i in range(options.size()):
		var entry = options[i]
		var val := str(entry.v) if entry is Dictionary else str(entry)
		var txt := str(entry.t) if entry is Dictionary else str(entry)
		opt.add_item(txt, i)
		values.append(val)
		if val == current:
			sel = i
	opt.select(sel)
	opt.item_selected.connect(func(idx): on_change.call(str(values[idx])))
	row.add_child(opt)

func _apply_runtime() -> void:
	if not GameSettings:
		return
	Engine.max_fps = GameSettings.fps_limit
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if GameSettings.vsync else DisplayServer.VSYNC_DISABLED
	)
	var master_idx := AudioServer.get_bus_index("Master")
	if master_idx >= 0:
		AudioServer.set_bus_volume_db(master_idx, linear_to_db(maxf(GameSettings.master_volume, 0.001)))
		AudioServer.set_bus_mute(master_idx, GameSettings.master_volume <= 0.001)
	var cm = get_tree().get_first_node_in_group("chunk_manager")
	if cm and cm.has_method("set_radius"):
		cm.set_radius(GameSettings.chunk_radius)
	if TimeSync and TimeSync.has_method("set_time_mode"):
		TimeSync.set_time_mode(GameSettings.time_mode)
	var hud = get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("apply_controls_opacity"):
		hud.apply_controls_opacity(GameSettings.controls_opacity)
