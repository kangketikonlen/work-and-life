extends RefCounted

# Centralized registry for all 5 Confidant Pixel-Art Rhythm Skins:
#   - mom        : Cozy Sundanese Pixel Kitchen (DAPUR SUNDA)
#   - raka       : Mecha Hangar Super-Robot (MECHA HANGAR)
#   - girlfriend : Romantic Sakura Night (SAKURA NIGHT)
#   - client     : Mozart-Era Classical Salon (MOZART SALON)
#   - hacker     : ShadowBoard Cyber CRT Terminal (SHADOWBOARD CRT)

const FRAME_WIDTH := 342
const FRAME_HEIGHT := 192
const FRAME_COUNT := 8

static var _texture_cache: Dictionary = {}


static func get_skin(confidant_id: String) -> Dictionary:
	match confidant_id:
		"mom":
			return {
				"id": "mom",
				"skin_name_en": "SUNDANESE KITCHEN",
				"skin_name_id": "DAPUR SUNDA",
				"bg_sheet_path": "res://assets/skins/mom/bg_sheet.png",
				"note_sheet_path": "res://assets/skins/mom/notes.png",
				"fps": 6.0,
				"lane_colors": [
					Color("#FF6B5B"), # Chili Coral
					Color("#FFB830"), # Turmeric Gold
					Color("#58D68D"), # Pandan Green
					Color("#FF945E"), # Terracotta Peach
				],
				"highway_bg": Color("#1E110C", 0.70),
				"lane_divider": Color("#8A5430", 0.58),
				"rail_color": Color("#FFB85C"),
				"hit_line_color": Color("#FFF0C9", 0.88),
				"hold_core_color": Color("#FFF7D6"),
				"panel_bg": Color("#2A1710", 0.82),
				"panel_border": Color("#FFB478"),
				"panel_border_alt": Color("#F2C96B"),
				"frame_bg": Color("#21120C", 0.76),
				"frame_border": Color("#E89B54"),
				"topbar_bg": Color("#2B1710", 0.90),
				"topbar_border": Color("#FFB478"),
				"title_color": Color("#FFE6B8"),
				"subtitle_color": Color("#F0C298"),
				"progress_fill": Color("#FFB830"),
				"progress_bg": Color("#170C08", 0.90),
				"particle_style": "steam_heart",
				"judg_perfect": Color("#FFE066"),
				"judg_good": Color("#58D68D"),
				"judg_miss": Color("#FF5C66"),
				"glyph_color": Color("#241008"),
			}
		"raka":
			return {
				"id": "raka",
				"skin_name_en": "MECHA HANGAR",
				"skin_name_id": "HANGAR MECHA",
				"bg_sheet_path": "res://assets/skins/raka/bg_sheet.png",
				"note_sheet_path": "res://assets/skins/raka/notes.png",
				"fps": 8.0,
				"lane_colors": [
					Color("#38D9FF"), # Cyan Core
					Color("#5C8DFF"), # Cobalt Steel
					Color("#FFB830"), # Amber Thruster
					Color("#FF4B6E"), # Crimson Laser
				],
				"highway_bg": Color("#091122", 0.68),
				"lane_divider": Color("#285A8A", 0.60),
				"rail_color": Color("#38D9FF"),
				"hit_line_color": Color("#D8F8FF", 0.90),
				"hold_core_color": Color("#E5FBFF"),
				"panel_bg": Color("#0E182E", 0.80),
				"panel_border": Color("#38D9FF"),
				"panel_border_alt": Color("#FFB830"),
				"frame_bg": Color("#0B1326", 0.74),
				"frame_border": Color("#38D9FF"),
				"topbar_bg": Color("#0E182E", 0.90),
				"topbar_border": Color("#38D9FF"),
				"title_color": Color("#A8F2FF"),
				"subtitle_color": Color("#8AC0E8"),
				"progress_fill": Color("#38D9FF"),
				"progress_bg": Color("#060C18", 0.92),
				"particle_style": "mecha_spark",
				"judg_perfect": Color("#FFE45C"),
				"judg_good": Color("#38D9FF"),
				"judg_miss": Color("#FF4B6E"),
				"glyph_color": Color("#081020"),
			}
		"girlfriend":
			return {
				"id": "girlfriend",
				"skin_name_en": "SAKURA NIGHT",
				"skin_name_id": "MALAM SAKURA",
				"bg_sheet_path": "res://assets/skins/girlfriend/bg_sheet.png",
				"note_sheet_path": "res://assets/skins/girlfriend/notes.png",
				"fps": 5.5,
				"lane_colors": [
					Color("#FF85B8"), # Sakura Pink
					Color("#C49BFF"), # Moon Lavender
					Color("#FF7EA1"), # Rose Coral
					Color("#FFB98A"), # Starlight Peach
				],
				"highway_bg": Color("#1B0F2B", 0.68),
				"lane_divider": Color("#8A4A7A", 0.55),
				"rail_color": Color("#FF9EC8"),
				"hit_line_color": Color("#FFF0F8", 0.90),
				"hold_core_color": Color("#FFF5FA"),
				"panel_bg": Color("#261330", 0.80),
				"panel_border": Color("#FF85B8"),
				"panel_border_alt": Color("#FFD1E8"),
				"frame_bg": Color("#1E102B", 0.74),
				"frame_border": Color("#FF9EC8"),
				"topbar_bg": Color("#261330", 0.90),
				"topbar_border": Color("#FF85B8"),
				"title_color": Color("#FFD6EC"),
				"subtitle_color": Color("#E4B8D8"),
				"progress_fill": Color("#FF85B8"),
				"progress_bg": Color("#14091E", 0.90),
				"particle_style": "sakura_petal",
				"judg_perfect": Color("#FFE596"),
				"judg_good": Color("#FFB5D8"),
				"judg_miss": Color("#FF5C77"),
				"glyph_color": Color("#260D20"),
			}
		"client":
			return {
				"id": "client",
				"skin_name_en": "MOZART SALON",
				"skin_name_id": "SALON MOZART",
				"bg_sheet_path": "res://assets/skins/client/bg_sheet.png",
				"note_sheet_path": "res://assets/skins/client/notes.png",
				"fps": 6.0,
				"lane_colors": [
					Color("#F5EBD6"), # Ivory Pearl
					Color("#F2C96B"), # Antique Gold
					Color("#5CE0B0"), # Emerald Velvet
					Color("#E05A78"), # Royal Ruby
				],
				"highway_bg": Color("#191014", 0.70),
				"lane_divider": Color("#8C6A2E", 0.58),
				"rail_color": Color("#F2C96B"),
				"hit_line_color": Color("#FFF5D6", 0.90),
				"hold_core_color": Color("#FFF8DE"),
				"panel_bg": Color("#211418", 0.82),
				"panel_border": Color("#E8C56A"),
				"panel_border_alt": Color("#66E6B8"),
				"frame_bg": Color("#1A1014", 0.76),
				"frame_border": Color("#D9AE4E"),
				"topbar_bg": Color("#241519", 0.90),
				"topbar_border": Color("#E8C56A"),
				"title_color": Color("#FFE9A8"),
				"subtitle_color": Color("#D8C29C"),
				"progress_fill": Color("#E8C56A"),
				"progress_bg": Color("#120A0D", 0.92),
				"particle_style": "music_note",
				"judg_perfect": Color("#FFE580"),
				"judg_good": Color("#5CE0B0"),
				"judg_miss": Color("#E05A78"),
				"glyph_color": Color("#1E110A"),
			}
		"hacker":
			return {
				"id": "hacker",
				"skin_name_en": "SHADOWBOARD CRT",
				"skin_name_id": "TERMINAL SHADOWBOARD",
				"bg_sheet_path": "res://assets/skins/hacker/bg_sheet.png",
				"note_sheet_path": "res://assets/skins/hacker/notes.png",
				"fps": 9.0,
				"lane_colors": [
					Color("#FF4D6D"), # Neon Crimson
					Color("#39FF88"), # Matrix Green
					Color("#38D9FF"), # Cyber Cyan
					Color("#FFB830"), # Warning Amber
				],
				"highway_bg": Color("#060B10", 0.70),
				"lane_divider": Color("#1A6E40", 0.58),
				"rail_color": Color("#39FF88"),
				"hit_line_color": Color("#FF4D6D", 0.92),
				"hold_core_color": Color("#D6FFE8"),
				"panel_bg": Color("#0A1016", 0.82),
				"panel_border": Color("#FF4D6D"),
				"panel_border_alt": Color("#39FF88"),
				"frame_bg": Color("#080E14", 0.76),
				"frame_border": Color("#39FF88"),
				"topbar_bg": Color("#0A1016", 0.92),
				"topbar_border": Color("#FF4D6D"),
				"title_color": Color("#39FF88"),
				"subtitle_color": Color("#FF8CA0"),
				"progress_fill": Color("#FF4D6D"),
				"progress_bg": Color("#04080C", 0.94),
				"particle_style": "hex_glitch",
				"judg_perfect": Color("#39FF88"),
				"judg_good": Color("#38D9FF"),
				"judg_miss": Color("#FF4D6D"),
				"glyph_color": Color("#05090E"),
			}
		_:
			return get_skin("raka")


static func get_skin_display_name(skin: Dictionary, lang: String) -> String:
	if lang == "id":
		return str(skin.get("skin_name_id", skin.get("skin_name_en", "PIXEL STAGE")))
	return str(skin.get("skin_name_en", "PIXEL STAGE"))


static func load_pixel_texture(res_path: String) -> Texture2D:
	if res_path == "":
		return null
	if _texture_cache.has(res_path):
		return _texture_cache[res_path]

	var tex: Texture2D = null
	if ResourceLoader.exists(res_path):
		var loaded = load(res_path)
		if loaded is Texture2D:
			tex = loaded

	if tex == null:
		var abs_path := ProjectSettings.globalize_path(res_path)
		if FileAccess.file_exists(abs_path):
			var img := Image.new()
			if img.load(abs_path) == OK:
				tex = ImageTexture.create_from_image(img)

	if tex != null:
		_texture_cache[res_path] = tex
	return tex


static func make_pixel_panel_style(
	bg_color: Color,
	border_color: Color,
	border_width: int = 3,
	shadow_size: int = 4
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(2) # Crisp pixel-stepped corners
	sb.anti_aliasing = false
	if shadow_size > 0:
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
		sb.shadow_size = 0
		sb.shadow_offset = Vector2(shadow_size, shadow_size)
	return sb
