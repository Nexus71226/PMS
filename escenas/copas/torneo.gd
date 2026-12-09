extends Control

const BASE := Vector2(1671, 941)
const QF := [
	Rect2(66, 271, 228, 69), Rect2(66, 378, 228, 71), Rect2(66, 486, 228, 69), Rect2(66, 591, 228, 69),
	Rect2(1378, 271, 228, 69), Rect2(1378, 378, 228, 71), Rect2(1378, 486, 228, 69), Rect2(1378, 591, 228, 69),
]
const SF := [Rect2(370, 336, 188, 63), Rect2(370, 543, 188, 62), Rect2(1113, 336, 188, 63), Rect2(1113, 543, 188, 62)]
const FINAL := Rect2(704, 437, 261, 64)
const B_JUGAR := Rect2(140, 790, 500, 90)
const B_RECOMPENSAS := Rect2(650, 790, 470, 90)
const B_AJUSTES := Rect2(1135, 790, 410, 90)
const C_ORO := Color("#F2CC6B")
const NOMBRES_RONDA := ["CUARTOS DE FINAL", "SEMIFINALES", "FINAL"]

var _lienzo: Control
var _capa_cuadro: Control
var _lineas: Control
var _trofeo: TextureRect
var _lbl_titulo: Label
var _lbl_sub: Label
var _lbl_info: Label
var _modal: Control
var _ocupado := false
var _t := 0.0

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	EstiloCopas.fondo(self, "torneo_fondo.jpg")
	_lienzo = EstiloCopas.lienzo(self, BASE)
	var base := EstiloCopas.imagen("torneo_fondo.jpg", Rect2(Vector2.ZERO, BASE))
	base.stretch_mode = TextureRect.STRETCH_SCALE
	_lienzo.add_child(base)
	_trofeo = EstiloCopas.imagen("trofeo_cuadro_oro.png", Rect2(680, 240, 310, 400))
	_trofeo.stretch_mode = TextureRect.STRETCH_SCALE
	_trofeo.modulate.a = 0.0
	_lienzo.add_child(_trofeo)
	_lbl_titulo = EstiloCopas.label("", 50, Color.WHITE, EstiloCopas.fuente_titulo())
	_lbl_titulo.position = Vector2(206, 60)
	_lbl_titulo.size = Vector2(540, 92)
	_lbl_titulo.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	_lbl_titulo.add_theme_constant_override("shadow_offset_y", 3)
	_lienzo.add_child(_lbl_titulo)
	_lbl_sub = EstiloCopas.label("", 19, Color("#3A2350"), null, HORIZONTAL_ALIGNMENT_RIGHT)
	_lbl_sub.position = Vector2(840, 64)
	_lbl_sub.size = Vector2(770, 38)
	_lienzo.add_child(_lbl_sub)
	var volver := EstiloEventos.boton("‹  VOLVER", EstiloCopas.C_MORADO, _volver, 18)
	volver.set_meta("sonido", "atras")
	volver.position = Vector2(1446, 128)
	volver.size = Vector2(164, 50)
	_lienzo.add_child(volver)
	_lineas = Control.new()
	_lineas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lineas.size = BASE
	_lineas.draw.connect(_dibujar_lineas)
	_lienzo.add_child(_lineas)
	_capa_cuadro = Control.new()
	_capa_cuadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa_cuadro.size = BASE
	_lienzo.add_child(_capa_cuadro)
	_lbl_info = EstiloCopas.label("", 22, Color("#24132F"), EstiloCopas.fuente_negrita(), HORIZONTAL_ALIGNMENT_CENTER)
	_lbl_info.position = Vector2(140, 712)
	_lbl_info.size = Vector2(1400, 56)
	_lienzo.add_child(_lbl_info)
	_lienzo.add_child(_boton_zona(B_JUGAR, _jugar, -0.28))
	_lienzo.add_child(_boton_zona(B_RECOMPENSAS, _recompensas, -0.28))
	_lienzo.add_child(_boton_zona(B_AJUSTES, _ajustes, -0.28))
	_pintar(true)

func _process(delta: float):
	_t += delta
	if Config.animaciones and is_instance_valid(_lineas):
		_lineas.queue_redraw()

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if is_instance_valid(_modal):
			_cerrar_modal()
		elif not _ocupado:
			_volver()

func _volver():
	Transicion.ir("res://escenas/copas/copas.tscn" if Copas.actual in ["champions", "mundial"] else "res://escenas/copas/otros_torneos.tscn")

func _boton_zona(rect: Rect2, accion: Callable, inclinacion: float) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.position = rect.position
	b.size = rect.size
	b.pivot_offset = rect.size / 2.0
	var vacio := StyleBoxEmpty.new()
	var luz := StyleBoxFlat.new()
	luz.bg_color = Color(1, 1, 1, 0.12)
	luz.skew = Vector2(inclinacion, 0)
	luz.set_corner_radius_all(6)
	var pulsado := luz.duplicate()
	pulsado.bg_color = Color(0, 0, 0, 0.22)
	b.add_theme_stylebox_override("normal", vacio)
	b.add_theme_stylebox_override("focus", vacio)
	b.add_theme_stylebox_override("hover", luz)
	b.add_theme_stylebox_override("pressed", pulsado)
	b.pressed.connect(accion)
	return b

func _titulo() -> String:
	var e := Copas.estado(Copas.actual)
	return str(e.get("nombre", Copas.info(Copas.actual)["nombre"]))

func _pintar(animar := false):
	var e := Copas.estado(Copas.actual)
	var titulo := _titulo()
	_lbl_titulo.text = titulo
	var tam := 50
	while tam > 26 and EstiloCopas.fuente_titulo().get_string_size(titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > 520:
		tam -= 2
	_lbl_titulo.add_theme_font_size_override("font_size", tam)
	var n := Copas.titulos(Copas.actual)
	_lbl_sub.text = "%s  ·  DIFICULTAD %s  ·  %d TÍTULO%s" % [str(Copas.info(Copas.actual)["desc"]).to_upper(), Copas.DIFICULTADES[Copas.dificultad(Copas.actual)][0], n, "" if n == 1 else "S"]
	for h in _capa_cuadro.get_children():
		h.queue_free()
	var nodos: Array = []
	if e.is_empty():
		_lbl_info.text = "PULSA JUGAR PARA " + ("CREAR TU TORNEO" if Copas.actual == "personalizado" else "ELEGIR TU EQUIPO Y SORTEAR EL CUADRO")
		_trofeo.modulate.a = 0.0
		_lineas.queue_redraw()
		return
	var equipos: Array = e["equipos"]
	var ganadores: Array = e["ganadores"]
	var marcadores: Array = e["marcadores"]
	var mio := str(e["mio"])
	for i in equipos.size():
		var gana := ganadores.size() > 0 and (ganadores[0] as Array).has(equipos[i])
		var marca := _marca(marcadores, 0, i)
		nodos.append(_casilla(QF[i], str(equipos[i]), i >= 4, mio, ganadores.size() > 0 and not gana, marca))
	if ganadores.size() > 0:
		for i in (ganadores[0] as Array).size():
			var id := str(ganadores[0][i])
			var fuera := ganadores.size() > 1 and not (ganadores[1] as Array).has(id)
			nodos.append(_casilla(SF[i], id, i >= 2, mio, fuera, _marca(marcadores, 1, i)))
	_casilla_final(e)
	match str(e["estado"]):
		"jugando":
			var rv := Copas.rival(Copas.actual)
			_lbl_info.text = "%s  ·  %s  VS  %s" % [NOMBRES_RONDA[int(e["ronda"])], Copas.nombre(mio).to_upper(), Copas.nombre(rv).to_upper()]
		"campeon":
			_lbl_info.text = "¡%s ES CAMPEÓN!  ·  PULSA JUGAR PARA UN NUEVO TORNEO" % Copas.nombre(mio).to_upper()
		_:
			_lbl_info.text = "ELIMINADO  ·  CAMPEÓN: %s  ·  PULSA JUGAR PARA REINTENTARLO" % Copas.nombre(str(e.get("campeon", ""))).to_upper()
	var hay_campeon := str(e.get("campeon", "")) != ""
	if hay_campeon and _trofeo.modulate.a < 1.0:
		_trofeo.create_tween().tween_property(_trofeo, "modulate:a", 1.0, 0.8 if Config.animaciones else 0.01)
	elif not hay_campeon:
		_trofeo.modulate.a = 0.0
	_lineas.queue_redraw()
	if animar and Config.animaciones:
		for k in nodos.size():
			var c: Control = nodos[k]
			c.modulate.a = 0.0
			c.create_tween().tween_property(c, "modulate:a", 1.0, 0.25).set_delay(0.04 * k)

func _marca(marcadores: Array, ronda: int, i: int) -> String:
	if ronda >= marcadores.size():
		return ""
	var m: Array = marcadores[ronda]
	var k := i / 2
	if k >= m.size():
		return ""
	var datos = m[k]
	if not (datos is Array):
		return ""
	var propio := int(datos[0]) if i % 2 == 0 else int(datos[1])
	var pen := ""
	if (datos as Array).size() >= 4:
		pen = " (%d)" % (int(datos[2]) if i % 2 == 0 else int(datos[3]))
	return str(propio) + pen

func _casilla(rect: Rect2, id: String, derecha: bool, mio: String, eliminado: bool, marca: String) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = rect.position
	c.size = rect.size
	_capa_cuadro.add_child(c)
	if id == mio:
		var marco := Panel.new()
		marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var st := StyleBoxFlat.new()
		st.bg_color = Color(C_ORO, 0.1)
		st.border_color = C_ORO
		st.set_border_width_all(3)
		st.set_corner_radius_all(8)
		st.draw_center = true
		marco.add_theme_stylebox_override("panel", st)
		c.add_child(marco)
		marco.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 8)
	h.alignment = BoxContainer.ALIGNMENT_END if derecha else BoxContainer.ALIGNMENT_BEGIN
	c.add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var lateral := 30.0 if rect.size.x > 200 else 12.0
	h.offset_left = 12.0 if derecha else lateral
	h.offset_right = -lateral if derecha else -12.0
	var icono := TextureRect.new()
	icono.texture = Copas.logo(id)
	icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono.custom_minimum_size = Vector2(40, rect.size.y - 18)
	icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nombre := EstiloCopas.label(Copas.nombre(id), 17 if rect.size.x > 200 else 15, C_ORO if id == mio else Color.WHITE)
	nombre.clip_text = true
	nombre.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nombre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if derecha else HORIZONTAL_ALIGNMENT_LEFT
	var goles := EstiloCopas.label(marca, 18, C_ORO if not eliminado else Color(1, 1, 1, 0.7), null, HORIZONTAL_ALIGNMENT_CENTER)
	goles.custom_minimum_size = Vector2(34 if marca.length() < 3 else 56, 0)
	goles.visible = marca != ""
	if derecha:
		h.add_child(goles)
		h.add_child(nombre)
		h.add_child(icono)
	else:
		h.add_child(icono)
		h.add_child(nombre)
		h.add_child(goles)
	if eliminado:
		icono.modulate = Color(1, 1, 1, 0.4)
		nombre.modulate = Color(1, 1, 1, 0.4)
	return c

func _casilla_final(e: Dictionary):
	var ganadores: Array = e["ganadores"]
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = FINAL.position
	c.size = FINAL.size
	_capa_cuadro.add_child(c)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	c.add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var campeon := str(e.get("campeon", ""))
	if campeon != "":
		h.add_child(_icono(campeon, 44))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(EstiloCopas.label("CAMPEÓN", 13, C_ORO))
		var n := EstiloCopas.label(Copas.nombre(campeon), 18, Color.WHITE)
		n.clip_text = true
		n.custom_minimum_size = Vector2(170, 0)
		v.add_child(n)
		h.add_child(v)
	elif ganadores.size() >= 2:
		var f: Array = ganadores[1]
		h.add_child(_icono(str(f[0]), 40))
		h.add_child(EstiloCopas.label("FINAL", 20, C_ORO, EstiloCopas.fuente_titulo()))
		h.add_child(_icono(str(f[1]), 40))
	else:
		h.add_child(EstiloCopas.label("FINAL", 24, Color(1, 1, 1, 0.75), EstiloCopas.fuente_titulo()))

func _icono(id: String, tam: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = Copas.logo(id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(tam, tam)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

func _dibujar_lineas():
	var e := Copas.estado(Copas.actual)
	if e.is_empty():
		return
	var ganadores: Array = e["ganadores"]
	var equipos: Array = e["equipos"]
	var mio := str(e["mio"])
	var pulso := 0.75 + 0.25 * sin(_t * 4.0)
	if ganadores.size() > 0:
		for i in equipos.size():
			if (ganadores[0] as Array).has(equipos[i]):
				var a: Rect2 = QF[i]
				var b: Rect2 = SF[i / 2]
				_camino(a, b, i >= 4, equipos[i] == mio, pulso)
	if ganadores.size() > 1:
		var sf: Array = ganadores[0]
		for i in sf.size():
			if (ganadores[1] as Array).has(sf[i]):
				_camino(SF[i], FINAL, i >= 2, sf[i] == mio, pulso)

func _camino(a: Rect2, b: Rect2, derecha: bool, propio: bool, pulso: float):
	var col := Color(C_ORO, pulso) if propio else Color(C_ORO, 0.85)
	var y0 := a.get_center().y
	var y1 := b.get_center().y
	var x0 := a.position.x if derecha else a.end.x
	var x1 := b.end.x if derecha else b.position.x
	var xm := (x0 + x1) / 2.0
	var pts := PackedVector2Array([Vector2(x0, y0), Vector2(xm, y0), Vector2(xm, y1), Vector2(x1, y1)])
	_lineas.draw_polyline(pts, col, 6.0 if propio else 4.0, true)

func _abrir_modal(ancho: float, titulo: String) -> VBoxContainer:
	if is_instance_valid(_modal):
		_modal.queue_free()
	_modal = Control.new()
	_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_modal)
	_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var velo := ColorRect.new()
	velo.color = Color(0.04, 0.01, 0.08, 0.8)
	_modal.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var lienzo := EstiloCopas.lienzo(_modal, BASE)
	var centro := CenterContainer.new()
	centro.size = BASE
	lienzo.add_child(centro)
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(ancho, 0)
	var st := EstiloEventos.estilo(Color(0.09, 0.05, 0.13, 0.98), EstiloCopas.C_MORADO, 18, 3, 28)
	st.shadow_color = Color(EstiloCopas.C_MORADO, 0.4)
	st.shadow_size = 24
	p.add_theme_stylebox_override("panel", st)
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	if titulo != "":
		var cab := HBoxContainer.new()
		var t := EstiloCopas.label(titulo, 34, Color.WHITE, EstiloCopas.fuente_titulo())
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cab.add_child(t)
		var x := EstiloEventos.boton("✕", EstiloCopas.C_MORADO, _cerrar_modal, 18)
		x.custom_minimum_size = Vector2(52, 52)
		x.set_meta("sonido", "atras")
		cab.add_child(x)
		v.add_child(cab)
	if Config.animaciones:
		p.modulate.a = 0.0
		p.scale = Vector2(0.92, 0.92)
		p.resized.connect(func(): p.pivot_offset = p.size / 2.0)
		var tw := p.create_tween().set_parallel(true)
		tw.tween_property(p, "modulate:a", 1.0, 0.2)
		tw.tween_property(p, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return v

func _cerrar_modal():
	if is_instance_valid(_modal):
		_modal.queue_free()
	_modal = null

func _jugar():
	if _ocupado or is_instance_valid(_modal):
		return
	var e := Copas.estado(Copas.actual)
	if e.is_empty() or str(e["estado"]) != "jugando":
		if Copas.actual == "personalizado":
			_crear_personalizado()
		else:
			_elegir_equipo()
		return
	_ocupado = true
	var partido := Copas.simular_mi_partido(Copas.actual)
	var ronda := int(e["ronda"])
	var res := Copas.registrar_resultado(Copas.actual, partido)
	Musica.amortiguar(true)
	await _mostrar_partido(partido, ronda, res)
	Musica.amortiguar(false)
	_pintar()
	_ocupado = false

func _mostrar_partido(p: Dictionary, ronda: int, res: Dictionary):
	var v := _abrir_modal(760, "")
	var cab := EstiloCopas.label("%s  ·  %s" % [_titulo(), NOMBRES_RONDA[ronda]], 18, C_ORO, null, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(cab)
	var reloj := EstiloCopas.label("0'", 22, Color.WHITE, EstiloCopas.fuente_titulo(), HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(reloj)
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 22)
	v.add_child(fila)
	for k in 3:
		if k == 1:
			var marcador := EstiloCopas.label("0 - 0", 70, Color.WHITE, EstiloCopas.fuente_titulo(), HORIZONTAL_ALIGNMENT_CENTER)
			marcador.custom_minimum_size = Vector2(230, 0)
			marcador.name = "Marcador"
			fila.add_child(marcador)
			continue
		var id := str(p["a"] if k == 0 else p["b"])
		var col := VBoxContainer.new()
		col.custom_minimum_size = Vector2(200, 0)
		col.add_theme_constant_override("separation", 6)
		col.add_child(_icono(id, 110))
		var n := EstiloCopas.label(Copas.nombre(id), 20, C_ORO if k == 0 else Color.WHITE, null, HORIZONTAL_ALIGNMENT_CENTER)
		n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(n)
		col.add_child(EstiloCopas.label("MEDIA %d" % Copas.media(id), 14, Color(1, 1, 1, 0.55), null, HORIZONTAL_ALIGNMENT_CENTER))
		fila.add_child(col)
	var marcador_l: Label = fila.get_node("Marcador")
	var resultado := EstiloCopas.label("", 34, Color.WHITE, EstiloCopas.fuente_titulo(), HORIZONTAL_ALIGNMENT_CENTER)
	resultado.modulate.a = 0.0
	v.add_child(resultado)
	var premios := HBoxContainer.new()
	premios.alignment = BoxContainer.ALIGNMENT_CENTER
	premios.add_theme_constant_override("separation", 16)
	premios.modulate.a = 0.0
	v.add_child(premios)
	var cont := EstiloEventos.boton("CONTINUAR", EstiloEventos.C_V, Callable(), 20)
	cont.custom_minimum_size = Vector2(0, 58)
	cont.disabled = true
	v.add_child(cont)
	var mins: Array = p.get("minutos", [[], []])
	var dur := 3.0 if Config.animaciones else 0.2
	var t := 0.0
	var ga := 0
	var gb := 0
	while t < dur:
		await get_tree().process_frame
		if not is_instance_valid(reloj):
			return
		t += get_process_delta_time()
		var m := int(90.0 * t / dur)
		reloj.text = "%d'" % m
		var na := (mins[0] as Array).filter(func(x): return int(x) <= m).size()
		var nb := (mins[1] as Array).filter(func(x): return int(x) <= m).size()
		if na != ga or nb != gb:
			ga = na
			gb = nb
			marcador_l.text = "%d - %d" % [ga, gb]
			marcador_l.pivot_offset = marcador_l.size / 2.0
			marcador_l.scale = Vector2(1.3, 1.3)
			marcador_l.create_tween().tween_property(marcador_l, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
			Sonidos.tocar("gol", true, -4.0)
	marcador_l.text = "%d - %d" % [int(p["ga"]), int(p["gb"])]
	var pen: Array = p.get("pen", [])
	reloj.text = "FINAL" + ("  ·  PENALTIS %d - %d" % [int(pen[0]), int(pen[1])] if not pen.is_empty() else "")
	var gano := bool(res.get("gano", false))
	if str(res.get("estado", "")) == "campeon":
		resultado.text = "¡CAMPEONES!"
		resultado.add_theme_color_override("font_color", C_ORO)
		Sonidos.tocar("victoria")
		Config.vibrar(150)
		_confeti()
	elif gano:
		resultado.text = "¡CLASIFICADOS A %s!" % NOMBRES_RONDA[ronda + 1]
		resultado.add_theme_color_override("font_color", EstiloEventos.C_V)
		Sonidos.tocar("victoria")
	else:
		resultado.text = "ELIMINADOS"
		resultado.add_theme_color_override("font_color", EstiloEventos.C_D)
		Sonidos.tocar("silbato")
	for pr in res.get("premios", []):
		var caja := VBoxContainer.new()
		caja.add_theme_constant_override("separation", 2)
		caja.add_child(EstiloEventos.imagen(str(pr["img"]), Vector2(0, 64)))
		caja.add_child(EstiloCopas.label(str(pr["texto"]), 14, Color.WHITE, null, HORIZONTAL_ALIGNMENT_CENTER))
		premios.add_child(caja)
	var tw := resultado.create_tween()
	tw.tween_property(resultado, "modulate:a", 1.0, 0.3)
	tw.tween_property(premios, "modulate:a", 1.0, 0.3)
	tw.tween_callback(func():
		if is_instance_valid(cont):
			cont.disabled = false)
	await cont.pressed
	_cerrar_modal()

func _confeti():
	if not Config.efectos_medios():
		return
	var c := CPUParticles2D.new()
	c.one_shot = true
	c.amount = 160
	c.lifetime = 2.2
	c.explosiveness = 0.85
	c.direction = Vector2(0, -1)
	c.spread = 80.0
	c.initial_velocity_min = 300.0
	c.initial_velocity_max = 620.0
	c.gravity = Vector2(0, 650)
	c.scale_amount_min = 5.0
	c.scale_amount_max = 10.0
	var g := Gradient.new()
	g.colors = PackedColorArray([C_ORO, Color.WHITE, EstiloCopas.C_MORADO, Color("#F2B705")])
	c.color_initial_ramp = g
	c.position = Vector2(size.x / 2.0, size.y * 0.7)
	add_child(c)
	c.emitting = true
	get_tree().create_timer(3.0).timeout.connect(c.queue_free)

func _rejilla_equipos(ids: Array, columnas: int, al_pulsar: Callable, marcados: Dictionary = {}) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size = Vector2(0, 470)
	var g := GridContainer.new()
	g.columns = columnas
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(g)
	for id in ids:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 132)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = not marcados.is_empty()
		_estilo_opcion(b, bool(marcados.get(id, false)))
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 2)
		b.add_child(v)
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
		v.add_child(_icono(str(id), 62))
		var n := EstiloCopas.label(Copas.nombre(str(id)), 14, Color.WHITE, null, HORIZONTAL_ALIGNMENT_CENTER)
		n.clip_text = true
		n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		v.add_child(n)
		v.add_child(EstiloCopas.label("MEDIA %d" % Copas.media(str(id)), 11, C_ORO, null, HORIZONTAL_ALIGNMENT_CENTER))
		b.pressed.connect(al_pulsar.bind(str(id), b))
		g.add_child(b)
	return sc

func _estilo_opcion(b: Button, marcado: bool):
	var normal := EstiloEventos.estilo(Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.14), 12, 2, 6)
	var activo := EstiloEventos.estilo(Color(EstiloCopas.C_MORADO, 0.45), C_ORO, 12, 3, 6)
	b.add_theme_stylebox_override("normal", activo if marcado else normal)
	b.add_theme_stylebox_override("hover", EstiloEventos.estilo(Color(1, 1, 1, 0.1), EstiloCopas.C_MORADO.lightened(0.3), 12, 2, 6))
	b.add_theme_stylebox_override("pressed", activo)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _elegir_equipo():
	var selecciones := str(Copas.info(Copas.actual)["tipo"]) == "selecciones"
	var v := _abrir_modal(1240, "ELIGE TU SELECCIÓN" if selecciones else "ELIGE TU EQUIPO")
	v.add_child(EstiloCopas.label("Se sorteará un cuadro de %d equipos: cuartos, semifinales y final. Dificultad: %s." % [Copas.TAM, Copas.DIFICULTADES[Copas.dificultad(Copas.actual)][0]], 15, Color(1, 1, 1, 0.65)))
	v.add_child(_rejilla_equipos(Copas.candidatos(Copas.actual), 6, func(id: String, _b: Button):
		_cerrar_modal()
		Copas.empezar(Copas.actual, id)
		Sonidos.tocar("aparecer")
		_pintar(true)))

func _crear_personalizado():
	var elegidos: Array = []
	var v := _abrir_modal(1280, "CREA TU TORNEO")
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 12)
	v.add_child(fila)
	var nombre := LineEdit.new()
	nombre.text = "Mi Torneo"
	nombre.max_length = 22
	nombre.custom_minimum_size = Vector2(340, 48)
	nombre.add_theme_font_size_override("font_size", 18)
	nombre.add_theme_stylebox_override("normal", EstiloEventos.estilo(Color(1, 1, 1, 0.06), Color(1, 1, 1, 0.2), 10, 2, 10))
	nombre.add_theme_stylebox_override("focus", EstiloEventos.estilo(Color(1, 1, 1, 0.1), C_ORO, 10, 2, 10))
	fila.add_child(EstiloCopas.label("NOMBRE", 15, C_ORO))
	fila.add_child(nombre)
	var contador := EstiloCopas.label("0 / %d EQUIPOS" % Copas.TAM, 18, Color.WHITE, null, HORIZONTAL_ALIGNMENT_RIGHT)
	contador.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(contador)
	var pestanas := HBoxContainer.new()
	pestanas.add_theme_constant_override("separation", 10)
	v.add_child(pestanas)
	var zona := VBoxContainer.new()
	v.add_child(zona)
	var siguiente := EstiloEventos.boton("SIGUIENTE  ›", EstiloEventos.C_V, Callable(), 19)
	siguiente.custom_minimum_size = Vector2(0, 56)
	siguiente.disabled = true
	var marcar := func(id: String, b: Button):
		if elegidos.has(id):
			elegidos.erase(id)
		elif elegidos.size() < Copas.TAM:
			elegidos.append(id)
		else:
			Config.aviso("Ya tienes %d equipos: quita uno para cambiarlo" % Copas.TAM)
		_estilo_opcion(b, elegidos.has(id))
		b.button_pressed = elegidos.has(id)
		contador.text = "%d / %d EQUIPOS" % [elegidos.size(), Copas.TAM]
		siguiente.disabled = elegidos.size() != Copas.TAM
	var clubes: Array = []
	if Partida.cartas_propias().size() >= 11:
		clubes.append(SimuladorPartido.MI_CLUB)
	for e in Equipos.LISTA:
		clubes.append(str(e["id"]))
	var naciones: Array = []
	for c in Copas.SELECCIONES:
		naciones.append(Copas.PREFIJO_SELECCION + c)
	var mostrar := func(lista: Array):
		for h in zona.get_children():
			h.queue_free()
		var marcados := {}
		for id in lista:
			marcados[id] = elegidos.has(id)
		marcados["_"] = false
		zona.add_child(_rejilla_equipos(lista, 7, marcar, marcados))
	for par in [["CLUBES", clubes], ["SELECCIONES", naciones]]:
		var b := EstiloEventos.boton(par[0], EstiloCopas.C_MORADO, mostrar.bind(par[1]), 15)
		b.custom_minimum_size = Vector2(180, 44)
		pestanas.add_child(b)
	mostrar.call(clubes)
	v.add_child(siguiente)
	siguiente.pressed.connect(func():
		var titulo := nombre.text.strip_edges()
		_elegir_propio(elegidos.duplicate(), titulo if titulo != "" else "Mi Torneo"))

func _elegir_propio(elegidos: Array, titulo: String):
	var v := _abrir_modal(1240, "¿CON QUIÉN JUEGAS?")
	v.add_child(EstiloCopas.label("Elige tu equipo entre los %d del torneo «%s»." % [Copas.TAM, titulo], 15, Color(1, 1, 1, 0.65)))
	v.add_child(_rejilla_equipos(elegidos, 4, func(id: String, _b: Button):
		_cerrar_modal()
		Copas.empezar(Copas.actual, id, elegidos, titulo.to_upper())
		Sonidos.tocar("aparecer")
		_pintar(true)))

func _recompensas():
	if is_instance_valid(_modal):
		return
	var v := _abrir_modal(820, "RECOMPENSAS")
	var e := Copas.estado(Copas.actual)
	var obtenidas: Array = e.get("premios", [])
	var etiquetas := ["SUPERAR CUARTOS DE FINAL", "SUPERAR SEMIFINALES", "GANAR LA FINAL"]
	var premios: Array = Copas.info(Copas.actual)["premios"]
	for k in premios.size():
		var p := PanelContainer.new()
		var hecho := obtenidas.has(k) or obtenidas.has(float(k))
		p.add_theme_stylebox_override("panel", EstiloEventos.estilo(Color(1, 1, 1, 0.05), C_ORO if hecho else Color(1, 1, 1, 0.12), 12, 2, 12))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		p.add_child(h)
		var t := EstiloCopas.label(etiquetas[k], 18, C_ORO if k == 2 else Color.WHITE)
		t.custom_minimum_size = Vector2(300, 0)
		h.add_child(t)
		for pr in premios[k]:
			h.add_child(EstiloEventos.imagen(str(Premios.TIPOS[pr[0]]["img"]), Vector2(44, 44)))
			h.add_child(EstiloCopas.label(Premios.nombre(str(pr[0]), int(pr[1])), 15, Color(1, 1, 1, 0.85)))
		var hueco := Control.new()
		hueco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(hueco)
		h.add_child(EstiloCopas.label("✓ CONSEGUIDO" if hecho else "", 14, EstiloEventos.C_V))
		v.add_child(p)
	v.add_child(EstiloCopas.label("Las recompensas se entregan al superar cada ronda del torneo en curso.", 13, Color(1, 1, 1, 0.55)))

func _ajustes():
	if is_instance_valid(_modal):
		return
	var v := _abrir_modal(780, "AJUSTES DEL TORNEO")
	v.add_child(EstiloCopas.label("DIFICULTAD", 16, C_ORO))
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	v.add_child(fila)
	var actual := Copas.dificultad(Copas.actual)
	for i in Copas.DIFICULTADES.size():
		var b := EstiloEventos.boton(str(Copas.DIFICULTADES[i][0]), EstiloEventos.C_V if i == actual else EstiloCopas.C_MORADO, func():
			Copas.cambiar_dificultad(Copas.actual, i)
			_cerrar_modal()
			_pintar()
			_ajustes(), 16)
		b.custom_minimum_size = Vector2(0, 52)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fila.add_child(b)
	v.add_child(EstiloCopas.label("La dificultad cambia la fuerza de los rivales y se aplica al empezar un torneo nuevo.", 13, Color(1, 1, 1, 0.55)))
	var e := Copas.estado(Copas.actual)
	v.add_child(EstiloCopas.label("TÍTULOS GANADOS: %d" % Copas.titulos(Copas.actual), 18, Color.WHITE))
	if not e.is_empty():
		var activo := str(e["estado"]) == "jugando"
		var b := EstiloEventos.boton("ABANDONAR TORNEO" if activo else "BORRAR CUADRO", EstiloEventos.C_D, func():
			Copas.abandonar(Copas.actual)
			_cerrar_modal()
			Config.aviso("Torneo abandonado" if activo else "Cuadro borrado")
			_pintar(true), 17)
		b.custom_minimum_size = Vector2(0, 54)
		v.add_child(b)
