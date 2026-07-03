extends Control

# Elfo fantasy: orecchie a punta, capelli chiari, mantello, tunica da ranger,
# arco decorativo sulla schiena. Sopra al corpo base si sovrappone
# l'equipaggiamento trovato, colorato in base alla rarità.

var equip = {"weapon": null, "armor": null, "amulet": null, "boots": null}


func update_visual(new_equip: Dictionary):
	equip = new_equip
	queue_redraw()


func _draw():
	var w = size.x
	var h = size.y
	var cx = w / 2.0

	var skin = Color(0.93, 0.82, 0.68)
	var hair_color = Color(0.85, 0.75, 0.35)
	var tunic_color = Color(0.20, 0.45, 0.30)
	var cloak_color = Color(0.24, 0.30, 0.20)
	var leg_color = Color(0.30, 0.25, 0.20)
	var bow_color = Color(0.35, 0.22, 0.10)
	var outline = Color(0.15, 0.15, 0.15)

	# --- mantello, dietro al corpo ---
	var cloak_pts = PackedVector2Array([
		Vector2(cx - 15, h * 0.30),
		Vector2(cx + 15, h * 0.30),
		Vector2(cx + 25, h * 0.86),
		Vector2(cx - 25, h * 0.86),
	])
	draw_colored_polygon(cloak_pts, cloak_color)

	# --- arco decorativo sulla schiena ---
	draw_arc(Vector2(cx, h * 0.42), 20.0, -PI * 0.35, PI * 0.35, 14, bow_color, 2.5)

	# --- testa con orecchie a punta ---
	var head_r = 13.0
	var head_center = Vector2(cx, h * 0.15)
	draw_circle(head_center, head_r, skin)

	var ear_l = PackedVector2Array([
		Vector2(cx - head_r + 2, h * 0.12),
		Vector2(cx - head_r - 10, h * 0.09),
		Vector2(cx - head_r + 3, h * 0.17),
	])
	var ear_r = PackedVector2Array([
		Vector2(cx + head_r - 2, h * 0.12),
		Vector2(cx + head_r + 10, h * 0.09),
		Vector2(cx + head_r - 3, h * 0.17),
	])
	draw_colored_polygon(ear_l, skin)
	draw_colored_polygon(ear_r, skin)
	draw_arc(head_center, head_r, 0, TAU, 24, outline, 1.5)

	# capelli
	draw_arc(head_center + Vector2(0, -2), head_r + 2, PI * 1.05, PI * 1.95, 16, hair_color, 5.0)

	# --- busto snello ---
	var torso_top = Vector2(cx, h * 0.27)
	var torso_bottom = Vector2(cx, h * 0.58)
	draw_line(torso_top, torso_bottom, tunic_color, 13.0)

	# cintura
	draw_line(Vector2(cx - 8, h * 0.50), Vector2(cx + 8, h * 0.50), Color(0.35, 0.22, 0.10), 4.0)

	# braccia
	draw_line(Vector2(cx, h * 0.33), Vector2(cx - 20, h * 0.50), skin, 6.0)
	draw_line(Vector2(cx, h * 0.33), Vector2(cx + 20, h * 0.50), skin, 6.0)

	# gambe
	draw_line(torso_bottom, Vector2(cx - 11, h * 0.90), leg_color, 8.0)
	draw_line(torso_bottom, Vector2(cx + 11, h * 0.90), leg_color, 8.0)

	# --- equipaggiamento, colorato per rarità ---

	if equip["armor"] != null:
		var col = Color(equip["armor"]["rarity"]["color"])
		var rect = Rect2(cx - 15, h * 0.27, 30, h * 0.28)
		draw_rect(rect, col, true)
		draw_rect(rect, outline, false, 2.0)

	if equip["boots"] != null:
		var colb = Color(equip["boots"]["rarity"]["color"])
		draw_rect(Rect2(cx - 18, h * 0.86, 12, 10), colb, true)
		draw_rect(Rect2(cx + 6, h * 0.86, 12, 10), colb, true)

	if equip["amulet"] != null:
		var cola = Color(equip["amulet"]["rarity"]["color"])
		draw_circle(Vector2(cx, h * 0.24), 5.0, cola)
		draw_arc(Vector2(cx, h * 0.24), 5.0, 0, TAU, 16, outline, 1.0)

	if equip["weapon"] != null:
		var colw = Color(equip["weapon"]["rarity"]["color"])
		var hand = Vector2(cx + 20, h * 0.50)
		var tip = Vector2(cx + 40, h * 0.18)
		draw_line(hand, tip, colw, 5.0)
		draw_circle(tip, 3.5, colw)
		draw_circle(hand, 3.0, colw)
