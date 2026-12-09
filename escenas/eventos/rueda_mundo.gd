extends Control

const BANDERAS := "res://recursos/tienda/banderas/"
const PARADAS := [
	{"pais": "PAÍSES BAJOS", "bandera": "nl", "club": "ehv", "premio": 2},
	{"pais": "TURQUÍA", "bandera": "tr", "club": "fenerbachko", "premio": 2},
	{"pais": "ARGENTINA", "bandera": "ar", "club": "river_plate", "premio": 3},
	{"pais": "ITALIA", "bandera": "it", "club": "milan", "premio": 3},
	{"pais": "INGLATERRA", "bandera": "gb-eng", "club": "gallos", "premio": 4},
	{"pais": "ALEMANIA", "bandera": "de", "club": "bayerns", "premio": 5},
	{"pais": "ESPAÑA", "bandera": "es", "club": "rials", "premio": 6},
	{"pais": "FRANCIA", "bandera": "fr", "club": "pgs", "premio": 8},
]
const PREMIO_VUELTA := 20

var _mapa: Control
var _nodos: Array = []
var _panel: VBoxContainer
var _t := 0.0
var _ocupado := false
var _parada := 0
var _vuelta := 1

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	EstiloEventos.fondo(self)
	_parada = int(EventosDatos.leer("rueda_parada", 0))
	_vuelta = int(EventosDatos.leer("rueda_vuelta", 1))
	var v := EstiloEventos.raiz(self, "RUEDA POR EL MUNDO", "VUELTA %d  ·  GANA EN CADA PAÍS PARA SEGUIR TU GIRA" % _vuelta, _volver)
	_mapa = Control.new()
	_mapa.custom_minimum_size = Vector2(0, 190)
	_mapa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mapa.draw.connect(_dibujar_ruta)
	_mapa.resized.connect(_colocar_nodos)
	v.add_child(_mapa)
	for i in PARADAS.size():
		var n := _nodo(i)
		_mapa.add_child(n)
		_nodos.append(n)
	_panel = VBoxContainer.new()
	_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_panel)
	_armar_panel()
	await get_tree().process_frame
	_colocar_nodos()
	EstiloEventos.entrada(_nodos)

func _process(delta: float):
	_t += delta
	if _parada < _nodos.size() and Config.animaciones:
		var n: Control = _nodos[_parada]
		var k := 1.0 + 0.07 * sin(_t * 4.0)
		n.scale = Vector2(k, k)
	_mapa.queue_redraw()

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if not _ocupado:
			_volver()

func _volver():
	Transicion.ir("res://escenas/eventos/eventos.tscn")

func _posicion(i: int) -> Vector2:
	var s := _mapa.size
	var x := s.x * (0.06 + 0.88 * i / float(PARADAS.size() - 1))
	var y := s.y * (0.42 + 0.22 * sin(i * 1.3))
	return Vector2(x, y)

func _dibujar_ruta():
	for i in PARADAS.size() - 1:
		var a := _posicion(i)
		var b := _posicion(i + 1)
		var hecho := i < _parada
		var pasos := 14
		for k in pasos:
			if k % 2 == 1:
				continue
			var p0 := a.lerp(b, float(k) / pasos)
			var p1 := a.lerp(b, float(k + 1) / pasos)
			_mapa.draw_line(p0, p1, EstiloPMS.C_ACENTO if hecho else Color(1, 1, 1, 0.25), 4.0 if hecho else 3.0, true)
	if _parada < PARADAS.size():
		var c := _posicion(_parada)
		var r := 46.0 + 8.0 * fmod(_t * 0.8, 1.0)
		_mapa.draw_arc(c, r, 0, TAU, 40, Color(EstiloPMS.C_ACENTO, 1.0 - fmod(_t * 0.8, 1.0)), 3.0, true)

func _nodo(i: int) -> Control:
	var p: Dictionary = PARADAS[i]
	var hecho := i < _parada
	var actual := i == _parada
	var c := VBoxContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_theme_constant_override("separation", 2)
	c.custom_minimum_size = Vector2(96, 0)
	var marco := PanelContainer.new()
	marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marco.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var borde := EstiloPMS.C_ACENTO if hecho else (Color.WHITE if actual else Color(1, 1, 1, 0.25))
	marco.add_theme_stylebox_override("panel", EstiloEventos.estilo(Color(0.05, 0.03, 0.14, 0.95), borde, 10, 3, 4))
	var b := EstiloEventos.imagen(BANDERAS + str(p["bandera"]) + ".png", Vector2(64, 42))
	marco.add_child(b)
	c.add_child(marco)
	c.add_child(EstiloEventos.label(str(p["pais"]), 11, Color.WHITE if (hecho or actual) else Color(1, 1, 1, 0.45), false, HORIZONTAL_ALIGNMENT_CENTER))
	if hecho:
		c.add_child(EstiloEventos.label("✓ SUPERADA", 10, EstiloPMS.C_ACENTO, true, HORIZONTAL_ALIGNMENT_CENTER))
	elif actual:
		c.add_child(EstiloEventos.label("AHORA", 10, EstiloEventos.C_ORO, true, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		c.add_child(EstiloEventos.label("PARADA %d" % (i + 1), 10, Color(1, 1, 1, 0.4), false, HORIZONTAL_ALIGNMENT_CENTER))
	return c

func _colocar_nodos():
	for i in _nodos.size():
		var n: Control = _nodos[i]
		n.reset_size()
		n.position = _posicion(i) - Vector2(n.size.x / 2.0, 30)
		n.pivot_offset = Vector2(n.size.x / 2.0, 30)

func _rival(i: int) -> Dictionary:
	var eq := SimuladorPartido.crear_equipo(str(PARADAS[i]["club"]))
	var ajuste := -9.0 + i * 1.4 + (_vuelta - 1) * 2.5
	var f: Dictionary = eq["fuerza"]
	for k in ["ataque", "medio", "defensa"]:
		f[k] = float(f[k]) + ajuste
	return eq

func _armar_panel():
	for h in _panel.get_children():
		h.queue_free()
	var centro := CenterContainer.new()
	centro.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel.add_child(centro)
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(760, 0)
	p.add_theme_stylebox_override("panel", EstiloEventos.estilo(Color(0.05, 0.03, 0.14, 0.92), Color(EstiloEventos.C_MORADO, 0.6), 22, 2, 20))
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	if _parada >= PARADAS.size():
		v.add_child(EstiloEventos.label("¡VUELTA AL MUNDO COMPLETADA!", 28, EstiloEventos.C_ORO, true, HORIZONTAL_ALIGNMENT_CENTER))
		v.add_child(EstiloEventos.label("Has ganado en los 8 países. La siguiente vuelta será más difícil.", 15, EstiloEventos.C_LILA, false, HORIZONTAL_ALIGNMENT_CENTER))
		var nb := EstiloEventos.boton("EMPEZAR VUELTA %d" % (_vuelta + 1), EstiloEventos.C_V, _nueva_vuelta, 20)
		nb.custom_minimum_size = Vector2(0, 58)
		v.add_child(nb)
		return
	var pa: Dictionary = PARADAS[_parada]
	var rival := str(pa["club"])
	var cab := HBoxContainer.new()
	cab.alignment = BoxContainer.ALIGNMENT_CENTER
	cab.add_theme_constant_override("separation", 10)
	cab.add_child(EstiloEventos.imagen(BANDERAS + str(pa["bandera"]) + ".png", Vector2(36, 24)))
	cab.add_child(EstiloEventos.label("PARADA %d DE %d  ·  %s" % [_parada + 1, PARADAS.size(), pa["pais"]], 16, EstiloEventos.C_LILA, true, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(cab)
	var f := HBoxContainer.new()
	f.alignment = BoxContainer.ALIGNMENT_CENTER
	f.add_theme_constant_override("separation", 30)
	v.add_child(f)
	var mi := SimuladorPartido.crear_equipo(SimuladorPartido.MI_CLUB)
	for k in 3:
		if k == 1:
			f.add_child(EstiloEventos.label("VS", 44, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER))
			continue
		var col := VBoxContainer.new()
		col.custom_minimum_size = Vector2(220, 0)
		var id := SimuladorPartido.MI_CLUB if k == 0 else rival
		col.add_child(EstiloEventos.imagen("res://recursos/imagenes/iconos/icono_app.png" if k == 0 else Equipos.CARPETA_LOGOS + id + ".png", Vector2(0, 96)))
		col.add_child(EstiloEventos.label("MI CLUB" if k == 0 else Equipos.nombre(rival).to_upper(), 18, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER))
		var media := int(mi["media"]) if k == 0 else Equipos.media(rival) + (_vuelta - 1) * 2
		col.add_child(EstiloEventos.label("MEDIA %d" % media, 13, EstiloEventos.C_LILA, false, HORIZONTAL_ALIGNMENT_CENTER))
		f.add_child(col)
	var premio := HBoxContainer.new()
	premio.alignment = BoxContainer.ALIGNMENT_CENTER
	premio.add_theme_constant_override("separation", 8)
	premio.add_child(EstiloEventos.label("RECOMPENSA", 13, EstiloEventos.C_LILA))
	premio.add_child(EstiloEventos.imagen("res://recursos/tienda/tokens/token_icono_mini.png", Vector2(26, 26)))
	premio.add_child(EstiloEventos.label("x%d" % (int(pa["premio"]) + _vuelta - 1), 18, EstiloEventos.C_ORO, true))
	premio.add_child(EstiloEventos.imagen(str(Premios.TIPOS["xp"]["img"]), Vector2(24, 24)))
	premio.add_child(EstiloEventos.label("+%d XP DEL PASE" % PaseEvento.XP_RUEDA_PARADA, 15, EstiloEventos.C_LILA, true))
	v.add_child(premio)
	var jugar := EstiloEventos.boton("JUGAR PARTIDO", EstiloEventos.C_V, _jugar, 22)
	jugar.custom_minimum_size = Vector2(0, 60)
	v.add_child(jugar)

func _jugar():
	if _ocupado:
		return
	_ocupado = true
	var mi := SimuladorPartido.crear_equipo(SimuladorPartido.MI_CLUB)
	var rival := _rival(_parada)
	var sim := SimuladorPartido.new(mi, rival)
	var res := sim.simular()
	var g: Array = res["goles"]
	var gana := int(g[0]) > int(g[1])
	var penales := ""
	if int(g[0]) == int(g[1]):
		var a := randi_range(3, 5)
		var b := randi_range(2, 5)
		if a == b:
			b -= 1
		gana = a > b
		penales = "Penaltis %d - %d" % [a, b]
	Musica.amortiguar(true)
	await _mostrar_resultado(int(g[0]), int(g[1]), str(PARADAS[_parada]["club"]), gana, penales)
	Musica.amortiguar(false)
	if gana:
		var premio := int(PARADAS[_parada]["premio"]) + _vuelta - 1
		Partida.ganar_fichas("oro", premio)
		_parada += 1
		EventosDatos.guardar("rueda_parada", _parada)
		Misiones.registrar("rueda_parada")
		PaseEvento.ganar_xp(PaseEvento.XP_RUEDA_PARADA)
		if _parada >= PARADAS.size():
			Partida.ganar_fichas("violeta", PREMIO_VUELTA)
			Misiones.registrar("rueda_completa")
			PaseEvento.ganar_xp(PaseEvento.XP_RUEDA_VUELTA)
			Config.aviso("¡Vuelta al mundo completada! +%d fichas" % PREMIO_VUELTA)
		Transicion.ir("res://escenas/eventos/rueda_mundo.tscn")
	else:
		_ocupado = false

func _mostrar_resultado(gl: int, gv: int, rival: String, gana: bool, penales: String):
	var capa := Control.new()
	capa.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(capa)
	capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var velo := ColorRect.new()
	velo.color = Color(0.02, 0.01, 0.08, 0.85)
	capa.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centro := CenterContainer.new()
	capa.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(640, 0)
	p.add_theme_stylebox_override("panel", EstiloEventos.estilo(Color(0.06, 0.03, 0.16, 0.98), EstiloEventos.C_MORADO, 24, 2, 26))
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	var reloj := EstiloEventos.label("0'", 18, EstiloEventos.C_V, true, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(reloj)
	var f := HBoxContainer.new()
	f.alignment = BoxContainer.ALIGNMENT_CENTER
	f.add_theme_constant_override("separation", 26)
	v.add_child(f)
	f.add_child(EstiloEventos.imagen("res://recursos/imagenes/iconos/icono_app.png", Vector2(90, 90)))
	var marcador := EstiloEventos.label("0 - 0", 64, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
	marcador.custom_minimum_size = Vector2(220, 0)
	f.add_child(marcador)
	f.add_child(EstiloEventos.imagen(Equipos.CARPETA_LOGOS + rival + ".png", Vector2(90, 90)))
	var titulo := EstiloEventos.label("", 26, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
	titulo.modulate.a = 0.0
	v.add_child(titulo)
	var dur := 2.6 if Config.animaciones else 0.2
	var t := 0.0
	var a := 0
	var b := 0
	var min_a: Array = []
	var min_b: Array = []
	for k in gl:
		min_a.append(randi_range(3, 88))
	for k in gv:
		min_b.append(randi_range(3, 88))
	while t < dur:
		await get_tree().process_frame
		t += get_process_delta_time()
		var m := int(90.0 * t / dur)
		reloj.text = "%d'" % m
		var na := min_a.filter(func(x): return x <= m).size()
		var nb := min_b.filter(func(x): return x <= m).size()
		if na != a or nb != b:
			a = na
			b = nb
			marcador.text = "%d - %d" % [a, b]
			marcador.pivot_offset = marcador.size / 2.0
			marcador.scale = Vector2(1.3, 1.3)
			marcador.create_tween().tween_property(marcador, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
			Sonidos.tocar("gol", true, -4.0)
	reloj.text = "FINAL" + ("  ·  " + penales if penales != "" else "")
	marcador.text = "%d - %d" % [gl, gv]
	titulo.text = "¡VICTORIA! SIGUIENTE PAÍS" if gana else "ELIMINADO · INTÉNTALO DE NUEVO"
	titulo.add_theme_color_override("font_color", EstiloEventos.C_V if gana else EstiloEventos.C_D)
	create_tween().tween_property(titulo, "modulate:a", 1.0, 0.3)
	Sonidos.tocar("victoria" if gana else "silbato")
	var cont := EstiloEventos.boton("CONTINUAR", EstiloEventos.C_MORADO, Callable(), 18)
	cont.custom_minimum_size = Vector2(0, 54)
	v.add_child(cont)
	await cont.pressed
	capa.queue_free()

func _nueva_vuelta():
	_vuelta += 1
	_parada = 0
	EventosDatos.guardar("rueda_vuelta", _vuelta)
	EventosDatos.guardar("rueda_parada", 0)
	Transicion.ir("res://escenas/eventos/rueda_mundo.tscn")
