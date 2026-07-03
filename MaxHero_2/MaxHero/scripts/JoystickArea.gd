extends Control

# Joystick virtuale in stile mobile: non è disegnato finché non tocchi lo
# schermo in questa zona. Al tocco, appare centrato lì dove hai messo il
# dito. Trascinando, la levetta si sposta (fino a un raggio massimo) ed
# emette una direzione normalizzata (-1..1 per asse). Funziona sia con
# touch reale che con il mouse (utile per testare nell'editor).

signal direction_changed(dir: Vector2)

var active = false
var base_pos = Vector2.ZERO
var knob_pos = Vector2.ZERO
var touch_index = -1

const MAX_RADIUS = 55.0
const BASE_RADIUS = 55.0
const KNOB_RADIUS = 26.0


func _ready():
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(event):
	if event is InputEventScreenTouch:
		if event.pressed and not active:
			touch_index = event.index
			start_touch(event.position)
		elif not event.pressed and event.index == touch_index:
			end_touch()
	elif event is InputEventScreenDrag:
		if active and event.index == touch_index:
			update_touch(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			start_touch(event.position)
		else:
			end_touch()
	elif event is InputEventMouseMotion:
		if active:
			update_touch(event.position)


func start_touch(pos: Vector2):
	active = true
	base_pos = pos
	knob_pos = pos
	queue_redraw()


func update_touch(pos: Vector2):
	var offset = pos - base_pos
	if offset.length() > MAX_RADIUS:
		offset = offset.normalized() * MAX_RADIUS
	knob_pos = base_pos + offset
	var dir = offset / MAX_RADIUS
	direction_changed.emit(dir)
	queue_redraw()


func end_touch():
	active = false
	touch_index = -1
	direction_changed.emit(Vector2.ZERO)
	queue_redraw()


func _draw():
	if not active:
		return
	draw_circle(base_pos, BASE_RADIUS, Color(1, 1, 1, 0.15))
	draw_arc(base_pos, BASE_RADIUS, 0, TAU, 32, Color(1, 1, 1, 0.45), 2.0)
	draw_circle(knob_pos, KNOB_RADIUS, Color(1, 1, 1, 0.4))
	draw_arc(knob_pos, KNOB_RADIUS, 0, TAU, 24, Color(1, 1, 1, 0.7), 2.0)
