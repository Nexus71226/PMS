extends Control

const ICO_VOLVER := "res://recursos/imagenes/iconos/ico_volver.png"
const FUENTE := "res://recursos/fuentes/Montserrat-SemiBold.ttf"
const ICONO_MONEDA := {"oro": "res://recursos/tienda/tokens/token_icono_mini.png", "violeta": "res://recursos/tienda/tokens/token_flashback_mini.png"}
const PESTANAS := [
	["diarias", "DIARIAS", "res://recursos/imagenes/eventos/icono_calendario.png"],
	["semanales", "SEMANALES", "res://recursos/imagenes/eventos/icono_reloj.png"],
	["logros", "LOGROS", "res://recursos/imagenes/eventos/icono_trofeo.png"],
]
const C_ACENTO := Color("#3FD8E2")
const C_V := Color("#34D46A")
const C_ORO := Color("#F2B705")
const C_SUAVE := Color("#9FB8C4")

var _fuente: FontVariation
var _grupo := "diarias"
var _botones_tab: Array = []
var _lista: VBoxContainer
var _scroll: ScrollContainer
var _lbl_renueva: Label
var _btn_todo: Button
var _lbl_monedas := {}
var _iconos_monedas := {}
var _reloj := 0.0
var _t := 0.0
var _pulsos: Array = []

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fuente = FontVariation.new()
	_fuente.base_font = load(FUENTE)
	_fuente.variation_embolden = 0.6
	_fuente.variation_transform = Transform2D(Vector2(1, 0), Vector2(-0.18, 1), Vector2.ZERO)
	EstiloPMS.poner_fondo(self, true)
	_construir()
	_mostrar("diarias")

func _process(delta: float):
	_t += delta
	_reloj += delta
	if _reloj >= 1.0:
		_reloj = 0.0
		_actualizar_renueva()
	for b in _pulsos:
		if is_instance_valid(b) and Config.animaciones:
			var k := 1.0 + 0.04 * maxf(sin(_t * 5.0), 0.0)
			b.scale = Vector2(k, k)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_volver()

func _volver():
	Partida.volver_al_origen()

func _estilo(bg: Color, borde: Color, radio := 14, grosor := 1, margen := 10.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borde
	s.set_border_width_all(grosor)
	s.set_corner_radius_all(radio)
	s.set_content_margin_all(margen)
	s.anti_aliasing = true
	return s

func _label(t: String, tam: int, color := Color.WHITE, italica := false) -> Label:
	var l := Label.new()
	l.text = t
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	if italica:
		l.add_theme_font_override("font", _fuente)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _imagen(ruta: String, tam: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(ruta) if ResourceLoader.exists(ruta) else null
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = tam
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

func _boton(texto: String, color: Color, accion: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", _fuente)
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.4))
	b.add_theme_stylebox_override("normal", _estilo(Color(color, 0.25), color, 20, 2, 8))
	b.add_theme_stylebox_override("hover", _estilo(Color(color, 0.4), color.lightened(0.2), 20, 2, 8))
	b.add_theme_stylebox_override("pressed", _estilo(Color(color, 0.55), Color.WHITE, 20, 2, 8))
	b.add_theme_stylebox_override("disabled", _estilo(Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.12), 20, 1, 8))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if accion.is_valid():
		b.pressed.connect(accion)
	return b

func _construir():
	var margen := MarginContainer.new()
	margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in [["margin_left", 28], ["margin_right", 28], ["margin_top", 14], ["margin_bottom", 16]]:
		margen.add_theme_constant_override(k[0], k[1])
	add_child(margen)
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var raiz := VBoxContainer.new()
	raiz.add_theme_constant_override("separation", 12)
	margen.add_child(raiz)

	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 14)
	raiz.add_child(barra)
	var volver := _boton("  Regresar", Color("#2A8C99"), _volver)
	volver.custom_minimum_size = Vector2(160, 46)
	if ResourceLoader.exists(ICO_VOLVER):
		volver.icon = load(ICO_VOLVER)
		volver.expand_icon = true
		volver.add_theme_constant_override("icon_max_width", 18)
	barra.add_child(volver)
	var titulos := VBoxContainer.new()
	titulos.add_theme_constant_override("separation", -4)
	titulos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var t := _label("MISIONES", 32, Color.WHITE, true)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulos.add_child(t)
	var st := _label("DIARIAS  ·  SEMANALES  ·  LOGROS", 12, C_ACENTO)
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulos.add_child(st)
	barra.add_child(titulos)
	for moneda in ["oro", "violeta"]:
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", _estilo(Color(0.02, 0.06, 0.09, 0.9), Color(1, 1, 1, 0.15), 20, 1, 6))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		chip.add_child(h)
		var ico := _imagen(ICONO_MONEDA[moneda], Vector2(26, 26))
		h.add_child(ico)
		_iconos_monedas[moneda] = ico
		var l := _label("", 16)
		l.custom_minimum_size = Vector2(64, 0)
		h.add_child(l)
		_lbl_monedas[moneda] = l
		barra.add_child(chip)
	_actualizar_monedas()

	var pest := HBoxContainer.new()
	pest.add_theme_constant_override("separation", 10)
	raiz.add_child(pest)
	for p in PESTANAS:
		var b := Button.new()
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(170, 44)
		b.add_theme_font_override("font", _fuente)
		b.add_theme_font_size_override("font_size", 15)
		b.add_theme_color_override("font_pressed_color", Color("#04151C"))
		b.add_theme_color_override("font_hover_pressed_color", Color("#04151C"))
		b.add_theme_stylebox_override("normal", _estilo(Color(0.02, 0.06, 0.09, 0.85), Color(1, 1, 1, 0.15), 22, 1, 6))
		b.add_theme_stylebox_override("hover", _estilo(Color(0.04, 0.1, 0.14, 0.9), C_ACENTO, 22, 1, 6))
		b.add_theme_stylebox_override("pressed", _estilo(C_ACENTO, C_ACENTO, 22, 1, 6))
		b.add_theme_stylebox_override("hover_pressed", _estilo(C_ACENTO, C_ACENTO, 22, 1, 6))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.icon = load(p[2]) if ResourceLoader.exists(p[2]) else null
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 20)
		b.set_meta("grupo", p[0])
		b.set_meta("texto", p[1])
		b.pressed.connect(_mostrar.bind(p[0]))
		pest.add_child(b)
		_botones_tab.append(b)
	var hueco := Control.new()
	hueco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pest.add_child(hueco)
	_lbl_renueva = _label("", 14, C_SUAVE)
	pest.add_child(_lbl_renueva)
	_btn_todo = _boton("RECLAMAR TODO", C_V, _reclamar_todo)
	_btn_todo.custom_minimum_size = Vector2(190, 44)
	pest.add_child(_btn_todo)

	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _estilo(Color(0.01, 0.04, 0.06, 0.85), Color(1, 1, 1, 0.08), 18, 1, 14))
	raiz.add_child(panel)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(_scroll)
	_lista = VBoxContainer.new()
	_lista.add_theme_constant_override("separation", 10)
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_lista)

func _actualizar_monedas():
	for m in _lbl_monedas:
		var v := Partida.fichas_de(m)
		_lbl_monedas[m].text = "∞" if Partida.FICHAS_INFINITAS else str(v)

func _actualizar_pestanas():
	for b in _botones_tab:
		var g: String = b.get_meta("grupo")
		b.set_pressed_no_signal(g == _grupo)
		var n := Misiones.pendientes(g)
		b.text = "  %s%s" % [b.get_meta("texto"), ("  (%d)" % n) if n > 0 else ""]
	_btn_todo.visible = Misiones.pendientes(_grupo) > 1
	_actualizar_renueva()

func _actualizar_renueva():
	if _grupo == "logros":
		_lbl_renueva.text = "Permanentes"
		return
	var s := Misiones.segundos_para_renovar(_grupo)
	var d := s / 86400
	var h := (s % 86400) / 3600
	var m := (s % 3600) / 60
	_lbl_renueva.text = "Se renuevan en " + ("%dd %dh" % [d, h] if d > 0 else "%dh %02dm" % [h, m])

func _mostrar(grupo: String):
	_grupo = grupo
	_pulsos.clear()
	for h in _lista.get_children():
		h.queue_free()
	var lista: Array = Misiones.GRUPOS[grupo].duplicate()
	lista.sort_custom(func(a, b): return _orden(a) < _orden(b))
	var filas: Array = []
	for m in lista:
		var f := _fila(m)
		_lista.add_child(f)
		filas.append(f)
	_actualizar_pestanas()
	_scroll.scroll_vertical = 0
	if Config.animaciones:
		await get_tree().process_frame
		for i in filas.size():
			var f: Control = filas[i]
			if not is_instance_valid(f):
				continue
			f.modulate.a = 0.0
			var tw := f.create_tween()
			tw.tween_property(f, "modulate:a", 1.0, 0.3).set_delay(i * 0.06)

func _orden(m: Dictionary) -> int:
	if Misiones.reclamada(m["id"]):
		return 2
	if Misiones.completa(m):
		return 0
	return 1

func _fila(m: Dictionary) -> PanelContainer:
	var hecha := Misiones.reclamada(m["id"])
	var lista := Misiones.completa(m) and not hecha
	var p := PanelContainer.new()
	var borde := C_V if lista else Color(1, 1, 1, 0.08)
	p.add_theme_stylebox_override("panel", _estilo(Color(1, 1, 1, 0.05) if not hecha else Color(1, 1, 1, 0.02), borde, 14, 2 if lista else 1, 14))
	if hecha:
		p.modulate = Color(1, 1, 1, 0.55)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	p.add_child(h)
	var icono := ""
	for t in PESTANAS:
		if Misiones.GRUPOS[t[0]].has(m):
			icono = t[2]
	h.add_child(_imagen(icono, Vector2(48, 48)))
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 4)
	h.add_child(v)
	v.add_child(_label(str(m["titulo"]).to_upper(), 18, Color.WHITE, true))
	v.add_child(_label(str(m["desc"]), 13, C_SUAVE))
	var prog := Misiones.progreso(m["id"])
	var meta := int(m["meta"])
	var fb := HBoxContainer.new()
	fb.add_theme_constant_override("separation", 10)
	v.add_child(fb)
	var barra := Control.new()
	barra.custom_minimum_size = Vector2(0, 10)
	barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var k := float(prog) / float(meta)
	barra.draw.connect(func():
		var s := barra.size
		barra.draw_rect(Rect2(Vector2.ZERO, s), Color(1, 1, 1, 0.1))
		barra.draw_rect(Rect2(0, 0, s.x * k, s.y), C_V if k >= 1.0 else C_ACENTO))
	fb.add_child(barra)
	var lp := _label("%d / %d" % [prog, meta], 13, Color.WHITE)
	lp.custom_minimum_size = Vector2(60, 0)
	lp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fb.add_child(lp)
	var premio := PanelContainer.new()
	premio.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	premio.add_theme_stylebox_override("panel", _estilo(Color(C_ORO, 0.08), Color(C_ORO, 0.4), 12, 1, 6))
	var hp := HBoxContainer.new()
	hp.add_theme_constant_override("separation", 4)
	premio.add_child(hp)
	var ico := _imagen(ICONO_MONEDA[str(m["moneda"])], Vector2(26, 26))
	hp.add_child(ico)
	hp.add_child(_label("x%d" % int(m["premio"]), 16, C_ORO))
	h.add_child(premio)
	var b: Button
	if hecha:
		b = _boton("✓  RECLAMADA", C_SUAVE, Callable())
		b.disabled = true
	elif lista:
		b = _boton("RECLAMAR", C_V, Callable())
		b.pressed.connect(_reclamar.bind(m, b, ico))
		b.set_meta("sonido", "victoria")
		b.resized.connect(func(): b.pivot_offset = b.size / 2.0)
		_pulsos.append(b)
	else:
		b = _boton("EN CURSO", C_ACENTO, Callable())
		b.disabled = true
	b.custom_minimum_size = Vector2(160, 46)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(b)
	return p

func _reclamar(m: Dictionary, boton: Button, ico: TextureRect):
	if not Misiones.reclamar(m):
		return
	Config.vibrar(30)
	_volar(ico, str(m["moneda"]))
	boton.disabled = true
	boton.text = "✓  RECLAMADA"
	_pulsos.erase(boton)
	await get_tree().create_timer(Config.t(0.7)).timeout
	_actualizar_monedas()
	_mostrar(_grupo)

func _reclamar_todo():
	var n := 0
	for m in Misiones.GRUPOS[_grupo]:
		if Misiones.reclamar(m):
			n += 1
	if n == 0:
		return
	Sonidos.tocar("victoria")
	Config.aviso("Has reclamado %d recompensas" % n)
	_actualizar_monedas()
	_mostrar(_grupo)

func _volar(origen: TextureRect, moneda: String):
	if not Config.animaciones or not _iconos_monedas.has(moneda):
		return
	var destino: Control = _iconos_monedas[moneda]
	for k in 5:
		var copia := TextureRect.new()
		copia.texture = origen.texture
		copia.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		copia.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		copia.size = origen.size
		copia.mouse_filter = Control.MOUSE_FILTER_IGNORE
		copia.z_index = 100
		add_child(copia)
		copia.global_position = origen.global_position + Vector2(randf_range(-20, 20), randf_range(-14, 14))
		var tw := copia.create_tween().set_parallel(true)
		tw.tween_property(copia, "global_position", destino.global_position, 0.55).set_delay(k * 0.05).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.tween_property(copia, "scale", Vector2(0.6, 0.6), 0.55).set_delay(k * 0.05)
		tw.chain().tween_callback(copia.queue_free)
	var tw2 := destino.create_tween()
	destino.pivot_offset = destino.size / 2.0
	tw2.tween_interval(0.55)
	tw2.tween_property(destino, "scale", Vector2(1.4, 1.4), 0.1)
	tw2.tween_property(destino, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
