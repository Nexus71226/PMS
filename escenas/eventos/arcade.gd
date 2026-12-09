extends Control

const TIROS := 5
const PIXEL := 4
const JUEGOS := [
	{"id": "penaltis", "titulo": "TANDA DE PENALTIS", "desc": "5 tiros. Apunta y supera a los guantes.", "listo": true, "color": Color("#FF6B3D")},
	{"id": "tiro_libre", "titulo": "TIRO LIBRE", "desc": "Supera la barrera y clávala en la escuadra.", "listo": false, "color": Color("#3FD8E2")},
	{"id": "toques", "titulo": "TOQUES", "desc": "Mantén el balón en el aire.", "listo": false, "color": Color("#FF5A9E")},
]
const GUANTE := [
	"..##.##.##.",
	".#WW#WW#WW#",
	".#WW#WW#WW#",
	".#WWWWWWWW#",
	"##WWWWWWWW#",
	"#W#WWWWWWW#",
	"#WW#WWWWWW#",
	".#WWWWWWW#.",
	"..#OOOOO#..",
	"..#OOOOO#..",
	"...#####...",
]
const BALON := [
	"..######..",
	".#WWWWWW#.",
	"#WWW##WWW#",
	"#WW####WW#",
	"#WWW##WWW#",
	"#W#WWWW#W#",
	"#WWWWWWWW#",
	"#WW#WW#WW#",
	".#WWWWWW#.",
	"..######..",
]
const BALON_MINI := [
	".####.",
	"#W##W#",
	"#WWWW#",
	"#W##W#",
	".####.",
]
const C_GRADA := [Color("#8B5CF6"), Color("#3FD8E2"), Color("#F2B705"), Color("#FF5A9E"), Color("#E5484D"), Color("#FFFFFF")]

var _cielo: Control
var _parpadeo: Label
var _menu: Control
var _juego: Control
var _vista: SubViewport
var _pant: Control
var _fondo_tex: ImageTexture
var _botones_fin: HBoxContainer
var _grada: Array = []
var _particulas: Array = []
var _t := 0.0
var _apuntando := false
var _mira := Vector2(0.5, 0.5)
var _tiro := 0
var _goles := 0
var _velocidad := 1.0
var _resultados: Array = []
var _guantes := Vector2.ZERO
var _balon_t := -1.0
var _balon_destino := Vector2.ZERO
var _mensaje := ""
var _mensaje_col := Color.WHITE
var _sub_mensaje := ""
var _temblor := 0.0
var _fiesta := 0.0
var _terminado := false
var _premio_txt := ""
var _record_nuevo := false

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cielo = EstiloArcade.fondo(self)
	var record := int(EventosDatos.leer("arcade_record", 0))
	var v := EstiloArcade.raiz(self, "ARCADE", "HI-SCORE PENALTIS  %d/%d" % [record, TIROS], _volver)
	_menu = HBoxContainer.new()
	_menu.size_flags_vertical = Control.SIZE_EXPAND_FILL
	(_menu as HBoxContainer).add_theme_constant_override("separation", 24)
	v.add_child(_menu)
	var monitor := PanelContainer.new()
	monitor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	monitor.size_flags_stretch_ratio = 1.1
	monitor.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	monitor.add_theme_stylebox_override("panel", EstiloArcade.caja(Color("#000000"), EstiloArcade.C_MORADO, 6, 10))
	_menu.add_child(monitor)
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 8)
	monitor.add_child(mv)
	var img := TextureRect.new()
	img.texture = load("res://recursos/imagenes/eventos/arcade_pixel.png")
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	img.custom_minimum_size = Vector2(0, 340)
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mv.add_child(img)
	var parpadeo := EstiloArcade.label("PULSA START PARA JUGAR", 2, EstiloArcade.C_AMARILLO, HORIZONTAL_ALIGNMENT_CENTER)
	_parpadeo = parpadeo
	mv.add_child(parpadeo)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.alignment = BoxContainer.ALIGNMENT_CENTER
	lista.add_theme_constant_override("separation", 14)
	_menu.add_child(lista)
	lista.add_child(EstiloArcade.label("ELIGE MINIJUEGO", 2, EstiloArcade.C_CIAN))
	var filas: Array = [monitor]
	for j in JUEGOS:
		var f := _fila(j)
		lista.add_child(f)
		filas.append(f)
	await get_tree().process_frame
	EstiloEventos.entrada(filas)

func _fila(j: Dictionary) -> Button:
	var listo: bool = j["listo"]
	var col: Color = j["color"] if listo else Color(1, 1, 1, 0.35)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 96)
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.add_theme_stylebox_override("normal", EstiloArcade.caja(Color(EstiloArcade.C_PANEL, 0.95), col, 4, 0))
	b.add_theme_stylebox_override("hover", EstiloArcade.caja(Color(col, 0.18), col.lightened(0.3), 4, 0))
	b.add_theme_stylebox_override("pressed", EstiloArcade.caja(Color(col, 0.4), Color.WHITE, 4, 0))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 18
	h.offset_right = -18
	var tv := VBoxContainer.new()
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_theme_constant_override("separation", 8)
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_child(EstiloArcade.label(str(j["titulo"]), 2, Color.WHITE if listo else Color(1, 1, 1, 0.5)))
	tv.add_child(EstiloArcade.label(str(j["desc"]), 1, EstiloArcade.C_LILA if listo else Color(1, 1, 1, 0.4)))
	h.add_child(tv)
	h.add_child(EstiloArcade.label("START ▶" if listo else "SOON", 2, col.lightened(0.2) if listo else Color(1, 1, 1, 0.4)))
	if listo:
		b.pressed.connect(_empezar)
	else:
		b.pressed.connect(func():
			Sonidos.tocar("error")
			Config.aviso("Este minijuego llegará pronto"))
	return b

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if is_instance_valid(_juego):
			_salir_juego()
		else:
			_volver()

func _volver():
	Transicion.ir("res://escenas/eventos/eventos.tscn")

func _empezar():
	_tiro = 0
	_goles = 0
	_resultados.clear()
	_particulas.clear()
	_velocidad = 1.0
	_terminado = false
	_record_nuevo = false
	_menu.visible = false
	if is_instance_valid(_juego):
		_juego.queue_free()
	_juego = Control.new()
	add_child(_juego)
	_juego.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_juego.offset_top = 84
	_juego.offset_left = 24
	_juego.offset_right = -24
	_juego.offset_bottom = -16
	var marco := Panel.new()
	marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.add_theme_stylebox_override("panel", EstiloArcade.caja(Color.BLACK, EstiloArcade.C_MORADO, 6, 0))
	_juego.add_child(marco)
	marco.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cont := SubViewportContainer.new()
	cont.stretch = true
	cont.stretch_shrink = PIXEL
	cont.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cont.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_juego.add_child(cont)
	cont.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	_vista = SubViewport.new()
	_vista.disable_3d = true
	_vista.transparent_bg = false
	_vista.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	cont.add_child(_vista)
	_pant = Control.new()
	_pant.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pant.draw.connect(_dibujar)
	_vista.add_child(_pant)
	_vista.size_changed.connect(_al_redimensionar)
	EstiloArcade.capa_crt(_juego)
	var toque := Control.new()
	toque.mouse_filter = Control.MOUSE_FILTER_STOP
	toque.gui_input.connect(_toque)
	_juego.add_child(toque)
	toque.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_botones_fin = HBoxContainer.new()
	_botones_fin.alignment = BoxContainer.ALIGNMENT_CENTER
	_botones_fin.add_theme_constant_override("separation", 16)
	_botones_fin.visible = false
	_juego.add_child(_botones_fin)
	_botones_fin.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_botones_fin.offset_left = -300
	_botones_fin.offset_right = 300
	_botones_fin.offset_top = -96
	_botones_fin.offset_bottom = -36
	var otra := EstiloArcade.boton("OTRA TANDA", EstiloArcade.C_VERDE, _empezar, 2)
	otra.custom_minimum_size = Vector2(260, 60)
	_botones_fin.add_child(otra)
	var salir := EstiloArcade.boton("MENÚ", EstiloArcade.C_CIAN, _salir_juego, 2)
	salir.custom_minimum_size = Vector2(200, 60)
	_botones_fin.add_child(salir)
	await get_tree().process_frame
	_al_redimensionar()
	_preparar_tiro()

func _salir_juego():
	if is_instance_valid(_juego):
		_juego.queue_free()
	_apuntando = false
	_menu.visible = true

func _tam() -> Vector2:
	return Vector2(_vista.size) if is_instance_valid(_vista) else Vector2(280, 130)

func _al_redimensionar():
	if not is_instance_valid(_pant):
		return
	_pant.size = _tam()
	_fondo_tex = ImageTexture.create_from_image(_pintar_fondo())
	var s := _tam()
	var g := _horizonte()
	var azar := RandomNumberGenerator.new()
	azar.seed = 9
	_grada.clear()
	var porteria := _porteria().grow(1)
	for y in range(g - 15, g - 2, 2):
		for x in range((y / 2) % 2, int(s.x), 2):
			if porteria.has_point(Vector2i(x, y)):
				continue
			if azar.randf() < 0.5:
				_grada.append(Vector3i(x, y, azar.randi_range(0, C_GRADA.size() - 1)))

func _horizonte() -> int:
	return int(_tam().y * 0.44)

func _porteria() -> Rect2i:
	var s := _tam()
	var w := int(minf(s.x * 0.58, s.y * 1.55))
	var h := int(w * 0.36)
	var y0 := int(maxf(20.0, s.y * 0.2))
	return Rect2i(int((s.x - w) / 2.0), y0, w, h)

func _k() -> int:
	return maxi(1, int(_porteria().size.y / 26.0))

func _punto_penal() -> Vector2i:
	var s := _tam()
	return Vector2i(int(s.x / 2.0), int(s.y * 0.86))

func _pintar_fondo() -> Image:
	var s := Vector2i(_tam())
	var img := Image.create(maxi(s.x, 8), maxi(s.y, 8), false, Image.FORMAT_RGBA8)
	var g := _horizonte()
	var cielo := [Color("#07041F"), Color("#0E0838"), Color("#170C4E"), Color("#231063"), Color("#2E1478")]
	for y in g:
		var t := float(y) / g * (cielo.size() - 1)
		var i := int(t)
		var f := t - i
		for x in s.x:
			var umbral := ((x % 2) * 2 + (y % 2)) / 4.0
			img.set_pixel(x, y, cielo[mini(i + 1, cielo.size() - 1)] if f > umbral + 0.12 else cielo[i])
	var azar := RandomNumberGenerator.new()
	azar.seed = 27
	for k in int(s.x * 0.25):
		var x := azar.randi_range(0, s.x - 1)
		var y := azar.randi_range(0, maxi(1, g - 22))
		img.set_pixel(x, y, EstiloArcade.C_LILA if azar.randf() < 0.7 else Color.WHITE)
	for lado in 2:
		var bx := 10 if lado == 0 else s.x - 14
		img.fill_rect(Rect2i(bx + 1, 14, 2, g - 14), Color("#3B3560"))
		img.fill_rect(Rect2i(bx - 2, 9, 8, 5), Color("#55507E"))
		for k in 4:
			img.fill_rect(Rect2i(bx - 1 + k * 2, 10, 1, 3), Color("#FFF6CF"))
		for y in range(15, g - 16):
			var ancho := (y - 15) / 2
			var cx := bx + 2 + (y - 15) * (1 if lado == 0 else -1)
			for x in range(cx - ancho, cx + ancho + 1):
				if x >= 0 and x < s.x and (x + y) % 3 == 0:
					img.set_pixel(x, y, img.get_pixel(x, y).lightened(0.16))
	img.fill_rect(Rect2i(0, g - 17, s.x, 16), Color("#160B3A"))
	img.fill_rect(Rect2i(0, g - 17, s.x, 1), Color("#3A1A7A"))
	img.fill_rect(Rect2i(0, g - 1, s.x, 3), Color("#0B0624"))
	for x in range(0, s.x, 16):
		img.fill_rect(Rect2i(x, g - 1, 10, 2), EstiloArcade.C_AMARILLO if (x / 16) % 2 == 0 else EstiloArcade.C_MORADO)
	for y in range(g + 2, s.y):
		var banda := ((y - g) / 6) % 2
		img.fill_rect(Rect2i(0, y, s.x, 1), Color("#1E7A3A") if banda == 0 else Color("#25913F"))
	var p := _porteria()
	var linea := p.end.y
	img.fill_rect(Rect2i(0, linea, s.x, 1), Color("#E8F5E9"))
	var area := Rect2i(p.position.x - p.size.x / 4, linea, p.size.x + p.size.x / 2, int(s.y * 0.3))
	img.fill_rect(Rect2i(area.position.x, linea, 1, mini(area.size.y, s.y - linea)), Color("#E8F5E9"))
	img.fill_rect(Rect2i(area.end.x - 1, linea, 1, mini(area.size.y, s.y - linea)), Color("#E8F5E9"))
	if area.end.y < s.y:
		img.fill_rect(Rect2i(area.position.x, area.end.y, area.size.x, 1), Color("#E8F5E9"))
	var pp := _punto_penal()
	img.fill_rect(Rect2i(pp.x - 2, pp.y - 1, 4, 2), Color.WHITE)
	for y in range(p.position.y + 2, p.end.y):
		for x in range(p.position.x + 2, p.end.x - 2):
			var red := (x - p.position.x) % 4 == 0 or (y - p.position.y) % 4 == 0
			if red:
				img.set_pixel(x, y, Color("#7C7AA8") if (x + y) % 2 == 0 else Color("#5C5A88"))
			else:
				img.set_pixel(x, y, Color("#140A33") if y < g else Color("#10421F"))
	img.fill_rect(Rect2i(p.position.x, p.position.y, 2, p.size.y), Color.WHITE)
	img.fill_rect(Rect2i(p.end.x - 2, p.position.y, 2, p.size.y), Color.WHITE)
	img.fill_rect(Rect2i(p.position.x, p.position.y, p.size.x, 2), Color.WHITE)
	img.fill_rect(Rect2i(p.position.x + 2, p.position.y + 2, 1, p.size.y - 2), Color("#B8B6D8"))
	img.fill_rect(Rect2i(p.position.x + 2, p.position.y + 2, p.size.x - 4, 1), Color("#B8B6D8"))
	return img

func _preparar_tiro():
	_guantes = Vector2.ZERO
	_balon_t = -1.0
	_mensaje = ""
	_sub_mensaje = ""
	_apuntando = true

func _process(delta: float):
	_t += delta
	if Config.animaciones and is_instance_valid(_cielo) and _menu.visible:
		_cielo.queue_redraw()
	if _menu.visible and _parpadeo:
		_parpadeo.modulate.a = 1.0 if int(_t * 2.0) % 2 == 0 else 0.0
	if _apuntando:
		_mira = Vector2(0.5 + 0.62 * sin(_t * 1.9 * _velocidad), 0.5 + 0.55 * sin(_t * 2.7 * _velocidad + 1.0))
	_temblor = maxf(0.0, _temblor - delta * 3.0)
	_fiesta = maxf(0.0, _fiesta - delta)
	for p in _particulas:
		p["v"] = p["v"] + Vector2(0, 90.0) * delta
		p["p"] = p["p"] + p["v"] * delta
		p["vida"] = float(p["vida"]) - delta
	_particulas = _particulas.filter(func(p): return float(p["vida"]) > 0.0)
	if is_instance_valid(_pant):
		_pant.queue_redraw()

func _sprite(patron: Array, pos: Vector2i, k: int, colores: Dictionary, espejo := false):
	var ancho: int = str(patron[0]).length()
	for y in patron.size():
		var fila := str(patron[y])
		for x in ancho:
			var ch := fila[x]
			if colores.has(ch):
				var xx := (ancho - 1 - x) if espejo else x
				_pant.draw_rect(Rect2(Vector2(pos + Vector2i(xx * k, y * k)), Vector2(k, k)), colores[ch])

func _texto(t: String, centro_x: int, y: int, escala: int, col: Color, sombra := Color(0, 0, 0, 0.9)):
	var f := EstiloArcade.fuente()
	var tam := EstiloArcade.BASE * escala
	var ancho := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var x := int(centro_x - ancho / 2.0)
	_pant.draw_string(f, Vector2(x + escala, y + escala), t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, sombra)
	_pant.draw_string(f, Vector2(x, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, col)

func _texto_izq(t: String, x: int, y: int, col: Color):
	var f := EstiloArcade.fuente()
	_pant.draw_string(f, Vector2(x + 1, y + 1), t, HORIZONTAL_ALIGNMENT_LEFT, -1, EstiloArcade.BASE, Color(0, 0, 0, 0.9))
	_pant.draw_string(f, Vector2(x, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, EstiloArcade.BASE, col)

func _a_pantalla(m: Vector2) -> Vector2i:
	var p := _porteria()
	return Vector2i(p.position + Vector2i(Vector2(p.size) * m))

func _dentro(m: Vector2) -> bool:
	return m.x >= 0.0 and m.x <= 1.0 and m.y >= 0.0 and m.y <= 1.0

func _dibujar():
	var s := _tam()
	var sacudida := Vector2i.ZERO
	if _temblor > 0.0 and Config.animaciones:
		sacudida = Vector2i(randi_range(-2, 2), randi_range(-1, 1)) * int(ceilf(_temblor))
	_pant.draw_set_transform(Vector2(sacudida))
	if _fondo_tex:
		_pant.draw_texture(_fondo_tex, Vector2.ZERO)
	var salto := 1 if _fiesta > 0.0 and int(_t * 12.0) % 2 == 0 else 0
	for e in _grada:
		var col: Color = C_GRADA[e.z] if (e.x * 7 + e.y) % 3 == 0 else Color("#2B1A5E")
		if _fiesta > 0.0 and (e.x + int(_t * 20.0)) % 5 == 0:
			col = Color.WHITE
		_pant.draw_rect(Rect2(e.x, e.y - salto * ((e.x / 3) % 2), 1, 1), col)
	var p := _porteria()
	var k := _k()
	var gw := str(GUANTE[0]).length() * k
	var centro := p.position.x + p.size.x / 2
	var gy := p.end.y - GUANTE.size() * k - 1 + int(_guantes.y)
	var colores_guante := {"#": Color("#0B0624"), "W": EstiloArcade.C_CIAN, "O": EstiloArcade.C_NARANJA}
	_sprite(GUANTE, Vector2i(centro - gw - 1 + int(_guantes.x), gy), k, colores_guante)
	_sprite(GUANTE, Vector2i(centro + 1 + int(_guantes.x), gy), k, colores_guante, true)
	var colores_balon := {"#": Color("#15112E"), "W": Color.WHITE}
	if _balon_t >= 0.0:
		var ini := Vector2(_punto_penal())
		var fin := Vector2(_balon_destino)
		var pos := ini.lerp(fin, _balon_t) - Vector2(0, sin(_balon_t * PI) * 14.0)
		var kb := 2 if _balon_t < 0.45 else 1
		var patron: Array = BALON if _balon_t < 0.8 else BALON_MINI
		var tam := Vector2i(str(patron[0]).length() * kb, patron.size() * kb)
		for r in 4:
			var tr := maxf(0.0, _balon_t - 0.06 * (r + 1))
			var pr := ini.lerp(fin, tr) - Vector2(0, sin(tr * PI) * 14.0)
			_pant.draw_rect(Rect2(Vector2(Vector2i(pr) - Vector2i(1, 1)), Vector2(2, 2)), [EstiloArcade.C_AMARILLO, EstiloArcade.C_NARANJA, EstiloArcade.C_ROSA, EstiloArcade.C_MORADO][r])
		_sprite(patron, Vector2i(pos) - tam / 2, kb, colores_balon)
	elif not _terminado:
		var pp := _punto_penal()
		_pant.draw_rect(Rect2(Vector2(pp + Vector2i(-8, 9)), Vector2(16, 2)), Color(0, 0, 0, 0.35))
		_sprite(BALON, pp - Vector2i(10, 10), 2, colores_balon)
	if _apuntando:
		var m := _a_pantalla(_mira)
		var col := EstiloArcade.C_AMARILLO if _dentro(_mira) else EstiloArcade.C_ROJO
		if int(_t * 8.0) % 2 == 0:
			col = col.lightened(0.35)
		for d in [Vector2i(-6, 0), Vector2i(-5, 0), Vector2i(-4, 0), Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0), Vector2i(0, -6), Vector2i(0, -5), Vector2i(0, -4), Vector2i(0, 4), Vector2i(0, 5), Vector2i(0, 6)]:
			_pant.draw_rect(Rect2(Vector2(m + d), Vector2(1, 1)), col)
		for d in [Vector2i(-2, -2), Vector2i(2, -2), Vector2i(-2, 2), Vector2i(2, 2)]:
			_pant.draw_rect(Rect2(Vector2(m + d), Vector2(1, 1)), col)
		_pant.draw_rect(Rect2(Vector2(m), Vector2(1, 1)), Color.WHITE)
	for q in _particulas:
		_pant.draw_rect(Rect2(Vector2(Vector2i(q["p"])), Vector2(2, 2) if float(q["vida"]) > 0.5 else Vector2(1, 1)), q["c"])
	_pant.draw_set_transform(Vector2.ZERO)
	_texto_izq("TIRO %d/%d" % [mini(_tiro + 1, TIROS), TIROS], 4, 11, Color.WHITE)
	var gol_txt := "GOLES %d" % _goles
	var ancho := EstiloArcade.fuente().get_string_size(gol_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, EstiloArcade.BASE).x
	_texto_izq(gol_txt, int(s.x - ancho - 4), 11, EstiloArcade.C_AMARILLO)
	var total := TIROS * 7 - 2
	for i in TIROS:
		var c := Color(1, 1, 1, 0.25)
		if i < _resultados.size():
			c = EstiloArcade.C_VERDE if _resultados[i] else EstiloArcade.C_ROJO
		_pant.draw_rect(Rect2(int(s.x / 2.0 - total / 2.0) + i * 7, 4, 5, 5), c)
	if _mensaje != "":
		var col := _mensaje_col
		if int(_t * 10.0) % 2 == 0:
			col = col.lightened(0.3)
		_texto(_mensaje, int(s.x / 2.0), int(s.y * 0.5) + 6, 2, col, EstiloArcade.C_FONDO)
		if _sub_mensaje != "":
			_texto(_sub_mensaje, int(s.x / 2.0), int(s.y * 0.5) + 20, 1, Color.WHITE)
	elif _apuntando and int(_t * 2.0) % 2 == 0:
		_texto("TOCA PARA DISPARAR", int(s.x / 2.0), int(s.y) - 8, 1, EstiloArcade.C_AMARILLO)
	if _terminado:
		_pant.draw_rect(Rect2(0, 0, s.x, s.y), Color(0.03, 0.02, 0.12, 0.72))
		_texto("FIN DE LA TANDA", int(s.x / 2.0), int(s.y * 0.26), 2, EstiloArcade.C_CIAN, EstiloArcade.C_FONDO)
		_texto("%d/%d GOLES" % [_goles, TIROS], int(s.x / 2.0), int(s.y * 0.26) + 22, 2, EstiloArcade.C_AMARILLO, EstiloArcade.C_ROSA)
		_texto(_premio_txt, int(s.x / 2.0), int(s.y * 0.26) + 36, 1, Color.WHITE)
		if _record_nuevo and int(_t * 3.0) % 2 == 0:
			_texto("¡NUEVO HI-SCORE!", int(s.x / 2.0), int(s.y * 0.26) + 50, 1, EstiloArcade.C_ROSA)

func _toque(event: InputEvent):
	var pulsado: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed)
	if pulsado and _apuntando:
		_disparar()

func _explosion(pos: Vector2, cantidad: int):
	var n := cantidad if Config.efectos_medios() else cantidad / 3
	for i in n:
		var a := randf() * TAU
		var vel := randf_range(30.0, 95.0)
		_particulas.append({"p": pos, "v": Vector2(cos(a), sin(a) - 0.8) * vel, "vida": randf_range(0.6, 1.3), "c": C_GRADA[randi() % C_GRADA.size()]})

func _disparar():
	_apuntando = false
	var objetivo := _mira
	_balon_destino = _a_pantalla(objetivo)
	Sonidos.tocar("click", false, 0.0, 0.7)
	var zona_balon := 0 if objetivo.x < 0.36 else (2 if objetivo.x > 0.64 else 1)
	var zona_guantes := randi() % 3
	if randf() < 0.3:
		zona_guantes = zona_balon
	var p := _porteria()
	var desplaz: float = [-p.size.x * 0.32, 0.0, p.size.x * 0.32][zona_guantes]
	var alto: float = -p.size.y * 0.28 if objetivo.y < 0.5 else 0.0
	var dur := 0.5 if Config.animaciones else 0.15
	_balon_t = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "_balon_t", 1.0, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "_guantes", Vector2(desplaz, alto), dur * 0.85).set_delay(0.06).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tw.finished
	if not is_instance_valid(_pant):
		return
	var escuadra := objetivo.y < 0.22 and (objetivo.x < 0.14 or objetivo.x > 0.86)
	var parada := zona_guantes == zona_balon and not escuadra and objetivo.y > 0.08
	var gol := _dentro(objetivo) and not parada
	if not _dentro(objetivo):
		_mensaje = "¡FUERA!"
		_mensaje_col = EstiloArcade.C_ROJO
		_sub_mensaje = "APUNTA DENTRO DE LA PORTERÍA"
		Sonidos.tocar("error")
	elif parada:
		_mensaje = "¡PARADÓN!"
		_mensaje_col = EstiloArcade.C_ROJO
		_sub_mensaje = "LOS GUANTES LA SACAN"
		Sonidos.tocar("silbato")
		_temblor = 1.0
	else:
		_mensaje = "¡ESCUADRA!" if escuadra else "¡GOOOL!"
		_mensaje_col = EstiloArcade.C_VERDE if not escuadra else EstiloArcade.C_AMARILLO
		_sub_mensaje = "IMPARABLE" if escuadra else ""
		Sonidos.tocar("gol")
		Config.vibrar(40)
		_goles += 1
		_temblor = 2.0
		_fiesta = 1.4
		_explosion(Vector2(_balon_destino), 46 if escuadra else 30)
	_resultados.append(gol)
	_tiro += 1
	await get_tree().create_timer(1.2 if Config.animaciones else 0.4).timeout
	if not is_instance_valid(_pant):
		return
	if _tiro >= TIROS:
		_terminar()
	else:
		_velocidad += 0.18
		_preparar_tiro()

func _terminar():
	_mensaje = ""
	_balon_t = -1.0
	_terminado = true
	var record := int(EventosDatos.leer("arcade_record", 0))
	_record_nuevo = _goles > record
	if _record_nuevo:
		EventosDatos.guardar("arcade_record", _goles)
		var sub: Label = find_child("Sub", true, false)
		if sub:
			sub.text = "HI-SCORE PENALTIS  %d/%d" % [_goles, TIROS]
	Partida.ganar_fichas("oro", _goles)
	var xp := _goles * PaseEvento.XP_GOL_ARCADE
	if xp > 0:
		PaseEvento.ganar_xp(xp)
	Misiones.registrar("penalti", _goles)
	Misiones.registrar("arcade")
	_premio_txt = "+%d FICHAS  ·  +%d XP DEL PASE" % [_goles, xp]
	_botones_fin.visible = true
	if Config.animaciones:
		_botones_fin.modulate.a = 0.0
		_botones_fin.create_tween().tween_property(_botones_fin, "modulate:a", 1.0, 0.3).set_delay(0.3)
	if _record_nuevo:
		Sonidos.tocar("victoria")
		_explosion(_tam() / 2.0, 60)
