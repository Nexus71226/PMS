extends Control

const ESCENA_MENU := "res://escenas/menu/menu.tscn"
const ICO_VOLVER := "res://recursos/imagenes/iconos/ico_volver.png"

const C_FONDO := Color("#04151C")
const C_PANEL := Color(0.02, 0.09, 0.12, 0.88)
const C_PANEL_2 := Color("#0C2A33")
const C_BORDE := Color("#1F5A66")
const C_ACENTO := Color("#3FD8E2")
const C_VERDE := Color("#34D46A")
const C_AMARILLO := Color("#FFD23F")
const C_ROJO := Color("#FF4D5E")
const C_TEXTO := Color("#F2F6FF")
const C_SUAVE := Color("#8FBFC6")
const C_ORO := Color("#F2B705")

const SEG_POR_MINUTO := [0.45, 0.22, 0.09]
const PAUSA_GOL := 1.7
const PAUSA_TARJETA := 0.8
const PAUSA_DESCANSO := 1.8
const MAX_NARRACION := 90

static var _ids_guardados := ["", ""]

var opciones: Array = []
var sel := [-1, -1]
var equipos: Array = [{}, {}]
var prediccion: Dictionary = {}

var pantalla_eleccion: Control
var tarjetas: Array = [{}, {}]
var pred: Dictionary = {}
var btn_jugar: Button

var modal_modo: Control
var modal_selector: Control
var selector_titulo: Label
var selector_grid: GridContainer
var selector_lado := 0
var modal_final: Control
var lbl_aviso: Label
var tween_aviso: Tween

var pantalla_partido: Control
var resultado: Dictionary = {}
var campo: CampoPartido
var i_minuto := -1
var acum := 0.0
var velocidad := 0
var pausado := false
var espera := 0.0
var jugando := false
var ui: Dictionary = {}

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Partida.asegurar_cargada()
	opciones = SimuladorPartido.opciones()
	_crear_fondo(self)
	_crear_eleccion()
	_crear_modal_modo()
	_crear_selector()
	_crear_aviso()
	for lado in 2:
		sel[lado] = opciones.find(_ids_guardados[lado])
	_actualizar_equipos()
	_entrada_eleccion()

func _entrada_eleccion():
	var medio: Control = tarjetas[0]["panel"].get_parent()
	var abajo: Control = btn_jugar.get_parent()
	for i in medio.get_child_count():
		var c: Control = medio.get_child(i)
		c.modulate.a = 0.0
		var tw := c.create_tween()
		tw.tween_interval(0.05 + i * 0.1)
		tw.tween_property(c, "modulate:a", 1.0, 0.35)
	abajo.modulate.a = 0.0
	abajo.create_tween().tween_property(abajo, "modulate:a", 1.0, 0.4).set_delay(0.35)

func _unhandled_input(event):
	if not event.is_action_pressed("ui_cancel"):
		return
	get_viewport().set_input_as_handled()
	if modal_final and modal_final.visible:
		_cerrar_final()
	elif modal_selector.visible:
		modal_selector.visible = false
	elif modal_modo.visible:
		modal_modo.visible = false
	elif pantalla_partido and pantalla_partido.visible:
		_salir_del_partido()
	else:
		_regresar()

func _regresar():
	jugando = false
	var destino := ESCENA_MENU
	if Partida.origen != "" and Partida.origen != ESCENA_MENU and ResourceLoader.exists(Partida.origen):
		destino = Partida.origen
	Partida.origen = ESCENA_MENU
	Partida.volver_a_mi_club = false
	Transicion.ir(destino)

func _process(delta: float):
	if not jugando or pausado:
		return
	if espera > 0.0:
		espera -= delta
		return
	acum += delta
	var spm: float = SEG_POR_MINUTO[velocidad]
	while acum >= spm and jugando and espera <= 0.0:
		acum -= spm
		_siguiente_minuto(false)

func _estilo(bg: Color, borde := Color(0, 0, 0, 0), radio := 14, grosor := 1, margen := 10.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borde
	s.set_border_width_all(grosor if borde.a > 0.0 else 0)
	s.set_corner_radius_all(radio)
	s.set_content_margin_all(margen)
	s.anti_aliasing = true
	return s

func _label(texto: String, tam := 16, color := C_TEXTO, alinear := HORIZONTAL_ALIGNMENT_LEFT, contorno := 0) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = alinear
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	if contorno > 0:
		l.add_theme_color_override("font_outline_color", Color(0.01, 0.03, 0.1, 0.9))
		l.add_theme_constant_override("outline_size", contorno)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _boton(texto: String, accion: Callable, tam := 16, bg := C_PANEL_2, borde := C_BORDE, alto := 44.0) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, alto)
	b.add_theme_font_size_override("font_size", tam)
	b.add_theme_color_override("font_color", C_TEXTO)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_stylebox_override("normal", _estilo(bg, borde, 12, 1, 12))
	b.add_theme_stylebox_override("hover", _estilo(bg.lightened(0.1), C_ACENTO, 12, 1, 12))
	b.add_theme_stylebox_override("pressed", _estilo(bg.darkened(0.15), C_ACENTO, 12, 2, 12))
	b.add_theme_stylebox_override("hover_pressed", _estilo(bg.darkened(0.05), C_ACENTO, 12, 2, 12))
	b.add_theme_stylebox_override("disabled", _estilo(bg.darkened(0.4), borde.darkened(0.4), 12, 1, 12))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if accion.is_valid():
		b.pressed.connect(accion)
	return b

func _boton_vacio(accion: Callable, radio := 14) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", _estilo(Color(1, 1, 1, 0.06), Color(0, 0, 0, 0), radio))
	b.add_theme_stylebox_override("pressed", _estilo(Color(1, 1, 1, 0.12), Color(0, 0, 0, 0), radio))
	b.add_theme_stylebox_override("hover_pressed", _estilo(Color(1, 1, 1, 0.12), Color(0, 0, 0, 0), radio))
	b.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())
	b.pressed.connect(accion)
	return b

func _panel(bg := C_PANEL, borde := C_BORDE, radio := 18, margen := 14.0) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _estilo(bg, borde, radio, 1, margen))
	return p

func _dibujo(tam: Vector2, fn: Callable) -> Control:
	var c := Control.new()
	c.custom_minimum_size = tam
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func(): fn.call(c))
	c.resized.connect(c.queue_redraw)
	return c

func _imagen(tex: Texture2D, tam: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.custom_minimum_size = tam
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

func _hbox(sep := 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return h

func _vbox(sep := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v

func _relleno() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

func _vaciar(n: Node):
	for h in n.get_children():
		n.remove_child(h)
		h.queue_free()

func _crear_modal(tam_min: Vector2, z := 50) -> Array:
	var raiz := Control.new()
	raiz.visible = false
	raiz.z_index = z
	raiz.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(raiz)
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var velo := ColorRect.new()
	velo.color = Color(0.0, 0.03, 0.04, 0.78)
	raiz.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centro := CenterContainer.new()
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := _panel(Color(0.02, 0.09, 0.12, 0.98), C_ACENTO.darkened(0.35), 22, 20)
	panel.custom_minimum_size = tam_min
	centro.add_child(panel)
	return [raiz, panel]

func _mostrar_modal(raiz: Control):
	raiz.visible = true
	raiz.modulate.a = 0.0
	var panel: Control = raiz.get_child(1).get_child(0)
	panel.pivot_offset = panel.size / 2.0
	panel.scale = Vector2(0.92, 0.92)
	var tw := raiz.create_tween().set_parallel(true)
	tw.tween_property(raiz, "modulate:a", 1.0, 0.15)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _texto_inclinado(c: Control, texto: String, tam: int, color: Color, sombra: Color, incl := 0.2):
	var f := c.get_theme_default_font()
	var ancho := f.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var alto := f.get_ascent(tam) + f.get_descent(tam)
	var x0 := (c.size.x - ancho) / 2.0
	var y0 := (c.size.y - alto) / 2.0 + f.get_ascent(tam)
	if sombra.a > 0.0:
		c.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-incl, 1), Vector2(x0 + 3, y0 + 4)))
		c.draw_string(f, Vector2.ZERO, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, sombra)
	c.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-incl, 1), Vector2(x0, y0)))
	c.draw_string(f, Vector2.ZERO, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)

func _estrella(c: Control, centro: Vector2, r: float, relleno: float, color: Color):
	var pts := PackedVector2Array()
	for i in 10:
		var ang := -PI / 2.0 + i * PI / 5.0
		var rr := r if i % 2 == 0 else r * 0.45
		pts.append(centro + Vector2(cos(ang), sin(ang)) * rr)
	c.draw_colored_polygon(pts, Color(1, 1, 1, 0.14))
	if relleno >= 0.99:
		c.draw_colored_polygon(pts, color)
	elif relleno > 0.01:
		var mitad := PackedVector2Array()
		for p in pts:
			mitad.append(Vector2(minf(p.x, centro.x - r + 2.0 * r * relleno), p.y))
		c.draw_colored_polygon(mitad, color)

func _icono(tipo: String, tam := 18.0) -> Control:
	return _dibujo(Vector2(tam, tam), func(c: Control):
		var s := c.size
		var ct := s / 2.0
		match tipo:
			"gol", "penal":
				c.draw_circle(ct, s.x * 0.42, Color.WHITE)
				c.draw_circle(ct, s.x * 0.16, Color(0.08, 0.08, 0.1))
				for k in 5:
					var a := -PI / 2.0 + k * TAU / 5.0
					c.draw_circle(ct + Vector2(cos(a), sin(a)) * s.x * 0.3, s.x * 0.07, Color(0.08, 0.08, 0.1))
			"amarilla":
				c.draw_rect(Rect2(s.x * 0.24, s.y * 0.08, s.x * 0.52, s.y * 0.84), C_AMARILLO)
			"roja":
				c.draw_rect(Rect2(s.x * 0.24, s.y * 0.08, s.x * 0.52, s.y * 0.84), C_ROJO)
			"doble_amarilla":
				c.draw_rect(Rect2(s.x * 0.12, s.y * 0.04, s.x * 0.46, s.y * 0.76), C_AMARILLO)
				c.draw_rect(Rect2(s.x * 0.42, s.y * 0.2, s.x * 0.46, s.y * 0.76), C_ROJO)
			"parada", "penal_fallado":
				c.draw_rect(Rect2(s.x * 0.18, s.y * 0.3, s.x * 0.64, s.y * 0.6), C_ACENTO)
				for k in 4:
					c.draw_rect(Rect2(s.x * (0.18 + k * 0.165), s.y * 0.08, s.x * 0.13, s.y * 0.3), C_ACENTO)
			"palo":
				c.draw_rect(Rect2(s.x * 0.15, s.y * 0.1, s.x * 0.12, s.y * 0.8), Color.WHITE)
				c.draw_rect(Rect2(s.x * 0.15, s.y * 0.1, s.x * 0.7, s.y * 0.12), Color.WHITE)
				c.draw_circle(Vector2(s.x * 0.62, s.y * 0.6), s.x * 0.16, Color(1, 1, 1, 0.7))
			"fuera":
				c.draw_arc(ct, s.x * 0.36, 0, TAU, 20, C_SUAVE, 2.0)
				c.draw_line(ct + Vector2(-s.x * 0.2, s.y * 0.2), ct + Vector2(s.x * 0.2, -s.y * 0.2), C_SUAVE, 2.0)
			"corner":
				c.draw_line(Vector2(s.x * 0.3, s.y * 0.1), Vector2(s.x * 0.3, s.y * 0.92), Color.WHITE, 2.0)
				c.draw_colored_polygon(PackedVector2Array([Vector2(s.x * 0.32, s.y * 0.1), Vector2(s.x * 0.85, s.y * 0.26), Vector2(s.x * 0.32, s.y * 0.44)]), C_ROJO)
			"fuera_juego":
				c.draw_line(Vector2(s.x * 0.3, s.y * 0.1), Vector2(s.x * 0.3, s.y * 0.92), Color.WHITE, 2.0)
				c.draw_colored_polygon(PackedVector2Array([Vector2(s.x * 0.32, s.y * 0.1), Vector2(s.x * 0.85, s.y * 0.26), Vector2(s.x * 0.32, s.y * 0.44)]), C_AMARILLO)
			"inicio", "inicio_2", "descanso", "final", "anadido":
				c.draw_circle(Vector2(s.x * 0.42, s.y * 0.58), s.x * 0.3, Color("#C9D3E6"))
				c.draw_rect(Rect2(s.x * 0.5, s.y * 0.22, s.x * 0.42, s.y * 0.2), Color("#C9D3E6"))
				c.draw_circle(Vector2(s.x * 0.42, s.y * 0.58), s.x * 0.1, Color(0.1, 0.14, 0.25))
			_:
				c.draw_circle(ct, s.x * 0.18, C_ACENTO.darkened(0.2))
	)

func _crear_fondo(padre: Control):
	EstiloPMS.poner_fondo(padre, true)
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.01, 0.05, 0.07, 0.15), Color(0.01, 0.05, 0.07, 0.45), Color(0.01, 0.03, 0.05, 0.8)])
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 4
	gt.height = 128
	var capa := TextureRect.new()
	capa.texture = gt
	capa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	capa.stretch_mode = TextureRect.STRETCH_SCALE
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(capa)
	capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var franjas := _dibujo(Vector2.ZERO, func(c: Control):
		var w := c.size.x
		var h := c.size.y
		var cian := Color(0.25, 0.85, 0.89, 0.45)
		var claro := Color(0.6, 0.95, 0.97, 0.14)
		c.draw_colored_polygon(PackedVector2Array([Vector2(0, h * 0.20), Vector2(w * 0.11, 0), Vector2(w * 0.145, 0), Vector2(0, h * 0.27)]), cian)
		c.draw_colored_polygon(PackedVector2Array([Vector2(0, h * 0.31), Vector2(w * 0.16, 0), Vector2(w * 0.18, 0), Vector2(0, h * 0.34)]), claro)
		c.draw_colored_polygon(PackedVector2Array([Vector2(w, h * 0.71), Vector2(w * 0.885, h), Vector2(w * 0.925, h), Vector2(w, h * 0.82)]), cian)
		c.draw_colored_polygon(PackedVector2Array([Vector2(w, h * 0.59), Vector2(w * 0.84, h), Vector2(w * 0.86, h), Vector2(w, h * 0.645)]), claro)
	)
	padre.add_child(franjas)
	franjas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _crear_eleccion():
	pantalla_eleccion = Control.new()
	pantalla_eleccion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pantalla_eleccion)
	pantalla_eleccion.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margen := MarginContainer.new()
	margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in [["margin_left", 26], ["margin_right", 26], ["margin_top", 14], ["margin_bottom", 18]]:
		margen.add_theme_constant_override(k[0], k[1])
	pantalla_eleccion.add_child(margen)
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var raiz := _vbox(14)
	margen.add_child(raiz)

	var barra := _hbox(12)
	raiz.add_child(barra)
	var volver := _boton("  Regresar", _regresar, 17, Color(0.02, 0.09, 0.12, 0.9), Color("#2A8C99"))
	volver.custom_minimum_size = Vector2(160, 44)
	if ResourceLoader.exists(ICO_VOLVER):
		volver.icon = load(ICO_VOLVER)
		volver.expand_icon = true
		volver.add_theme_constant_override("icon_max_width", 18)
	barra.add_child(volver)
	var titulos := _vbox(0)
	titulos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titulos.add_child(_label("PARTIDO RÁPIDO", 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 6))
	titulos.add_child(_label(SimuladorPartido.ESTADIO.to_upper() + "  ·  90 MINUTOS", 13, C_ACENTO, HORIZONTAL_ALIGNMENT_CENTER))
	barra.add_child(titulos)
	var azar := _boton("ALEATORIO", _equipos_al_azar, 15, Color(0.02, 0.09, 0.12, 0.9), Color("#2A8C99"))
	azar.custom_minimum_size = Vector2(160, 44)
	barra.add_child(azar)

	var medio := _hbox(18)
	medio.size_flags_vertical = Control.SIZE_EXPAND_FILL
	raiz.add_child(medio)
	medio.add_child(_crear_tarjeta_equipo(0))
	medio.add_child(_crear_centro())
	medio.add_child(_crear_tarjeta_equipo(1))

	var abajo := _hbox(14)
	abajo.custom_minimum_size = Vector2(0, 78)
	raiz.add_child(abajo)
	abajo.add_child(_boton_secundario("FORMACIÓN", "formacion", func(): _aviso("Próximamente")))
	btn_jugar = _crear_boton_jugar()
	abajo.add_child(btn_jugar)
	abajo.add_child(_boton_secundario("EQUIPACIÓN", "camiseta", func(): _aviso("Próximamente")))

func _crear_tarjeta_equipo(lado: int) -> Control:
	var t := {}
	var panel := _panel(C_PANEL, C_BORDE, 22, 14)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size = Vector2(330, 0)
	t["panel"] = panel
	var v := _vbox(6)
	panel.add_child(v)

	var chip := _label("LOCAL" if lado == 0 else "VISITANTE", 13, C_ACENTO, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(chip)
	t["chip"] = chip

	var fila := _hbox(0)
	fila.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(fila)
	fila.add_child(_flecha(lado, -1))
	var centro := _boton_vacio(_abrir_selector.bind(lado), 18)
	centro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	centro.custom_minimum_size = Vector2(0, 150)
	fila.add_child(centro)
	fila.add_child(_flecha(lado, 1))

	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	gt.width = 128
	gt.height = 128
	var brillo := TextureRect.new()
	brillo.texture = gt
	brillo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	brillo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	brillo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centro.add_child(brillo)
	brillo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t["brillo"] = brillo

	var logo := _imagen(null, Vector2.ZERO)
	centro.add_child(logo)
	logo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	logo.offset_top = 8
	logo.offset_bottom = -8
	t["logo"] = logo

	var vacio := _dibujo(Vector2.ZERO, _dibujar_escudo_vacio)
	centro.add_child(vacio)
	vacio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t["vacio"] = vacio

	var nombre := _label("Elige un equipo", 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 5)
	nombre.clip_text = true
	nombre.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(nombre)
	t["nombre"] = nombre

	var fila_media := _hbox(10)
	fila_media.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(fila_media)
	fila_media.add_child(_label("MEDIA", 12, C_SUAVE))
	var media := _label("—", 26, Color.WHITE)
	fila_media.add_child(media)
	t["media"] = media
	var estrellas := _dibujo(Vector2(112, 22), func(c: Control):
		var val := float(c.get_meta("valor", 0.0))
		for k in 5:
			_estrella(c, Vector2(11 + k * 22.5, 11), 9.5, clampf(val - k, 0.0, 1.0), C_ORO)
	)
	fila_media.add_child(estrellas)
	t["estrellas"] = estrellas

	var barras := _vbox(4)
	v.add_child(barras)
	t["barras"] = {}
	for nombre_barra in ["ATAQUE", "MEDIO", "DEFENSA"]:
		var fb := _hbox(8)
		var lb := _label(nombre_barra, 11, C_SUAVE)
		lb.custom_minimum_size = Vector2(64, 0)
		fb.add_child(lb)
		var barra := _dibujo(Vector2(0, 10), func(c: Control):
			var val := float(c.get_meta("valor", 0.0))
			var col: Color = c.get_meta("color", C_ACENTO)
			var r := Rect2(0, c.size.y / 2.0 - 4, c.size.x, 8)
			c.draw_rect(r, Color(1, 1, 1, 0.1))
			c.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf((val - 60.0) / 35.0, 0.0, 1.0), r.size.y)), col)
		)
		barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		fb.add_child(barra)
		var num := _label("—", 13, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
		num.custom_minimum_size = Vector2(28, 0)
		fb.add_child(num)
		barras.add_child(fb)
		t["barras"][nombre_barra] = [barra, num]

	var figura := _label("", 13, C_SUAVE, HORIZONTAL_ALIGNMENT_CENTER)
	figura.clip_text = true
	figura.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(figura)
	t["figura"] = figura
	tarjetas[lado] = t
	return panel

func _flecha(lado: int, paso: int) -> Button:
	var b := _boton_vacio(_cambiar_equipo.bind(lado, paso), 14)
	b.custom_minimum_size = Vector2(44, 0)
	var d := _dibujo(Vector2.ZERO, func(c: Control):
		var ct := c.size / 2.0
		var h := 16.0
		var pts := PackedVector2Array([ct + Vector2(-5 * paso, -h), ct + Vector2(-5 * paso, h), ct + Vector2(9 * paso, 0)])
		c.draw_colored_polygon(pts, Color.WHITE)
	)
	b.add_child(d)
	d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return b

func _dibujar_escudo_vacio(c: Control):
	var lado := minf(c.size.x, c.size.y) * 0.8
	var sw := lado * 0.75
	var sh := lado
	var o := Vector2((c.size.x - sw) / 2.0, (c.size.y - sh) / 2.0)
	var pts := PackedVector2Array()
	for p in [Vector2(0.5, 0.0), Vector2(0.97, 0.13), Vector2(0.97, 0.5), Vector2(0.8, 0.77), Vector2(0.5, 1.0),
			Vector2(0.2, 0.77), Vector2(0.03, 0.5), Vector2(0.03, 0.13)]:
		pts.append(o + p * Vector2(sw, sh))
	c.draw_colored_polygon(pts, Color("#24365E"))
	var borde := pts.duplicate()
	borde.append(borde[0])
	c.draw_polyline(borde, Color("#8EA3CC"), 2.5, true)
	var ct := o + Vector2(sw / 2.0, sh * 0.45)
	var a := sw * 0.2
	var g := sw * 0.055
	c.draw_rect(Rect2(ct.x - a, ct.y - g, a * 2.0, g * 2.0), Color.WHITE)
	c.draw_rect(Rect2(ct.x - g, ct.y - a, g * 2.0, a * 2.0), Color.WHITE)

func _crear_centro() -> Control:
	var col := _vbox(10)
	col.custom_minimum_size = Vector2(300, 0)
	col.alignment = BoxContainer.ALIGNMENT_CENTER

	var vs := _dibujo(Vector2(0, 120), func(c: Control):
		var w := c.size.x
		var h := c.size.y
		var cx := w / 2.0
		var rayo := PackedVector2Array([
			Vector2(cx + 30, 0), Vector2(cx - 8, h * 0.47), Vector2(cx + 12, h * 0.47),
			Vector2(cx - 34, h), Vector2(cx - 4, h * 0.55), Vector2(cx - 22, h * 0.55)])
		c.draw_colored_polygon(rayo, Color(0.25, 0.85, 0.89, 0.9))
		_texto_inclinado(c, "VS", 76, Color.WHITE, Color(0.02, 0.35, 0.4, 0.8), 0.2)
	)
	col.add_child(vs)

	var p := _panel(C_PANEL, C_BORDE, 18, 14)
	col.add_child(p)
	var v := _vbox(6)
	p.add_child(v)
	v.add_child(_label("PREDICCIÓN", 15, C_ACENTO, HORIZONTAL_ALIGNMENT_CENTER))

	var vacio := _label("Elige los dos equipos\npara ver la predicción", 14, C_SUAVE, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(vacio)
	pred["vacio"] = vacio

	var datos := _vbox(6)
	v.add_child(datos)
	pred["datos"] = datos
	var barra := _dibujo(Vector2(0, 14), func(c: Control):
		if prediccion.is_empty():
			return
		var vals := [float(prediccion["local"]), float(prediccion["empate"]), float(prediccion["visitante"])]
		var cols := [_color_lado(0), Color("#5B6B8F"), _color_lado(1)]
		var x := 0.0
		for k in 3:
			var w: float = c.size.x * vals[k]
			c.draw_rect(Rect2(x, 0, w, c.size.y), cols[k])
			x += w
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(1, 1, 1, 0.35), false, 1.0)
	)
	datos.add_child(barra)
	pred["barra"] = barra

	var fila := _hbox(4)
	datos.add_child(fila)
	for k in 3:
		var bloque := _vbox(-2)
		bloque.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pct := _label("—", 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		var txt := _label(["LOCAL", "EMPATE", "VISITANTE"][k], 11, C_SUAVE, HORIZONTAL_ALIGNMENT_CENTER)
		bloque.add_child(pct)
		bloque.add_child(txt)
		fila.add_child(bloque)
		pred["pct%d" % k] = pct

	var sep := ColorRect.new()
	sep.color = Color(1, 1, 1, 0.08)
	sep.custom_minimum_size = Vector2(0, 1)
	datos.add_child(sep)
	datos.add_child(_label("MARCADOR MÁS PROBABLE", 11, C_SUAVE, HORIZONTAL_ALIGNMENT_CENTER))
	var marcador := _label("—", 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 4)
	datos.add_child(marcador)
	pred["marcador"] = marcador
	var xg := _label("", 12, C_SUAVE, HORIZONTAL_ALIGNMENT_CENTER)
	datos.add_child(xg)
	pred["xg"] = xg
	return col

func _crear_boton_jugar() -> Button:
	var b := _boton_vacio(_pulsar_jugar, 14)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var d := _dibujo(Vector2.ZERO, func(c: Control):
		var listo: bool = sel[0] != -1 and sel[1] != -1
		var arriba := Color("#58F24E") if listo else Color("#59657E")
		var abajo := Color("#0C8B14") if listo else Color("#2C344A")
		var borde := Color("#C4FF6E") if listo else Color("#8A96B0")
		_paralelogramo(c, 18.0, 6.0, arriba, abajo, borde, 3.0, Color(0.3, 1.0, 0.2) if listo else Color(0, 0, 0, 0))
		var cy := c.size.y / 2.0
		var px := c.size.x / 2.0 - 132.0
		var t := 17.0
		c.draw_colored_polygon(PackedVector2Array([Vector2(px, cy - t), Vector2(px, cy + t), Vector2(px + t * 1.7, cy)]), Color.WHITE)
		_texto_inclinado(c, "JUGAR", 46, Color.WHITE, Color(0, 0.3, 0, 0.35), 0.2)
	)
	b.add_child(d)
	d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return b

func _boton_secundario(texto: String, icono: String, accion: Callable) -> Button:
	var b := _boton_vacio(accion, 14)
	b.custom_minimum_size = Vector2(240, 0)
	var d := _dibujo(Vector2.ZERO, func(c: Control):
		_paralelogramo(c, 14.0, 6.0, Color("#566B90"), Color("#33466B"), Color("#A9BBD8"), 2.0)
		var r := Rect2(30, c.size.y * 0.24, 40, c.size.y * 0.52)
		if icono == "formacion":
			_icono_formacion(c, r)
		else:
			_icono_camiseta(c, r)
	)
	b.add_child(d)
	d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var l := _label(texto, 19, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 4)
	b.add_child(l)
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.offset_left = 62
	l.offset_right = -10
	return b

func _paralelogramo(c: Control, lean: float, m: float, arriba: Color, abajo: Color, borde: Color, grosor: float, glow := Color(0, 0, 0, 0)):
	var x0 := m
	var y0 := m
	var x1 := c.size.x - m
	var y1 := c.size.y - m
	var tl := Vector2(x0 + lean, y0)
	var tr := Vector2(x1, y0)
	var br := Vector2(x1 - lean, y1)
	var bl := Vector2(x0, y1)
	if glow.a > 0.0:
		for i in 4:
			var e := float(i + 1) * 2.0
			var pg := PackedVector2Array([tl + Vector2(-e * 0.4, -e), tr + Vector2(e, -e), br + Vector2(e * 0.4, e), bl + Vector2(-e, e), tl + Vector2(-e * 0.4, -e)])
			c.draw_polyline(pg, Color(glow.r, glow.g, glow.b, 0.18 - 0.04 * i), 2.5)
	c.draw_polygon(PackedVector2Array([tl, tr, br, bl]), PackedColorArray([arriba, arriba, abajo, abajo]))
	c.draw_polygon(PackedVector2Array([tl, tr, Vector2(tr.x - lean * 0.1, y0 + (y1 - y0) * 0.45), Vector2(tl.x - lean * 0.45, y0 + (y1 - y0) * 0.45)]),
			PackedColorArray([Color(1, 1, 1, 0.22), Color(1, 1, 1, 0.22), Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.04)]))
	c.draw_polyline(PackedVector2Array([tl, tr, br, bl, tl]), borde, grosor)

func _icono_formacion(c: Control, r: Rect2):
	c.draw_rect(r, Color("#F2F6FF"))
	var l := Color("#2B3A5C")
	var cancha := r.grow(-r.size.x * 0.1)
	c.draw_rect(cancha, l, false, 1.5)
	c.draw_line(Vector2(cancha.get_center().x, cancha.position.y), Vector2(cancha.get_center().x, cancha.end.y), l, 1.5)
	c.draw_arc(cancha.get_center(), cancha.size.y * 0.2, 0, TAU, 16, l, 1.5)
	for p in [Vector2(0.25, 0.3), Vector2(0.25, 0.7), Vector2(0.38, 0.5), Vector2(0.75, 0.3), Vector2(0.75, 0.7), Vector2(0.62, 0.5)]:
		c.draw_circle(r.position + r.size * p, 2.2, l)

func _icono_camiseta(c: Control, r: Rect2):
	var pts := PackedVector2Array()
	for p in [Vector2(0.34, 0.1), Vector2(0.43, 0.2), Vector2(0.57, 0.2), Vector2(0.66, 0.1), Vector2(0.95, 0.28), Vector2(0.84, 0.5),
			Vector2(0.74, 0.44), Vector2(0.74, 0.95), Vector2(0.26, 0.95), Vector2(0.26, 0.44), Vector2(0.16, 0.5), Vector2(0.05, 0.28), Vector2(0.34, 0.1)]:
		pts.append(r.position + r.size * p)
	c.draw_polyline(pts, Color.WHITE, 2.5, true)

func _color_lado(lado: int) -> Color:
	if equipos[lado].is_empty():
		return C_ACENTO
	if equipos[0].is_empty() or equipos[1].is_empty():
		return _legible(equipos[lado]["color"])
	return _legible(CampoPartido.elegir_colores(equipos[0], equipos[1])[lado])

func _legible(c: Color) -> Color:
	return c.lightened(0.35) if c.get_luminance() < 0.18 else c

func _cambiar_equipo(lado: int, paso: int):
	var n := opciones.size()
	if n == 0:
		return
	var i: int = sel[lado]
	for _k in n:
		i = (0 if paso > 0 else n - 1) if i == -1 else (i + paso + n) % n
		if i != sel[1 - lado]:
			break
	sel[lado] = i
	_actualizar_equipos()

func _equipos_al_azar():
	if opciones.size() < 2:
		return
	var a := randi() % opciones.size()
	var b := randi() % (opciones.size() - 1)
	if b >= a:
		b += 1
	sel = [a, b]
	_actualizar_equipos()

func _elegir_desde_selector(i: int):
	sel[selector_lado] = i
	modal_selector.visible = false
	_actualizar_equipos()

func _actualizar_equipos():
	equipos = [{}, {}]
	var orden := [0, 1]
	if sel[1] != -1 and str(opciones[sel[1]]) == SimuladorPartido.MI_CLUB:
		orden = [1, 0]
	for lado in orden:
		if sel[lado] == -1:
			continue
		var excluir := {}
		for j in equipos[1 - lado].get("plantilla", []):
			if str(j["archivo"]) != "":
				excluir[j["archivo"]] = true
		equipos[lado] = SimuladorPartido.crear_equipo(str(opciones[sel[lado]]), excluir)
	for lado in 2:
		_ids_guardados[lado] = str(opciones[sel[lado]]) if sel[lado] != -1 else ""
		_refrescar_tarjeta(lado)
	prediccion = {}
	if not equipos[0].is_empty() and not equipos[1].is_empty():
		prediccion = SimuladorPartido.prediccion(equipos[0], equipos[1])
	_refrescar_prediccion()
	btn_jugar.get_child(0).queue_redraw()

func _refrescar_tarjeta(lado: int):
	var t: Dictionary = tarjetas[lado]
	var eq: Dictionary = equipos[lado]
	var vacio := eq.is_empty()
	t["logo"].visible = not vacio
	t["vacio"].visible = vacio
	t["brillo"].visible = not vacio
	var panel: PanelContainer = t["panel"]
	if vacio:
		t["nombre"].text = "Elige un equipo"
		t["media"].text = "—"
		t["estrellas"].set_meta("valor", 0.0)
		t["figura"].text = "Toca el escudo para ver todos"
		for k in t["barras"]:
			t["barras"][k][0].set_meta("valor", 0.0)
			t["barras"][k][1].text = "—"
		panel.add_theme_stylebox_override("panel", _estilo(C_PANEL, C_BORDE, 22, 1, 14))
	else:
		var col: Color = _color_lado(lado)
		t["logo"].texture = eq["logo"]
		t["brillo"].modulate = Color(col.r, col.g, col.b, 0.45)
		var nombre := str(eq["nombre"])
		t["nombre"].text = nombre
		t["nombre"].add_theme_font_size_override("font_size", 24 if nombre.length() <= 16 else 19)
		t["media"].text = str(eq["media"])
		t["estrellas"].set_meta("valor", clampf((float(eq["media"]) - 70.0) / 4.0, 0.5, 5.0))
		var f: Dictionary = eq["fuerza"]
		var vals := {"ATAQUE": f["ataque"], "MEDIO": f["medio"], "DEFENSA": f["defensa"]}
		for k in t["barras"]:
			t["barras"][k][0].set_meta("valor", float(vals[k]))
			t["barras"][k][0].set_meta("color", col.lerp(Color.WHITE, 0.15) if col.get_luminance() > 0.12 else C_ACENTO)
			t["barras"][k][1].text = str(roundi(float(vals[k])))
		var fig := SimuladorPartido.figura(eq)
		t["figura"].text = "FIGURA:  %s  ·  %d" % [fig.get("nombre", "—"), int(fig.get("val_carta", 0))] if not fig.is_empty() else ""
		var st := _estilo(C_PANEL, col.lerp(Color.WHITE, 0.25), 22, 2, 14)
		st.border_width_top = 5
		panel.add_theme_stylebox_override("panel", st)
	t["estrellas"].queue_redraw()
	for k in t["barras"]:
		t["barras"][k][0].queue_redraw()
	var logo: Control = t["logo"]
	logo.pivot_offset = logo.size / 2.0
	logo.scale = Vector2(0.85, 0.85)
	logo.create_tween().tween_property(logo, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _refrescar_prediccion():
	var hay := not prediccion.is_empty()
	pred["vacio"].visible = not hay
	pred["datos"].visible = hay
	if not hay:
		return
	var vals := [float(prediccion["local"]), float(prediccion["empate"]), float(prediccion["visitante"])]
	var pcts := [roundi(vals[0] * 100.0), 0, roundi(vals[2] * 100.0)]
	pcts[1] = 100 - pcts[0] - pcts[2]
	for k in 3:
		pred["pct%d" % k].text = "%d%%" % pcts[k]
	pred["pct0"].add_theme_color_override("font_color", _color_lado(0).lerp(Color.WHITE, 0.35))
	pred["pct2"].add_theme_color_override("font_color", _color_lado(1).lerp(Color.WHITE, 0.35))
	var m: Vector2i = prediccion["marcador"]
	pred["marcador"].text = "%d  -  %d" % [m.x, m.y]
	var xg: Vector2 = prediccion["xg"]
	pred["xg"].text = "Goles esperados:  %.1f  -  %.1f" % [xg.x, xg.y]
	pred["barra"].queue_redraw()

func _pulsar_jugar():
	if sel[0] == -1 or sel[1] == -1:
		_aviso("Elige los dos equipos primero")
		return
	_mostrar_modal(modal_modo)

func _crear_selector():
	var m := _crear_modal(Vector2(940, 540), 60)
	modal_selector = m[0]
	var v := _vbox(12)
	m[1].add_child(v)
	var cab := _hbox(10)
	v.add_child(cab)
	selector_titulo = _label("", 22, Color.WHITE)
	selector_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(selector_titulo)
	var cerrar := _boton("CERRAR", func(): modal_selector.visible = false, 14)
	cerrar.custom_minimum_size = Vector2(120, 40)
	cab.add_child(cerrar)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.custom_minimum_size = Vector2(0, 440)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	selector_grid = GridContainer.new()
	selector_grid.columns = 6
	selector_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selector_grid.add_theme_constant_override("h_separation", 10)
	selector_grid.add_theme_constant_override("v_separation", 10)
	sc.add_child(selector_grid)

func _abrir_selector(lado: int):
	selector_lado = lado
	selector_titulo.text = "ELIGE EL EQUIPO " + ("LOCAL" if lado == 0 else "VISITANTE")
	_vaciar(selector_grid)
	for i in opciones.size():
		var id := str(opciones[i])
		var es_rival: bool = i == sel[1 - lado]
		var es_actual: bool = i == sel[lado]
		var b := _boton_vacio(_elegir_desde_selector.bind(i), 14)
		b.custom_minimum_size = Vector2(138, 132)
		b.disabled = es_rival
		var col: Color = SimuladorPartido.colores_equipo(id)[0]
		b.add_theme_stylebox_override("normal", _estilo(C_PANEL_2, C_VERDE if es_actual else C_BORDE, 14, 3 if es_actual else 1, 6))
		b.add_theme_stylebox_override("hover", _estilo(C_PANEL_2.lightened(0.1), col.lerp(Color.WHITE, 0.3), 14, 2, 6))
		b.add_theme_stylebox_override("disabled", _estilo(C_PANEL_2.darkened(0.4), C_BORDE.darkened(0.4), 14, 1, 6))
		var caja := _vbox(2)
		caja.alignment = BoxContainer.ALIGNMENT_CENTER
		b.add_child(caja)
		caja.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
		var logo := _imagen(SimuladorPartido.logo_equipo(id), Vector2(0, 66))
		caja.add_child(logo)
		var nombre := _label(SimuladorPartido.nombre_equipo(id), 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		nombre.clip_text = true
		nombre.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		caja.add_child(nombre)
		var media := Equipos.media(id) if id != SimuladorPartido.MI_CLUB else int(SimuladorPartido.crear_equipo(id)["media"])
		caja.add_child(_label("RIVAL" if es_rival else "MEDIA %d" % media, 11, C_ROJO if es_rival else C_ACENTO, HORIZONTAL_ALIGNMENT_CENTER))
		if es_rival:
			b.modulate = Color(1, 1, 1, 0.45)
		selector_grid.add_child(b)
	_mostrar_modal(modal_selector)

func _crear_modal_modo():
	var m := _crear_modal(Vector2(860, 0), 55)
	modal_modo = m[0]
	var v := _vbox(16)
	m[1].add_child(v)
	var cab := _hbox(10)
	v.add_child(cab)
	var titulo := _label("¿CÓMO QUIERES JUGAR?", 24, Color.WHITE)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(titulo)
	var cerrar := _boton("CERRAR", func(): modal_modo.visible = false, 14)
	cerrar.custom_minimum_size = Vector2(120, 40)
	cab.add_child(cerrar)
	var fila := _hbox(14)
	v.add_child(fila)
	fila.add_child(_opcion_modo("JUGAR PARTIDO", "Controla tú a tu equipo en el campo.", "PRÓXIMAMENTE", Color("#59657E"), "mando",
			func(): _aviso("Próximamente")))
	fila.add_child(_opcion_modo("SIMULAR EN VIVO", "Mira el partido minuto a minuto con narración y estadísticas.", "RECOMENDADO", C_VERDE, "vivo",
			func():
				modal_modo.visible = false
				_empezar_partido(true)))
	fila.add_child(_opcion_modo("RESULTADO RÁPIDO", "Simula los 90 minutos al instante y ve el resumen.", "AL INSTANTE", C_ACENTO, "rayo",
			func():
				modal_modo.visible = false
				_empezar_partido(false)))

func _opcion_modo(titulo: String, desc: String, etiqueta: String, color: Color, icono: String, accion: Callable) -> Button:
	var b := _boton_vacio(accion, 18)
	b.custom_minimum_size = Vector2(260, 250)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_stylebox_override("normal", _estilo(C_PANEL_2, color.darkened(0.2), 18, 2, 14))
	b.add_theme_stylebox_override("hover", _estilo(C_PANEL_2.lightened(0.08), color, 18, 3, 14))
	b.add_theme_stylebox_override("pressed", _estilo(C_PANEL_2.darkened(0.1), color, 18, 3, 14))
	var v := _vbox(8)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	b.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
	v.add_child(_dibujo(Vector2(0, 86), func(c: Control):
		var ct := Vector2(c.size.x / 2.0, c.size.y / 2.0)
		match icono:
			"vivo":
				c.draw_arc(ct, 34, 0, TAU, 40, color, 4.0)
				c.draw_colored_polygon(PackedVector2Array([ct + Vector2(-11, -18), ct + Vector2(-11, 18), ct + Vector2(19, 0)]), Color.WHITE)
			"rayo":
				c.draw_colored_polygon(PackedVector2Array([ct + Vector2(10, -36), ct + Vector2(-18, 6), ct + Vector2(0, 6), ct + Vector2(-10, 36), ct + Vector2(20, -8), ct + Vector2(2, -8)]), color)
			_:
				var r := Rect2(ct.x - 40, ct.y - 20, 80, 42)
				c.draw_rect(r, Color("#8A96B0"), false, 4.0)
				c.draw_rect(Rect2(ct.x - 28, ct.y - 3, 18, 6), Color("#8A96B0"))
				c.draw_rect(Rect2(ct.x - 22, ct.y - 9, 6, 18), Color("#8A96B0"))
				c.draw_circle(ct + Vector2(18, -4), 5, Color("#8A96B0"))
				c.draw_circle(ct + Vector2(27, 6), 5, Color("#8A96B0"))
	))
	v.add_child(_label(titulo, 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	var d := _label(desc, 13, C_SUAVE, HORIZONTAL_ALIGNMENT_CENTER)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(d)
	var chip := PanelContainer.new()
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	chip.add_theme_stylebox_override("panel", _estilo(color.darkened(0.55), color, 10, 1, 5))
	chip.add_child(_label(etiqueta, 11, color.lerp(Color.WHITE, 0.4), HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(chip)
	return b

func _empezar_partido(en_vivo: bool):
	var sim := SimuladorPartido.new(equipos[0], equipos[1])
	resultado = sim.simular()
	resultado["notas"] = sim.notas()
	if not en_vivo:
		_mostrar_final()
		return
	_construir_partido()
	pantalla_eleccion.visible = false
	pantalla_partido.visible = true
	i_minuto = -1
	acum = 0.0
	espera = 0.4
	pausado = false
	jugando = true
	_set_velocidad(velocidad)
	_marcar_pausa()

func _salir_del_partido():
	jugando = false
	if pantalla_partido:
		pantalla_partido.queue_free()
		pantalla_partido = null
	pantalla_eleccion.visible = true

func _construir_partido():
	if pantalla_partido:
		pantalla_partido.queue_free()
	ui = {}
	pantalla_partido = Control.new()
	pantalla_partido.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(pantalla_partido)
	pantalla_partido.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	move_child(pantalla_partido, pantalla_eleccion.get_index() + 1)
	_crear_fondo(pantalla_partido)

	var margen := MarginContainer.new()
	margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in [["margin_left", 16], ["margin_right", 16], ["margin_top", 10], ["margin_bottom", 12]]:
		margen.add_theme_constant_override(k[0], k[1])
	pantalla_partido.add_child(margen)
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var raiz := _vbox(10)
	margen.add_child(raiz)

	raiz.add_child(_crear_marcador())

	var cuerpo := _hbox(12)
	cuerpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	raiz.add_child(cuerpo)

	var izq := _vbox(8)
	izq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	izq.size_flags_stretch_ratio = 1.7
	cuerpo.add_child(izq)
	var marco := _panel(Color(0.01, 0.06, 0.08, 0.92), C_BORDE, 16, 6)
	marco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	izq.add_child(marco)
	var capa := Control.new()
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.clip_contents = true
	marco.add_child(capa)
	campo = CampoPartido.new()
	capa.add_child(campo)
	campo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	campo.configurar(resultado["local"], resultado["visitante"])
	var banner := _crear_banner()
	capa.add_child(banner)
	banner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	izq.add_child(_crear_barra_posesion())
	izq.add_child(_crear_controles())

	var der := _panel(C_PANEL, C_BORDE, 16, 10)
	der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	der.size_flags_stretch_ratio = 1.0
	cuerpo.add_child(der)
	var dv := _vbox(8)
	der.add_child(dv)
	var pestanas := _hbox(6)
	dv.add_child(pestanas)
	var grupo := ButtonGroup.new()
	var contenidos: Array = []
	for k in 3:
		var nombre: String = ["NARRACIÓN", "ESTADÍSTICAS", "ALINEACIONES"][k]
		var b := _boton(nombre, Callable(), 12, C_PANEL_2, C_BORDE, 34)
		b.toggle_mode = true
		b.button_group = grupo
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_stylebox_override("pressed", _estilo(Color("#145361"), C_ACENTO, 12, 2, 8))
		b.add_theme_stylebox_override("hover_pressed", _estilo(Color("#145361"), C_ACENTO, 12, 2, 8))
		b.button_pressed = k == 0
		pestanas.add_child(b)
		b.pressed.connect(func():
			for j in contenidos.size():
				contenidos[j].visible = j == k)
	var pila := Control.new()
	pila.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dv.add_child(pila)

	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pila.add_child(sc)
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var feed := _vbox(6)
	feed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(feed)
	ui["feed"] = feed
	ui["feed_scroll"] = sc
	contenidos.append(sc)

	var stats := _crear_panel_stats()
	pila.add_child(stats)
	stats.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stats.visible = false
	contenidos.append(stats)

	var sc2 := ScrollContainer.new()
	sc2.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc2.visible = false
	pila.add_child(sc2)
	sc2.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var alin := _hbox(10)
	alin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc2.add_child(alin)
	ui["alineaciones"] = alin
	contenidos.append(sc2)

	_refrescar_marcador([0, 0])
	_refrescar_stats([SimuladorPartido._stats_vacias(), SimuladorPartido._stats_vacias()])
	_refrescar_alineaciones()
	ui["reloj"].text = "0'"
	ui["parte"].text = "PREVIA"

func _crear_marcador() -> Control:
	var centro := CenterContainer.new()
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p := _panel(Color(0.01, 0.06, 0.08, 0.95), C_BORDE, 18, 8)
	p.custom_minimum_size = Vector2(820, 0)
	centro.add_child(p)
	var v := _vbox(4)
	p.add_child(v)
	var fila := _hbox(12)
	v.add_child(fila)
	ui["tarjetas_marcador"] = []
	for lado in 2:
		var eq: Dictionary = resultado["local"] if lado == 0 else resultado["visitante"]
		var logo := _imagen(eq["logo"], Vector2(54, 54))
		var textos := _vbox(0)
		textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var al := HORIZONTAL_ALIGNMENT_RIGHT if lado == 0 else HORIZONTAL_ALIGNMENT_LEFT
		var nombre := _label(str(eq["nombre"]).to_upper(), 20 if str(eq["nombre"]).length() <= 16 else 16, Color.WHITE, al, 4)
		nombre.clip_text = true
		nombre.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		textos.add_child(nombre)
		var tarj := _hbox(3)
		tarj.alignment = BoxContainer.ALIGNMENT_END if lado == 0 else BoxContainer.ALIGNMENT_BEGIN
		tarj.custom_minimum_size = Vector2(0, 16)
		textos.add_child(tarj)
		ui["tarjetas_marcador"].append(tarj)
		var franja := ColorRect.new()
		franja.color = _color_partido(lado)
		franja.custom_minimum_size = Vector2(5, 0)
		if lado == 0:
			fila.add_child(logo)
			fila.add_child(textos)
			fila.add_child(franja)
			fila.add_child(_crear_caja_resultado())
		else:
			fila.add_child(franja)
			fila.add_child(textos)
			fila.add_child(logo)
	var barra := _dibujo(Vector2(0, 4), func(c: Control):
		var prog := float(c.get_meta("progreso", 0.0))
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(1, 1, 1, 0.08))
		c.draw_rect(Rect2(0, 0, c.size.x * prog, c.size.y), C_ACENTO)
		c.draw_rect(Rect2(c.size.x * 0.5 - 1, -1, 2, c.size.y + 2), Color(1, 1, 1, 0.4))
	)
	v.add_child(barra)
	ui["barra_tiempo"] = barra
	return centro

func _crear_caja_resultado() -> Control:
	var v := _vbox(0)
	v.custom_minimum_size = Vector2(170, 0)
	var caja := PanelContainer.new()
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_theme_stylebox_override("panel", _estilo(Color("#0C2A33"), C_ACENTO.darkened(0.3), 12, 1, 4))
	var marcador := _label("0 - 0", 38, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 5)
	caja.add_child(marcador)
	v.add_child(caja)
	ui["marcador"] = marcador
	var fila := _hbox(6)
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	var reloj := _label("0'", 16, C_VERDE, HORIZONTAL_ALIGNMENT_CENTER)
	var parte := _label("", 11, C_SUAVE, HORIZONTAL_ALIGNMENT_CENTER)
	fila.add_child(reloj)
	fila.add_child(parte)
	v.add_child(fila)
	ui["reloj"] = reloj
	ui["parte"] = parte
	return v

func _color_partido(lado: int) -> Color:
	if resultado.is_empty():
		return _color_lado(lado)
	return _legible(CampoPartido.elegir_colores(resultado["local"], resultado["visitante"])[lado])

func _refrescar_marcador(goles: Array):
	var txt := "%d - %d" % [goles[0], goles[1]]
	if ui["marcador"].text != txt:
		ui["marcador"].text = txt
		var l: Label = ui["marcador"]
		l.pivot_offset = l.size / 2.0
		l.scale = Vector2(1.35, 1.35)
		l.create_tween().tween_property(l, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _refrescar_tarjetas_marcador(stats: Array):
	for lado in 2:
		var fila: HBoxContainer = ui["tarjetas_marcador"][lado]
		_vaciar(fila)
		var am := int(stats[lado]["amarillas"])
		var ro := int(stats[lado]["rojas"])
		for _k in mini(am, 6):
			fila.add_child(_icono("amarilla", 14))
		for _k in ro:
			fila.add_child(_icono("roja", 14))

func _crear_banner() -> Control:
	var raiz := Control.new()
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var centro := CenterContainer.new()
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.modulate.a = 0.0
	centro.add_child(p)
	var v := _vbox(2)
	p.add_child(v)
	var t := _label("", 46, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 8)
	var s := _label("", 17, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 4)
	v.add_child(t)
	v.add_child(s)
	ui["banner"] = p
	ui["banner_t"] = t
	ui["banner_s"] = s
	return raiz

func _banner(titulo: String, sub: String, color: Color, dur := 1.4):
	var p: PanelContainer = ui["banner"]
	p.add_theme_stylebox_override("panel", _estilo(Color(color.r * 0.35, color.g * 0.35, color.b * 0.35, 0.92), color, 16, 2, 16))
	ui["banner_t"].text = titulo
	ui["banner_s"].text = sub
	ui["banner_s"].visible = sub != ""
	p.pivot_offset = p.size / 2.0
	if p.has_meta("tw"):
		var viejo = p.get_meta("tw")
		if viejo is Tween and viejo.is_valid():
			viejo.kill()
	p.scale = Vector2(0.6, 0.6)
	p.modulate.a = 0.0
	var tw := p.create_tween()
	p.set_meta("tw", tw)
	tw.set_parallel(true)
	tw.tween_property(p, "modulate:a", 1.0, 0.15)
	tw.tween_property(p, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(dur)
	tw.chain().tween_property(p, "modulate:a", 0.0, 0.3)
	await get_tree().process_frame
	if is_instance_valid(p):
		p.pivot_offset = p.size / 2.0

func _crear_barra_posesion() -> Control:
	var p := _panel(C_PANEL, C_BORDE, 12, 8)
	var fila := _hbox(10)
	p.add_child(fila)
	var pl := _label("50%", 15, Color.WHITE)
	pl.custom_minimum_size = Vector2(44, 0)
	fila.add_child(pl)
	var centro := _vbox(2)
	centro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(centro)
	centro.add_child(_label("POSESIÓN", 11, C_SUAVE, HORIZONTAL_ALIGNMENT_CENTER))
	var barra := _dibujo(Vector2(0, 8), func(c: Control):
		var v := float(c.get_meta("valor", 50.0)) / 100.0
		c.draw_rect(Rect2(0, 0, c.size.x * v, c.size.y), _color_partido(0))
		c.draw_rect(Rect2(c.size.x * v, 0, c.size.x * (1.0 - v), c.size.y), _color_partido(1))
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(1, 1, 1, 0.3), false, 1.0)
	)
	centro.add_child(barra)
	var pv := _label("50%", 15, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	pv.custom_minimum_size = Vector2(44, 0)
	fila.add_child(pv)
	ui["pos_l"] = pl
	ui["pos_v"] = pv
	ui["pos_barra"] = barra
	return p

func _crear_controles() -> Control:
	var fila := _hbox(8)
	var pausa := _boton("", _toggle_pausa, 14, C_PANEL_2, C_BORDE, 40)
	pausa.custom_minimum_size = Vector2(52, 40)
	var ic := _dibujo(Vector2.ZERO, func(c: Control):
		var ct := c.size / 2.0
		if pausado:
			c.draw_colored_polygon(PackedVector2Array([ct + Vector2(-6, -9), ct + Vector2(-6, 9), ct + Vector2(9, 0)]), Color.WHITE)
		else:
			c.draw_rect(Rect2(ct.x - 7, ct.y - 9, 5, 18), Color.WHITE)
			c.draw_rect(Rect2(ct.x + 2, ct.y - 9, 5, 18), Color.WHITE)
	)
	pausa.add_child(ic)
	ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui["pausa_icono"] = ic
	fila.add_child(pausa)
	ui["velocidades"] = []
	for k in 3:
		var b := _boton(["x1", "x2", "x4"][k], _set_velocidad.bind(k), 15, C_PANEL_2, C_BORDE, 40)
		b.custom_minimum_size = Vector2(56, 40)
		fila.add_child(b)
		ui["velocidades"].append(b)
	fila.add_child(_relleno())
	var saltar := _boton("SALTAR AL FINAL  ››", _saltar_al_final, 14, Color("#145361"), C_ACENTO, 40)
	saltar.custom_minimum_size = Vector2(200, 40)
	fila.add_child(saltar)
	var salir := _boton("SALIR", _salir_del_partido, 14, Color("#3A1020"), Color("#FF5C5C"), 40)
	salir.custom_minimum_size = Vector2(90, 40)
	fila.add_child(salir)
	return fila

func _set_velocidad(k: int):
	velocidad = k
	if ui.has("velocidades"):
		for j in ui["velocidades"].size():
			var b: Button = ui["velocidades"][j]
			var activo: bool = j == k
			b.add_theme_stylebox_override("normal", _estilo(Color("#145361") if activo else C_PANEL_2, C_ACENTO if activo else C_BORDE, 12, 2 if activo else 1, 8))
	if campo != null and is_instance_valid(campo):
		campo.velocidad = [1.0, 1.6, 2.6][k]

func _toggle_pausa():
	pausado = not pausado
	_marcar_pausa()

func _marcar_pausa():
	if ui.has("pausa_icono"):
		ui["pausa_icono"].queue_redraw()
	if campo != null and is_instance_valid(campo):
		campo.set_process(not pausado)

const FILAS_STATS := [
	["posesion", "Posesión", true], ["tiros", "Tiros", false], ["a_puerta", "Tiros a puerta", false],
	["paradas", "Paradas", false], ["corners", "Córners", false], ["faltas", "Faltas", false],
	["fueras_juego", "Fueras de juego", false], ["amarillas", "Amarillas", false], ["rojas", "Rojas", false],
]

func _crear_panel_stats() -> Control:
	var v := _vbox(7)
	ui["stats"] = {}
	for f in FILAS_STATS:
		var bloque := _vbox(2)
		var fila := _hbox(6)
		var a := _label("0", 15, Color.WHITE)
		a.custom_minimum_size = Vector2(46, 0)
		var n := _label(f[1], 13, C_SUAVE, HORIZONTAL_ALIGNMENT_CENTER)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var b := _label("0", 15, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
		b.custom_minimum_size = Vector2(46, 0)
		fila.add_child(a)
		fila.add_child(n)
		fila.add_child(b)
		bloque.add_child(fila)
		var barra := _dibujo(Vector2(0, 5), func(c: Control):
			var va := float(c.get_meta("a", 0.0))
			var vb := float(c.get_meta("b", 0.0))
			var tot := va + vb
			var mitad := c.size.x / 2.0
			c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(1, 1, 1, 0.07))
			if tot <= 0.0:
				return
			if f[2]:
				var wa := c.size.x * va / tot
				c.draw_rect(Rect2(0, 0, wa, c.size.y), _color_partido(0))
				c.draw_rect(Rect2(wa, 0, c.size.x - wa, c.size.y), _color_partido(1))
			else:
				var mx := maxf(va, vb)
				c.draw_rect(Rect2(mitad - mitad * va / mx, 0, mitad * va / mx, c.size.y), _color_partido(0))
				c.draw_rect(Rect2(mitad, 0, mitad * vb / mx, c.size.y), _color_partido(1))
		)
		bloque.add_child(barra)
		v.add_child(bloque)
		ui["stats"][f[0]] = [a, b, barra]
	return v

func _refrescar_stats(stats: Array):
	for f in FILAS_STATS:
		var r: Array = ui["stats"][f[0]]
		var va := int(stats[0][f[0]])
		var vb := int(stats[1][f[0]])
		r[0].text = ("%d%%" % va) if f[2] else str(va)
		r[1].text = ("%d%%" % vb) if f[2] else str(vb)
		r[2].set_meta("a", float(va))
		r[2].set_meta("b", float(vb))
		r[2].queue_redraw()
	ui["pos_l"].text = "%d%%" % int(stats[0]["posesion"])
	ui["pos_v"].text = "%d%%" % int(stats[1]["posesion"])
	ui["pos_barra"].set_meta("valor", float(stats[0]["posesion"]))
	ui["pos_barra"].queue_redraw()
	_refrescar_tarjetas_marcador(stats)

func _refrescar_alineaciones(hasta_minuto := -1):
	var alin: HBoxContainer = ui["alineaciones"]
	_vaciar(alin)
	var goles := [{}, {}]
	var amar := [{}, {}]
	var fuera := [{}, {}]
	for i in range(0, hasta_minuto + 1):
		for e in resultado["minutos"][i]["eventos"]:
			var lado: int = e["lado"]
			if lado < 0 or not e.has("jugador"):
				continue
			var idx: int = e["jugador"]["idx"]
			match str(e["tipo"]):
				"gol":
					goles[lado][idx] = int(goles[lado].get(idx, 0)) + 1
				"amarilla":
					amar[lado][idx] = true
				"roja", "doble_amarilla":
					fuera[lado][idx] = true
	for lado in 2:
		var eq: Dictionary = resultado["local"] if lado == 0 else resultado["visitante"]
		var col := _vbox(3)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		alin.add_child(col)
		var cab := _hbox(6)
		cab.add_child(_imagen(eq["logo"], Vector2(22, 22)))
		var nom := _label(str(eq["nombre"]), 13, Color.WHITE)
		nom.clip_text = true
		nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cab.add_child(nom)
		col.add_child(cab)
		for j in eq["plantilla"]:
			var idx: int = j["idx"]
			var fila := _hbox(4)
			var dorsal := _label(str(j["dorsal"]), 11, C_ACENTO, HORIZONTAL_ALIGNMENT_CENTER)
			dorsal.custom_minimum_size = Vector2(18, 0)
			fila.add_child(dorsal)
			var rol := _label(str(j["rol"]), 10, C_SUAVE)
			rol.custom_minimum_size = Vector2(28, 0)
			fila.add_child(rol)
			var n := _label(str(j["nombre"]), 12, Color.WHITE if not fuera[lado].has(idx) else Color(1, 1, 1, 0.35))
			n.clip_text = true
			n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			fila.add_child(n)
			for _g in int(goles[lado].get(idx, 0)):
				fila.add_child(_icono("gol", 12))
			if fuera[lado].has(idx):
				fila.add_child(_icono("roja", 12))
			elif amar[lado].has(idx):
				fila.add_child(_icono("amarilla", 12))
			col.add_child(fila)

func _agregar_narracion(e: Dictionary):
	var feed: VBoxContainer = ui["feed"]
	var tipo := str(e["tipo"])
	var lado: int = e["lado"]
	var importante := bool(e.get("importante", false)) or tipo in ["inicio", "descanso", "final", "inicio_2"]
	var bg := Color(1, 1, 1, 0.035)
	var borde := Color(0, 0, 0, 0)
	if tipo == "gol":
		var c := _color_partido(lado)
		bg = Color(c.r, c.g, c.b, 0.22)
		borde = c.lerp(Color.WHITE, 0.3)
	elif tipo in ["roja", "doble_amarilla"]:
		bg = Color(1.0, 0.3, 0.35, 0.16)
		borde = C_ROJO
	elif tipo == "amarilla":
		bg = Color(1.0, 0.82, 0.25, 0.1)
	elif importante:
		bg = Color(0.25, 0.85, 0.89, 0.08)
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", _estilo(bg, borde, 10, 1, 7))
	var fila := _hbox(8)
	p.add_child(fila)
	var minuto := _label(str(e.get("minuto_texto", "")), 13, C_VERDE if tipo == "gol" else C_ACENTO)
	minuto.custom_minimum_size = Vector2(44, 0)
	minuto.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	fila.add_child(minuto)
	var ic := _icono(tipo, 18)
	ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	fila.add_child(ic)
	var t := _label(str(e["texto"]), 13, Color.WHITE if importante else Color("#D5DEF2"))
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.custom_minimum_size = Vector2(120, 0)
	fila.add_child(t)
	feed.add_child(p)
	feed.move_child(p, 0)
	p.modulate.a = 0.0
	p.create_tween().tween_property(p, "modulate:a", 1.0, 0.25)
	while feed.get_child_count() > MAX_NARRACION:
		var ultimo := feed.get_child(feed.get_child_count() - 1)
		feed.remove_child(ultimo)
		ultimo.queue_free()
	ui["feed_scroll"].scroll_vertical = 0

func _siguiente_minuto(rapido: bool):
	var minutos: Array = resultado["minutos"]
	i_minuto += 1
	if i_minuto >= minutos.size():
		_terminar()
		return
	var m: Dictionary = minutos[i_minuto]
	var anterior: Dictionary = minutos[i_minuto - 1] if i_minuto > 0 else {}
	if not anterior.is_empty() and int(anterior["parte"]) == 1 and int(m["parte"]) == 2:
		campo.cambiar_de_lado()
	ui["reloj"].text = str(m["texto"])
	ui["parte"].text = "1ª PARTE" if int(m["parte"]) == 1 else "2ª PARTE"
	ui["barra_tiempo"].set_meta("progreso", float(m["progreso"]))
	ui["barra_tiempo"].queue_redraw()
	campo.set_minuto(int(m["dueno"]), float(m["zona"]))
	var hubo_cambios := false
	for e in m["eventos"]:
		_agregar_narracion(e)
		if not rapido:
			_animar_evento(e)
		if e.has("jugador"):
			hubo_cambios = true
		if str(e["tipo"]) in ["roja", "doble_amarilla"]:
			campo.expulsar(int(e["lado"]), int(e["jugador"]["idx"]))
	_refrescar_marcador(m["marcador"])
	_refrescar_stats(m["stats"])
	if hubo_cambios and not rapido:
		_refrescar_alineaciones(i_minuto)

func _animar_evento(e: Dictionary):
	var tipo := str(e["tipo"])
	var lado: int = e["lado"]
	var x: float = [1.0, 0.65, 0.35][velocidad]
	match tipo:
		"gol":
			var jug: Dictionary = e["jugador"]
			campo.tiro(lado, "gol")
			campo.destello(_color_partido(lado))
			campo.destacar(lado, int(jug["idx"]), "GOL  " + str(jug["nombre"]))
			var eq: Dictionary = resultado["local"] if lado == 0 else resultado["visitante"]
			var sub := "%s  ·  %s" % [jug["nombre"], eq["nombre"]]
			if bool(e.get("penal", false)):
				sub += "  (penal)"
			_banner("¡GOOOL!", sub, _color_partido(lado).lerp(Color.WHITE, 0.1), 1.2 * x)
			espera = PAUSA_GOL * x
			get_tree().create_timer(PAUSA_GOL * x * 0.9).timeout.connect(func():
				if campo != null and is_instance_valid(campo):
					campo.saque_centro())
		"parada", "fuera", "palo":
			campo.tiro(lado, tipo)
			if bool(e.get("importante", false)) and e.has("jugador"):
				campo.destacar(lado, int(e["jugador"]["idx"]), str(e["jugador"]["nombre"]))
		"penal":
			_banner("¡PENAL!", str(e["jugador"]["nombre"]) + " se prepara...", C_ACENTO, 0.9 * x)
			espera = 1.0 * x
		"penal_fallado":
			campo.tiro(lado, "parada")
			_banner("¡FALLADO!", str(e["jugador"]["nombre"]), Color("#8A96B0"), 0.9 * x)
			espera = 0.9 * x
		"amarilla":
			campo.destacar(lado, int(e["jugador"]["idx"]), "Amarilla  " + str(e["jugador"]["nombre"]))
			_banner("TARJETA AMARILLA", str(e["jugador"]["nombre"]), C_AMARILLO, 0.8 * x)
			espera = PAUSA_TARJETA * x
		"roja", "doble_amarilla":
			campo.destacar(lado, int(e["jugador"]["idx"]), "Expulsado  " + str(e["jugador"]["nombre"]))
			_banner("¡TARJETA ROJA!", str(e["jugador"]["nombre"]) + ("  (doble amarilla)" if tipo == "doble_amarilla" else ""), C_ROJO, 1.1 * x)
			espera = PAUSA_TARJETA * 1.4 * x
		"descanso":
			var g: Array = e["marcador"]
			_banner("DESCANSO", "%s %d - %d %s" % [resultado["local"]["nombre"], g[0], g[1], resultado["visitante"]["nombre"]], C_ACENTO, 1.3 * x)
			espera = PAUSA_DESCANSO * x

func _saltar_al_final():
	if not jugando:
		return
	while jugando:
		_siguiente_minuto(true)

func _terminar():
	jugando = false
	_refrescar_alineaciones(resultado["minutos"].size() - 1)
	ui["parte"].text = "FINAL"
	var g: Array = resultado["goles"]
	_banner("¡FINAL!", "%s %d - %d %s" % [resultado["local"]["nombre"], g[0], g[1], resultado["visitante"]["nombre"]], C_ACENTO, 1.0)
	await get_tree().create_timer(1.2).timeout
	if is_inside_tree():
		_mostrar_final()

func _mostrar_final():
	if modal_final:
		modal_final.queue_free()
	Misiones.registrar("partido_rapido")
	Misiones.registrar("gol_rapido", int(resultado["goles"][0]) + int(resultado["goles"][1]))
	var m := _crear_modal(Vector2(900, 0), 70)
	modal_final = m[0]
	var v := _vbox(10)
	m[1].add_child(v)
	var l: Dictionary = resultado["local"]
	var vi: Dictionary = resultado["visitante"]
	var g: Array = resultado["goles"]

	v.add_child(_label("FINAL DEL PARTIDO  ·  " + SimuladorPartido.ESTADIO.to_upper(), 13, C_ACENTO, HORIZONTAL_ALIGNMENT_CENTER))
	var fila := _hbox(16)
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(fila)
	var n_l := _label(str(l["nombre"]), 20, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, 4)
	n_l.custom_minimum_size = Vector2(240, 0)
	n_l.clip_text = true
	n_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	fila.add_child(n_l)
	fila.add_child(_imagen(l["logo"], Vector2(64, 64)))
	fila.add_child(_label("%d - %d" % [g[0], g[1]], 52, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 6))
	fila.add_child(_imagen(vi["logo"], Vector2(64, 64)))
	var n_v := _label(str(vi["nombre"]), 20, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 4)
	n_v.custom_minimum_size = Vector2(240, 0)
	n_v.clip_text = true
	n_v.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	fila.add_child(n_v)

	var txt_res := "EMPATE"
	var col_res := Color("#C9D3E6")
	if g[0] > g[1]:
		txt_res = "¡VICTORIA DE %s!" % str(l["nombre"]).to_upper()
		col_res = C_VERDE
	elif g[1] > g[0]:
		txt_res = "¡VICTORIA DE %s!" % str(vi["nombre"]).to_upper()
		col_res = C_VERDE
	v.add_child(_label(txt_res, 18, col_res, HORIZONTAL_ALIGNMENT_CENTER, 4))

	var cuerpo := _hbox(14)
	v.add_child(cuerpo)
	for lado in 2:
		var caja := _panel(C_PANEL_2, C_BORDE, 14, 10)
		caja.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		caja.custom_minimum_size = Vector2(0, 210)
		cuerpo.add_child(caja)
		var sc := ScrollContainer.new()
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		caja.add_child(sc)
		var lista := _vbox(4)
		lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sc.add_child(lista)
		var eq: Dictionary = l if lado == 0 else vi
		var cab := _hbox(6)
		cab.add_child(_imagen(eq["logo"], Vector2(22, 22)))
		cab.add_child(_label(str(eq["nombre"]).to_upper(), 13, Color.WHITE))
		lista.add_child(cab)
		var hay := false
		for e in resultado["eventos"]:
			if int(e["lado"]) != lado or not (str(e["tipo"]) in ["gol", "amarilla", "roja", "doble_amarilla"]):
				continue
			hay = true
			var f := _hbox(6)
			f.add_child(_icono(str(e["tipo"]), 15))
			var texto := "%s  %s" % [e.get("minuto_texto", ""), e["jugador"]["nombre"]]
			if str(e["tipo"]) == "gol":
				if bool(e.get("penal", false)):
					texto += "  (penal)"
				elif not (e.get("asistente", {}) as Dictionary).is_empty():
					texto += "   asist. " + str(e["asistente"]["nombre"])
			var lt := _label(texto, 13, Color.WHITE if str(e["tipo"]) == "gol" else C_SUAVE)
			lt.clip_text = true
			lt.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			lt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			f.add_child(lt)
			lista.add_child(f)
		if not hay:
			lista.add_child(_label("Sin goles ni tarjetas", 13, C_SUAVE))
		if lado == 0:
			cuerpo.add_child(_resumen_centro())

	var mvp: Dictionary = resultado["mvp"]
	if not mvp.is_empty():
		var pm := PanelContainer.new()
		pm.add_theme_stylebox_override("panel", _estilo(Color(0.95, 0.72, 0.02, 0.12), C_ORO, 14, 1, 10))
		var fm := _hbox(12)
		fm.alignment = BoxContainer.ALIGNMENT_CENTER
		pm.add_child(fm)
		fm.add_child(_dibujo(Vector2(26, 26), func(c: Control): _estrella(c, c.size / 2.0, 12, 1.0, C_ORO)))
		fm.add_child(_label("JUGADOR DEL PARTIDO", 13, C_ORO))
		var eq_mvp: Dictionary = l if int(mvp["lado"]) == 0 else vi
		fm.add_child(_label("%s  (%s)" % [mvp["jugador"]["nombre"], eq_mvp["nombre"]], 17, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, 3))
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", _estilo(C_ORO, Color(0, 0, 0, 0), 8, 0, 4))
		chip.add_child(_label("%.1f" % float(mvp["nota"]), 15, Color("#1A1200"), HORIZONTAL_ALIGNMENT_CENTER))
		fm.add_child(chip)
		v.add_child(pm)

	if not prediccion.is_empty():
		var mp: Vector2i = prediccion["marcador"]
		v.add_child(_label("Predicción antes del partido:  local %d%%  ·  empate %d%%  ·  visitante %d%%  ·  marcador probable %d-%d" % [
				roundi(float(prediccion["local"]) * 100.0), roundi(float(prediccion["empate"]) * 100.0),
				roundi(float(prediccion["visitante"]) * 100.0), mp.x, mp.y], 12, C_SUAVE, HORIZONTAL_ALIGNMENT_CENTER))

	var botones := _hbox(12)
	botones.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(botones)
	var b1 := _boton("REVANCHA", _revancha, 16, Color("#1E7A34"), C_VERDE, 46)
	b1.custom_minimum_size = Vector2(200, 46)
	botones.add_child(b1)
	var b2 := _boton("CAMBIAR EQUIPOS", _cerrar_final, 16, C_PANEL_2, C_ACENTO, 46)
	b2.custom_minimum_size = Vector2(220, 46)
	botones.add_child(b2)
	var b3 := _boton("MENÚ PRINCIPAL", _regresar, 16, C_PANEL_2, C_BORDE, 46)
	b3.custom_minimum_size = Vector2(200, 46)
	botones.add_child(b3)
	_mostrar_modal(modal_final)

func _resumen_centro() -> Control:
	var caja := _panel(C_PANEL_2, C_BORDE, 14, 10)
	caja.custom_minimum_size = Vector2(300, 0)
	var v := _vbox(5)
	caja.add_child(v)
	var st: Array = resultado["stats"]
	for f in [["posesion", "Posesión"], ["tiros", "Tiros"], ["a_puerta", "A puerta"], ["corners", "Córners"], ["faltas", "Faltas"], ["amarillas", "Amarillas"], ["rojas", "Rojas"]]:
		var fila := _hbox(6)
		var es_pct: bool = f[0] == "posesion"
		var a := _label(("%d%%" % int(st[0][f[0]])) if es_pct else str(st[0][f[0]]), 14, Color.WHITE)
		a.custom_minimum_size = Vector2(46, 0)
		var n := _label(f[1], 12, C_SUAVE, HORIZONTAL_ALIGNMENT_CENTER)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var b := _label(("%d%%" % int(st[1][f[0]])) if es_pct else str(st[1][f[0]]), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
		b.custom_minimum_size = Vector2(46, 0)
		fila.add_child(a)
		fila.add_child(n)
		fila.add_child(b)
		v.add_child(fila)
	return caja

func _revancha():
	modal_final.visible = false
	var en_vivo := pantalla_partido != null and is_instance_valid(pantalla_partido)
	_empezar_partido(en_vivo)

func _cerrar_final():
	modal_final.visible = false
	_salir_del_partido()

func _crear_aviso():
	lbl_aviso = _label("", 19, Color("#FFB84D"), HORIZONTAL_ALIGNMENT_CENTER, 6)
	lbl_aviso.z_index = 300
	lbl_aviso.modulate.a = 0.0
	add_child(lbl_aviso)
	lbl_aviso.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	lbl_aviso.grow_horizontal = Control.GROW_DIRECTION_BOTH
	lbl_aviso.offset_bottom = -104
	lbl_aviso.offset_top = -136

func _aviso(texto: String):
	lbl_aviso.text = texto
	lbl_aviso.modulate.a = 1.0
	if tween_aviso:
		tween_aviso.kill()
	tween_aviso = create_tween()
	tween_aviso.tween_interval(1.6)
	tween_aviso.tween_property(lbl_aviso, "modulate:a", 0.0, 0.4)
