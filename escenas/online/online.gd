extends Control

const ESCENA_ONLINE := "res://escenas/online/online.tscn"
const RUTAS_PLANTILLA := ["res://escenas/plantilla/plantilla.tscn"]
const RUTAS_TIENDA := ["res://escenas/tienda/tienda.tscn"]
const RUTAS_CLASIFICACION := []
const RUTAS_CARA_A_CARA := []
const RUTAS_CONTRA_BOTS := ["res://escenas/partido_rapido/partido_rapido.tscn"]
const RUTAS_TORNEO := []
const RUTAS_PASE := []

const LOGO_PMS := EstiloPMS.LOGO
const ICONO_MONEDA := "res://recursos/imagenes/menu/tarjeta_tienda.png"
const ICONO_TICKET_ICONO := "res://recursos/tienda/tokens/token_icono_mini.png"
const ICONO_TICKET_FLASHBACK := "res://recursos/tienda/tokens/token_flashback_mini.png"
const CARPETA_CARTAS := "res://recursos/cartas/"
const ARCHIVO_ALINEACION := "user://alineacion.json"
const ARCHIVO_CAPTURA := "user://captura_plantilla.png"
const ALTO_CAPTURA := 190
const CARPETAS_SOBRES := ["res://recursos/tienda/sobres/"]
const EXTENSIONES := ["png", "webp", "jpg", "jpeg"]

const C_PANEL := Color(0.02, 0.09, 0.12, 0.88)
const C_TARJETA := Color("#0C2A33")
const C_BORDE := Color("#1F5A66")
const C_ACENTO := EstiloPMS.C_ACENTO
const C_MARCO := Color("#2A8C99")
const C_TEXTO_SUAVE := Color("#8FBFC6")

const FORMACIONES := {
	"4-3-3": [4, 3, 3],
	"4-4-2": [4, 4, 2],
	"3-5-2": [3, 5, 2],
	"4-2-3-1": [4, 2, 3, 1],
	"5-3-2": [5, 3, 2],
}
const ORDEN_FORMACIONES := ["4-3-3", "4-4-2", "3-5-2", "4-2-3-1", "5-3-2"]

var lbl_aviso: Label
var tween_aviso: Tween

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Partida.asegurar_cargada()
	_crear_fondo()
	_crear_barra_superior()
	_crear_tarjetas()
	_crear_aviso()

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		_regresar()

func _regresar():
	Partida.origen = Partida.ESCENA_MENU
	Partida.volver_a_mi_club = false
	Transicion.ir(Partida.ESCENA_MENU)

func _ir(rutas: Array):
	for r in rutas:
		if ResourceLoader.exists(str(r)):
			Partida.origen = ESCENA_ONLINE
			Transicion.ir(str(r))
			return
	_aviso("Próximamente")

func _estilo(bg: Color, borde: Color, radio: int, margen: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borde
	s.set_border_width_all(1)
	s.set_corner_radius_all(radio)
	s.set_content_margin_all(margen)
	return s

func _estilo_boton(b: Button, bg: Color, borde: Color, radio: int):
	b.add_theme_stylebox_override("normal", _estilo(bg, borde, radio, 10))
	b.add_theme_stylebox_override("hover", _estilo(bg.lightened(0.08), C_ACENTO, radio, 10))
	b.add_theme_stylebox_override("pressed", _estilo(bg.darkened(0.15), C_ACENTO, radio, 10))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _texto(t: String, tam: int, color: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _anclar(n: Control, ax: float, ay: float, tam: Vector2):
	n.anchor_left = ax
	n.anchor_right = ax
	n.anchor_top = ay
	n.anchor_bottom = ay
	n.offset_left = -tam.x / 2.0
	n.offset_right = tam.x / 2.0
	n.offset_top = -tam.y / 2.0
	n.offset_bottom = tam.y / 2.0

func _buscar_textura(carpetas: Array, archivo: String) -> Texture2D:
	for carpeta in carpetas:
		var ruta: String = str(carpeta) + archivo
		if ResourceLoader.exists(ruta):
			return load(ruta) as Texture2D
	return null

func _logo_evento(nombre: String) -> Texture2D:
	for ext in EXTENSIONES:
		var ruta: String = Partida.CARPETA_LOGOS_EVENTOS + nombre + "." + str(ext)
		if ResourceLoader.exists(ruta):
			return load(ruta) as Texture2D
	return null

func _crear_fondo():
	EstiloPMS.poner_fondo(self, true)

func _crear_barra_superior():
	var volver := Button.new()
	volver.text = "  Regresar"
	volver.alignment = HORIZONTAL_ALIGNMENT_LEFT
	volver.position = Vector2(24, 16)
	volver.size = Vector2(170, 46)
	volver.focus_mode = Control.FOCUS_NONE
	volver.add_theme_font_size_override("font_size", 18)
	if ResourceLoader.exists("res://recursos/imagenes/iconos/ico_volver.png"):
		volver.icon = load("res://recursos/imagenes/iconos/ico_volver.png")
		volver.expand_icon = true
		volver.add_theme_constant_override("icon_max_width", 20)
	else:
		volver.text = "<  Regresar"
	_estilo_boton(volver, C_PANEL, C_MARCO, 23)
	volver.pressed.connect(_regresar)
	add_child(volver)

	var logo := VBoxContainer.new()
	logo.alignment = BoxContainer.ALIGNMENT_CENTER
	logo.add_theme_constant_override("separation", 0)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(logo)
	logo.set_anchors_preset(Control.PRESET_CENTER_TOP)
	logo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	logo.offset_left = 0
	logo.offset_right = 0
	logo.offset_top = 8
	if ResourceLoader.exists(LOGO_PMS):
		var t := TextureRect.new()
		t.texture = load(LOGO_PMS) as Texture2D
		t.custom_minimum_size = Vector2(0, 70)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		logo.add_child(t)
	else:
		var titulo := _texto("PMS27", 50, Color.WHITE)
		titulo.add_theme_color_override("font_outline_color", C_ACENTO)
		titulo.add_theme_constant_override("outline_size", 4)
		titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		logo.add_child(titulo)
		var sub := _texto(EstiloPMS.NOMBRE, 11, C_TEXTO_SUAVE)
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		logo.add_child(sub)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _estilo(C_PANEL, C_MARCO, 22, 8))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.offset_right = -24
	panel.offset_left = -24
	panel.offset_top = 16
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 16)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(fila)
	fila.add_child(_chip_moneda(ICONO_MONEDA, Color("#C9A24A"), Vector2(26, 26), Partida.fichas_de("monedas")))
	fila.add_child(_chip_moneda(ICONO_TICKET_ICONO, Color("#F2B705"), Vector2(16, 28), Partida.fichas_de("oro")))
	fila.add_child(_chip_moneda(ICONO_TICKET_FLASHBACK, Color("#A855F7"), Vector2(16, 28), Partida.fichas_de("violeta")))

func _chip_moneda(ruta: String, color: Color, tam: Vector2, valor: int) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(ruta):
		var ic := TextureRect.new()
		ic.texture = load(ruta) as Texture2D
		ic.custom_minimum_size = tam
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(ic)
	else:
		var punto := Panel.new()
		punto.custom_minimum_size = Vector2(20, 20)
		punto.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		punto.mouse_filter = Control.MOUSE_FILTER_IGNORE
		punto.add_theme_stylebox_override("panel", _estilo(color, color.darkened(0.4), 10, 0))
		h.add_child(punto)
	h.add_child(_texto("∞" if Partida.FICHAS_INFINITAS else str(valor), 20, Color.WHITE))
	return h

func _crear_tarjetas():
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 16)
	add_child(fila)
	fila.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	fila.offset_left = 24
	fila.offset_right = -24
	fila.offset_top = 128
	fila.offset_bottom = 548

	_tarjeta_plantilla(fila)
	_tarjeta_jugar(fila)
	_tarjeta_tienda(fila)
	_tarjeta_pase(fila)
	for i in fila.get_child_count():
		var c: Control = fila.get_child(i)
		c.modulate.a = 0.0
		var tw := c.create_tween()
		tw.tween_interval(0.08 + i * 0.08)
		tw.tween_property(c, "modulate:a", 1.0, 0.35)

func _nueva_tarjeta(fila: Control) -> VBoxContainer:
	var celda := Control.new()
	celda.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	celda.custom_minimum_size = Vector2(200, 0)
	fila.add_child(celda)

	var fondo := Panel.new()
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fondo.add_theme_stylebox_override("panel", _estilo(C_PANEL, C_MARCO, 22, 0))
	celda.add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 8)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	celda.add_child(caja)
	caja.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
	return caja

func _tarjeta_clicable(caja: Control, accion: Callable):
	var celda := caja.get_parent() as Control
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", _estilo(Color(0.24, 0.78, 1.0, 0.07), C_ACENTO, 22, 0))
	b.add_theme_stylebox_override("pressed", _estilo(Color(0.24, 0.78, 1.0, 0.15), C_ACENTO, 22, 0))
	b.pressed.connect(accion)
	celda.add_child(b)
	b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _boton_zona(alto: float, radio: int, accion: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, alto)
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", _estilo(Color(0.24, 0.78, 1.0, 0.07), C_ACENTO, radio, 0))
	b.add_theme_stylebox_override("pressed", _estilo(Color(0.24, 0.78, 1.0, 0.15), C_ACENTO, radio, 0))
	b.pressed.connect(accion)
	return b

func _meter_en_boton(b: Button, contenido: Control, margen: float = 0.0):
	b.add_child(contenido)
	contenido.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, int(margen))

func _tarjeta_plantilla(fila: Control):
	var caja := _nueva_tarjeta(fila)
	var vista: Control = _vista_captura()
	caja.add_child(vista if vista != null else _crear_vista_plantilla())
	var titulo := _texto("PLANTILLA", 24, Color.WHITE)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caja.add_child(titulo)
	_tarjeta_clicable(caja, _ir.bind(RUTAS_PLANTILLA))

func _vista_captura() -> Control:
	if not FileAccess.file_exists(ARCHIVO_CAPTURA):
		return null
	var img := Image.load_from_file(ARCHIVO_CAPTURA)
	if img == null or img.is_empty():
		return null

	var marco := Panel.new()
	marco.custom_minimum_size = Vector2(0, ALTO_CAPTURA)
	marco.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.add_theme_stylebox_override("panel", _estilo(Color("#0B1330"), C_BORDE, 12, 0))

	var t := TextureRect.new()
	t.texture = ImageTexture.create_from_image(img)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.add_child(t)
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var borde := Panel.new()
	borde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	borde.add_theme_stylebox_override("panel", _estilo(Color(0, 0, 0, 0), C_MARCO, 12, 0))
	marco.add_child(borde)
	borde.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return marco

func _leer_alineacion() -> Dictionary:
	var datos := {"formacion": 0, "titulares": [], "banca": []}
	if not FileAccess.file_exists(ARCHIVO_ALINEACION):
		return datos
	var leido = JSON.parse_string(FileAccess.get_file_as_string(ARCHIVO_ALINEACION))
	if typeof(leido) != TYPE_DICTIONARY:
		return datos
	var d: Dictionary = leido
	datos["formacion"] = clampi(int(d.get("formacion", 0)), 0, ORDEN_FORMACIONES.size() - 1)
	datos["titulares"] = d.get("titulares", [])
	datos["banca"] = d.get("banca", [])
	return datos

func _posiciones(forma: String) -> Array:
	var res: Array = [Vector2(0.5, 0.88)]
	var lineas: Array = FORMACIONES[forma]
	for n in lineas.size():
		var y := lerpf(0.68, 0.17, float(n) / float(maxi(lineas.size() - 1, 1)))
		var k: int = lineas[n]
		var margen := 0.22 if k <= 3 else 0.12
		for j in k:
			var x := 0.5 if k == 1 else lerpf(margen, 1.0 - margen, float(j) / float(k - 1))
			res.append(Vector2(x, y))
	return res

func _mini_carta(archivo: String, tam: Vector2) -> Control:
	var ruta := CARPETA_CARTAS + archivo
	if archivo != "" and ResourceLoader.exists(ruta):
		var t := TextureRect.new()
		t.texture = load(ruta) as Texture2D
		t.custom_minimum_size = tam
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return t
	var p := Panel.new()
	p.custom_minimum_size = tam
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", _estilo(Color("#C9A24A"), Color("#7A5E1C"), 3, 0))
	return p

func _crear_vista_plantilla() -> Control:
	var datos := _leer_alineacion()
	var forma: String = ORDEN_FORMACIONES[int(datos["formacion"])]
	var titulares: Array = datos["titulares"]
	var banca: Array = datos["banca"]

	var bloque := Control.new()
	bloque.custom_minimum_size = Vector2(0, 266)
	bloque.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var campo := Panel.new()
	campo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	campo.add_theme_stylebox_override("panel", _estilo(Color("#1C6B34"), Color("#2FA24F"), 12, 0))
	bloque.add_child(campo)
	campo.set_anchors_preset(Control.PRESET_TOP_WIDE)
	campo.offset_left = 0
	campo.offset_right = 0
	campo.offset_top = 0
	campo.offset_bottom = 214
	campo.draw.connect(func():
		var ancho := campo.size.x
		var alto := campo.size.y
		var linea := Color(1, 1, 1, 0.28)
		campo.draw_rect(Rect2(6, 6, ancho - 12, alto - 12), linea, false, 1.5)
		campo.draw_line(Vector2(6, alto / 2.0), Vector2(ancho - 6, alto / 2.0), linea, 1.5)
		campo.draw_arc(Vector2(ancho / 2.0, alto / 2.0), 22.0, 0.0, TAU, 32, linea, 1.5)
		campo.draw_rect(Rect2(ancho * 0.28, 6, ancho * 0.44, 32), linea, false, 1.5)
		campo.draw_rect(Rect2(ancho * 0.28, alto - 38, ancho * 0.44, 32), linea, false, 1.5))

	var tam := Vector2(24, 34)
	var pos: Array = _posiciones(forma)
	for i in pos.size():
		var archivo := str(titulares[i]) if i < titulares.size() else ""
		var carta := _mini_carta(archivo, tam)
		campo.add_child(carta)
		var p: Vector2 = pos[i]
		_anclar(carta, p.x, p.y, tam)

	var franja := Panel.new()
	franja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	franja.add_theme_stylebox_override("panel", _estilo(Color("#0B1330"), C_BORDE, 8, 0))
	bloque.add_child(franja)
	franja.set_anchors_preset(Control.PRESET_TOP_WIDE)
	franja.offset_left = 0
	franja.offset_right = 0
	franja.offset_top = 220
	franja.offset_bottom = 266
	var fila_banca := HBoxContainer.new()
	fila_banca.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_banca.add_theme_constant_override("separation", 4)
	fila_banca.mouse_filter = Control.MOUSE_FILTER_IGNORE
	franja.add_child(fila_banca)
	fila_banca.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for i in 7:
		var archivo_b := str(banca[i]) if i < banca.size() else ""
		var mc := _mini_carta(archivo_b, Vector2(26, 36))
		mc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		fila_banca.add_child(mc)
	return bloque

func _tarjeta_jugar(fila: Control):
	var caja := _nueva_tarjeta(fila)
	caja.add_theme_constant_override("separation", 6)

	var cab := VBoxContainer.new()
	cab.alignment = BoxContainer.ALIGNMENT_CENTER
	cab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cab.add_theme_constant_override("separation", 6)
	cab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(cab)
	cab.add_child(_icono_jugar())
	var titulo := _texto("JUGAR", 28, Color.WHITE)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cab.add_child(titulo)

	caja.add_child(_boton_opcion("CLASIFICACIÓN", RUTAS_CLASIFICACION))
	caja.add_child(_boton_opcion("CARA A CARA", RUTAS_CARA_A_CARA))
	caja.add_child(_boton_opcion("CONTRA BOTS", RUTAS_CONTRA_BOTS))
	caja.add_child(_boton_opcion("TORNEOS", RUTAS_TORNEO))

func _boton_opcion(texto: String, rutas: Array) -> Button:
	var b := Button.new()
	b.text = texto
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0, 42)
	b.focus_mode = Control.FOCUS_NONE
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 15)
	_estilo_boton(b, C_TARJETA, C_BORDE, 12)
	b.pressed.connect(_ir.bind(rutas))
	var flecha := Label.new()
	flecha.text = ">"
	flecha.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	flecha.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	flecha.add_theme_font_size_override("font_size", 16)
	flecha.add_theme_color_override("font_color", C_ACENTO)
	flecha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(flecha)
	flecha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flecha.offset_right = -14
	return b

func _icono_jugar() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 90)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var m := c.size.x / 2.0
		c.draw_colored_polygon(PackedVector2Array([
			Vector2(m - 30, 8), Vector2(m - 30, 82), Vector2(m + 36, 45)]), Color.WHITE))
	return c

func _tarjeta_tienda(fila: Control):
	var caja := _nueva_tarjeta(fila)
	caja.add_theme_constant_override("separation", 8)

	var cab := _boton_zona(180, 14, _ir.bind(RUTAS_TIENDA))
	cab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 10)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_icono_tienda())
	var titulo := _texto("TIENDA", 28, Color.WHITE)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(titulo)
	_meter_en_boton(cab, v)
	caja.add_child(cab)

	var temporales: Array = []
	for nombre in ["iconos", "flashback"]:
		var t := _logo_evento(str(nombre))
		if t != null:
			temporales.append(t)
	caja.add_child(_bloque_tienda("Tiendas temporales", temporales, Vector2(34, 34)))

	var cofres: Array = []
	for nombre in ["sobre_basico.png", "sobre_comun.png", "sobre_icono.png"]:
		var t := _buscar_textura(CARPETAS_SOBRES, str(nombre))
		if t != null:
			cofres.append(t)
	caja.add_child(_bloque_tienda("Cofres", cofres, Vector2(46, 34)))

func _bloque_tienda(titulo: String, miniaturas: Array, tam: Vector2) -> Button:
	var b := _boton_zona(72, 12, _ir.bind(RUTAS_TIENDA))
	b.add_theme_stylebox_override("normal", _estilo(C_TARJETA, C_BORDE, 12, 0))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_texto(titulo, 13, Color.WHITE))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for t in miniaturas:
		var ic := TextureRect.new()
		ic.texture = t
		ic.custom_minimum_size = tam
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(ic)
	v.add_child(h)
	_meter_en_boton(b, v, 8)
	var flecha := Label.new()
	flecha.text = ">"
	flecha.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	flecha.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	flecha.add_theme_font_size_override("font_size", 16)
	flecha.add_theme_color_override("font_color", C_ACENTO)
	flecha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(flecha)
	flecha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flecha.offset_right = -14
	return b

func _icono_tienda() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 96)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var m := c.size.x / 2.0
		var b := Color.WHITE
		c.draw_polyline(PackedVector2Array([
			Vector2(m - 44, 8), Vector2(m + 44, 8), Vector2(m + 52, 38),
			Vector2(m - 52, 38), Vector2(m - 44, 8)]), b, 4.0)
		c.draw_line(Vector2(m - 15, 8), Vector2(m - 17, 38), b, 3.0)
		c.draw_line(Vector2(m + 15, 8), Vector2(m + 17, 38), b, 3.0)
		c.draw_rect(Rect2(m - 42, 38, 84, 52), b, false, 4.0)
		c.draw_rect(Rect2(m - 14, 56, 28, 34), b, false, 4.0))
	return c

func _tarjeta_pase(fila: Control):
	var caja := _nueva_tarjeta(fila)
	caja.add_theme_constant_override("separation", 10)

	var cab := VBoxContainer.new()
	cab.alignment = BoxContainer.ALIGNMENT_CENTER
	cab.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cab.add_theme_constant_override("separation", 12)
	cab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(cab)
	cab.add_child(_icono_pase())
	var titulo := _texto("PASE", 28, Color.WHITE)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cab.add_child(titulo)

	var pildora := PanelContainer.new()
	pildora.add_theme_stylebox_override("panel", _estilo(C_TARJETA, C_ACENTO, 12, 8))
	pildora.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lbl := _texto("FLASHBACK", 15, Color.WHITE)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pildora.add_child(lbl)
	caja.add_child(pildora)

	_tarjeta_clicable(caja, _ir.bind(RUTAS_PASE))

func _icono_pase() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 150)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var ticket := Panel.new()
	ticket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := _estilo(Color(1, 1, 1, 0.0), Color.WHITE, 12, 0)
	s.set_border_width_all(4)
	ticket.add_theme_stylebox_override("panel", s)
	c.add_child(ticket)
	ticket.set_anchors_preset(Control.PRESET_CENTER)
	ticket.custom_minimum_size = Vector2(130, 78)
	ticket.size = Vector2(130, 78)
	ticket.offset_left = -65
	ticket.offset_right = 65
	ticket.offset_top = -39
	ticket.offset_bottom = 39
	ticket.pivot_offset = Vector2(65, 39)
	ticket.rotation_degrees = -28.0
	ticket.draw.connect(func():
		ticket.draw_colored_polygon(PackedVector2Array([
			Vector2(54, 24), Vector2(54, 54), Vector2(80, 39)]), Color.WHITE)
		ticket.draw_line(Vector2(36, 12), Vector2(36, 66), Color.WHITE, 2.0))
	return c

func _crear_aviso():
	lbl_aviso = Label.new()
	lbl_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_aviso.z_index = 300
	lbl_aviso.modulate.a = 0.0
	lbl_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl_aviso.add_theme_font_size_override("font_size", 18)
	lbl_aviso.add_theme_color_override("font_color", Color("#FFB84D"))
	lbl_aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl_aviso.add_theme_constant_override("outline_size", 6)
	add_child(lbl_aviso)
	lbl_aviso.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	lbl_aviso.grow_horizontal = Control.GROW_DIRECTION_BOTH
	lbl_aviso.offset_bottom = -40
	lbl_aviso.offset_top = -70

func _aviso(texto: String):
	lbl_aviso.text = texto
	lbl_aviso.modulate.a = 1.0
	if tween_aviso:
		tween_aviso.kill()
	tween_aviso = create_tween()
	tween_aviso.tween_interval(1.6)
	tween_aviso.tween_property(lbl_aviso, "modulate:a", 0.0, 0.4)
