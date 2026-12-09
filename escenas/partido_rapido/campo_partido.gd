class_name CampoPartido
extends Control

const LARGO := 105.0
const ANCHO := 68.0
const MARGEN := 0.035
const C_CESPED_1 := Color("#2F8F3F")
const C_CESPED_2 := Color("#2A8239")
const C_LINEA := Color(1, 1, 1, 0.82)
const R_JUGADOR := 7.5

var colores: Array = [Color.RED, Color.BLUE]
var colores_borde: Array = [Color.WHITE, Color.WHITE]
var puestos: Array = []
var expulsados: Array = [{}, {}]
var local_a_derecha := true
var velocidad := 1.0

var _jug: Array = [[], []]
var _balon := Vector2(0.5, 0.5)
var _balon_obj := Vector2(0.5, 0.5)
var _balon_vel := 2.0
var _dueno := 0
var _zona := 0.5
var _t := 0.0
var _t_cambio := 0.0
var _destacado := {}
var _flash := 0.0
var _flash_color := Color.WHITE
var _tiro_en_curso := 0.0

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func configurar(eq_local: Dictionary, eq_visitante: Dictionary):
	puestos = SimuladorPartido.PUESTOS
	colores = elegir_colores(eq_local, eq_visitante)
	colores_borde = [_borde_para(colores[0]), _borde_para(colores[1])]
	expulsados = [{}, {}]
	local_a_derecha = true
	_balon = Vector2(0.5, 0.5)
	_balon_obj = _balon
	_jug = [[], []]
	for lado in 2:
		for i in puestos.size():
			_jug[lado].append(_objetivo_jugador(lado, i))
	queue_redraw()

static func elegir_colores(eq_local: Dictionary, eq_visitante: Dictionary) -> Array:
	var c0: Color = eq_local["color"]
	var c1: Color = eq_visitante["color"]
	if _distancia(c0, c1) < 0.35:
		c1 = eq_visitante["color2"]
		if _distancia(c0, c1) < 0.35:
			c1 = Color("#F5F5F5") if c0.get_luminance() < 0.6 else Color("#1A1A2E")
	return [c0, c1]

static func _distancia(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()

func _borde_para(c: Color) -> Color:
	return Color(0.05, 0.08, 0.16) if c.get_luminance() > 0.7 else Color.WHITE

func set_minuto(dueno: int, zona: float):
	_dueno = dueno
	_zona = zona
	if _tiro_en_curso <= 0.0:
		_nuevo_objetivo_balon()

func saque_centro():
	_balon = Vector2(0.5, 0.5)
	_balon_obj = _balon
	_tiro_en_curso = 0.0

func cambiar_de_lado():
	local_a_derecha = not local_a_derecha
	saque_centro()

func tiro(lado: int, resultado: String):
	var hacia_derecha := _ataca_derecha(lado)
	var gx := 1.0 - MARGEN * 0.3 if hacia_derecha else MARGEN * 0.3
	var gy := 0.5 + randf_range(-0.035, 0.035)
	match resultado:
		"gol":
			gx = 1.0 if hacia_derecha else 0.0
		"fuera":
			gy = 0.5 + (0.09 if randf() < 0.5 else -0.09)
			gx = 1.0 if hacia_derecha else 0.0
		"palo":
			gy = 0.5 + (0.055 if randf() < 0.5 else -0.055)
		"parada":
			gx = (1.0 - MARGEN - 0.02) if hacia_derecha else (MARGEN + 0.02)
	_balon = Vector2((0.8 if hacia_derecha else 0.2) + randf_range(-0.04, 0.04), randf_range(0.3, 0.7))
	_balon_obj = Vector2(gx, gy)
	_balon_vel = 2.6
	_tiro_en_curso = 0.7

func destello(color: Color):
	_flash = 1.0
	_flash_color = color

func destacar(lado: int, idx: int, texto: String):
	_destacado = {"lado": lado, "idx": idx, "texto": texto, "t": 2.2}

func expulsar(lado: int, idx: int):
	expulsados[lado][idx] = true

func _ataca_derecha(lado: int) -> bool:
	return local_a_derecha if lado == 0 else not local_a_derecha

func _nuevo_objetivo_balon():
	var hacia_derecha := _ataca_derecha(_dueno)
	var prog := clampf(_zona + randf_range(-0.12, 0.12), 0.15, 0.9)
	var x := prog if hacia_derecha else 1.0 - prog
	_balon_obj = Vector2(x, randf_range(0.12, 0.88))
	_balon_vel = 1.6
	_t_cambio = randf_range(0.5, 0.9)

func _objetivo_jugador(lado: int, i: int) -> Vector2:
	var p: Dictionary = puestos[i]
	var der := _ataca_derecha(lado)
	var prog := _balon.x if der else 1.0 - _balon.x
	var bx: float = p["x"]
	var by: float = p["y"]
	var x: float
	if p["rol"] == "POR":
		x = bx + (prog - 0.5) * 0.05
	else:
		x = bx + (prog - 0.42) * 0.5 + (0.06 if lado == _dueno else -0.02)
	var y := by + (( _balon.y if der else 1.0 - _balon.y) - 0.5) * 0.18
	x += sin(_t * 0.9 + float(i) * 1.7 + float(lado) * 3.1) * 0.012
	y += cos(_t * 0.7 + float(i) * 2.3 + float(lado)) * 0.015
	x = clampf(x, 0.02, 0.98)
	y = clampf(y, 0.04, 0.96)
	if not der:
		x = 1.0 - x
		y = 1.0 - y
	return Vector2(x, y)

func _process(delta: float):
	var d := delta * velocidad
	_t += d
	if _flash > 0.0:
		_flash = maxf(_flash - delta * 1.6, 0.0)
	if not _destacado.is_empty():
		_destacado["t"] = float(_destacado["t"]) - delta
		if float(_destacado["t"]) <= 0.0:
			_destacado = {}
	if _tiro_en_curso > 0.0:
		_tiro_en_curso -= d
	else:
		_t_cambio -= d
		if _t_cambio <= 0.0:
			_nuevo_objetivo_balon()
	_balon = _balon.move_toward(_balon_obj, d * _balon_vel * 0.35)
	if _balon.distance_to(_balon_obj) < 0.002 and _tiro_en_curso <= 0.0:
		_balon_vel = 1.6

	for lado in 2:
		var cerca := -1
		var dmin := 99.0
		if lado == _dueno and _tiro_en_curso <= 0.0:
			for i in puestos.size():
				if expulsados[lado].has(i) or puestos[i]["rol"] == "POR":
					continue
				var dd: float = (_jug[lado][i] as Vector2).distance_to(_balon)
				if dd < dmin:
					dmin = dd
					cerca = i
		for i in puestos.size():
			var obj := _objetivo_jugador(lado, i)
			if i == cerca:
				obj = _balon + Vector2(-0.012 if _ataca_derecha(lado) else 0.012, 0.0)
			_jug[lado][i] = (_jug[lado][i] as Vector2).lerp(obj, clampf(d * 2.2, 0.0, 1.0))
	queue_redraw()

func _area() -> Rect2:
	var r := Rect2(Vector2.ZERO, size)
	var prop := LARGO / ANCHO
	var w := r.size.x
	var h := w / prop
	if h > r.size.y:
		h = r.size.y
		w = h * prop
	return Rect2((r.size.x - w) / 2.0, (r.size.y - h) / 2.0, w, h)

func _p(area: Rect2, v: Vector2) -> Vector2:
	var m := Vector2(area.size.x * MARGEN, area.size.y * MARGEN * LARGO / ANCHO)
	return area.position + m + v * (area.size - m * 2.0)

func _m(area: Rect2, metros: Vector2) -> Vector2:
	var m := Vector2(area.size.x * MARGEN, area.size.y * MARGEN * LARGO / ANCHO)
	var util := area.size - m * 2.0
	return Vector2(metros.x / LARGO * util.x, metros.y / ANCHO * util.y)

func _draw():
	var a := _area()
	var franjas := 14
	for k in franjas:
		var rx := Rect2(a.position.x + a.size.x * k / franjas, a.position.y, a.size.x / franjas + 1.0, a.size.y)
		draw_rect(rx, C_CESPED_1 if k % 2 == 0 else C_CESPED_2)

	var g := maxf(1.5, a.size.x / 420.0)
	var tl := _p(a, Vector2.ZERO)
	var br := _p(a, Vector2.ONE)
	var campo := Rect2(tl, br - tl)
	draw_rect(campo, C_LINEA, false, g)
	var cx := campo.position.x + campo.size.x / 2.0
	var cy := campo.position.y + campo.size.y / 2.0
	draw_line(Vector2(cx, campo.position.y), Vector2(cx, campo.end.y), C_LINEA, g)
	var r_centro := _m(a, Vector2(9.15, 9.15))
	draw_arc(Vector2(cx, cy), r_centro.y, 0, TAU, 48, C_LINEA, g)
	draw_circle(Vector2(cx, cy), g * 1.6, C_LINEA)
	for lado in [0, 1]:
		var dir := 1.0 if lado == 0 else -1.0
		var x0 := campo.position.x if lado == 0 else campo.end.x
		var area_g := _m(a, Vector2(16.5, 40.32))
		var area_p := _m(a, Vector2(5.5, 18.32))
		var porteria := _m(a, Vector2(2.0, 7.32))
		var x_g := x0 if lado == 0 else x0 - area_g.x
		draw_rect(Rect2(x_g, cy - area_g.y / 2.0, area_g.x, area_g.y), C_LINEA, false, g)
		var x_p := x0 if lado == 0 else x0 - area_p.x
		draw_rect(Rect2(x_p, cy - area_p.y / 2.0, area_p.x, area_p.y), C_LINEA, false, g)
		var punto := Vector2(x0 + dir * _m(a, Vector2(11.0, 0)).x, cy)
		draw_circle(punto, g * 1.4, C_LINEA)
		var ang := acos(clampf((area_g.x - _m(a, Vector2(11.0, 0)).x) / r_centro.y, -1.0, 1.0))
		if lado == 0:
			draw_arc(punto, r_centro.y, -ang, ang, 20, C_LINEA, g)
		else:
			draw_arc(punto, r_centro.y, PI - ang, PI + ang, 20, C_LINEA, g)
		var x_por := x0 - porteria.x if lado == 0 else x0
		draw_rect(Rect2(x_por, cy - porteria.y / 2.0, porteria.x, porteria.y), Color(1, 1, 1, 0.25))
		draw_rect(Rect2(x_por, cy - porteria.y / 2.0, porteria.x, porteria.y), Color.WHITE, false, g)
	var rc := _m(a, Vector2(1.0, 1.0)).x
	draw_arc(campo.position, rc, 0, PI / 2, 8, C_LINEA, g)
	draw_arc(Vector2(campo.end.x, campo.position.y), rc, PI / 2, PI, 8, C_LINEA, g)
	draw_arc(Vector2(campo.position.x, campo.end.y), rc, -PI / 2, 0, 8, C_LINEA, g)
	draw_arc(campo.end, rc, PI, PI * 1.5, 8, C_LINEA, g)

	var rj := clampf(a.size.x / 85.0, 5.0, 10.0)
	for lado in 2:
		for i in _jug[lado].size():
			if expulsados[lado].has(i):
				continue
			var pos := _p(a, _jug[lado][i])
			draw_circle(pos + Vector2(1.5, 2.0), rj, Color(0, 0, 0, 0.28))
			var col: Color = colores[lado]
			if puestos[i]["rol"] == "POR":
				col = Color("#F2C200") if lado == 0 else Color("#7CFC9A")
			draw_circle(pos, rj, col)
			draw_arc(pos, rj, 0, TAU, 20, colores_borde[lado], maxf(1.2, rj * 0.22))

	var pb := _p(a, _balon)
	var rb := rj * 0.55
	draw_circle(pb + Vector2(1.5, 2.0), rb, Color(0, 0, 0, 0.35))
	draw_circle(pb, rb, Color.WHITE)
	draw_circle(pb, rb * 0.42, Color(0.1, 0.1, 0.1))

	if not _destacado.is_empty():
		var lado_d: int = _destacado["lado"]
		var idx_d: int = _destacado["idx"]
		if lado_d >= 0 and idx_d >= 0 and idx_d < _jug[lado_d].size():
			var pd := _p(a, _jug[lado_d][idx_d])
			var alfa := clampf(float(_destacado["t"]), 0.0, 1.0)
			draw_arc(pd, rj * 1.8, 0, TAU, 28, Color(1, 1, 1, alfa), 2.5)
			var f := get_theme_default_font()
			var tam := 13
			var texto := str(_destacado["texto"])
			var ancho := f.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
			var caja := Rect2(pd.x - ancho / 2.0 - 6, pd.y - rj * 2.0 - 22, ancho + 12, 19)
			caja.position.x = clampf(caja.position.x, a.position.x, a.end.x - caja.size.x)
			caja.position.y = maxf(caja.position.y, a.position.y)
			draw_rect(caja, Color(0.02, 0.05, 0.14, 0.85 * alfa))
			draw_string(f, Vector2(caja.position.x + 6, caja.position.y + 14), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(1, 1, 1, alfa))

	if _flash > 0.0:
		draw_rect(a, Color(_flash_color.r, _flash_color.g, _flash_color.b, _flash * 0.35))
