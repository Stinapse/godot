extends Control

# Ogni mob è un poligono generato casualmente (numero di lati e "jitter" del
# raggio), cosi' la forma non è mai identica a se stessa, ma il colore
# resta coerente con il tipo di mob. I boss hanno un contorno più spesso
# e una piccola corona in cima.

var points: PackedVector2Array = []
var fill_color = Color(0.6, 0.6, 0.6)
var outline_color = Color(0.2, 0.2, 0.2)
var boss_flag = false

var rng = RandomNumberGenerator.new()


func _ready():
	rng.randomize()


func set_mob(mob_name: String, is_boss: bool):
	boss_flag = is_boss
	fill_color = color_for(mob_name)
	generate_shape()
	queue_redraw()


func color_for(mob_name: String) -> Color:
	match mob_name:
		"Slime", "Slime Reale":
			return Color(0.35, 0.75, 0.55)
		"Ratto gigante":
			return Color(0.55, 0.45, 0.35)
		"Scheletro", "Signore Scheletrico":
			return Color(0.85, 0.85, 0.78)
		"Goblin", "Capo Goblin":
			return Color(0.45, 0.65, 0.30)
		_:
			return Color(0.6, 0.6, 0.6)


func generate_shape():
	var cx = size.x / 2.0
	var cy = size.y / 2.0
	var base_r = min(size.x, size.y) * 0.36
	var sides = rng.randi_range(5, 9)

	points.clear()
	for i in range(sides):
		var angle = (TAU / sides) * i
		var jitter = rng.randf_range(0.7, 1.15)
		var r = base_r * jitter
		points.append(Vector2(cx + cos(angle) * r, cy + sin(angle) * r))


func _draw():
	if points.size() < 3:
		return

	draw_colored_polygon(points, fill_color)

	var closed = points.duplicate()
	closed.append(points[0])
	var line_width = 4.0 if boss_flag else 2.0
	draw_polyline(closed, outline_color, line_width)

	# occhietti semplici per dare vita alla forma
	var cx = size.x / 2.0
	var cy = size.y / 2.0
	draw_circle(Vector2(cx - 8, cy - 4), 2.5, Color(0.1, 0.1, 0.1))
	draw_circle(Vector2(cx + 8, cy - 4), 2.5, Color(0.1, 0.1, 0.1))

	if boss_flag:
		var crown_color = Color(0.52, 0.31, 0.04)
		var top = cy - min(size.x, size.y) * 0.36 - 10
		var crown = PackedVector2Array([
			Vector2(cx - 14, top + 12),
			Vector2(cx - 7, top),
			Vector2(cx, top + 8),
			Vector2(cx + 7, top),
			Vector2(cx + 14, top + 12),
		])
		draw_colored_polygon(crown, crown_color)
