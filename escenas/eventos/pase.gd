extends Control

const ANCHO_COL := 118.0
const C_PREMIUM := Color("#3FD8E2")

var _cuerpo: VBoxContainer
var _scroll: ScrollContainer
var _lbl_gemas: Label
var _t := 0.0
var _disponibles: Array = []
var _ocupado := false

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	EstiloEventos.fondo(self)
	var v := EstiloEventos.raiz(self, PaseEvento.NOMBRE, "SUBE DE NIVEL JUGANDO LA RUEDA, EL ARCADE Y LA RULETA  ·  %d NIVELES" % PaseEvento.NIVELES, _volver)
	_lbl_gemas = EstiloEventos.monedero(v)
	_cuerpo = VBoxContainer.new()
	_cuerpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cuerpo.add_theme_constant_override("separation", 12)
	v.add_child(_cuerpo)
	_armar()
	await get_tree().process_frame
	_ir_al_nivel(false)
	EstiloEventos.entrada(_cuerpo.get_children())

func _process(delta: float):
	_t += delta
	if not Config.animaciones:
		return
	var k := 1.0 + 0.04 * sin(_t * 5.0)
	for b in _disponibles:
		if is_instance_valid(b):
			b.scale = Vector2(k, k)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if not _ocupado:
			_volver()

func _volver():
	Transicion.ir("res://escenas/eventos/eventos.tscn")

func _armar():
	for h in _cuerpo.get_children():
		h.queue_free()
	_disponibles.clear()
	_lbl_gemas.text = str(Partida.objeto("gemas"))
	_cuerpo.add_child(_cabecera())
	_cuerpo.add_child(_pista())

func _cabecera() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", EstiloEventos.estilo(Color(0.05, 0.03, 0.14, 0.92), Color(EstiloEventos.C_MORADO, 0.6), 20, 2, 14))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	p.add_child(h)
	var insignia := PanelContainer.new()
	insignia.custom_minimum_size = Vector2(78, 78)
	insignia.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sti := EstiloEventos.estilo(Color("#2A0F5C"), EstiloEventos.C_ORO, 39, 3, 0)
	sti.shadow_color = Color(EstiloEventos.C_ORO, 0.35)
	sti.shadow_size = 12
	insignia.add_theme_stylebox_override("panel", sti)
	var iv := VBoxContainer.new()
	iv.alignment = BoxContainer.ALIGNMENT_CENTER
	iv.add_theme_constant_override("separation", -6)
	iv.add_child(EstiloEventos.label("NIVEL", 10, EstiloEventos.C_LILA, false, HORIZONTAL_ALIGNMENT_CENTER))
	iv.add_child(EstiloEventos.label(str(PaseEvento.nivel()), 34, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER))
	insignia.add_child(iv)
	h.add_child(insignia)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 6)
	h.add_child(info)
	var t1 := HBoxContainer.new()
	var tit := EstiloEventos.label("NIVEL %d DE %d" % [PaseEvento.nivel(), PaseEvento.NIVELES], 20, Color.WHITE, true)
	tit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t1.add_child(tit)
	var xp_txt := "PASE COMPLETADO" if PaseEvento.completo() else "%d / %d XP" % [PaseEvento.xp() % PaseEvento.XP_NIVEL, PaseEvento.XP_NIVEL]
	t1.add_child(EstiloEventos.label(xp_txt, 14, EstiloEventos.C_ORO, true))
	info.add_child(t1)
	info.add_child(EstiloEventos.barra(PaseEvento.progreso(), EstiloEventos.C_MORADO.lightened(0.2), 14.0))
	var ayuda := "Rueda: +%d XP por país  ·  Arcade: +%d XP por gol  ·  Ruleta: +%d XP por giro" % [PaseEvento.XP_RUEDA_PARADA, PaseEvento.XP_GOL_ARCADE, PaseEvento.XP_GIRO]
	info.add_child(EstiloEventos.label(ayuda, 11, EstiloEventos.C_LILA))
	var der := VBoxContainer.new()
	der.alignment = BoxContainer.ALIGNMENT_CENTER
	der.add_theme_constant_override("separation", 8)
	der.custom_minimum_size = Vector2(250, 0)
	h.add_child(der)
	if PaseEvento.premium():
		var ok := PanelContainer.new()
		ok.add_theme_stylebox_override("panel", EstiloEventos.estilo(Color(C_PREMIUM, 0.2), C_PREMIUM, 22, 2, 8))
		ok.add_child(EstiloEventos.label("✓ PREMIUM ACTIVO", 15, C_PREMIUM, true, HORIZONTAL_ALIGNMENT_CENTER))
		der.add_child(ok)
	else:
		var bp := EstiloEventos.boton("ACTIVAR PREMIUM  ·  %d" % PaseEvento.PRECIO_PREMIUM, C_PREMIUM, _comprar_premium, 15)
		bp.icon = Premios.textura("gemas")
		bp.expand_icon = true
		bp.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		bp.add_theme_constant_override("icon_max_width", 22)
		bp.custom_minimum_size = Vector2(0, 46)
		der.add_child(bp)
	var pend := PaseEvento.pendientes()
	var bt := EstiloEventos.boton("RECLAMAR TODO (%d)" % pend if pend > 0 else "NADA QUE RECLAMAR", EstiloEventos.C_V, _reclamar_todo, 15)
	bt.custom_minimum_size = Vector2(0, 44)
	bt.disabled = pend == 0
	der.add_child(bt)
	return p

func _pista() -> HBoxContainer:
	var fila := HBoxContainer.new()
	fila.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fila.add_theme_constant_override("separation", 10)
	var etiquetas := VBoxContainer.new()
	etiquetas.custom_minimum_size = Vector2(104, 0)
	etiquetas.add_theme_constant_override("separation", 8)
	fila.add_child(etiquetas)
	var hueco := Control.new()
	hueco.custom_minimum_size = Vector2(0, 30)
	etiquetas.add_child(hueco)
	etiquetas.add_child(_etiqueta_fila("GRATIS", "Para todos", EstiloEventos.C_LILA, ""))
	etiquetas.add_child(_etiqueta_fila("PREMIUM", "Pase del evento", C_PREMIUM, str(Premios.TIPOS["premium"]["img"])))
	_scroll = ScrollContainer.new()
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	var hb := _scroll.get_h_scroll_bar()
	hb.custom_minimum_size = Vector2(0, 8)
	hb.add_theme_stylebox_override("scroll", EstiloEventos.estilo(Color(1, 1, 1, 0.06), Color(0, 0, 0, 0), 4, 0, 0))
	for k in ["grabber", "grabber_highlight", "grabber_pressed"]:
		hb.add_theme_stylebox_override(k, EstiloEventos.estilo(Color(EstiloEventos.C_MORADO, 0.8 if k == "grabber" else 1.0), Color(0, 0, 0, 0), 4, 0, 0))
	fila.add_child(_scroll)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 8)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var hueco_barra := MarginContainer.new()
	hueco_barra.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hueco_barra.add_theme_constant_override("margin_bottom", 14)
	hueco_barra.add_child(cols)
	_scroll.add_child(hueco_barra)
	for n in range(1, PaseEvento.NIVELES + 1):
		cols.add_child(_columna(n))
	return fila

func _etiqueta_fila(titulo: String, sub: String, color: Color, icono: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", EstiloEventos.estilo(Color(color, 0.12), Color(color, 0.55), 16, 2, 8))
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	p.add_child(v)
	if icono != "":
		v.add_child(EstiloEventos.imagen(icono, Vector2(0, 40)))
	v.add_child(EstiloEventos.label(titulo, 15, color, true, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(EstiloEventos.label(sub, 10, Color(1, 1, 1, 0.6), false, HORIZONTAL_ALIGNMENT_CENTER))
	if titulo == "PREMIUM" and not PaseEvento.premium():
		v.add_child(EstiloEventos.label("BLOQUEADO", 10, EstiloEventos.C_D, true, HORIZONTAL_ALIGNMENT_CENTER))
	return p

func _columna(n: int) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.custom_minimum_size = Vector2(ANCHO_COL, 0)
	c.add_theme_constant_override("separation", 8)
	var alcanzado := n <= PaseEvento.nivel()
	var actual := n == PaseEvento.nivel() + 1
	var nv := PanelContainer.new()
	nv.custom_minimum_size = Vector2(0, 30)
	var col_nv := EstiloEventos.C_ORO if alcanzado else (EstiloEventos.C_MORADO if actual else Color(1, 1, 1, 0.2))
	nv.add_theme_stylebox_override("panel", EstiloEventos.estilo(Color(col_nv, 0.3 if alcanzado else 0.12), col_nv, 15, 2, 2))
	nv.add_child(EstiloEventos.label("NIVEL %d" % n, 12, Color.WHITE if (alcanzado or actual) else Color(1, 1, 1, 0.5), true, HORIZONTAL_ALIGNMENT_CENTER))
	c.add_child(nv)
	c.add_child(_casilla(n, false))
	c.add_child(_casilla(n, true))
	return c

func _casilla(n: int, de_premium: bool) -> Button:
	var r: Array = PaseEvento.recompensa(n, de_premium)
	var tipo := str(r[0])
	var cant := int(r[1])
	var reclamada := PaseEvento.reclamada(n, de_premium)
	var disponible := PaseEvento.disponible(n, de_premium)
	var bloqueada := de_premium and not PaseEvento.premium()
	var alcanzado := n <= PaseEvento.nivel()
	var color := Premios.color(tipo)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(ANCHO_COL, 112)
	b.set_meta("sin_sonido", not disponible)
	var borde := EstiloEventos.C_ORO if disponible else (Color(color, 0.5) if alcanzado else Color(1, 1, 1, 0.14))
	var fondo := Color(0.05, 0.03, 0.14, 0.92) if not de_premium else Color(0.02, 0.1, 0.16, 0.92)
	var st := EstiloEventos.estilo(fondo, borde, 16, 3 if disponible else 2, 6)
	if disponible:
		st.shadow_color = Color(EstiloEventos.C_ORO, 0.45)
		st.shadow_size = 10
	for k in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(k, st)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	b.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	var ico := EstiloEventos.imagen(str(Premios.TIPOS[tipo]["img"]), Vector2(0, 54))
	ico.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(ico)
	v.add_child(EstiloEventos.label(Premios.corto(tipo, cant), 15, EstiloEventos.C_ORO if tipo in ["jugador", "sobre80"] else Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER))
	var estado := ""
	var c_estado := EstiloEventos.C_LILA
	if reclamada:
		estado = "✓ RECLAMADO"
		c_estado = EstiloEventos.C_V
	elif disponible:
		estado = "¡RECLAMAR!"
		c_estado = EstiloEventos.C_ORO
	elif bloqueada:
		estado = "PREMIUM"
		c_estado = C_PREMIUM
	else:
		estado = "NIVEL %d" % n
		c_estado = Color(1, 1, 1, 0.4)
	v.add_child(EstiloEventos.label(estado, 10, c_estado, true, HORIZONTAL_ALIGNMENT_CENTER))
	if reclamada or not alcanzado or bloqueada:
		ico.modulate = Color(1, 1, 1, 0.38 if reclamada else 0.55)
	b.tooltip_text = Premios.nombre(tipo, cant)
	b.pressed.connect(_pulsar.bind(n, de_premium))
	if disponible:
		b.resized.connect(func(): b.pivot_offset = b.size / 2.0)
		_disponibles.append(b)
	return b

func _pulsar(n: int, de_premium: bool):
	if _ocupado:
		return
	if not PaseEvento.disponible(n, de_premium):
		var r: Array = PaseEvento.recompensa(n, de_premium)
		if PaseEvento.reclamada(n, de_premium):
			Config.aviso("Ya reclamaste esta recompensa")
		elif de_premium and not PaseEvento.premium():
			Config.aviso("Activa el pase premium para conseguir: %s" % Premios.nombre(str(r[0]), int(r[1])))
		else:
			Config.aviso("Llega al nivel %d para conseguir: %s" % [n, Premios.nombre(str(r[0]), int(r[1]))])
		return
	_ocupado = true
	var tipo := str(PaseEvento.recompensa(n, de_premium)[0])
	var premio := PaseEvento.reclamar(n, de_premium)
	Misiones.registrar("pase_reclamar")
	Sonidos.tocar("victoria")
	Config.vibrar(60)
	await EstiloEventos.modal_premio(self, premio, Premios.color(tipo), "NIVEL %d  ·  %s" % [n, "PREMIUM" if de_premium else "GRATIS"], tipo in ["jugador", "sobre80"])
	_ocupado = false
	_rehacer()

func _reclamar_todo():
	if _ocupado:
		return
	_ocupado = true
	var total := 0
	var cartas: Array = []
	for n in range(1, PaseEvento.nivel() + 1):
		for de_premium in [false, true]:
			if PaseEvento.disponible(n, de_premium):
				var premio := PaseEvento.reclamar(n, de_premium)
				total += 1
				if bool(premio.get("carta", false)):
					cartas.append(premio)
	if total > 0:
		Sonidos.tocar("victoria")
		Config.vibrar(80)
		Config.aviso("%d recompensas reclamadas" % total)
		Misiones.registrar("pase_reclamar", total)
	for premio in cartas:
		await EstiloEventos.modal_premio(self, premio, EstiloEventos.C_ORO, "RECOMPENSA DEL PASE", true)
	_ocupado = false
	_rehacer()

func _comprar_premium():
	if _ocupado:
		return
	if PaseEvento.comprar_premium():
		Sonidos.tocar("victoria")
		Config.vibrar(100)
		Config.aviso("¡Pase premium activado!")
		_rehacer()
	else:
		Sonidos.tocar("error")
		Config.aviso("Necesitas %d gemas (tienes %d)" % [PaseEvento.PRECIO_PREMIUM, Partida.objeto("gemas")])

func _rehacer():
	var desplaz := _scroll.scroll_horizontal if is_instance_valid(_scroll) else 0
	_armar()
	await get_tree().process_frame
	_scroll.scroll_horizontal = desplaz

func _ir_al_nivel(animado: bool):
	var objetivo := maxi(0, int((PaseEvento.nivel() - 1) * (ANCHO_COL + 8.0)))
	if animado and Config.animaciones:
		create_tween().tween_property(_scroll, "scroll_horizontal", objetivo, 0.5).set_trans(Tween.TRANS_CUBIC)
	else:
		_scroll.scroll_horizontal = objetivo
