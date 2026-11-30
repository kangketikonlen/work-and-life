extends Control

# Cute expression-reactive anime chibi MC portrait for the VN dialogue box.

var accent_color: Color = Color("#FF85B8")
var expression: String = "happy" # happy, sparkle, love, focused, sleepy, dizzy
var speaker_role: String = "mc" # mc, mom, doctor, girlfriend, client, landlord, narrator
var _time: float = 0.0


func _ready() -> void:
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(88, 88)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_character(speaker: String, mood_text: String, accent: Color) -> void:
	var sp := speaker.to_lower()
	if sp.contains("mom") or sp.contains("emak"):
		speaker_role = "mom"
	elif sp.contains("doctor") or sp.contains("dokter"):
		speaker_role = "doctor"
	elif sp.contains("girlfriend") or sp.contains("partner") or sp.contains("ayang"):
		speaker_role = "girlfriend"
	elif sp.contains("raka") or sp.contains("friend") or sp.contains("sobat") or sp.contains("bestie"):
		speaker_role = "raka"
	elif sp.contains("hacker") or sp.contains("neko") or sp.contains("phantom") or sp.contains("shadowboard"):
		speaker_role = "hacker"
	elif sp.contains("client") or sp.contains("klien") or sp.contains("broker") or sp.contains("hendra") or sp.contains("sinta") or sp.contains("dimas") or sp.contains("alvin") or sp.contains("clara") or sp.contains("reza") or sp.contains("bagas") or sp.contains("nabila") or sp.contains("@"):
		speaker_role = "client"
	elif sp.contains("landlord") or sp.contains("ibu kos"):
		speaker_role = "landlord"
	elif sp.contains("hr") or sp.contains("boss") or sp.contains("bos") or sp.contains("manager"):
		speaker_role = "hr"
	elif sp.contains("narrator") or sp.contains("narator"):
		speaker_role = "narrator"
	else:
		speaker_role = "mc"
	set_mood(mood_text, accent)


func set_mood(mood_text: String, accent: Color) -> void:
	accent_color = accent
	var lower := mood_text.to_lower()
	if lower.contains("sleep") or lower.contains("night") or lower.contains("relief"):
		expression = "sleepy"
	elif lower.contains("exhaust") or lower.contains("rough") or lower.contains("sloppy") or lower.contains("missed") or lower.contains("starving") or lower.contains("burnout") or lower.contains("messy") or lower.contains("distant") or lower.contains("guilty") or lower.contains("shatter") or lower.contains("heartbroken") or lower.contains("panic") or lower.contains("collaps") or lower.contains("failure") or lower.contains("rock bottom") or lower.contains("regret") or lower.contains("worried"):
		expression = "dizzy"
	elif lower.contains("check") or lower.contains("partner"):
		expression = "love"
	elif lower.contains("deploy") or lower.contains("revis") or lower.contains("co-worker") or lower.contains("dark") or lower.contains("thin ice") or lower.contains("firm") or lower.contains("code blue") or lower.contains("somber") or lower.contains("emergency") or lower.contains("terminat") or lower.contains("evict") or lower.contains("final"):
		expression = "focused"
	elif lower.contains("chore") or lower.contains("laundry") or lower.contains("gig"):
		expression = "sparkle"
	else:
		expression = "happy"
	queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var bob := sin(_time * 3.0) * 1.8
	var r := minf(size.x, size.y) * 0.46

	# Circular pastel badge frame
	draw_circle(c, r + 3.0, accent_color)
	draw_circle(c, r, Color("#24183B"))
	draw_circle(c + Vector2(0, 2), r * 0.88, accent_color.lerp(Color("#2D1F4A"), 0.72))

	var head := c + Vector2(0, 3.0 + bob)

	if speaker_role == "narrator":
		# Dreamy crescent moon + sparkle emblem for Narrator beats
		draw_circle(head + Vector2(0, -2), 14.0, Color("#FFE8A3"))
		draw_circle(head + Vector2(6, -5), 11.5, accent_color.lerp(Color("#2D1F4A"), 0.72))
		draw_circle(head + Vector2(-12, -10), 2.5, Color("#FFF5FA"))
		draw_circle(head + Vector2(13, 10), 2.0, Color("#FFD6EA"))
		return

	# Outfit / shoulders per speaker role
	var coat_col := Color("#2E4478") # Boy MC navy hoodie
	if speaker_role == "doctor":
		coat_col = Color("#F2F6FF")
	elif speaker_role == "mom":
		coat_col = Color("#D96B98")
	elif speaker_role == "girlfriend":
		coat_col = Color("#FF85B8")
	elif speaker_role == "raka":
		coat_col = Color("#2C85B8")
	elif speaker_role == "hacker":
		coat_col = Color("#1B1026")
	elif speaker_role == "client" or speaker_role == "landlord":
		coat_col = Color("#4B5578")
	elif speaker_role == "hr":
		coat_col = Color("#2C354A")
	draw_arc(head + Vector2(0, 34), 24.0, PI * 1.15, PI * 1.85, 20, coat_col, 16.0, true)
	if speaker_role == "mc":
		# Hoodie collar & white drawstrings for Boy MC
		draw_arc(head + Vector2(0, 22), 11.5, 0.15, PI - 0.15, 12, Color("#1D2B4F"), 3.2, true)
		draw_line(head + Vector2(-5.5, 22), head + Vector2(-5.5, 31), Color("#E6F2FF"), 1.8, true)
		draw_line(head + Vector2(5.5, 22), head + Vector2(5.5, 31), Color("#E6F2FF"), 1.8, true)
	elif speaker_role == "hr":
		# Corporate white collar + red tie
		draw_colored_polygon(PackedVector2Array([head + Vector2(-5, 21), head + Vector2(5, 21), head + Vector2(0, 31)]), Color("#F2F4F8"))
		draw_colored_polygon(PackedVector2Array([head + Vector2(-2, 23), head + Vector2(2, 23), head + Vector2(0, 33)]), Color("#E04860"))

	# Hair palette per speaker role
	var hair_col := Color("#232A45") # Boy MC crisp dark indigo-black hair
	var hair_hl := Color("#5468A3")
	match speaker_role:
		"mom":
			hair_col = Color("#5C3A4E")
			hair_hl = Color("#8C5D78")
		"doctor":
			hair_col = Color("#3A4F6B")
			hair_hl = Color("#6B87AB")
		"girlfriend":
			hair_col = Color("#C95B8E")
			hair_hl = Color("#FF9EC8")
		"raka":
			hair_col = Color("#633E2B")
			hair_hl = Color("#A87353")
		"hacker":
			hair_col = Color("#1A1326")
			hair_hl = Color("#FF4D6D")
		"client":
			hair_col = Color("#4A3B31")
			hair_hl = Color("#7A6454")
		"landlord":
			hair_col = Color("#5B5E6B")
			hair_hl = Color("#8B8FA1")
		"hr":
			hair_col = Color("#2F3342")
			hair_hl = Color("#606780")

	draw_circle(head + Vector2(0, -5), 23.5, hair_col)
	# Hair silhouettes per role: Boy MC has short spiky top + visible ears (no long side hair)
	if speaker_role == "mom":
		draw_circle(head + Vector2(0, -24), 9.0, hair_col)
	elif speaker_role == "girlfriend":
		draw_circle(head + Vector2(-18, 12), 10.5, hair_col)
		draw_circle(head + Vector2(18, 12), 10.5, hair_col)
	elif speaker_role == "raka":
		# Energetic messy tufts + cool teal/sky headphones around ears
		draw_colored_polygon(PackedVector2Array([head + Vector2(-21, -10), head + Vector2(-26, -18), head + Vector2(-14, -20)]), hair_col)
		draw_colored_polygon(PackedVector2Array([head + Vector2(21, -10), head + Vector2(26, -18), head + Vector2(14, -20)]), hair_col)
		draw_colored_polygon(PackedVector2Array([head + Vector2(-4, -25), head + Vector2(3, -33), head + Vector2(9, -23)]), hair_col)
		draw_arc(head + Vector2(0, -4), 23.0, PI * 1.05, PI * 1.95, 16, Color("#7CD8FF"), 3.2, true)
		draw_circle(head + Vector2(-20.5, 4.0), 5.6, Color("#7CD8FF"))
		draw_circle(head + Vector2(20.5, 4.0), 5.6, Color("#7CD8FF"))
		draw_circle(head + Vector2(-20.5, 4.0), 2.8, Color("#FFE082"))
		draw_circle(head + Vector2(20.5, 4.0), 2.8, Color("#FFE082"))
	elif speaker_role == "hacker":
		# Sleek cyberpunk cat-ear hood silhouette + neon magenta trim
		draw_circle(head + Vector2(0, -4), 25.5, Color("#241230"))
		draw_colored_polygon(PackedVector2Array([head + Vector2(-21, -12), head + Vector2(-17, -30), head + Vector2(-5, -20)]), Color("#241230"))
		draw_colored_polygon(PackedVector2Array([head + Vector2(21, -12), head + Vector2(17, -30), head + Vector2(5, -20)]), Color("#241230"))
		draw_colored_polygon(PackedVector2Array([head + Vector2(-18, -14), head + Vector2(-16, -25), head + Vector2(-9, -19)]), Color("#FF4D6D"))
		draw_colored_polygon(PackedVector2Array([head + Vector2(18, -14), head + Vector2(16, -25), head + Vector2(9, -19)]), Color("#FF4D6D"))
		draw_arc(head + Vector2(0, -2), 24.8, PI * 0.92, PI * 2.08, 22, Color("#FF4D6D"), 2.4, true)
	elif speaker_role == "mc":
		# Spiky short boyish silhouette tufts on top/sides
		draw_colored_polygon(PackedVector2Array([head + Vector2(-22, -8), head + Vector2(-26, -15), head + Vector2(-16, -18)]), hair_col)
		draw_colored_polygon(PackedVector2Array([head + Vector2(22, -8), head + Vector2(26, -15), head + Vector2(16, -18)]), hair_col)
		draw_colored_polygon(PackedVector2Array([head + Vector2(-6, -25), head + Vector2(-1, -33), head + Vector2(6, -24)]), hair_col)
		# Visible boyish ears
		draw_circle(head + Vector2(-18.5, 4.0), 4.0, Color("#FFE2D6"))
		draw_circle(head + Vector2(18.5, 4.0), 4.0, Color("#FFE2D6"))
	else:
		draw_circle(head + Vector2(-17.5, 4), 5.5, hair_col)
		draw_circle(head + Vector2(17.5, 4), 5.5, hair_col)

	# Chibi face
	var skin := Color("#FFE2D6")
	draw_circle(head + Vector2(0, 3), 18.0, skin)

	# Front anime bangs (sharper spiky fringe for Boy MC)
	var bangs: PackedVector2Array
	if speaker_role == "mc":
		bangs = PackedVector2Array([
			head + Vector2(-20, -1),
			head + Vector2(-19, -19),
			head + Vector2(-8, -26),
			head + Vector2(4, -27),
			head + Vector2(18, -20),
			head + Vector2(20, -1),
			head + Vector2(14, -7),
			head + Vector2(10, 1),
			head + Vector2(5, -8),
			head + Vector2(-1, 2),
			head + Vector2(-6, -8),
			head + Vector2(-12, 0),
			head + Vector2(-15, -7)
		])
	else:
		bangs = PackedVector2Array([
			head + Vector2(-21, -2),
			head + Vector2(-17, -20),
			head + Vector2(0, -25),
			head + Vector2(17, -20),
			head + Vector2(21, -2),
			head + Vector2(13, -7),
			head + Vector2(7, 0),
			head + Vector2(2, -8),
			head + Vector2(-4, 0),
			head + Vector2(-11, -7)
		])
	draw_colored_polygon(bangs, hair_col)
	# Hair shine crescent
	draw_arc(head + Vector2(0, -11), 11.5, PI * 1.2, PI * 1.8, 12, hair_hl, 2.2, true)
	# Doctor red cross badge
	if speaker_role == "doctor":
		draw_line(head + Vector2(10, 21), head + Vector2(10, 27), Color("#FF4D6D"), 2.4)
		draw_line(head + Vector2(7, 24), head + Vector2(13, 24), Color("#FF4D6D"), 2.4)

	# Cheek blush: subtle only for girlfriend/mom or MC love state
	if speaker_role in ["girlfriend", "mom"] or expression == "love":
		var blush := Color("#FF85B8", 0.52 if speaker_role in ["girlfriend", "mom"] else 0.35)
		draw_circle(head + Vector2(-10.5, 8.5), 3.6, blush)
		draw_circle(head + Vector2(10.5, 8.5), 3.6, blush)

	# Eyes & Mouth by expression
	var ink := Color("#231D38")
	if speaker_role == "hacker":
		# Neon cyber visor across eyes + sly hacker smirk
		draw_rect(Rect2(head + Vector2(-15.5, 0.5), Vector2(31.0, 8.2)), Color("#170B22"), true)
		draw_rect(Rect2(head + Vector2(-15.5, 0.5), Vector2(31.0, 8.2)), Color("#FF4D6D"), false, 1.8)
		var visor_col := Color("#FF4D6D") if expression == "dizzy" else Color("#66E6B8")
		if expression == "love":
			visor_col = Color("#FF85B8")
		draw_circle(head + Vector2(-7.0, 4.6), 2.5, visor_col)
		draw_circle(head + Vector2(7.0, 4.6), 2.5, visor_col)
		draw_arc(head + Vector2(0, 10.6), 3.6, 0.12, PI - 0.12, 10, ink, 2.0, true)
		return
	if speaker_role == "mc" and expression in ["happy", "sparkle"]:
		# Subtle boyish eyebrows
		draw_line(head + Vector2(-11.0, -1.2), head + Vector2(-4.5, -1.8), ink, 1.9, true)
		draw_line(head + Vector2(4.5, -1.8), head + Vector2(11.0, -1.2), ink, 1.9, true)

	match expression:
		"happy":
			if speaker_role == "mc":
				# Confident boyish smile & bright eyes
				for sx in [-7.2, 7.2]:
					draw_circle(head + Vector2(sx, 4.2), 3.8, ink)
					draw_circle(head + Vector2(sx - 1.1, 3.0), 1.3, Color.WHITE)
				draw_arc(head + Vector2(0, 9.6), 4.2, 0.15, PI - 0.15, 10, ink, 2.0, true)
			else:
				draw_arc(head + Vector2(-7.5, 4.5), 4.2, PI * 1.15, PI * 1.85, 10, ink, 2.4, true)
				draw_arc(head + Vector2(7.5, 4.5), 4.2, PI * 1.15, PI * 1.85, 10, ink, 2.4, true)
				draw_arc(head + Vector2(0, 10.0), 3.4, 0.15, PI - 0.15, 10, ink, 1.9, true)
		"sparkle":
			# Big shiny anime eyes
			for sx in [-7.5, 7.5]:
				draw_circle(head + Vector2(sx, 4.0), 4.4, ink)
				draw_circle(head + Vector2(sx - 1.3, 2.6), 1.7, Color.WHITE)
				draw_circle(head + Vector2(sx + 1.4, 5.4), 1.0, Color("#C9F0FF"))
			draw_arc(head + Vector2(0, 10.0), 3.4, 0.15, PI - 0.15, 10, ink, 1.9, true)
		"love":
			for sx in [-7.5, 7.5]:
				draw_arc(head + Vector2(sx, 4.5), 4.0, PI * 1.15, PI * 1.85, 10, ink, 2.4, true)
			draw_arc(head + Vector2(0, 10.0), 3.6, 0.15, PI - 0.15, 10, ink, 2.0, true)
			# Floating little heart
			var hy := -20.0 + sin(_time * 4.5) * 2.5
			var hc := head + Vector2(21.0, hy)
			draw_circle(hc + Vector2(-2.2, 0), 2.8, Color("#FF6FA8"))
			draw_circle(hc + Vector2(2.2, 0), 2.8, Color("#FF6FA8"))
			draw_colored_polygon(PackedVector2Array([hc + Vector2(-4.8, 1.0), hc + Vector2(4.8, 1.0), hc + Vector2(0, 6.2)]), Color("#FF6FA8"))
		"focused":
			for sx in [-7.5, 7.5]:
				draw_circle(head + Vector2(sx, 4.2), 3.8, ink)
				draw_circle(head + Vector2(sx - 1.1, 3.0), 1.4, Color.WHITE)
			# Determined angled brows
			draw_line(head + Vector2(-11.5, -1.5), head + Vector2(-4.0, 0.5), ink, 2.0, true)
			draw_line(head + Vector2(11.5, -1.5), head + Vector2(4.0, 0.5), ink, 2.0, true)
			draw_line(head + Vector2(-3.0, 11.2), head + Vector2(3.0, 11.2), ink, 2.0, true)
		"sleepy":
			draw_arc(head + Vector2(-7.5, 4.0), 4.0, 0.2, PI - 0.2, 10, ink, 2.2, true)
			draw_arc(head + Vector2(7.5, 4.0), 4.0, 0.2, PI - 0.2, 10, ink, 2.2, true)
			draw_circle(head + Vector2(0, 11.0), 2.2, Color("#E892A8"))
		"dizzy":
			# > < eyes
			draw_line(head + Vector2(-10.5, 2.0), head + Vector2(-5.0, 4.5), ink, 2.2, true)
			draw_line(head + Vector2(-10.5, 7.0), head + Vector2(-5.0, 4.5), ink, 2.2, true)
			draw_line(head + Vector2(10.5, 2.0), head + Vector2(5.0, 4.5), ink, 2.2, true)
			draw_line(head + Vector2(10.5, 7.0), head + Vector2(5.0, 4.5), ink, 2.2, true)
			draw_arc(head + Vector2(0, 12.5), 3.0, PI * 1.15, PI * 1.85, 8, ink, 1.9, true)
			# Anime sweatdrop
			draw_circle(head + Vector2(16.0, -5.0), 3.0, Color("#7CD8FF"))
