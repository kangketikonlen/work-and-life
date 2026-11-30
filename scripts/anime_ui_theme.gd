extends RefCounted

# --- CUTE ANIME PASTEL-TWILIGHT PALETTE ---
const BG_PLUM := Color("#2B1E42")
const BG_PANEL := Color("#33234F")
const BG_INNER := Color("#211636")
const BG_HEADER := Color("#432D66")

const SAKURA := Color("#FF85B8")
const SAKURA_DEEP := Color("#D6558B")
const LAVENDER := Color("#C59BFF")
const LAVENDER_DEEP := Color("#8B62CC")
const SKY := Color("#7CD8FF")
const SKY_DEEP := Color("#459CC7")
const MINT := Color("#66E6B8")
const MINT_DEEP := Color("#38A882")
const PEACH := Color("#FFB478")
const PEACH_DEEP := Color("#CC7E43")
const ROSE_SOFT := Color("#FF9EBB")
const CREAM_TEXT := Color("#FFF5FA")
const DARK_TEXT := Color("#2B193D")
const MUTED_TEXT := Color("#B8A4D6")

static var _icon_cache: Dictionary = {}
static var _icon_token_regex: RegEx = null


static func _ensure_icon_token_regex() -> void:
	if _icon_token_regex == null:
		_icon_token_regex = RegEx.new()
		_icon_token_regex.compile("\\{icon:([a-z0-9_]+)\\}")


static func has_icon_tokens(text: String) -> bool:
	return text.contains("{icon:")


static func append_rich_with_icons(
	rtl: RichTextLabel,
	text: String,
	icon_size: int = 16,
	parse_bbcode: bool = true
) -> void:
	if rtl == null:
		return
	if not text.contains("{icon:"):
		if parse_bbcode:
			rtl.append_text(text)
		else:
			rtl.add_text(text)
		return
	_ensure_icon_token_regex()
	var matches := _icon_token_regex.search_all(text)
	if matches.is_empty():
		if parse_bbcode:
			rtl.append_text(text)
		else:
			rtl.add_text(text)
		return
	var last_end := 0
	for m in matches:
		var chunk := text.substr(last_end, m.get_start() - last_end)
		if chunk != "":
			if parse_bbcode:
				rtl.append_text(chunk)
			else:
				rtl.add_text(chunk)
		var icon_name: String = m.get_string(1)
		var tex := get_icon(icon_name)
		if tex != null:
			rtl.add_image(tex, icon_size, icon_size, Color.WHITE, INLINE_ALIGNMENT_CENTER)
		else:
			rtl.add_text(m.get_string(0))
		last_end = m.get_end()
	var tail := text.substr(last_end)
	if tail != "":
		if parse_bbcode:
			rtl.append_text(tail)
		else:
			rtl.add_text(tail)


static func set_rich_with_icons(
	rtl: RichTextLabel,
	text: String,
	icon_size: int = 16,
	parse_bbcode: bool = true
) -> void:
	if rtl == null:
		return
	rtl.clear()
	append_rich_with_icons(rtl, text, icon_size, parse_bbcode)


static func get_button_icon_text(btn: Button) -> String:
	if btn == null:
		return ""
	return str(btn.get_meta("raw_icon_text", btn.text))


static func set_button_icon_text(btn: Button, text: String, icon_size: int = 15) -> void:
	if btn == null:
		return
	btn.set_meta("raw_icon_text", text)
	if not btn.has_meta("_orig_min_size"):
		btn.set_meta("_orig_min_size", btn.custom_minimum_size)
	if btn.icon != null:
		btn.set_meta("_orig_icon", btn.icon)

	if not text.contains("{icon:"):
		if btn.has_node("_RichLabel"):
			var old_rtl := btn.get_node("_RichLabel") as RichTextLabel
			old_rtl.visible = false
			btn.custom_minimum_size = btn.get_meta("_orig_min_size", Vector2.ZERO)
		if btn.icon == null and btn.has_meta("_orig_icon"):
			btn.icon = btn.get_meta("_orig_icon")
		btn.text = text
		return

	btn.text = ""
	btn.icon = null

	var rtl: RichTextLabel
	if btn.has_node("_RichLabel"):
		rtl = btn.get_node("_RichLabel") as RichTextLabel
	else:
		rtl = RichTextLabel.new()
		rtl.name = "_RichLabel"
		rtl.bbcode_enabled = false
		rtl.fit_content = false
		rtl.scroll_active = false
		rtl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rtl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		rtl.offset_left = 12
		rtl.offset_right = -12
		rtl.offset_top = 6
		rtl.offset_bottom = -8
		btn.add_child(rtl)

	rtl.visible = true
	rtl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if btn.autowrap_mode != TextServer.AUTOWRAP_OFF else TextServer.AUTOWRAP_OFF
	rtl.horizontal_alignment = btn.alignment
	rtl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var fsize := btn.get_theme_font_size("font_size")
	if fsize > 0:
		rtl.add_theme_font_size_override("normal_font_size", fsize)

	rtl.clear()
	if btn.has_meta("_orig_icon"):
		var orig_icon: Texture2D = btn.get_meta("_orig_icon")
		if orig_icon != null:
			rtl.add_image(orig_icon, 18, 18, Color.WHITE, INLINE_ALIGNMENT_CENTER)
			rtl.add_text("  ")
	append_rich_with_icons(rtl, text, icon_size, false)

	_sync_rich_button_color(btn, rtl)
	if not btn.has_meta("_rich_connected"):
		btn.set_meta("_rich_connected", true)
		btn.resized.connect(func() -> void:
			if btn.has_node("_RichLabel"):
				var r := btn.get_node("_RichLabel") as RichTextLabel
				if r.visible:
					_sync_rich_button_size(btn, r)
		)
		btn.draw.connect(func() -> void:
			if btn.has_node("_RichLabel"):
				var r := btn.get_node("_RichLabel") as RichTextLabel
				if r.visible:
					_sync_rich_button_color(btn, r)
		)

	_sync_rich_button_size(btn, rtl)
	_sync_rich_button_size.call_deferred(btn, rtl)


static func _sync_rich_button_color(btn: Button, rtl: RichTextLabel) -> void:
	var col := btn.get_theme_color("font_disabled_color") if btn.disabled else btn.get_theme_color("font_color")
	rtl.add_theme_color_override("default_color", col)
	rtl.modulate.a = 0.65 if btn.disabled else 1.0


static func _sync_rich_button_size(btn: Button, rtl: RichTextLabel) -> void:
	if not is_instance_valid(btn) or not is_instance_valid(rtl) or not rtl.visible:
		return
	var orig_min: Vector2 = btn.get_meta("_orig_min_size", Vector2.ZERO)
	var content_h := int(ceil(rtl.get_content_height()))
	var target_h := maxi(maxi(int(orig_min.y), 40), content_h + 20)
	if btn.autowrap_mode == TextServer.AUTOWRAP_OFF:
		var content_w := int(ceil(rtl.get_content_width()))
		var target_w := maxi(int(orig_min.x), content_w + 30)
		var target := Vector2(target_w, target_h)
		if btn.custom_minimum_size.distance_to(target) > 0.5:
			btn.custom_minimum_size = target
	else:
		var target := Vector2(orig_min.x, target_h)
		if absf(btn.custom_minimum_size.y - target.y) > 0.5:
			btn.custom_minimum_size = target


static func set_label_icon_text(lbl: Label, text: String, icon_size: int = 15) -> void:
	if lbl == null:
		return
	if not lbl.has_meta("_orig_min_size"):
		lbl.set_meta("_orig_min_size", lbl.custom_minimum_size)

	if not text.contains("{icon:"):
		if lbl.has_node("_RichLabel"):
			var old_rtl := lbl.get_node("_RichLabel") as RichTextLabel
			old_rtl.visible = false
			lbl.custom_minimum_size = lbl.get_meta("_orig_min_size", Vector2.ZERO)
		lbl.text = text
		return

	lbl.text = ""
	var rtl: RichTextLabel
	if lbl.has_node("_RichLabel"):
		rtl = lbl.get_node("_RichLabel") as RichTextLabel
	else:
		rtl = RichTextLabel.new()
		rtl.name = "_RichLabel"
		rtl.bbcode_enabled = false
		rtl.fit_content = false
		rtl.scroll_active = false
		rtl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rtl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		lbl.add_child(rtl)

	rtl.visible = true
	rtl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if lbl.autowrap_mode != TextServer.AUTOWRAP_OFF else TextServer.AUTOWRAP_OFF
	rtl.horizontal_alignment = lbl.horizontal_alignment
	rtl.vertical_alignment = lbl.vertical_alignment
	var fsize := lbl.get_theme_font_size("font_size")
	if fsize > 0:
		rtl.add_theme_font_size_override("normal_font_size", fsize)
	rtl.add_theme_color_override("default_color", lbl.get_theme_color("font_color"))

	rtl.clear()
	append_rich_with_icons(rtl, text, icon_size, false)

	if not lbl.has_meta("_rich_connected"):
		lbl.set_meta("_rich_connected", true)
		lbl.resized.connect(func() -> void:
			if lbl.has_node("_RichLabel"):
				var r := lbl.get_node("_RichLabel") as RichTextLabel
				if r.visible:
					_sync_rich_label_size(lbl, r)
		)
		lbl.draw.connect(func() -> void:
			if lbl.has_node("_RichLabel"):
				var r := lbl.get_node("_RichLabel") as RichTextLabel
				if r.visible:
					r.add_theme_color_override("default_color", lbl.get_theme_color("font_color"))
		)

	_sync_rich_label_size(lbl, rtl)
	_sync_rich_label_size.call_deferred(lbl, rtl)


static func _sync_rich_label_size(lbl: Label, rtl: RichTextLabel) -> void:
	if not is_instance_valid(lbl) or not is_instance_valid(rtl) or not rtl.visible:
		return
	var orig_min: Vector2 = lbl.get_meta("_orig_min_size", Vector2.ZERO)
	var content_h := int(ceil(rtl.get_content_height()))
	var target_h := maxi(int(orig_min.y), content_h + 2)
	if lbl.autowrap_mode == TextServer.AUTOWRAP_OFF:
		var content_w := int(ceil(rtl.get_content_width()))
		var target := Vector2(maxi(int(orig_min.x), content_w + 4), target_h)
		if lbl.custom_minimum_size.distance_to(target) > 0.5:
			lbl.custom_minimum_size = target
	else:
		var target := Vector2(orig_min.x, target_h)
		if absf(lbl.custom_minimum_size.y - target.y) > 0.5:
			lbl.custom_minimum_size = target


static func get_icon(icon_name: String) -> Texture2D:
	if _icon_cache.has(icon_name):
		return _icon_cache[icon_name]

	var svg := _get_icon_svg(icon_name)
	if svg == "":
		return null

	var img := Image.new()
	var err := img.load_svg_from_string(svg, 1.0)
	if err != OK:
		push_error("AnimeUITheme: Failed to rasterize SVG icon '%s' (err %d)" % [icon_name, err])
		return null

	var tex := ImageTexture.create_from_image(img)
	_icon_cache[icon_name] = tex
	return tex


static func _get_icon_svg(icon_name: String) -> String:
	match icon_name:
		"eat":
			# Cute kawaii onigiri (rice ball)
			return """<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24">
				<path d="M12 3 C15.5 3 21 12.5 21 16.8 C21 19.8 18.8 21 12 21 C5.2 21 3 19.8 3 16.8 C3 12.5 8.5 3 12 3 Z" fill="#FFF8F2" stroke="#3A2347" stroke-width="2"/>
				<rect x="8" y="14.5" width="8" height="6.2" rx="1.5" fill="#3A2347"/>
				<circle cx="9.2" cy="11.2" r="1.2" fill="#3A2347"/>
				<circle cx="14.8" cy="11.2" r="1.2" fill="#3A2347"/>
				<circle cx="7.2" cy="12.8" r="1.3" fill="#FF85B8"/>
				<circle cx="16.8" cy="12.8" r="1.3" fill="#FF85B8"/>
			</svg>"""
		"laundry":
			# Cute pastel soap bubbles
			return """<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24">
				<circle cx="10" cy="14" r="6.5" fill="#E3F8FF" stroke="#2B4B6F" stroke-width="2"/>
				<circle cx="7.8" cy="11.8" r="1.7" fill="#FFFFFF"/>
				<circle cx="17.5" cy="8.5" r="4.2" fill="#FFE6F4" stroke="#2B4B6F" stroke-width="1.8"/>
				<circle cx="16.2" cy="7.2" r="1.1" fill="#FFFFFF"/>
				<circle cx="18.2" cy="17.2" r="2.3" fill="#D5F7EC" stroke="#2B4B6F" stroke-width="1.6"/>
			</svg>"""
		"partner":
			# Cute sakura love letter
			return """<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24">
				<rect x="2.5" y="5" width="19" height="14" rx="3" fill="#FFF5FA" stroke="#4A1F3D" stroke-width="2"/>
				<path d="M3.5 6.5 L12 13 L20.5 6.5" fill="none" stroke="#4A1F3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
				<path d="M12 16.5 L9.2 13.7 C8.2 12.7 8.4 11 9.8 10.6 C10.7 10.3 11.5 10.8 12 11.5 C12.5 10.8 13.3 10.3 14.2 10.6 C15.6 11 15.8 12.7 14.8 13.7 Z" fill="#FF4D94"/>
			</svg>"""
		"sleep":
			# Cute crescent moon + star
			return """<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24">
				<path d="M15.8 4.2 C10.6 4.4 6.5 8.7 6.5 14 C6.5 17.8 9.2 20.5 13 20.5 C16.3 20.5 19.1 18.4 20 15.4 C18.8 16 17.5 16.2 16.1 16 C12.7 15.4 10.5 12.2 11.1 8.8 C11.5 6.8 13.4 5 15.8 4.2 Z" fill="#FFF2A6" stroke="#3A2347" stroke-width="2" stroke-linejoin="round"/>
				<path d="M18.5 4 L19.3 6.2 L21.5 7 L19.3 7.8 L18.5 10 L17.7 7.8 L15.5 7 L17.7 6.2 Z" fill="#FFF8D6"/>
			</svg>"""
		"deploy":
			# Cute pastel sparkle rocket/bolt
			return """<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24">
				<path d="M12 2.5 L14.8 9.2 L21.5 12 L14.8 14.8 L12 21.5 L9.2 14.8 L2.5 12 L9.2 9.2 Z" fill="#FFF8D6" stroke="#224A3B" stroke-width="2" stroke-linejoin="round"/>
			</svg>"""
		"flower":
			# Cute 5-petal sakura blossom
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<circle cx="12" cy="6.2" r="4" fill="#FFD1E8" stroke="#4A1F3D" stroke-width="1.6"/>
				<circle cx="17.5" cy="10.2" r="4" fill="#FFD1E8" stroke="#4A1F3D" stroke-width="1.6"/>
				<circle cx="15.4" cy="16.6" r="4" fill="#FFD1E8" stroke="#4A1F3D" stroke-width="1.6"/>
				<circle cx="8.6" cy="16.6" r="4" fill="#FFD1E8" stroke="#4A1F3D" stroke-width="1.6"/>
				<circle cx="6.5" cy="10.2" r="4" fill="#FFD1E8" stroke="#4A1F3D" stroke-width="1.6"/>
				<circle cx="12" cy="12" r="3" fill="#FFE082"/>
			</svg>"""
		"heart":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24">
				<path d="M12 20.5 L4.6 13.2 C2.2 10.8 2.6 6.6 5.8 5.2 C8.1 4.2 10.6 5.2 12 7.2 C13.4 5.2 15.9 4.2 18.2 5.2 C21.4 6.6 21.8 10.8 19.4 13.2 Z" fill="#FF85B8" stroke="#4A1F3D" stroke-width="1.8" stroke-linejoin="round"/>
			</svg>"""
		"chat":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<path d="M4 5.5 C4 4.1 5.1 3 6.5 3 H17.5 C18.9 3 20 4.1 20 5.5 V14.5 C20 15.9 18.9 17 17.5 17 H10 L5.5 21 V17 H6.5 C5.1 17 4 15.9 4 14.5 Z" fill="#FFE0F0" stroke="#4A1F3D" stroke-width="1.8" stroke-linejoin="round"/>
				<circle cx="9" cy="10" r="1.3" fill="#FF6FA8"/>
				<circle cx="12" cy="10" r="1.3" fill="#B58BFF"/>
				<circle cx="15" cy="10" r="1.3" fill="#56C2F0"/>
			</svg>"""
		"dots":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="46" height="16" viewBox="0 0 46 16">
				<circle cx="7" cy="8" r="5.5" fill="#FF85B8"/>
				<circle cx="23" cy="8" r="5.5" fill="#FFD166"/>
				<circle cx="39" cy="8" r="5.5" fill="#66E6B8"/>
			</svg>"""
		"search":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24">
				<circle cx="10.5" cy="10.5" r="6.2" fill="#E3F8FF" stroke="#2B4B6F" stroke-width="2.2"/>
				<line x1="15.2" y1="15.2" x2="20.5" y2="20.5" stroke="#2B4B6F" stroke-width="2.8" stroke-linecap="round"/>
				<circle cx="8.5" cy="8.5" r="1.5" fill="#FFFFFF"/>
			</svg>"""
		"dark":
			# Cute edgy cyber-skull icon for darknet gigs
			return """<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24">
				<path d="M12 3 C7 3 4 6.5 4 11 C4 13.8 5.4 16 7.5 17.2 V20 H16.5 V17.2 C18.6 16 20 13.8 20 11 C20 6.5 17 3 12 3 Z" fill="#FFE6EE" stroke="#3B0D1E" stroke-width="2" stroke-linejoin="round"/>
				<circle cx="9" cy="11.2" r="2.1" fill="#FF3864"/>
				<circle cx="15" cy="11.2" r="2.1" fill="#FF3864"/>
				<line x1="10" y1="17" x2="10" y2="20" stroke="#3B0D1E" stroke-width="1.6"/>
				<line x1="14" y1="17" x2="14" y2="20" stroke="#3B0D1E" stroke-width="1.6"/>
			</svg>"""
		"chip":
			# Cute pastel CPU & RAM chip icon
			return """<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24">
				<rect x="6" y="6" width="12" height="12" rx="2.5" fill="#E3F8FF" stroke="#2B3D5E" stroke-width="2"/>
				<rect x="9.5" y="9.5" width="5" height="5" rx="1" fill="#7CD8FF"/>
				<line x1="9" y1="2.5" x2="9" y2="5.5" stroke="#2B3D5E" stroke-width="2" stroke-linecap="round"/>
				<line x1="15" y1="2.5" x2="15" y2="5.5" stroke="#2B3D5E" stroke-width="2" stroke-linecap="round"/>
				<line x1="9" y1="18.5" x2="9" y2="21.5" stroke="#2B3D5E" stroke-width="2" stroke-linecap="round"/>
				<line x1="15" y1="18.5" x2="15" y2="21.5" stroke="#2B3D5E" stroke-width="2" stroke-linecap="round"/>
				<line x1="2.5" y1="9" x2="5.5" y2="9" stroke="#2B3D5E" stroke-width="2" stroke-linecap="round"/>
				<line x1="2.5" y1="15" x2="5.5" y2="15" stroke="#2B3D5E" stroke-width="2" stroke-linecap="round"/>
				<line x1="18.5" y1="9" x2="21.5" y2="9" stroke="#2B3D5E" stroke-width="2" stroke-linecap="round"/>
				<line x1="18.5" y1="15" x2="21.5" y2="15" stroke="#2B3D5E" stroke-width="2" stroke-linecap="round"/>
			</svg>"""
		"tv":
			# Cute pastel Netplik play screen icon
			return """<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24">
				<rect x="3" y="5" width="18" height="14" rx="3" fill="#FFE6F0" stroke="#4A1F3D" stroke-width="2"/>
				<polygon points="10,8.5 16.5,12 10,15.5" fill="#FF4D88"/>
			</svg>"""
		"scooter":
			# Cute GoTek meal voucher icon
			return """<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24">
				<rect x="3" y="6" width="18" height="12" rx="3" fill="#E3FFF4" stroke="#1E4D3B" stroke-width="2"/>
				<circle cx="9" cy="12" r="2.2" fill="#38A882"/>
				<line x1="13" y1="10" x2="18" y2="10" stroke="#1E4D3B" stroke-width="2" stroke-linecap="round"/>
				<line x1="13" y1="14" x2="17" y2="14" stroke="#1E4D3B" stroke-width="2" stroke-linecap="round"/>
			</svg>"""
		"bot":
			# Cute kawaii AI bot face icon
			return """<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24">
				<line x1="12" y1="3" x2="12" y2="6.5" stroke="#3A2347" stroke-width="2" stroke-linecap="round"/>
				<circle cx="12" cy="2.8" r="1.6" fill="#FF85B8"/>
				<rect x="4" y="6.5" width="16" height="13" rx="4" fill="#F0E6FF" stroke="#3A2347" stroke-width="2"/>
				<circle cx="9.2" cy="12.2" r="1.6" fill="#3A2347"/>
				<circle cx="14.8" cy="12.2" r="1.6" fill="#3A2347"/>
				<path d="M9.5 15.8 Q12 17.5 14.5 15.8" fill="none" stroke="#FF6FA8" stroke-width="1.8" stroke-linecap="round"/>
			</svg>"""
		"coffee":
			# Cute pastel coffee mug with steam
			return """<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24">
				<path d="M5 9 H16 V16.5 C16 18.8 14.2 20.5 11.8 20.5 H9.2 C6.8 20.5 5 18.8 5 16.5 Z" fill="#FFF3E0" stroke="#4A2E1B" stroke-width="2" stroke-linejoin="round"/>
				<path d="M16 10.5 H18 C19.5 10.5 20.5 11.6 20.5 13 C20.5 14.4 19.5 15.5 18 15.5 H16" fill="none" stroke="#4A2E1B" stroke-width="2" stroke-linecap="round"/>
				<path d="M8.5 6.2 Q9.5 4.5 8.5 3" fill="none" stroke="#8C5A3C" stroke-width="1.8" stroke-linecap="round"/>
				<path d="M12.5 6.2 Q13.5 4.5 12.5 3" fill="none" stroke="#8C5A3C" stroke-width="1.8" stroke-linecap="round"/>
			</svg>"""
		"sound_on":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<polygon points="4,9 9,9 14,5 14,19 9,15 4,15" fill="#FFF5FA" stroke="#3A2347" stroke-width="2" stroke-linejoin="round"/>
				<path d="M17.2 8.8 Q20 12 17.2 15.2" fill="none" stroke="#3A2347" stroke-width="2" stroke-linecap="round"/>
				<path d="M19.8 6.4 Q23.2 12 19.8 17.6" fill="none" stroke="#3A2347" stroke-width="1.8" stroke-linecap="round"/>
			</svg>"""
		"sound_off":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<polygon points="4,9 9,9 14,5 14,19 9,15 4,15" fill="#FFE6EE" stroke="#3A2347" stroke-width="2" stroke-linejoin="round"/>
				<line x1="17" y1="9" x2="22" y2="15" stroke="#FF4D6D" stroke-width="2.2" stroke-linecap="round"/>
				<line x1="22" y1="9" x2="17" y2="15" stroke="#FF4D6D" stroke-width="2.2" stroke-linecap="round"/>
			</svg>"""
		"stat_energy":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<polygon points="13.5,2 4.5,13.5 11.2,13.5 9.8,22 19.5,10.2 12.8,10.2" fill="#FFE066" stroke="#23193B" stroke-width="1.8" stroke-linejoin="round"/>
			</svg>"""
		"stat_hunger":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<path d="M4 12 H20 C20 17 16.8 20.5 12 20.5 C7.2 20.5 4 17 4 12 Z" fill="#FFB478" stroke="#23193B" stroke-width="1.8" stroke-linejoin="round"/>
				<path d="M6.5 12 C7.2 8.2 9.4 6.5 12 6.5 C14.6 6.5 16.8 8.2 17.5 12 Z" fill="#FFF7EB" stroke="#23193B" stroke-width="1.6"/>
				<line x1="14.5" y1="4.2" x2="20.5" y2="8.5" stroke="#FFE0A3" stroke-width="2" stroke-linecap="round"/>
			</svg>"""
		"stat_hygiene":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<path d="M12 2.5 C12 2.5 5.5 10.2 5.5 14.8 C5.5 18.6 8.4 21.5 12 21.5 C15.6 21.5 18.5 18.6 18.5 14.8 C18.5 10.2 12 2.5 12 2.5 Z" fill="#7CD8FF" stroke="#1A2C4A" stroke-width="1.8" stroke-linejoin="round"/>
				<path d="M9.5 14.2 C9.5 16.2 10.7 17.6 12.2 18" fill="none" stroke="#FFFFFF" stroke-width="2" stroke-linecap="round"/>
			</svg>"""
		"stat_sanity":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<path d="M9.5 4.5 C6.8 4.5 5 6.6 5 9.2 C3.8 10.2 3.5 12.2 4.6 13.8 C4.2 16 5.8 18.2 8.2 18.5 C9.2 19.6 10.8 19.6 11.8 18.8 V5.5 C11.2 4.8 10.4 4.5 9.5 4.5 Z" fill="#C59BFF" stroke="#23193B" stroke-width="1.7" stroke-linejoin="round"/>
				<path d="M14.5 4.5 C17.2 4.5 19 6.6 19 9.2 C20.2 10.2 20.5 12.2 19.4 13.8 C19.8 16 18.2 18.2 15.8 18.5 C14.8 19.6 13.2 19.6 12.2 18.8 V5.5 C12.8 4.8 13.6 4.5 14.5 4.5 Z" fill="#9BB1FF" stroke="#23193B" stroke-width="1.7" stroke-linejoin="round"/>
			</svg>"""
		"bond_partner":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<path d="M12 20.5 L4.4 13 C2 10.6 2.5 6.4 5.7 5 C8 4 10.5 5 12 7 C13.5 5 16 4 18.3 5 C21.5 6.4 22 10.6 19.6 13 Z" fill="#FF6FA8" stroke="#2B142C" stroke-width="1.8" stroke-linejoin="round"/>
				<circle cx="8.2" cy="8.8" r="1.4" fill="#FFD6EA"/>
			</svg>"""
		"bond_client":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<rect x="8.5" y="4" width="7" height="4" rx="1.2" fill="none" stroke="#66E6B8" stroke-width="2"/>
				<rect x="3" y="7.5" width="18" height="12.5" rx="2.8" fill="#66E6B8" stroke="#183830" stroke-width="1.8"/>
				<line x1="3.5" y1="13" x2="20.5" y2="13" stroke="#183830" stroke-width="1.6"/>
				<rect x="10.2" y="11.5" width="3.6" height="3.2" rx="0.8" fill="#FFF8D6"/>
			</svg>"""
		"bond_mom":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<path d="M3.5 11.5 L12 4 L20.5 11.5 V20 H3.5 Z" fill="#FFD180" stroke="#362218" stroke-width="1.8" stroke-linejoin="round"/>
				<path d="M12 17.6 L9.3 14.9 C8.3 13.9 8.6 12.2 9.9 11.8 C10.7 11.5 11.5 11.9 12 12.6 C12.5 11.9 13.3 11.5 14.1 11.8 C15.4 12.2 15.7 13.9 14.7 14.9 Z" fill="#FF5C8A"/>
			</svg>"""
		"bond_raka":
			# Cool pastel headphones icon for best friend Raka
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<path d="M4.5 14 V12 C4.5 7.6 7.8 4.2 12 4.2 C16.2 4.2 19.5 7.6 19.5 12 V14" fill="none" stroke="#7CD8FF" stroke-width="2.4" stroke-linecap="round"/>
				<rect x="2.8" y="12.5" width="4.4" height="7" rx="2" fill="#7CD8FF" stroke="#182B47" stroke-width="1.7"/>
				<rect x="16.8" y="12.5" width="4.4" height="7" rx="2" fill="#7CD8FF" stroke="#182B47" stroke-width="1.7"/>
				<circle cx="12" cy="11.5" r="2.2" fill="#FFE082"/>
			</svg>"""
		"bond_hacker":
			# Neon cyberpunk cat-hoodie visor icon for secret hacker confidant NekoPhantom
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<path d="M5 10 L7 4 L10.5 7.5 H13.5 L17 4 L19 10 C20.2 12.2 20 16.5 18 19.2 H6 C4 16.5 3.8 12.2 5 10 Z" fill="#23122B" stroke="#FF4D6D" stroke-width="1.9" stroke-linejoin="round"/>
				<rect x="6.5" y="11" width="11" height="4.2" rx="2" fill="#FF4D6D"/>
				<circle cx="9.6" cy="13.1" r="1.2" fill="#FFF5FA"/>
				<circle cx="14.4" cy="13.1" r="1.2" fill="#FFF5FA"/>
			</svg>"""
		"hangout":
			# Cute pastel double music-note icon for Hangout & Rhythm Social Links
			return """<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24">
				<path d="M9 17.5 V6.5 L19 4.5 V15.5" fill="none" stroke="#3A2347" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>
				<circle cx="6.8" cy="17.8" r="2.8" fill="#FF85B8" stroke="#3A2347" stroke-width="1.8"/>
				<circle cx="16.8" cy="15.8" r="2.8" fill="#7CD8FF" stroke="#3A2347" stroke-width="1.8"/>
				<path d="M9 9.5 L19 7.5" stroke="#FFE082" stroke-width="2" stroke-linecap="round"/>
			</svg>"""
		"star_filled":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<polygon points="12,2.4 14.9,8.4 21.5,9.3 16.7,13.9 17.9,20.5 12,17.3 6.1,20.5 7.3,13.9 2.5,9.3 9.1,8.4" fill="#FFE066" stroke="#3A2347" stroke-width="1.6" stroke-linejoin="round"/>
			</svg>"""
		"star_empty":
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<polygon points="12,2.4 14.9,8.4 21.5,9.3 16.7,13.9 17.9,20.5 12,17.3 6.1,20.5 7.3,13.9 2.5,9.3 9.1,8.4" fill="#2A1D42" stroke="#7A65A3" stroke-width="1.6" stroke-linejoin="round"/>
			</svg>"""
		"quest_log":
			# Cute pastel clipboard / quest journal icon
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<rect x="4.5" y="4.5" width="15" height="17" rx="3" fill="#FFF5FA" stroke="#2B193D" stroke-width="1.8"/>
				<rect x="8.5" y="2.5" width="7" height="4" rx="1.5" fill="#FFE066" stroke="#2B193D" stroke-width="1.6"/>
				<line x1="8" y1="11" x2="16" y2="11" stroke="#FF85B8" stroke-width="2" stroke-linecap="round"/>
				<line x1="8" y1="15" x2="14.5" y2="15" stroke="#7CD8FF" stroke-width="2" stroke-linecap="round"/>
				<line x1="8" y1="18.5" x2="12.5" y2="18.5" stroke="#66E6B8" stroke-width="2" stroke-linecap="round"/>
			</svg>"""
		"learn":
			# Cute pastel coding textbook / academy icon
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<path d="M3 6.5 C3 5.2 4.2 4.5 6 4.5 H11.5 V19.5 H6 C4.2 19.5 3 20.1 3 21 Z" fill="#E3F8FF" stroke="#2B193D" stroke-width="1.8" stroke-linejoin="round"/>
				<path d="M21 6.5 C21 5.2 19.8 4.5 18 4.5 H12.5 V19.5 H18 C19.8 19.5 21 20.1 21 21 Z" fill="#FFF5FA" stroke="#2B193D" stroke-width="1.8" stroke-linejoin="round"/>
				<polyline points="8.6,9.5 6.4,12 8.6,14.5" fill="none" stroke="#459CC7" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>
				<polyline points="15.4,9.5 17.6,12 15.4,14.5" fill="none" stroke="#D6558B" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>
			</svg>"""
		"skills":
			# Cute pastel RPG skill star / talent crest icon
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<polygon points="12,2.2 14.9,8.4 21.6,9.2 16.6,13.9 18,20.6 12,17.2 6,20.6 7.4,13.9 2.4,9.2 9.1,8.4" fill="#FFE066" stroke="#2B193D" stroke-width="1.8" stroke-linejoin="round"/>
				<circle cx="12" cy="12" r="2.3" fill="#FFF5FA"/>
			</svg>"""
		"boss":
			# Neon glitch bug skull boss icon
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<circle cx="12" cy="11.5" r="7.5" fill="#FF4D6D" stroke="#231024" stroke-width="1.8"/>
				<rect x="8" y="9" width="2.8" height="2.8" rx="0.6" fill="#FFF5FA"/>
				<rect x="13.2" y="9" width="2.8" height="2.8" rx="0.6" fill="#FFF5FA"/>
				<path d="M8.5 15.5 H15.5" stroke="#231024" stroke-width="2" stroke-linecap="round"/>
				<line x1="4" y1="6" x2="7.5" y2="8" stroke="#FF85B8" stroke-width="2" stroke-linecap="round"/>
				<line x1="20" y1="6" x2="16.5" y2="8" stroke="#FF85B8" stroke-width="2" stroke-linecap="round"/>
			</svg>"""
		"shield":
			# Cute pastel refactor shield icon
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<path d="M12 2.8 L19.5 6 V11.5 C19.5 16.4 16.2 19.9 12 21.5 C7.8 19.9 4.5 16.4 4.5 11.5 V6 Z" fill="#7CD8FF" stroke="#1A2C4A" stroke-width="1.8" stroke-linejoin="round"/>
				<path d="M9 12.2 L11.2 14.4 L15.5 9.8" fill="none" stroke="#FFFFFF" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"/>
			</svg>"""
		"sword_code":
			# Cute pastel code strike blade icon
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<polygon points="19.5,3.5 15.5,4.2 7.2,12.5 11.5,16.8 19.8,8.5" fill="#66E6B8" stroke="#183830" stroke-width="1.8" stroke-linejoin="round"/>
				<line x1="6.5" y1="11.5" x2="12.5" y2="17.5" stroke="#FFE066" stroke-width="2.4" stroke-linecap="round"/>
				<line x1="4.5" y1="19.5" x2="8.8" y2="15.2" stroke="#D6558B" stroke-width="2.6" stroke-linecap="round"/>
			</svg>"""
		"odd_job":
			# Cute goofy pastel boba mascot cup icon for Odd Jobs
			return """<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
				<line x1="12" y1="2.5" x2="14.2" y2="7.5" stroke="#FF4D94" stroke-width="2.4" stroke-linecap="round"/>
				<path d="M6 8 H18 L16.6 20.5 H7.4 Z" fill="#FFE0B5" stroke="#362218" stroke-width="1.8" stroke-linejoin="round"/>
				<rect x="5" y="6.8" width="14" height="2.4" rx="1.2" fill="#FF85B8" stroke="#362218" stroke-width="1.5"/>
				<circle cx="9.6" cy="12.2" r="1.1" fill="#362218"/>
				<circle cx="14.4" cy="12.2" r="1.1" fill="#362218"/>
				<circle cx="9.2" cy="17.6" r="1.4" fill="#362218"/>
				<circle cx="12.2" cy="18.2" r="1.4" fill="#362218"/>
				<circle cx="14.8" cy="17.2" r="1.4" fill="#362218"/>
			</svg>"""
	return ""


static func build_theme() -> Theme:
	var t := Theme.new()

	# Default font colors
	t.set_color("font_color", "Label", CREAM_TEXT)
	t.set_color("default_color", "RichTextLabel", CREAM_TEXT)
	t.set_color("font_color", "Button", DARK_TEXT)
	t.set_color("font_hover_color", "Button", DARK_TEXT)
	t.set_color("font_pressed_color", "Button", DARK_TEXT)
	t.set_color("font_focus_color", "Button", DARK_TEXT)
	t.set_color("font_disabled_color", "Button", Color("#9382B0"))

	# PanelContainer default (cozy rounded pastel-bordered card)
	var panel := make_panel_style(BG_PANEL, LAVENDER, 16, 2, 8)
	t.set_stylebox("panel", "PanelContainer", panel)

	# Default Button (kawaii chunky pastel pill)
	t.set_stylebox("normal", "Button", make_button_style(SAKURA, Color("#FFB8D8"), SAKURA_DEEP, 12, 4))
	t.set_stylebox("hover", "Button", make_button_style(Color("#FF9CC5"), Color("#FFD4E8"), SAKURA_DEEP, 12, 4))
	t.set_stylebox("pressed", "Button", make_button_style(Color("#EB6FA3"), Color("#FFB8D8"), SAKURA_DEEP, 12, 1))
	t.set_stylebox("disabled", "Button", make_button_style(Color("#3F305C"), Color("#564478"), Color("#2E2146"), 12, 2))
	var focus_sb := StyleBoxEmpty.new()
	t.set_stylebox("focus", "Button", focus_sb)

	# ProgressBar (candy track + sakura fill)
	var pb_bg := StyleBoxFlat.new()
	pb_bg.bg_color = BG_INNER
	pb_bg.border_color = Color("#6B5199")
	pb_bg.set_border_width_all(2)
	pb_bg.set_corner_radius_all(10)
	t.set_stylebox("background", "ProgressBar", pb_bg)

	var pb_fill := StyleBoxFlat.new()
	pb_fill.bg_color = SAKURA
	pb_fill.border_color = Color("#FFC7DF")
	pb_fill.border_width_top = 2
	pb_fill.set_corner_radius_all(8)
	t.set_stylebox("fill", "ProgressBar", pb_fill)
	t.set_color("font_color", "ProgressBar", CREAM_TEXT)

	# HSeparator (soft sakura-lavender line)
	var sep := StyleBoxLine.new()
	sep.color = Color("#6B5199", 0.7)
	sep.thickness = 2
	t.set_stylebox("separator", "HSeparator", sep)

	# VScrollBar (slim rounded pastel grabber)
	var scroll_bg := StyleBoxFlat.new()
	scroll_bg.bg_color = Color("#211636", 0.55)
	scroll_bg.set_corner_radius_all(6)
	scroll_bg.content_margin_left = 4
	scroll_bg.content_margin_right = 4
	t.set_stylebox("scroll", "VScrollBar", scroll_bg)

	var grabber := StyleBoxFlat.new()
	grabber.bg_color = Color("#B58BFF", 0.75)
	grabber.set_corner_radius_all(6)
	t.set_stylebox("grabber", "VScrollBar", grabber)

	var grabber_hl := StyleBoxFlat.new()
	grabber_hl.bg_color = SKY
	grabber_hl.set_corner_radius_all(6)
	t.set_stylebox("grabber_highlight", "VScrollBar", grabber_hl)
	t.set_stylebox("grabber_pressed", "VScrollBar", grabber_hl)

	# Styled TooltipPanel + TooltipLabel for crisp HUD icon tooltips
	var tip_sb := StyleBoxFlat.new()
	tip_sb.bg_color = Color("#151C36", 0.97)
	tip_sb.border_color = SKY
	tip_sb.set_border_width_all(2)
	tip_sb.set_corner_radius_all(8)
	tip_sb.content_margin_left = 10
	tip_sb.content_margin_right = 10
	tip_sb.content_margin_top = 6
	tip_sb.content_margin_bottom = 6
	tip_sb.shadow_color = Color(0.02, 0.04, 0.12, 0.5)
	tip_sb.shadow_size = 8
	t.set_stylebox("panel", "TooltipPanel", tip_sb)
	t.set_color("font_color", "TooltipLabel", CREAM_TEXT)
	t.set_font_size("font_size", "TooltipLabel", 13)

	return t


static func make_panel_style(
	bg: Color,
	border: Color,
	radius: int = 16,
	border_width: int = 2,
	shadow_size: int = 8
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	if shadow_size > 0:
		sb.shadow_color = Color(0.08, 0.03, 0.18, 0.36)
		sb.shadow_size = shadow_size
		sb.shadow_offset = Vector2(0, 4)
	return sb


static func make_button_style(
	fill: Color,
	top_edge: Color,
	bottom_lip: Color,
	radius: int = 12,
	bottom_width: int = 4
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = bottom_lip
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = bottom_width
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10 + (4 - bottom_width)
	# Subtle highlight tint via anti-aliasing & crisp border
	if top_edge.a > 0.0:
		sb.anti_aliasing = true
	return sb


static func style_pastel_button(btn: Button, fill: Color, lip: Color, text_col: Color = DARK_TEXT) -> void:
	if btn == null:
		return
	var hover := fill.lightened(0.12)
	var pressed := fill.darkened(0.08)
	btn.add_theme_stylebox_override("normal", make_button_style(fill, hover, lip, 12, 4))
	btn.add_theme_stylebox_override("hover", make_button_style(hover, hover, lip, 12, 4))
	btn.add_theme_stylebox_override("pressed", make_button_style(pressed, fill, lip, 12, 1))
	btn.add_theme_stylebox_override("disabled", make_button_style(Color("#3D2E59"), Color("#514070"), Color("#2A1F40"), 12, 2))
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col)
	btn.add_theme_color_override("font_pressed_color", text_col)
	btn.add_theme_color_override("font_focus_color", text_col)
	btn.add_theme_color_override("font_disabled_color", Color("#8F7CAE"))
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
