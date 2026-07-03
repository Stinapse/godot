extends Control

# Due modalità:
# - "corridor": corridoio in pietra con colonne, torce e stendardi che
#    scorrono in base alla distanza percorsa dal giocatore
# - "arena": stanza in stile accampamento di guerra medievale, con
#    pavimento a piastrelle, casse e uno stendardo fisso

var mode = "corridor"
var scroll_offset = 0.0


func set_mode(m: String):
	mode = m
	queue_redraw()


func set_scroll(offset: float):
	scroll_offset = offset
	queue_redraw()


func _draw():
	var w = size.x
	var h = size.y
	if w <= 0 or h <= 0:
		return

	if mode == "corridor":
		draw_corridor(w, h)
	else:
		draw_arena_room(w, h)


func draw_corridor(w: float, h: float):
	# muro in alto, pavimento in terra battuta in basso
	draw_rect(Rect2(0, 0, w, h * 0.6), Color(0.5, 0.5, 0.53), true)
	draw_rect(Rect2(0, h * 0.6, w, h * 0.4), Color(0.36, 0.30, 0.24), true)

	# colonne di pietra che scorrono
	var spacing = 140.0
	var x = -fmod(scroll_offset, spacing)
	while x < w:
		draw_rect(Rect2(x, h * 0.04, 18, h * 0.56), Color(0.40, 0.40, 0.42), true)
		draw_rect(Rect2(x, h * 0.04, 18, h * 0.56), Color(0.2, 0.2, 0.2), false, 2.0)
		# torcia sulla colonna
		draw_rect(Rect2(x + 3, h * 0.28, 12, 16), Color(0.25, 0.15, 0.08), true)
		draw_circle(Vector2(x + 9, h * 0.26), 6.0, Color(0.95, 0.55, 0.15))
		draw_circle(Vector2(x + 9, h * 0.26), 6.0, Color(0.95, 0.75, 0.35))
		x += spacing

	# stendardi da guerra appesi, scorrono più lenti (parallasse)
	var banner_spacing = 300.0
	var bx = -fmod(scroll_offset * 0.7, banner_spacing)
	while bx < w:
		draw_rect(Rect2(bx, h * 0.06, 26, h * 0.26), Color(0.55, 0.14, 0.14), true)
		draw_line(Vector2(bx + 13, h * 0.06), Vector2(bx + 13, h * 0.32), Color(0.15, 0.10, 0.10), 2.0)
		draw_line(Vector2(bx + 4, h * 0.14), Vector2(bx + 22, h * 0.24), Color(0.15, 0.10, 0.10), 2.0)
		draw_line(Vector2(bx + 22, h * 0.14), Vector2(bx + 4, h * 0.24), Color(0.15, 0.10, 0.10), 2.0)
		bx += banner_spacing


func draw_arena_room(w: float, h: float):
	draw_rect(Rect2(0, 0, w, h), Color(0.42, 0.40, 0.37), true)

	# griglia di piastrelle in pietra
	var tile = 48.0
	var gy = 0.0
	while gy < h:
		draw_line(Vector2(0, gy), Vector2(w, gy), Color(0.30, 0.28, 0.25), 1.0)
		gy += tile
	var gx = 0.0
	while gx < w:
		draw_line(Vector2(gx, 0), Vector2(gx, h), Color(0.30, 0.28, 0.25), 1.0)
		gx += tile

	# casse da campo di battaglia
	draw_rect(Rect2(w * 0.05, h * 0.78, 34, 34), Color(0.45, 0.32, 0.18), true)
	draw_rect(Rect2(w * 0.05, h * 0.78, 34, 34), Color(0.2, 0.15, 0.1), false, 2.0)
	draw_rect(Rect2(w * 0.09, h * 0.05, 30, 30), Color(0.45, 0.32, 0.18), true)
	draw_rect(Rect2(w * 0.09, h * 0.05, 30, 30), Color(0.2, 0.15, 0.1), false, 2.0)

	# stendardo fisso sulla parete destra
	draw_rect(Rect2(w * 0.88, h * 0.06, 24, 66), Color(0.55, 0.14, 0.14), true)
	draw_line(Vector2(w * 0.88 + 12, h * 0.06), Vector2(w * 0.88 + 12, h * 0.06 + 66), Color(0.15, 0.10, 0.10), 2.0)
