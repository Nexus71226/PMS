extends Control

const MODOS := [
	{"id": "rueda", "titulo": "RUEDA POR EL MUNDO", "desc": "Recorre 8 países ganando partidos contra sus mejores clubes.", "color": Color("#3B82F6"),
		"img": "res://recursos/imagenes/eventos/rueda_mundo.png", "escena": "res://escenas/eventos/rueda_mundo.tscn"},
	{"id": "arcade", "titulo": "ARCADE", "desc": "Minijuegos retro: tanda de penaltis y más retos.", "color": Color("#3FD8E2"),
		"img": "res://recursos/imagenes/eventos/arcade_pixel.png", "escena": "res://escenas/eventos/arcade.tscn", "pixel": true},
	{"id": "ruleta", "titulo": "RULETA FLASHBACK", "desc": "Gira gratis cada día: tokens, gemas, sobres 80+ y el pase premium.", "color": Color("#A855F7"),
		"img": "res://recursos/tienda/sobres/sobre_flashback.png", "escena": "res://escenas/eventos/ruleta.tscn"},
]

var _tarjetas: Array = []
var _t := 0.0

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	EstiloEventos.fondo(self)
	var v := EstiloEventos.raiz(self, "EVENTOS", "RUEDA POR EL MUNDO  ·  ARCADE  ·  RULETA FLASHBACK", _volver)
	EstiloEventos.monedero(v)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 18)
	fila.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(fila)
	for m in MODOS:
		var t := _tarjeta(m)
		fila.add_child(t)
		_tarjetas.append(t)
	var pase := _franja_pase()
	v.add_child(pase)
	_tarjetas.append(pase)
	await get_tree().process_frame
	EstiloEventos.entrada(_tarjetas)

func _process(delta: float):
	_t += delta
	if not Config.animaciones:
		return
	for i in _tarjetas.size():
		if not _tarjetas[i].has_meta("imagen"):
			continue
		var img: Control = _tarjetas[i].get_meta("imagen")
		img.pivot_offset = img.size / 2.0
		var k := 1.0 + 0.025 * sin(_t * 1.8 + i * 1.4)
		img.scale = Vector2(k, k)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_volver()

func _volver():
	Partida.volver_al_origen()

func _estado(id: String) -> String:
	match id:
		"rueda":
			var parada := int(EventosDatos.leer("rueda_parada", 0))
			return "VUELTA %d  ·  PARADA %d/8" % [int(EventosDatos.leer("rueda_vuelta", 1)), mini(parada + 1, 8)]
		"arcade":
			return "HI-SCORE %d/5" % int(EventosDatos.leer("arcade_record", 0))
		_:
			return "¡GIRO GRATIS DISPONIBLE!" if EventosDatos.ruleta_gratis() else "GIRO GRATIS MAÑANA"

func _tarjeta(m: Dictionary) -> Button:
	if m.get("pixel", false):
		return _tarjeta_pixel(m)
	var color: Color = m["color"]
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_contents = true
	var st := EstiloEventos.estilo(Color(0.05, 0.03, 0.14, 0.92), Color(color, 0.7), 22, 2, 0)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", EstiloEventos.estilo(Color(0.08, 0.05, 0.2, 0.95), color, 22, 3, 0))
	b.add_theme_stylebox_override("pressed", EstiloEventos.estilo(Color(0.03, 0.02, 0.1, 0.95), Color.WHITE, 22, 3, 0))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(func(): Transicion.ir(m["escena"]))
	var brillo := Control.new()
	brillo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brillo.draw.connect(func():
		var s := brillo.size
		brillo.draw_colored_polygon(PackedVector2Array([Vector2(s.x * 0.3, 0), Vector2(s.x, 0), Vector2(s.x, s.y * 0.6), Vector2(0, s.y * 0.6), Vector2(0, s.y * 0.15)]), Color(color, 0.22))
		brillo.draw_colored_polygon(PackedVector2Array([Vector2(s.x * 0.6, 0), Vector2(s.x, 0), Vector2(s.x, s.y * 0.28)]), Color(color, 0.4)))
	brillo.resized.connect(brillo.queue_redraw)
	b.add_child(brillo)
	brillo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 18)
	var img := EstiloEventos.imagen(str(m["img"]))
	img.size_flags_vertical = Control.SIZE_EXPAND_FILL
	img.custom_minimum_size = Vector2(0, 140)
	v.add_child(img)
	b.set_meta("imagen", img)
	v.add_child(EstiloEventos.label(str(m["titulo"]), 23, Color.WHITE, true))
	var d := EstiloEventos.label(str(m["desc"]), 13, EstiloEventos.C_LILA)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(0, 36)
	v.add_child(d)
	var estado := PanelContainer.new()
	estado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	estado.add_theme_stylebox_override("panel", EstiloEventos.estilo(Color(color, 0.85), color.lightened(0.3), 14, 1, 8))
	estado.add_child(EstiloEventos.label(_estado(str(m["id"])), 14, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(estado)
	b.resized.connect(func(): b.pivot_offset = b.size / 2.0)
	return b

func _tarjeta_pixel(m: Dictionary) -> Button:
	var color: Color = m["color"]
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_contents = true
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.add_theme_stylebox_override("normal", EstiloArcade.caja(EstiloArcade.C_FONDO, color, 4, 0))
	b.add_theme_stylebox_override("hover", EstiloArcade.caja(EstiloArcade.C_PANEL, color.lightened(0.3), 4, 0))
	b.add_theme_stylebox_override("pressed", EstiloArcade.caja(EstiloArcade.C_FONDO, Color.WHITE, 4, 0))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(func(): Transicion.ir(m["escena"]))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 16)
	var img := TextureRect.new()
	img.texture = load(str(m["img"]))
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	img.size_flags_vertical = Control.SIZE_EXPAND_FILL
	img.custom_minimum_size = Vector2(0, 140)
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(img)
	var titulo := EstiloArcade.label(str(m["titulo"]), 2, EstiloArcade.C_AMARILLO)
	titulo.add_theme_color_override("font_shadow_color", EstiloArcade.C_ROSA)
	v.add_child(titulo)
	var d := EstiloArcade.label(str(m["desc"]), 1, EstiloArcade.C_LILA)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(0, 36)
	v.add_child(d)
	var estado := PanelContainer.new()
	estado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	estado.add_theme_stylebox_override("panel", EstiloArcade.caja(Color(color, 0.25), color, 4, 8))
	estado.add_child(EstiloArcade.label(_estado(str(m["id"])), 1, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(estado)
	b.resized.connect(func(): b.pivot_offset = b.size / 2.0)
	EstiloArcade.capa_crt(b)
	return b

func _franja_pase() -> Button:
	var color := Color("#3FD8E2")
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 74)
	b.add_theme_stylebox_override("normal", EstiloEventos.estilo(Color(0.05, 0.03, 0.14, 0.92), Color(EstiloEventos.C_MORADO, 0.8), 20, 2, 0))
	b.add_theme_stylebox_override("hover", EstiloEventos.estilo(Color(0.08, 0.05, 0.2, 0.95), color, 20, 3, 0))
	b.add_theme_stylebox_override("pressed", EstiloEventos.estilo(Color(0.03, 0.02, 0.1, 0.95), Color.WHITE, 20, 3, 0))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(func(): Transicion.ir("res://escenas/eventos/pase.tscn"))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 16
	h.offset_right = -18
	h.offset_top = 8
	h.offset_bottom = -8
	h.add_child(EstiloEventos.imagen(str(Premios.TIPOS["premium"]["img"]), Vector2(56, 56)))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 6)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(info)
	var fila := HBoxContainer.new()
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_theme_constant_override("separation", 12)
	fila.add_child(EstiloEventos.label(PaseEvento.NOMBRE, 19, Color.WHITE, true))
	fila.add_child(EstiloEventos.label("NIVEL %d/%d" % [PaseEvento.nivel(), PaseEvento.NIVELES], 15, EstiloEventos.C_ORO, true))
	if PaseEvento.premium():
		fila.add_child(EstiloEventos.label("✓ PREMIUM", 13, color, true))
	info.add_child(fila)
	info.add_child(EstiloEventos.barra(PaseEvento.progreso(), EstiloEventos.C_MORADO.lightened(0.2), 10.0))
	var pend := PaseEvento.pendientes()
	if pend > 0:
		var chip := PanelContainer.new()
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		chip.add_theme_stylebox_override("panel", EstiloEventos.estilo(EstiloEventos.C_D, Color.WHITE, 14, 2, 8))
		chip.add_child(EstiloEventos.label("%d POR RECLAMAR" % pend, 13, Color.WHITE, true))
		h.add_child(chip)
	h.add_child(EstiloEventos.label("VER PASE  ›", 17, color, true))
	b.resized.connect(func(): b.pivot_offset = b.size / 2.0)
	return b
