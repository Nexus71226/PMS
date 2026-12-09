extends CarreraBase

const C_OSC := Color(0.02, 0.08, 0.11, 0.9)
const C_OSC_2 := Color("#0C2A33")
const C_LINEA := Color(1, 1, 1, 0.10)
const C_GRIS := Color("#8FBFC6")
const C_V := Color("#34D46A")
const C_E := Color("#B9C3C9")
const C_D := Color("#FF5A64")
const C_ORO := Color("#F2B705")

var raiz: VBoxContainer
var modal: Control
var ocupado := false
var _rearmar := false

func _construir():
	Carrera.cargar()
	if not Carrera.hay_jugador():
		Transicion.ir.call_deferred("res://escenas/carrera/carrera.tscn")
		return
	Carrera.asegurar_temporada()
	_armar()

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if ocupado:
			return
		if modal and is_instance_valid(modal):
			_cerrar_modal()
		else:
			_regresar()

func _regresar():
	Transicion.ir("res://escenas/carrera/carrera.tscn")

func _st(bg: Color, borde := Color(0, 0, 0, 0), radio := 14, grosor := 1, margen := 12.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borde
	s.set_border_width_all(grosor if borde.a > 0.0 else 0)
	s.set_corner_radius_all(radio)
	s.set_content_margin_all(margen)
	s.anti_aliasing = true
	return s

func _l(t: String, tam := 14, color := Color.WHITE, al := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = al
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _h(sep := 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return h

func _v(sep := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v

func _expand(c: Control, ratio := 1.0) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_stretch_ratio = ratio
	return c

func _panel(titulo := "", extra: Control = null) -> Array:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _st(C_OSC, C_LINEA, 16, 1, 12))
	var v := _v(8)
	p.add_child(v)
	if titulo != "":
		var cab := _h(8)
		var barra := ColorRect.new()
		barra.color = C_CYAN
		barra.custom_minimum_size = Vector2(4, 16)
		barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cab.add_child(barra)
		cab.add_child(_expand(_l(titulo, 13, Color.WHITE)))
		if extra:
			cab.add_child(extra)
		v.add_child(cab)
	return [p, v]

func _chip(t: String, color: Color, tam := 11) -> PanelContainer:
	var c := PanelContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_theme_stylebox_override("panel", _st(Color(color.r, color.g, color.b, 0.16), color, 8, 1, 4))
	c.add_child(_l(t, tam, color.lerp(Color.WHITE, 0.35), HORIZONTAL_ALIGNMENT_CENTER))
	return c

func _btn(t: String, accion: Callable, bg := C_OSC_2, borde := Color("#1F5A66"), tam := 15, alto := 46.0) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, alto)
	b.add_theme_font_size_override("font_size", tam)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.35))
	b.add_theme_stylebox_override("normal", _st(bg, borde, 12, 1, 10))
	b.add_theme_stylebox_override("hover", _st(bg.lightened(0.1), C_CYAN, 12, 1, 10))
	b.add_theme_stylebox_override("pressed", _st(bg.darkened(0.15), C_CYAN, 12, 2, 10))
	b.add_theme_stylebox_override("disabled", _st(bg.darkened(0.35), borde.darkened(0.4), 12, 1, 10))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if accion.is_valid():
		b.pressed.connect(accion)
	return b

func _escudo(id: String, tam: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = Carrera.logo(id)
	t.custom_minimum_size = Vector2(tam, tam)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

func _dib(tam: Vector2, fn: Callable) -> Control:
	var c := Control.new()
	c.custom_minimum_size = tam
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func(): fn.call(c))
	c.resized.connect(c.queue_redraw)
	return c

func _forma(letras: Array, tam := 16.0) -> HBoxContainer:
	var h := _h(3)
	for i in 5:
		var letra: String = letras[i] if i < letras.size() else ""
		var col := C_V if letra == "V" else (C_E if letra == "E" else (C_D if letra == "D" else Color(1, 1, 1, 0.12)))
		var c := PanelContainer.new()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.custom_minimum_size = Vector2(tam, tam)
		c.add_theme_stylebox_override("panel", _st(col if letra != "" else Color(0, 0, 0, 0), col, 4, 1, 0))
		var l := _l(letra, int(tam * 0.62), Color("#06161C"), HORIZONTAL_ALIGNMENT_CENTER)
		c.add_child(l)
		h.add_child(c)
	return h

func _color_nota(n: float) -> Color:
	if n >= 8.0:
		return Color("#2FD5A0")
	if n >= 7.0:
		return C_V
	if n >= 6.0:
		return C_ORO
	return C_D

func _animar_entrada(nodos: Array):
	for i in nodos.size():
		var n: Control = nodos[i]
		n.modulate.a = 0.0
		n.scale = Vector2(0.97, 0.97)
		n.resized.connect(func(): n.pivot_offset = n.size / 2.0, CONNECT_ONE_SHOT)
		var tw := n.create_tween().set_parallel(true)
		tw.tween_property(n, "modulate:a", 1.0, 0.28).set_delay(0.05 * i)
		tw.tween_property(n, "scale", Vector2.ONE, 0.35).set_delay(0.05 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _contar(l: Label, desde: float, hasta: float, formato := "%d", dur := 0.6):
	l.create_tween().tween_method(func(v: float): l.text = formato % (roundi(v) if formato == "%d" else v), desde, hasta, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _armar():
	if raiz:
		raiz.queue_free()
	var j: Dictionary = Carrera.jugador
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in [["margin_left", 18], ["margin_right", 18], ["margin_top", 12], ["margin_bottom", 14]]:
		m.add_theme_constant_override(k[0], k[1])
	add_child(m)
	move_child(m, 1)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz = _v(10)
	m.add_child(raiz)
	raiz.tree_exiting.connect(m.queue_free)

	var bloques: Array = []
	var cab := _cabecera(j)
	raiz.add_child(cab)
	bloques.append(cab)

	var medio := _h(12)
	medio.size_flags_vertical = Control.SIZE_EXPAND_FILL
	raiz.add_child(medio)
	var col_a := _expand(_v(10), 1.35)
	var col_b := _expand(_v(10), 1.0)
	var col_c := _expand(_v(10), 1.0)
	medio.add_child(col_a)
	medio.add_child(col_b)
	medio.add_child(col_c)
	var pp := _panel_partido(j)
	pp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col_a.add_child(pp)
	var ul := _panel_ultimo(j)
	col_a.add_child(ul)
	var cl := _panel_clasificacion()
	cl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col_b.add_child(cl)
	var te := _panel_temporada(j)
	col_c.add_child(te)
	var no := _panel_noticias(j)
	no.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col_c.add_child(no)
	bloques.append_array([pp, cl, te, ul, no])

	var pie := _pie()
	raiz.add_child(pie)
	bloques.append(pie)
	_animar_entrada(bloques)

func _cabecera(j: Dictionary) -> Control:
	var fila := _h(10)
	fila.custom_minimum_size = Vector2(0, 66)
	var volver := _btn("", _regresar, C_OSC, C_LINEA)
	volver.custom_minimum_size = Vector2(56, 0)
	var flecha := _dib(Vector2.ZERO, func(c: Control):
		var ct := c.size / 2.0
		c.draw_polyline(PackedVector2Array([ct + Vector2(5, -10), ct + Vector2(-5, 0), ct + Vector2(5, 10)]), Color.WHITE, 3.0, true))
	volver.add_child(flecha)
	flecha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fila.add_child(volver)

	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _st(C_OSC, C_LINEA, 16, 1, 8))
	_expand(p, 2.2)
	fila.add_child(p)
	var h := _h(12)
	p.add_child(h)
	var piel: Color = Carrera.PIELES[clampi(int(j.get("piel", 1)), 0, 5)]
	var pelo: Color = Carrera.PELOS[clampi(int(j.get("pelo", 1)), 0, 5)]
	var col_eq := Equipos.color(str(j["equipo"]))
	h.add_child(_dib(Vector2(52, 52), func(c: Control):
		c.draw_circle(c.size / 2.0, c.size.x / 2.0, C_OSC_2)
		dibujar_avatar(c, Rect2(6, 4, c.size.x - 12, c.size.y - 4), piel, pelo, col_eq)
		c.draw_arc(c.size / 2.0, c.size.x / 2.0 - 1, 0, TAU, 32, C_CYAN, 2.0, true)))
	var txt := _v(0)
	txt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var nombre := ("%s %s" % [j.get("nombre", ""), j.get("apellido", "")]).to_upper()
	txt.add_child(_l(nombre, 20, Color.WHITE))
	txt.add_child(_l("%s  ·  #%d  ·  %d años  ·  %s" % [Carrera.nombre_posicion(str(j.get("posicion", "DC"))), int(j.get("dorsal", 9)),
			Carrera.edad_de(j), Carrera.equipo_nombre(str(j["equipo"]))], 12, C_GRIS))
	_expand(txt)
	h.add_child(txt)
	var bloque_media := _v(-4)
	bloque_media.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bloque_media.add_child(_l("MEDIA", 10, C_GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	var lm := _l(str(j.get("media", 60)), 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	bloque_media.add_child(lm)
	var prog := Carrera.progreso_media()
	var bm := _dib(Vector2(54, 5), func(c: Control):
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(1, 1, 1, 0.1))
		c.draw_rect(Rect2(0, 0, c.size.x * float(c.get_meta("v", 0.0)), c.size.y), C_ORO))
	bm.tooltip_text = "Progreso hacia la siguiente media"
	bloque_media.add_child(bm)
	bm.set_meta("v", 0.0)
	bm.create_tween().tween_method(func(k: float):
		bm.set_meta("v", k)
		bm.queue_redraw(), 0.0, prog, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	h.add_child(bloque_media)
	h.add_child(_chip("POT %d" % int(j.get("potencial", 85)), C_CYAN, 12))
	h.add_child(_escudo(str(j["equipo"]), 48))

	var pt := PanelContainer.new()
	pt.add_theme_stylebox_override("panel", _st(C_OSC, C_LINEA, 16, 1, 10))
	pt.custom_minimum_size = Vector2(170, 0)
	var vt := _v(0)
	vt.alignment = BoxContainer.ALIGNMENT_CENTER
	pt.add_child(vt)
	vt.add_child(_l("TEMPORADA %d" % int(j.get("temporada", 1)), 11, C_CYAN))
	var jor := mini(int(j.get("jornada", 0)) + 1, Carrera.jornadas_totales())
	vt.add_child(_l("Jornada %d / %d" % [jor, Carrera.jornadas_totales()], 18, Color.WHITE))
	fila.add_child(pt)

	var pe := PanelContainer.new()
	pe.add_theme_stylebox_override("panel", _st(C_OSC, C_LINEA, 16, 1, 10))
	pe.custom_minimum_size = Vector2(190, 0)
	var ve := _v(6)
	ve.alignment = BoxContainer.ALIGNMENT_CENTER
	pe.add_child(ve)
	var en := int(j.get("energia", 100))
	var fe := _h(4)
	fe.add_child(_expand(_l("ENERGÍA", 11, C_GRIS)))
	fe.add_child(_l("%d%%" % en, 13, Color.WHITE))
	ve.add_child(fe)
	var barra := _dib(Vector2(0, 8), func(c: Control):
		var v := float(c.get_meta("v", 0.0))
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(1, 1, 1, 0.1))
		var col := C_V if v > 0.6 else (C_ORO if v > 0.35 else C_D)
		c.draw_rect(Rect2(0, 0, c.size.x * v, c.size.y), col))
	ve.add_child(barra)
	barra.set_meta("v", 0.0)
	barra.create_tween().tween_method(func(v: float):
		barra.set_meta("v", v)
		barra.queue_redraw(), 0.0, en / 100.0, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	fila.add_child(pe)
	return fila

func _panel_partido(j: Dictionary) -> Control:
	var terminada := Carrera.temporada_terminada()
	var jor := int(j.get("jornada", 0))
	var extra := _chip("%s  ·  JORNADA %d" % [Carrera.liga_nombre(), mini(jor + 1, Carrera.jornadas_totales())], C_CYAN)
	var pv := _panel("FIN DE TEMPORADA" if terminada else "PRÓXIMO PARTIDO", extra)
	var v: VBoxContainer = pv[1]
	if terminada:
		_contenido_fin_temporada(v, j)
		return pv[0]
	if Carrera.descansa():
		var c := _v(10)
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
		v.add_child(c)
		c.add_child(_l("JORNADA DE DESCANSO", 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
		var t := _l("En una liga de %d equipos cada jornada descansa uno. Esta semana le toca a %s: recuperas %d de energía." % [(j["tabla"] as Dictionary).size(), Carrera.equipo_nombre(str(j["equipo"])), Carrera.RECUPERA_SEMANA], 14, C_GRIS, HORIZONTAL_ALIGNMENT_CENTER)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.custom_minimum_size = Vector2(300, 0)
		c.add_child(t)
		v.add_child(_btn("AVANZAR A LA JORNADA %d" % (jor + 2), _jugar, Color("#145361"), C_CYAN, 19, 54))
		return pv[0]
	var p := Carrera.partido_actual()
	var propio := str(j["equipo"])
	var rival := str(p["rival"])
	var local: String = propio if p["local"] else rival
	var visit: String = rival if p["local"] else propio

	var fila := _h(6)
	fila.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(fila)
	for lado in 2:
		var id := local if lado == 0 else visit
		var b := _v(4)
		b.alignment = BoxContainer.ALIGNMENT_CENTER
		_expand(b)
		b.add_child(_escudo(id, 92))
		var n := _l(Carrera.equipo_nombre(id), 16, Color.WHITE if id != propio else C_CYAN, HORIZONTAL_ALIGNMENT_CENTER)
		n.clip_text = true
		n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.add_child(n)
		var pos := Carrera.posicion_en_liga(id)
		b.add_child(_l("%dº en la liga" % pos if jor > 0 else "Media %d" % Equipos.media(id), 11, C_GRIS, HORIZONTAL_ALIGNMENT_CENTER))
		var f := _forma(Carrera.forma_de(id), 14)
		f.alignment = BoxContainer.ALIGNMENT_CENTER
		b.add_child(f)
		fila.add_child(b)
		if lado == 0:
			var c := _v(2)
			c.alignment = BoxContainer.ALIGNMENT_CENTER
			c.custom_minimum_size = Vector2(150, 0)
			c.add_child(_l("VS", 34, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
			c.add_child(_l(str(p["fecha"]), 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
			var est := _l(str(p["estadio"]), 11, C_GRIS, HORIZONTAL_ALIGNMENT_CENTER)
			est.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			c.add_child(est)
			var chip := _chip("EN CASA" if p["local"] else "FUERA", C_V if p["local"] else C_ORO)
			chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			c.add_child(chip)
			fila.add_child(c)

	v.add_child(_fila_rol())
	var jugar := _btn("JUGAR JORNADA %d" % (jor + 1), _jugar, Color("#1E8A3A"), C_V, 19, 54)
	v.add_child(jugar)
	var nota := _l("El partido gasta %d de energía · descansas %d durante la semana" % [Carrera.COSTE_PARTIDO, Carrera.RECUPERA_SEMANA], 11, C_GRIS, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(nota)
	return pv[0]

func _fila_rol() -> Control:
	var p := PanelContainer.new()
	var titular := Carrera.rol() == "titular"
	var col := C_V if titular else C_ORO
	p.add_theme_stylebox_override("panel", _st(Color(col, 0.08), Color(col, 0.4), 12, 1, 10))
	var v := _v(6)
	p.add_child(v)
	var cab := _h(10)
	v.add_child(cab)
	cab.add_child(_chip("TITULAR" if titular else "SUPLENTE", col, 13))
	var t := _l("El míster te pone en el once inicial." if titular else "Empiezas en el banquillo: juega bien y entrena para subir la barra.", 12, Color.WHITE)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(120, 0)
	cab.add_child(_expand(t))
	cab.add_child(_l("%d%%  ·  %s" % [Carrera.confianza(), Carrera.estado_titularidad()], 13, _color_zona(Carrera.zona_titularidad()), HORIZONTAL_ALIGNMENT_RIGHT))
	v.add_child(_barra_titularidad(float(Carrera.confianza()), float(Carrera.confianza())))
	return p

func _color_zona(zona: String) -> Color:
	return {"titular": C_V, "rotacion": C_ORO, "suplente": C_D}.get(zona, C_GRIS)

func _barra_titularidad(desde: float, hasta: float, retardo := 0.0) -> Control:
	var c := _dib(Vector2(0, 34), func(c: Control):
		var v := float(c.get_meta("v", desde))
		var w := c.size.x
		var y := 4.0
		var alto := 12.0
		var zonas := [[0.0, Carrera.UMBRAL_SUPLENTE, C_D], [Carrera.UMBRAL_SUPLENTE, Carrera.UMBRAL_TITULAR, C_ORO], [Carrera.UMBRAL_TITULAR, 100.0, C_V]]
		for z in zonas:
			c.draw_rect(Rect2(w * float(z[0]) / 100.0, y, w * (float(z[1]) - float(z[0])) / 100.0, alto), Color(z[2], 0.18))
		var lleno := w * clampf(v, 0.0, 100.0) / 100.0
		for z in zonas:
			var x0 := w * float(z[0]) / 100.0
			var x1 := minf(lleno, w * float(z[1]) / 100.0)
			if x1 > x0:
				c.draw_rect(Rect2(x0, y, x1 - x0, alto), z[2])
		for u in [Carrera.UMBRAL_SUPLENTE, Carrera.UMBRAL_TITULAR]:
			c.draw_line(Vector2(w * u / 100.0, y - 3), Vector2(w * u / 100.0, y + alto + 3), Color.WHITE, 2.0)
		var mx := clampf(lleno, 6.0, w - 6.0)
		c.draw_colored_polygon(PackedVector2Array([Vector2(mx - 7, y - 4), Vector2(mx + 7, y - 4), Vector2(mx, y + 5)]), Color.WHITE)
		var f := c.get_theme_default_font()
		var textos := [["SUPLENTE", Carrera.UMBRAL_SUPLENTE / 2.0], ["ROTACIÓN", (Carrera.UMBRAL_SUPLENTE + Carrera.UMBRAL_TITULAR) / 2.0], ["TITULAR", (Carrera.UMBRAL_TITULAR + 100.0) / 2.0]]
		for tx in textos:
			var ancho := f.get_string_size(tx[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			c.draw_string(f, Vector2(w * float(tx[1]) / 100.0 - ancho / 2.0, y + alto + 14), tx[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, C_GRIS))
	c.set_meta("v", desde)
	c.tooltip_text = "Barra de titularidad: por encima de %d eres titular seguro" % int(Carrera.UMBRAL_TITULAR)
	if not is_equal_approx(desde, hasta):
		c.create_tween().tween_method(func(k: float):
			c.set_meta("v", k)
			c.queue_redraw(), desde, hasta, 0.9).set_delay(retardo).set_trans(Tween.TRANS_CUBIC)
	return c

func _contenido_fin_temporada(v: VBoxContainer, j: Dictionary):
	var propio := str(j["equipo"])
	var pos := Carrera.posicion_en_liga(propio)
	var campeon := str(Carrera.clasificacion()[0][0])
	var c := _v(8)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(c)
	var fila := _h(14)
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_child(_escudo(campeon, 84))
	var t := _v(2)
	t.add_child(_l("CAMPEÓN", 12, C_ORO))
	t.add_child(_l(Carrera.equipo_nombre(campeon), 26, Color.WHITE))
	t.add_child(_l("Tu equipo terminó %dº" % pos, 14, C_V if pos == 1 else C_GRIS))
	fila.add_child(t)
	c.add_child(fila)
	var st: Dictionary = j.get("stats_temp", {})
	c.add_child(_l("Tu temporada: %d partidos · %d goles · %d asistencias" % [int(st.get("pj", 0)), int(st.get("goles", 0)), int(st.get("asist", 0))], 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(_btn("EMPEZAR TEMPORADA %d" % (int(j.get("temporada", 1)) + 1), func():
		Carrera.siguiente_temporada()
		_armar(), Color("#1E8A3A"), C_V, 19, 54))

func _panel_ultimo(j: Dictionary) -> Control:
	var u: Dictionary = j.get("ultimo", {})
	var pv := _panel("ÚLTIMO PARTIDO")
	var v: VBoxContainer = pv[1]
	if u.is_empty():
		v.add_child(_l("Todavía no has jugado esta temporada.", 13, C_GRIS))
		return pv[0]
	var fila := _h(10)
	v.add_child(fila)
	var letra := str(u.get("letra", "E"))
	fila.add_child(_chip({"V": "VICTORIA", "E": "EMPATE", "D": "DERROTA"}.get(letra, ""), C_V if letra == "V" else (C_E if letra == "E" else C_D), 11))
	fila.add_child(_escudo(str(u["rival"]), 30))
	var t := "%s  %d - %d  (%s)" % [Carrera.equipo_nombre(str(u["rival"])), int(u["gf"]), int(u["gc"]), "casa" if u["local"] else "fuera"]
	fila.add_child(_expand(_l(t, 15, Color.WHITE)))
	if int(u["goles"]) > 0:
		fila.add_child(_chip("%d GOL%s" % [int(u["goles"]), "ES" if int(u["goles"]) > 1 else ""], C_V))
	if int(u["asist"]) > 0:
		fila.add_child(_chip("%d ASIST." % int(u["asist"]), C_CYAN))
	if int(u.get("minutos", 90)) > 0:
		if str(u.get("rol", "titular")) == "suplente":
			fila.add_child(_chip("%d'" % int(u["minutos"]), C_ORO))
		fila.add_child(_chip("%.1f" % float(u["nota"]), _color_nota(float(u["nota"])), 14))
	else:
		fila.add_child(_chip("NO JUGÓ", C_GRIS, 12))
	var b := _btn("VER", func(): _modal_resultado(u, false), C_OSC_2, Color("#1F5A66"), 12, 32)
	b.custom_minimum_size = Vector2(60, 32)
	fila.add_child(b)
	return pv[0]

func _panel_clasificacion() -> Control:
	var ver := _btn("VER TODA", _modal_tabla, C_OSC_2, Color("#1F5A66"), 11, 26)
	ver.custom_minimum_size = Vector2(80, 26)
	var pv := _panel("CLASIFICACIÓN", ver)
	var v: VBoxContainer = pv[1]
	v.add_child(_fila_tabla(["#", "", "CLUB", "PJ", "DG", "PTS"], true))
	var c := Carrera.clasificacion()
	var propio := str(Carrera.jugador["equipo"])
	var mi_pos := Carrera.posicion_en_liga(propio)
	var mostrar: Array = []
	var desde := clampi(mi_pos - 5, 3, maxi(3, c.size() - 8))
	for i in 3:
		mostrar.append(i)
	for i in range(desde, mini(desde + 8, c.size())):
		mostrar.append(i)
	var anterior := -1
	for i in mostrar:
		if anterior != -1 and i != anterior + 1:
			v.add_child(_l("···", 11, C_GRIS, HORIZONTAL_ALIGNMENT_CENTER))
		anterior = i
		var f: Array = c[i]
		v.add_child(_fila_tabla([str(i + 1), f[0], Carrera.equipo_nombre(str(f[0])), str(int(f[1])), "%+d" % (int(f[5]) - int(f[6])), str(int(f[7]))],
				false, str(f[0]) == propio, i, c.size()))
	return pv[0]

func _fila_tabla(datos: Array, cabecera := false, mio := false, pos := 0, total := 22, completa := false) -> Control:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := Color(0, 0, 0, 0)
	if mio:
		bg = Color(C_CYAN.r, C_CYAN.g, C_CYAN.b, 0.18)
	p.add_theme_stylebox_override("panel", _st(bg, C_CYAN if mio else Color(0, 0, 0, 0), 6, 1, 2))
	var h := _h(6)
	p.add_child(h)
	var col := C_GRIS if cabecera else Color.WHITE
	var tam := 10 if cabecera else 13
	var zona := ColorRect.new()
	zona.custom_minimum_size = Vector2(3, 0)
	zona.color = Color(0, 0, 0, 0)
	if not cabecera:
		var z := Liga.zona(Carrera.division(), pos + 1, total)
		if z == "campeon":
			zona.color = C_ORO
		elif z == "ascenso":
			zona.color = C_V
		elif z == "descenso":
			zona.color = C_D
	h.add_child(zona)
	var n := _l(str(datos[0]), tam, col, HORIZONTAL_ALIGNMENT_CENTER)
	n.custom_minimum_size = Vector2(22, 0)
	h.add_child(n)
	if cabecera or str(datos[1]) == "":
		var hueco := Control.new()
		hueco.custom_minimum_size = Vector2(20, 0)
		h.add_child(hueco)
	else:
		h.add_child(_escudo(str(datos[1]), 20))
	var nom := _l(str(datos[2]), tam, C_CYAN if mio else col)
	nom.clip_text = true
	nom.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	h.add_child(_expand(nom))
	for k in range(3, datos.size()):
		var l := _l(str(datos[k]), tam, col if k < datos.size() - 1 else (C_GRIS if cabecera else Color.WHITE), HORIZONTAL_ALIGNMENT_CENTER)
		l.custom_minimum_size = Vector2(30 if not completa else 34, 0)
		if k == datos.size() - 1 and not cabecera:
			l.add_theme_font_size_override("font_size", 14)
		h.add_child(l)
	return p

func _panel_temporada(j: Dictionary) -> Control:
	var pv := _panel("TU TEMPORADA")
	var v: VBoxContainer = pv[1]
	var st: Dictionary = j.get("stats_temp", {})
	var pj := int(st.get("pj", 0))
	var nota := float(st.get("nota_total", 0.0)) / float(pj) if pj > 0 else 0.0
	var rejilla := GridContainer.new()
	rejilla.columns = 3
	rejilla.add_theme_constant_override("h_separation", 6)
	rejilla.add_theme_constant_override("v_separation", 6)
	v.add_child(rejilla)
	var datos := [["PJ", pj, Color.WHITE], ["GOLES", int(st.get("goles", 0)), C_V], ["ASIST.", int(st.get("asist", 0)), C_CYAN],
			["NOTA", nota, _color_nota(nota) if pj > 0 else C_GRIS], ["MVP", int(st.get("mvp", 0)), C_ORO],
			["TITULAR", int(st.get("titular", 0)), C_GRIS]]
	for d in datos:
		var t := PanelContainer.new()
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.add_theme_stylebox_override("panel", _st(Color(1, 1, 1, 0.04), C_LINEA, 10, 1, 6))
		_expand(t)
		var tv := _v(-2)
		t.add_child(tv)
		var num := _l("0", 20, d[2], HORIZONTAL_ALIGNMENT_CENTER)
		tv.add_child(num)
		tv.add_child(_l(d[0], 10, C_GRIS, HORIZONTAL_ALIGNMENT_CENTER))
		rejilla.add_child(t)
		if d[0] == "NOTA":
			num.text = "%.1f" % nota if pj > 0 else "—"
		else:
			_contar(num, 0.0, float(d[1]))
	return pv[0]

func _panel_noticias(j: Dictionary) -> Control:
	var pv := _panel("NOTICIAS")
	var v: VBoxContainer = pv[1]
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sc)
	var lista := _v(6)
	_expand(lista)
	sc.add_child(lista)
	var cols := {"estrella": C_ORO, "gol": C_V, "mejora": Color("#2FD5A0"), "mala": C_D, "liga": C_CYAN, "fichaje": C_CYAN}
	var noticias: Array = j.get("noticias", [])
	if noticias.is_empty():
		lista.add_child(_l("Sin noticias por ahora.", 12, C_GRIS))
	for n in noticias.slice(0, 12):
		var f := _h(8)
		var barra := ColorRect.new()
		barra.color = cols.get(str(n.get("tipo", "")), C_GRIS)
		barra.custom_minimum_size = Vector2(3, 0)
		f.add_child(barra)
		var t := _l(str(n["t"]), 12, Color("#DCEFF1"))
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.custom_minimum_size = Vector2(100, 0)
		f.add_child(_expand(t))
		f.add_child(_l("T%d·J%d" % [int(n.get("temp", 1)), int(n.get("jor", 0))], 9, C_GRIS))
		lista.add_child(f)
	return pv[0]

func _pie() -> Control:
	var fila := _h(10)
	var aviso := Carrera.puede_entrenar()
	var ent := _btn("ENTRENAMIENTO" + ("  ✓" if bool(Carrera.jugador.get("entrenado", false)) else ""), _modal_entreno)
	if aviso == "":
		ent.add_theme_stylebox_override("normal", _st(Color("#145361"), C_CYAN, 12, 1, 10))
	for b in [ent, _btn("CALENDARIO", _modal_calendario), _btn("MI JUGADOR", func(): Transicion.ir("res://escenas/carrera/carrera_jugador.tscn")),
			_btn("HISTORIAL", _modal_historial)]:
		fila.add_child(_expand(b))
	var nueva := _btn("NUEVA CARRERA", _modal_nueva, Color("#3A1020"), Color("#FF5C5C"))
	nueva.custom_minimum_size = Vector2(170, 46)
	fila.add_child(nueva)
	return fila

func _abrir_modal(ancho: float, titulo: String) -> VBoxContainer:
	_cerrar_modal()
	modal = Control.new()
	modal.z_index = 50
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(modal)
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var velo := ColorRect.new()
	velo.color = Color(0, 0.02, 0.03, 0.8)
	modal.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and not ocupado:
			_cerrar_modal())
	var centro := CenterContainer.new()
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(ancho, 0)
	p.add_theme_stylebox_override("panel", _st(Color(0.02, 0.08, 0.1, 0.98), Color("#2A8C99"), 20, 1, 18))
	centro.add_child(p)
	var v := _v(12)
	p.add_child(v)
	if titulo != "":
		var cab := _h(10)
		var barra := ColorRect.new()
		barra.color = C_CYAN
		barra.custom_minimum_size = Vector2(4, 20)
		barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cab.add_child(barra)
		cab.add_child(_expand(_l(titulo, 20, Color.WHITE)))
		var x := _btn("CERRAR", _cerrar_modal, C_OSC_2, Color("#1F5A66"), 12, 34)
		x.custom_minimum_size = Vector2(90, 34)
		cab.add_child(x)
		v.add_child(cab)
	modal.modulate.a = 0.0
	p.scale = Vector2(0.92, 0.92)
	p.resized.connect(func(): p.pivot_offset = p.size / 2.0)
	var tw := modal.create_tween().set_parallel(true)
	tw.tween_property(modal, "modulate:a", 1.0, 0.16)
	tw.tween_property(p, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return v

func _cerrar_modal():
	if modal and is_instance_valid(modal):
		var m := modal
		modal = null
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tw := m.create_tween()
		tw.tween_property(m, "modulate:a", 0.0, 0.12)
		tw.tween_callback(m.queue_free)
	if _rearmar:
		_rearmar = false
		ocupado = false
		_armar()

func _jugar():
	if ocupado:
		return
	ocupado = true
	var r := Carrera.jugar_jornada()
	if r.is_empty():
		ocupado = false
		return
	if bool(r.get("descanso", false)):
		ocupado = false
		_aviso("Jornada %d: tu equipo descansa" % int(r["jornada"]))
		_armar()
		return
	_modal_resultado(r, true)

func _modal_resultado(r: Dictionary, en_vivo: bool):
	var v := _abrir_modal(760, "")
	var propio := str(Carrera.jugador["equipo"])
	var rival := str(r["rival"])
	var local: String = propio if r["local"] else rival
	var visit: String = rival if r["local"] else propio
	var cab := _h(8)
	cab.add_child(_expand(_l("%s  ·  JORNADA %d" % [Carrera.liga_nombre(), int(r["jornada"])], 13, C_CYAN)))
	var reloj := _l("90'" if not en_vivo else "0'", 16, C_V, HORIZONTAL_ALIGNMENT_RIGHT)
	cab.add_child(reloj)
	v.add_child(cab)

	var fila := _h(18)
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(fila)
	var nl := _l(Carrera.equipo_nombre(local), 18, C_CYAN if local == propio else Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	nl.custom_minimum_size = Vector2(190, 0)
	fila.add_child(nl)
	fila.add_child(_escudo(local, 72))
	var marcador := _l("0 - 0" if en_vivo else "%d - %d" % [r["marcador"][0], r["marcador"][1]], 48, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	marcador.custom_minimum_size = Vector2(150, 0)
	fila.add_child(marcador)
	fila.add_child(_escudo(visit, 72))
	var nv := _l(Carrera.equipo_nombre(visit), 18, C_CYAN if visit == propio else Color.WHITE)
	nv.custom_minimum_size = Vector2(190, 0)
	fila.add_child(nv)

	var letra := str(r["letra"])
	var res_txt: String = {"V": "VICTORIA", "E": "EMPATE", "D": "DERROTA"}[letra]
	var res := _l(res_txt, 18, C_V if letra == "V" else (C_E if letra == "E" else C_D), HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(res)

	var cuerpo := _h(14)
	v.add_child(cuerpo)
	var pm := PanelContainer.new()
	pm.add_theme_stylebox_override("panel", _st(Color(1, 1, 1, 0.04), C_LINEA, 12, 1, 10))
	pm.custom_minimum_size = Vector2(0, 190)
	_expand(pm, 1.5)
	cuerpo.add_child(pm)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pm.add_child(sc)
	var lista := _v(5)
	_expand(lista)
	sc.add_child(lista)
	var filas_mom: Array = []
	for mo in r["momentos"]:
		var tipo := str(mo["tipo"])
		var f := _h(8)
		var icono := ColorRect.new()
		icono.custom_minimum_size = Vector2(10, 14)
		icono.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icono.color = {"gol": Color.WHITE, "amarilla": C_ORO, "roja": C_D, "doble_amarilla": C_D, "penal_fallado": C_GRIS, "cambio": C_V}.get(tipo, C_GRIS)
		f.add_child(icono)
		var lm := _l(str(mo["min"]), 12, C_CYAN)
		lm.custom_minimum_size = Vector2(42, 0)
		f.add_child(lm)
		var t := _l(str(mo["texto"]), 12, C_ORO if bool(mo["yo"]) else (Color.WHITE if bool(mo["mio"]) else C_GRIS))
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.custom_minimum_size = Vector2(100, 0)
		f.add_child(_expand(t))
		lista.add_child(f)
		filas_mom.append([f, mo])
	if r["momentos"].is_empty():
		lista.add_child(_l("Partido sin goles ni tarjetas.", 12, C_GRIS))

	var pt := PanelContainer.new()
	pt.add_theme_stylebox_override("panel", _st(Color(1, 1, 1, 0.04), C_LINEA, 12, 1, 10))
	_expand(pt, 1.0)
	cuerpo.add_child(pt)
	var tv := _v(6)
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	pt.add_child(tv)
	tv.add_child(_l("TU ACTUACIÓN", 11, C_GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	var minutos := int(r.get("minutos", 90))
	var rol := str(r.get("rol", "titular"))
	var rol_txt := "TITULAR  ·  %d'" % minutos
	if rol == "suplente":
		rol_txt = "SUPLENTE  ·  ENTRASTE EN EL %d'" % int(r.get("entrada", 0)) if minutos > 0 else "SUPLENTE  ·  NO JUGASTE"
	elif minutos < 90:
		rol_txt = "TITULAR  ·  %d' (%s)" % [minutos, "EXPULSADO" if bool(r["roja"]) else "SUSTITUIDO"]
	tv.add_child(_l(rol_txt, 11, C_V if rol == "titular" else C_ORO, HORIZONTAL_ALIGNMENT_CENTER))
	var nota := float(r["nota"])
	var circ := _dib(Vector2(0, 76), func(c: Control):
		var ct := c.size / 2.0
		var k := float(c.get_meta("k", 1.0))
		c.draw_circle(ct, 34, Color(1, 1, 1, 0.06))
		c.draw_arc(ct, 34, -PI / 2, -PI / 2 + TAU * clampf(nota / 10.0, 0, 1) * k, 48, _color_nota(nota), 5.0, true))
	tv.add_child(circ)
	var ln := _l("%.1f" % nota if minutos > 0 else "—", 26, _color_nota(nota) if minutos > 0 else C_GRIS, HORIZONTAL_ALIGNMENT_CENTER)
	circ.add_child(ln)
	ln.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var chips := _h(6)
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	if int(r["goles"]) > 0:
		chips.add_child(_chip("%d GOL%s" % [int(r["goles"]), "ES" if int(r["goles"]) > 1 else ""], C_V))
	if int(r["asist"]) > 0:
		chips.add_child(_chip("%d ASIST." % int(r["asist"]), C_CYAN))
	if bool(r["mvp"]):
		chips.add_child(_chip("MVP", C_ORO))
	if bool(r["roja"]):
		chips.add_child(_chip("ROJA", C_D))
	elif bool(r["amarilla"]):
		chips.add_child(_chip("AMARILLA", C_ORO))
	tv.add_child(chips)
	var subio := int(r["media_nueva"]) > int(r["media_antes"])
	tv.add_child(_l("MEDIA %d → %d" % [int(r["media_antes"]), int(r["media_nueva"])] if subio else "Media %d" % int(r["media_nueva"]),
			14, C_V if subio else C_GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	var p_ini := 0.0 if subio else float(r.get("progreso_antes", 0.0))
	var p_fin := float(r.get("progreso", 0.0))
	var barra_prog := _dib(Vector2(0, 6), func(c: Control):
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(1, 1, 1, 0.1))
		c.draw_rect(Rect2(0, 0, c.size.x * float(c.get_meta("v", p_ini)), c.size.y), C_ORO))
	barra_prog.set_meta("v", p_ini)
	tv.add_child(barra_prog)
	barra_prog.create_tween().tween_method(func(k: float):
		barra_prog.set_meta("v", k)
		barra_prog.queue_redraw(), p_ini, p_fin, 1.0).set_delay(0.4 if not en_vivo else 3.4).set_trans(Tween.TRANS_CUBIC)
	var dc := int(r.get("confianza", 50)) - int(r.get("confianza_antes", 50))
	tv.add_child(_l("TITULARIDAD %d%% (%s%d)" % [int(r.get("confianza", 50)), "+" if dc >= 0 else "", dc], 11, C_V if dc > 0 else (C_D if dc < 0 else C_GRIS), HORIZONTAL_ALIGNMENT_CENTER))
	tv.add_child(_barra_titularidad(float(r.get("confianza_antes", 50)), float(r.get("confianza", 50)), 0.4 if not en_vivo else 3.4))
	if r.has("rol_siguiente") and not Carrera.temporada_terminada():
		var sig := str(r["rol_siguiente"]) == "titular"
		tv.add_child(_l("Próximo partido: %s" % ("TITULAR" if sig else "SUPLENTE"), 12, C_V if sig else C_ORO, HORIZONTAL_ALIGNMENT_CENTER))

	var cont := _btn("CONTINUAR", _cerrar_modal, Color("#1E8A3A"), C_V, 17, 48)
	v.add_child(cont)
	_rearmar = true

	if not en_vivo:
		ocupado = false
		return
	for fm in filas_mom:
		fm[0].modulate.a = 0.0
	pt.modulate.a = 0.0
	res.modulate.a = 0.0
	cont.disabled = true
	var gl := 0
	var gv := 0
	var mostrados := 0
	var duracion := 2.6
	var t := 0.0
	while t < duracion:
		await get_tree().process_frame
		if not is_instance_valid(reloj):
			return
		t += get_process_delta_time()
		var minuto := int(90.0 * t / duracion)
		reloj.text = "%d'" % minuto
		while mostrados < filas_mom.size() and _minuto_de(str(filas_mom[mostrados][1]["min"])) <= minuto:
			var fm: Array = filas_mom[mostrados]
			fm[0].create_tween().tween_property(fm[0], "modulate:a", 1.0, 0.25)
			if str(fm[1]["tipo"]) == "gol":
				var del_local: bool = (bool(fm[1]["mio"]) and r["local"]) or (not bool(fm[1]["mio"]) and not r["local"])
				if del_local:
					gl += 1
				else:
					gv += 1
				marcador.text = "%d - %d" % [gl, gv]
				marcador.pivot_offset = marcador.size / 2.0
				marcador.scale = Vector2(1.3, 1.3)
				marcador.create_tween().tween_property(marcador, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
			mostrados += 1
	reloj.text = "FINAL"
	marcador.text = "%d - %d" % [r["marcador"][0], r["marcador"][1]]
	for fm in filas_mom:
		fm[0].modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(res, "modulate:a", 1.0, 0.25)
	tw.tween_property(pt, "modulate:a", 1.0, 0.3)
	circ.set_meta("k", 0.0)
	tw.tween_method(func(k: float):
		circ.set_meta("k", k)
		circ.queue_redraw(), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		cont.disabled = false
		ocupado = false)

func _minuto_de(texto: String) -> int:
	var limpio := texto.replace("'", "")
	var partes := limpio.split("+")
	return int(partes[0])

func _modal_entreno():
	var v := _abrir_modal(640, "ENTRENAMIENTO")
	var j: Dictionary = Carrera.jugador
	var aviso := Carrera.puede_entrenar()
	v.add_child(_l("Una sesión por semana. Cuesta %d de energía (tienes %d%%). Los atributos con ★ son clave para tu posición." % [
			Carrera.COSTE_ENTRENAR, int(j.get("energia", 0))], 12, C_GRIS))
	if aviso != "":
		v.add_child(_l(aviso, 14, C_ORO))
	var pesos: Dictionary = Carrera.PESOS_POS.get(str(j.get("posicion", "DC")), {})
	var botones: Array = []
	for a in Carrera.ATRIBUTOS:
		var f := _h(10)
		var nombre := _l(("★ " if pesos.has(a) else "   ") + str(Carrera.NOMBRES_ATRIB[a]), 15, C_ORO if pesos.has(a) else Color.WHITE)
		nombre.custom_minimum_size = Vector2(120, 0)
		f.add_child(nombre)
		var val := int(j["atributos"].get(a, 60))
		var xp := float(j.get("xp", {}).get(a, 0.0))
		var barra := _dib(Vector2(0, 14), func(c: Control):
			var vv := float(c.get_meta("v", val))
			var xx := float(c.get_meta("x", xp))
			c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(1, 1, 1, 0.08))
			c.draw_rect(Rect2(0, 0, c.size.x * vv / 99.0, c.size.y), C_CYAN.darkened(0.15))
			c.draw_rect(Rect2(0, c.size.y - 3, c.size.x * xx, 3), C_ORO))
		barra.set_meta("v", val)
		barra.set_meta("x", xp)
		barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		f.add_child(_expand(barra))
		var num := _l(str(val), 16, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		num.custom_minimum_size = Vector2(34, 0)
		f.add_child(num)
		var b := _btn("ENTRENAR", Callable(), Color("#145361"), C_CYAN, 12, 34)
		b.custom_minimum_size = Vector2(110, 34)
		b.disabled = aviso != ""
		b.pressed.connect(func():
			for bb in botones:
				bb.disabled = true
			var res := Carrera.entrenar(a)
			var tw := barra.create_tween()
			tw.tween_method(func(k: float):
				barra.set_meta("v", lerpf(res["antes"], res["despues"], k))
				barra.queue_redraw(), 0.0, 1.0, 0.6)
			barra.set_meta("x", float(Carrera.jugador["xp"].get(a, 0.0)))
			num.text = str(res["despues"])
			if bool(res.get("gana_puesto", false)):
				_aviso("¡Te has ganado el puesto! Serás titular en la próxima jornada")
			elif res["despues"] > res["antes"]:
				_aviso("¡%s sube a %d!" % [Carrera.NOMBRES_ATRIB[a], res["despues"]] + ("  Media %d" % res["media"] if res["media"] > res["media_antes"] else ""))
			else:
				_aviso("Buena sesión: progreso en %s" % str(Carrera.NOMBRES_ATRIB[a]).to_lower())
			get_tree().create_timer(1.1).timeout.connect(func():
				_cerrar_modal()
				_armar()))
		botones.append(b)
		f.add_child(b)
		v.add_child(f)
	v.add_child(_l("La barra dorada es el progreso hacia el siguiente punto.", 11, C_GRIS))

func _modal_calendario():
	var v := _abrir_modal(920, "CALENDARIO  ·  TEMPORADA %d" % int(Carrera.jugador.get("temporada", 1)))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 430)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	_expand(g)
	sc.add_child(g)
	var resultados: Array = Carrera.jugador.get("resultados", [])
	var actual := int(Carrera.jugador.get("jornada", 0))
	for k in Carrera.jornadas_totales():
		var p := Carrera.partido_de(k)
		if p.is_empty():
			var celda_d := PanelContainer.new()
			celda_d.add_theme_stylebox_override("panel", _st(Color(1, 1, 1, 0.02), C_LINEA, 10, 1, 8))
			_expand(celda_d)
			var fd := _h(8)
			celda_d.add_child(fd)
			var njd := _l("J%d" % (k + 1), 12, C_CYAN)
			njd.custom_minimum_size = Vector2(30, 0)
			fd.add_child(njd)
			fd.add_child(_expand(_l("DESCANSO", 12, C_GRIS)))
			g.add_child(celda_d)
			continue
		var celda := PanelContainer.new()
		var es_actual := k == actual
		celda.add_theme_stylebox_override("panel", _st(Color(1, 1, 1, 0.04) if not es_actual else Color("#145361"), C_CYAN if es_actual else C_LINEA, 10, 1, 8))
		_expand(celda)
		var f := _h(8)
		celda.add_child(f)
		var nj := _l("J%d" % (k + 1), 12, C_CYAN)
		nj.custom_minimum_size = Vector2(30, 0)
		f.add_child(nj)
		f.add_child(_escudo(str(p["rival"]), 26))
		var n := _l(Carrera.equipo_nombre(str(p["rival"])), 12, Color.WHITE)
		n.clip_text = true
		n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		f.add_child(_expand(n))
		f.add_child(_l("C" if p["local"] else "F", 11, C_GRIS))
		if k < resultados.size() and not bool((resultados[k] as Dictionary).get("descanso", false)):
			var rr: Dictionary = resultados[k]
			var letra := "V" if rr["gf"] > rr["gc"] else ("E" if rr["gf"] == rr["gc"] else "D")
			f.add_child(_chip("%d-%d" % [rr["gf"], rr["gc"]], C_V if letra == "V" else (C_E if letra == "E" else C_D), 12))
		elif es_actual:
			f.add_child(_chip("PRÓXIMO", C_CYAN, 10))
		g.add_child(celda)
	v.add_child(_l("C = en casa  ·  F = fuera", 11, C_GRIS))

func _modal_tabla():
	var v := _abrir_modal(640, "CLASIFICACIÓN  ·  %s" % Carrera.liga_nombre())
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 440)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var lista := _v(2)
	_expand(lista)
	sc.add_child(lista)
	lista.add_child(_fila_tabla(["#", "", "CLUB", "PJ", "G", "E", "P", "GF", "GC", "PTS"], true, false, 0, 22, true))
	var c := Carrera.clasificacion()
	var propio := str(Carrera.jugador["equipo"])
	for i in c.size():
		var f: Array = c[i]
		lista.add_child(_fila_tabla([str(i + 1), f[0], Carrera.equipo_nombre(str(f[0])), str(int(f[1])), str(int(f[2])), str(int(f[3])), str(int(f[4])),
				str(int(f[5])), str(int(f[6])), str(int(f[7]))], false, str(f[0]) == propio, i, c.size(), true))
	var ley := _h(14)
	ley.add_child(_l("■ Puestos de honor", 11, C_CYAN))
	ley.add_child(_l("■ Descenso", 11, C_D))
	v.add_child(ley)

func _modal_historial():
	var v := _abrir_modal(700, "HISTORIAL")
	var j: Dictionary = Carrera.jugador
	var tot: Dictionary = j.get("stats_total", {})
	var pj := int(tot.get("pj", 0))
	v.add_child(_l("CARRERA:  %d partidos  ·  %d goles  ·  %d asistencias  ·  %d MVP  ·  nota media %s" % [
			pj, int(tot.get("goles", 0)), int(tot.get("asist", 0)), int(tot.get("mvp", 0)),
			("%.2f" % (float(tot.get("nota_total", 0.0)) / pj)) if pj > 0 else "—"], 14, Color.WHITE))
	var hist: Array = j.get("historial", [])
	if hist.is_empty():
		v.add_child(_l("Aún no has terminado ninguna temporada.", 13, C_GRIS))
	for h in hist:
		var f := PanelContainer.new()
		f.add_theme_stylebox_override("panel", _st(Color(1, 1, 1, 0.04), C_LINEA, 10, 1, 8))
		var fila := _h(10)
		f.add_child(fila)
		fila.add_child(_l("T%d" % int(h["temporada"]), 16, C_CYAN))
		fila.add_child(_escudo(str(h["equipo"]), 28))
		fila.add_child(_expand(_l("%dº en liga  ·  %d PJ  ·  %d goles  ·  %d asist.  ·  nota %.2f  ·  media %d" % [
				int(h["posicion"]), int(h["pj"]), int(h["goles"]), int(h["asist"]), float(h["nota"]), int(h["media"])], 13, Color.WHITE)))
		if int(h["posicion"]) == 1:
			fila.add_child(_chip("CAMPEÓN", C_ORO))
		v.add_child(f)

func _modal_nueva():
	var v := _abrir_modal(520, "¿EMPEZAR DE CERO?")
	v.add_child(_l("Se borrará tu jugador, sus estadísticas y su historial. No se puede deshacer.", 14, C_GRIS))
	var f := _h(10)
	f.add_child(_expand(_btn("CANCELAR", _cerrar_modal)))
	f.add_child(_expand(_btn("BORRAR Y EMPEZAR", func():
		Carrera.nueva = true
		Carrera.borrar_jugador()
		Transicion.ir("res://escenas/carrera/carrera_jugador.tscn"), Color("#3A1020"), Color("#FF5C5C"))))
	v.add_child(f)
