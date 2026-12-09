extends Control

const DIR := "res://recursos/imagenes/carrera_dt/"
const FUENTE := "res://recursos/fuentes/Montserrat-SemiBold.ttf"
const BASE := Vector2(1721, 914)
const C_AZUL := Color("#1E8BFF")
const C_CYAN := Color("#3FD8E2")
const C_GRIS := Color("#9FB3C2")
const C_CLARO := Color("#D6E4F0")
const C_V := Color("#34D46A")
const C_D := Color("#FF5A64")
const C_ORO := Color("#F2B705")

var _fuente: FontVariation
var _fuente_normal: Font
var _lienzo: Control
var _hub: Control
var _capa_modal: Control
var _modal: Control
var _ocupado := false
var _boton_jugar: TextureButton
var _brillo_jugar: Panel
var _t := 0.0

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fuente = FontVariation.new()
	_fuente.base_font = load(FUENTE)
	_fuente.variation_embolden = 0.7
	_fuente.variation_transform = Transform2D(Vector2(1, 0), Vector2(-0.2, 1), Vector2.ZERO)
	_fuente_normal = load(FUENTE)
	EstiloPMS.poner_fondo(self)
	_crear_destellos()
	_lienzo = Control.new()
	_lienzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_lienzo)
	_capa_modal = Control.new()
	_capa_modal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_capa_modal)
	_capa_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_encajar)
	_encajar()
	CarreraDT.cargar()
	if CarreraDT.hay_partida():
		_armar_hub()
	else:
		_armar_creacion()

func _encajar():
	EstiloPMS.encajar(_lienzo, BASE, 6.0)

func _process(delta: float):
	_t += delta
	if is_instance_valid(_boton_jugar) and _boton_jugar.visible and Config.animaciones:
		var s := 1.0 + 0.015 * sin(_t * 3.0)
		_boton_jugar.scale = Vector2(s, s)
		if is_instance_valid(_brillo_jugar):
			_brillo_jugar.modulate.a = 0.35 + 0.35 * sin(_t * 3.0)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _ocupado:
			return
		if is_instance_valid(_modal):
			_cerrar_modal()
		else:
			_volver()

func _volver():
	Transicion.ir("res://escenas/carrera/carrera.tscn")

func _crear_destellos():
	var d := Control.new()
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.draw.connect(func():
		var s := d.size
		d.draw_colored_polygon(PackedVector2Array([Vector2(s.x * 0.55, 0), Vector2(s.x * 0.72, 0), Vector2(s.x * 0.38, s.y), Vector2(s.x * 0.21, s.y)]), Color(0.3, 0.85, 0.95, 0.045))
		d.draw_colored_polygon(PackedVector2Array([Vector2(s.x * 0.86, 0), Vector2(s.x * 0.9, 0), Vector2(s.x * 0.62, s.y), Vector2(s.x * 0.58, s.y)]), Color(0.3, 0.85, 0.95, 0.055))
		d.draw_rect(Rect2(0, 0, s.x, s.y), Color(0.0, 0.03, 0.05, 0.3)))
	d.resized.connect(d.queue_redraw)
	add_child(d)
	d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _en(n: Control, x0: float, y0: float, x1: float, y1: float, padre: Control = null):
	var p := padre if padre else _hub
	if n.get_parent() == null:
		p.add_child(n)
	n.set_anchors_preset(Control.PRESET_TOP_LEFT)
	n.position = Vector2(x0, y0)
	n.size = Vector2(x1 - x0, y1 - y0)
	return n

func _tex(nombre: String) -> Texture2D:
	var r := DIR + nombre + ".png"
	return load(r) if ResourceLoader.exists(r) else null

static func dinero(v: float) -> String:
	return ("%.1f M€" % v).replace(".", ",")

func _titulo_panel(texto: String, x0: float, y0: float, x1: float, padre: Control, tam := 36):
	var barra := ColorRect.new()
	barra.color = C_AZUL
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_en(barra, x0, y0 + 8, x0 + 8, y0 + 50, padre)
	_en(_suelto(texto, tam), x0 + 22, y0, x1, y0 + 58, padre)

func _boton_img(nombre: String, accion: Callable) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = _tex(nombre)
	b.texture_pressed = _tex(nombre + "_pulsado")
	b.texture_hover = b.texture_normal
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(accion)
	b.resized.connect(func(): b.pivot_offset = b.size / 2.0)
	if nombre == "volver":
		b.set_meta("sonido", "atras")
		b.flip_h = true
	return b

func _panel(nombre := "panel") -> NinePatchRect:
	var p := NinePatchRect.new()
	p.texture = _tex(nombre)
	if nombre == "pastilla":
		p.patch_margin_left = 80
		p.patch_margin_right = 100
		p.patch_margin_top = 50
		p.patch_margin_bottom = 50
	else:
		p.patch_margin_left = 50
		p.patch_margin_right = 70
		p.patch_margin_top = 60
		p.patch_margin_bottom = 70
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

func _l(texto: String, tam: int, color := Color.WHITE, alinear := HORIZONTAL_ALIGNMENT_LEFT, italica := true) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = alinear
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", _fuente if italica else _fuente_normal)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 3)
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _parrafo(texto: String, tam: int, color := Color.WHITE, alinear := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := _l(texto, tam, color, alinear, false)
	l.clip_text = false
	l.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _suelto(texto: String, tam: int, color := Color.WHITE, alinear := HORIZONTAL_ALIGNMENT_LEFT, italica := true) -> Label:
	var l := _l(texto, tam, color, alinear, italica)
	l.clip_text = false
	l.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	return l

func _escudo(id: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = Equipos.logo(id) if id != "" else null
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

func _imagen(nombre: String, alfa := 1.0) -> TextureRect:
	var t := TextureRect.new()
	t.texture = _tex(nombre)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.modulate.a = alfa
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

func _estilo(bg: Color, borde: Color, radio := 14, grosor := 2, margen := 14.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borde
	s.set_border_width_all(grosor)
	s.set_corner_radius_all(radio)
	s.set_content_margin_all(margen)
	s.anti_aliasing = true
	return s

func _boton(texto: String, accion: Callable, color := C_CYAN, tam := 26) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", _fuente)
	b.add_theme_font_size_override("font_size", tam)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.35))
	var st := _estilo(Color(0.01, 0.015, 0.025, 0.97), Color(0.86, 0.89, 0.93), 40, 4)
	st.shadow_color = Color(color, 0.25)
	st.shadow_size = 10
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", _estilo(Color(0.04, 0.07, 0.1, 0.97), color, 40, 4))
	b.add_theme_stylebox_override("pressed", _estilo(Color(0, 0, 0, 1), color.lightened(0.3), 40, 4))
	b.add_theme_stylebox_override("disabled", _estilo(Color(0.05, 0.05, 0.06, 0.8), Color(0.35, 0.37, 0.4), 40, 3))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(accion)
	return b

func _entrada(nodos: Array):
	if not Config.animaciones:
		return
	for i in nodos.size():
		var n: Control = nodos[i]
		var destino := n.position
		n.modulate.a = 0.0
		n.position.y += 34.0 if i % 2 == 0 else -34.0
		var tw := n.create_tween().set_parallel(true)
		tw.tween_property(n, "modulate:a", 1.0, 0.35).set_delay(0.04 + i * 0.04)
		tw.tween_property(n, "position", destino, 0.55).set_delay(0.04 + i * 0.04).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _nuevo_hub() -> Control:
	if is_instance_valid(_hub):
		_hub.queue_free()
	_hub = Control.new()
	_hub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lienzo.add_child(_hub)
	_hub.position = Vector2.ZERO
	_hub.size = BASE
	return _hub

func _armar_hub():
	_nuevo_hub()
	var d: Dictionary = CarreraDT.datos
	var propio := str(d["equipo"])
	var nodos: Array = []
	nodos.append(_en(_boton_img("volver", _volver), 16, 17, 153, 123))

	var cab: Control = _en(_panel("pastilla"), 188, 17, 1413, 125)
	nodos.append(cab)
	_en(_escudo(propio), 32, 16, 102, 92, cab)
	_en(_l(str(d["nombre"]).to_upper(), 36), 122, 8, 740, 56, cab)
	_en(_l("%d AÑOS  |  %s" % [int(d["edad"]), Equipos.nombre(propio).to_upper()], 27, C_CLARO), 122, 52, 740, 98, cab)
	_en(_l("OBJETIVO", 17, C_CYAN, HORIZONTAL_ALIGNMENT_RIGHT), 740, 18, 1135, 46, cab)
	_en(_l(CarreraDT.objetivo().to_upper(), 23, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT), 740, 44, 1135, 90, cab)

	var tem: Control = _en(_panel("pastilla"), 1428, 17, 1703, 125)
	nodos.append(tem)
	var jor := mini(int(d["jornada"]) + 1, CarreraDT.jornadas_totales())
	_en(_l("TEMPORADA %d" % int(d["temporada"]), 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER), 18, 12, 252, 56, tem)
	_en(_l("JORNADA %d/%d" % [jor, CarreraDT.jornadas_totales()], 22, C_CLARO, HORIZONTAL_ALIGNMENT_CENTER), 18, 52, 252, 96, tem)

	var grande: Control = _en(_panel(), 12, 134, 706, 665)
	nodos.append(grande)
	_contenido_partido(grande)
	_brillo_jugar = Panel.new()
	var sg := StyleBoxFlat.new()
	sg.bg_color = Color(0, 0, 0, 0)
	sg.set_corner_radius_all(50)
	sg.shadow_color = Color(C_AZUL, 0.55)
	sg.shadow_size = 26
	_brillo_jugar.add_theme_stylebox_override("panel", sg)
	_brillo_jugar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_en(_brillo_jugar, 92, 496, 634, 578)
	_boton_jugar = _boton_img("jugar", _jugar)
	_en(_boton_jugar, 76, 482, 650, 592)
	if CarreraDT.temporada_terminada() or CarreraDT.despedido():
		_boton_jugar.visible = false
		_brillo_jugar.visible = false
		var sig := _boton("NUEVA CARRERA" if CarreraDT.despedido() else "SIGUIENTE TEMPORADA", _siguiente_temporada, C_V, 34)
		_en(sig, 82, 490, 644, 584)
		nodos.append(sig)
	else:
		nodos.append(_boton_jugar)

	var clas: Control = _en(_panel(), 719, 134, 1121, 785)
	nodos.append(clas)
	_contenido_clasificacion(clas)

	var est: Control = _en(_panel(), 1146, 134, 1706, 414)
	nodos.append(est)
	_contenido_estado(est)

	var noti: Control = _en(_panel(), 1146, 427, 1706, 786)
	nodos.append(noti)
	_contenido_noticias(noti)

	for b in [["ajustes", func(): PanelAjustes.abrir(0), 19, 673, 133, 787], ["calendario", _modal_calendario, 175, 673, 289, 787], ["entreno", _modal_entreno, 323, 673, 437, 787],
			["nueva", _modal_nueva, 14, 793, 482, 891], ["negociaciones", _modal_negociaciones, 504, 796, 960, 882], ["editar", _modal_editar, 980, 796, 1321, 882]]:
		nodos.append(_en(_boton_img(b[0], b[1]), b[2], b[3], b[4], b[5]))
	if str(d.get("entreno", "")) != "":
		var marca := Panel.new()
		marca.add_theme_stylebox_override("panel", _estilo(C_V, Color.WHITE, 20, 3, 0))
		marca.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_en(marca, 404, 668, 444, 708)
		_en(_l("✓", 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false), 0, 0, 40, 40, marca)
	_entrada(nodos)

func _contenido_partido(p: Control):
	var d: Dictionary = CarreraDT.datos
	if CarreraDT.despedido():
		_en(_l("HAS SIDO DESTITUIDO", 46, C_D, HORIZONTAL_ALIGNMENT_CENTER), 30, 120, 664, 200, p)
		_en(_l("La directiva ha perdido la confianza en ti.", 22, C_GRIS, HORIZONTAL_ALIGNMENT_CENTER, false), 30, 200, 664, 250, p)
		return
	if CarreraDT.temporada_terminada():
		var pos := CarreraDT.posicion()
		var ok := pos <= CarreraDT.objetivo_puesto()
		_en(_l("TEMPORADA TERMINADA", 42, C_ORO, HORIZONTAL_ALIGNMENT_CENTER), 30, 90, 664, 160, p)
		_en(_l("Puesto final: %dº" % pos, 34, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER), 30, 170, 664, 230, p)
		_en(_l("Objetivo %s" % ("cumplido" if ok else "no cumplido"), 24, C_V if ok else C_D, HORIZONTAL_ALIGNMENT_CENTER, false), 30, 235, 664, 280, p)
		return
	if CarreraDT.descansa():
		_en(_l("PRÓXIMA JORNADA  ·  %s" % CarreraDT.liga_nombre(), 22, C_CYAN), 46, 30, 660, 64, p)
		_en(_l("JORNADA DE DESCANSO", 44, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER), 30, 110, 664, 180, p)
		_en(_l("Tu equipo no juega esta semana. El resto de la liga sí.", 20, C_GRIS, HORIZONTAL_ALIGNMENT_CENTER, false), 30, 190, 664, 230, p)
		return
	var pa := CarreraDT.partido_actual()
	var propio := str(d["equipo"])
	var rival := str(pa["rival"])
	var local := propio if pa["local"] else rival
	var visit := rival if pa["local"] else propio
	_en(_l("PRÓXIMO PARTIDO  ·  %s" % CarreraDT.liga_nombre(), 22, C_CYAN), 46, 30, 660, 64, p)
	for k in 2:
		var id := local if k == 0 else visit
		var x0 := 30.0 if k == 0 else 450.0
		_en(_escudo(id), x0 + 40, 78, x0 + 180, 218, p)
		_en(_l(Equipos.nombre(id).to_upper(), 22, C_CYAN if id == propio else Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER), x0, 222, x0 + 220, 256, p)
		_en(_l("MEDIA %d  ·  %dº" % [Equipos.media(id), Liga.posicion(d["tabla"], id)], 17, C_GRIS, HORIZONTAL_ALIGNMENT_CENTER, false), x0, 256, x0 + 220, 282, p)
	_en(_l("VS", 76, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER), 262, 90, 432, 190, p)
	var pred := SimuladorPartido.prediccion(Liga.equipo(local), Liga.equipo(visit))
	var vals := [float(pred["local"]), float(pred["empate"]), float(pred["visitante"])]
	_en(_l("PRONÓSTICO", 15, C_GRIS, HORIZONTAL_ALIGNMENT_CENTER, false), 262, 196, 432, 218, p)
	var barra := Control.new()
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra.draw.connect(func():
		var s := barra.size
		var cols := [C_CYAN if local == propio else C_GRIS, Color("#5B6B8F"), C_CYAN if visit == propio else C_GRIS]
		var x := 0.0
		for i in 3:
			var w: float = s.x * vals[i]
			barra.draw_rect(Rect2(x, 0, maxf(w - 2.0, 0.0), s.y), cols[i])
			x += w)
	_en(barra, 270, 224, 424, 234, p)
	_en(_l("%d%%   %d%%   %d%%" % [roundi(vals[0] * 100), roundi(vals[1] * 100), roundi(vals[2] * 100)], 17, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false), 262, 238, 432, 262, p)
	var u: Dictionary = d.get("ultimo", {})
	if not u.is_empty():
		var col := C_V if u["letra"] == "V" else (C_D if u["letra"] == "D" else C_CLARO)
		var palabra: String = {"V": "VICTORIA", "E": "EMPATE", "D": "DERROTA"}.get(str(u["letra"]), "")
		_en(_l("ÚLTIMO: %s %d-%d ANTE %s  ·  %s" % [palabra, int(u["gf"]), int(u["gc"]), Equipos.nombre(str(u["rival"])).to_upper(), "EN CASA" if u["local"] else "FUERA"], 18, col, HORIZONTAL_ALIGNMENT_CENTER), 30, 298, 664, 332, p)

func _contenido_clasificacion(p: Control):
	var d: Dictionary = CarreraDT.datos
	_en(_imagen("trofeo", 0.07), 109, 228, 305, 464, p)
	_titulo_panel("CLASIFICACIÓN", 26, 44, 300, p, 29)
	_en(_l(CarreraDT.liga_nombre(), 17, C_CYAN, HORIZONTAL_ALIGNMENT_RIGHT), 300, 60, 374, 92, p)
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 8)
	_en(cab, 30, 108, 372, 132, p)
	for c in [["#", 34, HORIZONTAL_ALIGNMENT_RIGHT], ["", 28, 0], ["EQUIPO", 0, HORIZONTAL_ALIGNMENT_LEFT], ["PJ", 30, HORIZONTAL_ALIGNMENT_RIGHT], ["DG", 36, HORIZONTAL_ALIGNMENT_RIGHT], ["PTS", 40, HORIZONTAL_ALIGNMENT_RIGHT]]:
		var l := _l(c[0], 15, C_GRIS, c[2], false)
		l.custom_minimum_size = Vector2(c[1], 0)
		if c[1] == 0:
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cab.add_child(l)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_en(sc, 24, 136, 378, 616, p)
	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", 2)
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(lista)
	var c := Liga.clasificacion(d["tabla"])
	var propio := str(d["equipo"])
	var objetivo := CarreraDT.objetivo_puesto()
	var mi_fila: Control
	for i in c.size():
		var fila := PanelContainer.new()
		var mio := str(c[i][0]) == propio
		var st := StyleBoxFlat.new()
		st.bg_color = Color(C_AZUL, 0.4) if mio else (Color(1, 1, 1, 0.035) if i % 2 == 0 else Color(0, 0, 0, 0))
		st.set_corner_radius_all(8)
		st.content_margin_left = 6
		st.content_margin_right = 8
		if i + 1 == objetivo:
			st.border_width_bottom = 2
			st.border_color = Color(C_ORO, 0.7)
		fila.add_theme_stylebox_override("panel", st)
		fila.custom_minimum_size = Vector2(0, 34)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		fila.add_child(h)
		var z := Liga.zona(CarreraDT.division(), i + 1, c.size())
		var zb := ColorRect.new()
		zb.custom_minimum_size = Vector2(5, 0)
		zb.color = C_ORO if z == "campeon" else (C_V if z == "ascenso" else (C_D if z == "descenso" else Color(0, 0, 0, 0)))
		zb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(zb)
		var pos := _l(str(i + 1), 18, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, false)
		pos.custom_minimum_size = Vector2(28, 0)
		h.add_child(pos)
		var e := _escudo(str(c[i][0]))
		e.custom_minimum_size = Vector2(28, 28)
		h.add_child(e)
		var n := _l(Equipos.nombre(str(c[i][0])), 18, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, false)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(n)
		var pj := _l(str(int(c[i][1])), 17, C_GRIS, HORIZONTAL_ALIGNMENT_RIGHT, false)
		pj.custom_minimum_size = Vector2(30, 0)
		h.add_child(pj)
		var dg := int(c[i][5]) - int(c[i][6])
		var ldg := _l("%+d" % dg if dg != 0 else "0", 16, C_V if dg > 0 else (C_D if dg < 0 else C_GRIS), HORIZONTAL_ALIGNMENT_RIGHT, false)
		ldg.custom_minimum_size = Vector2(36, 0)
		h.add_child(ldg)
		var pts := _l(str(int(c[i][7])), 20, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
		pts.custom_minimum_size = Vector2(40, 0)
		h.add_child(pts)
		lista.add_child(fila)
		if mio:
			mi_fila = fila
	if mi_fila:
		await get_tree().process_frame
		await get_tree().process_frame
		if is_instance_valid(sc) and is_instance_valid(mi_fila):
			sc.scroll_vertical = int(maxf(0.0, mi_fila.position.y - sc.size.y * 0.4))

func _contenido_estado(p: Control):
	var d: Dictionary = CarreraDT.datos
	_en(_l("PRESUPUESTO", 18, C_GRIS), 40, 36, 300, 62, p)
	var pre := _l(dinero(0.0), 48, C_V)
	_en(pre, 40, 60, 330, 120, p)
	var objetivo_pre := float(d["presupuesto"])
	if Config.animaciones:
		pre.create_tween().tween_method(func(v: float): pre.text = dinero(v), 0.0, objetivo_pre, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		pre.text = dinero(objetivo_pre)
	_en(_l("FORMA", 18, C_GRIS, HORIZONTAL_ALIGNMENT_RIGHT), 330, 36, 516, 62, p)
	var chips := HBoxContainer.new()
	chips.add_theme_constant_override("separation", 6)
	chips.alignment = BoxContainer.ALIGNMENT_END
	_en(chips, 300, 70, 516, 108, p)
	var forma: Array = d.get("forma", [])
	if forma.is_empty():
		chips.add_child(_suelto("—", 24, C_GRIS, HORIZONTAL_ALIGNMENT_RIGHT))
	for letra in forma:
		var c := PanelContainer.new()
		var st := _estilo(C_V if letra == "V" else (C_D if letra == "D" else Color("#8A96A8")), Color(0, 0, 0, 0), 8, 0, 0)
		c.add_theme_stylebox_override("panel", st)
		c.custom_minimum_size = Vector2(36, 36)
		c.add_child(_l(str(letra), 18, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false))
		chips.add_child(c)
	var conf := int(d["confianza"])
	_en(_l("CONFIANZA DE LA DIRECTIVA", 18, C_GRIS), 40, 138, 400, 166, p)
	_en(_l("%d%%" % conf, 22, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT), 400, 136, 516, 166, p)
	var barra := Control.new()
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra.set_meta("k", 0.0 if Config.animaciones else 1.0)
	barra.draw.connect(func():
		var s := barra.size
		var k := float(barra.get_meta("k", 1.0))
		var col := C_V if conf >= 55 else (C_ORO if conf >= 25 else C_D)
		barra.draw_rect(Rect2(Vector2.ZERO, s), Color(1, 1, 1, 0.1))
		barra.draw_rect(Rect2(0, 0, s.x * conf / 100.0 * k, s.y), col)
		barra.draw_rect(Rect2(s.x * conf / 100.0 * k - 3, 0, 3, s.y), Color(1, 1, 1, 0.85)))
	_en(barra, 40, 174, 516, 192, p)
	if Config.animaciones:
		barra.create_tween().tween_method(func(v: float):
			barra.set_meta("k", v)
			barra.queue_redraw(), 0.0, 1.0, 0.9).set_delay(0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var fich: Array = d.get("fichajes", [])
	var entreno := str(d.get("entreno", ""))
	var txt := "FICHAJES %d/%d" % [fich.size(), CarreraDT.MAX_FICHAJES]
	if entreno != "":
		txt += "   ·   ENTRENO: %s" % str(CarreraDT.ENTRENOS[entreno]["nombre"])
	_en(_l(txt, 18, C_CLARO, HORIZONTAL_ALIGNMENT_LEFT, false), 40, 206, 516, 236, p)

func _contenido_noticias(p: Control):
	var d: Dictionary = CarreraDT.datos
	_titulo_panel("NOTICIAS", 32, 24, 330, p)
	var todas := _boton("VER TODAS", _modal_noticias, C_CYAN, 16)
	_en(todas, 352, 34, 516, 74, p)
	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", 8)
	lista.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_en(lista, 36, 92, 516, 330, p)
	var noticias: Array = d.get("noticias", [])
	for n in noticias.slice(0, 4):
		lista.add_child(_fila_noticia(n, 16))

func _fila_noticia(n: Dictionary, tam: int) -> Control:
	var colores := {"estrella": C_ORO, "gol": C_V, "mala": C_D, "liga": C_CYAN, "fichaje": Color("#B98CFF")}
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var marca := ColorRect.new()
	marca.color = colores.get(str(n["tipo"]), C_GRIS)
	marca.custom_minimum_size = Vector2(5, 0)
	marca.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(marca)
	var l := _parrafo(str(n["t"]), tam, Color("#E6EEF5"))
	l.max_lines_visible = 2
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	return h

func _modal_noticias():
	var c := _abrir_modal("NOTICIAS", 1100, 720)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_en(sc, 0, 76, c.size.x, c.size.y, c)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 12)
	sc.add_child(lista)
	for n in CarreraDT.datos.get("noticias", []):
		var fila := _fila_noticia(n, 19)
		var tag := _l("T%d · J%d" % [int(n.get("temp", CarreraDT.datos.get("temporada", 1))), int(n.get("jor", 0))], 14, C_GRIS, HORIZONTAL_ALIGNMENT_RIGHT, false)
		tag.custom_minimum_size = Vector2(90, 0)
		fila.add_child(tag)
		lista.add_child(fila)

func _abrir_modal(titulo: String, ancho := 1100.0, alto := 680.0) -> Control:
	if is_instance_valid(_modal):
		_modal.queue_free()
	_modal = Control.new()
	_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	_capa_modal.add_child(_modal)
	_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var velo := ColorRect.new()
	velo.color = Color(0, 0.02, 0.03, 0.84)
	_modal.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and not _ocupado:
			_cerrar_modal())
	var lienzo := Control.new()
	lienzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal.add_child(lienzo)
	lienzo.position = _lienzo.position
	lienzo.scale = _lienzo.scale
	lienzo.size = BASE
	var x0 := (BASE.x - ancho) / 2.0
	var y0 := (BASE.y - alto) / 2.0
	var p := _panel()
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	_en(p, x0, y0, x0 + ancho, y0 + alto, lienzo)
	var cont := Control.new()
	cont.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_en(cont, 56, 44, ancho - 70, alto - 60, p)
	if titulo != "":
		var barra := ColorRect.new()
		barra.color = C_AZUL
		_en(barra, 0, 6, 9, 50, cont)
		_en(_l(titulo, 38), 26, 0, cont.size.x - 180, 56, cont)
		_en(_boton("CERRAR", _cerrar_modal, C_CYAN, 22), cont.size.x - 170, 0, cont.size.x, 56, cont)
	if Config.animaciones:
		_modal.modulate.a = 0.0
		p.pivot_offset = p.size / 2.0
		p.scale = Vector2(0.9, 0.9)
		var tw := _modal.create_tween().set_parallel(true)
		tw.tween_property(_modal, "modulate:a", 1.0, 0.18)
		tw.tween_property(p, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sonidos.tocar("aparecer", false, -6.0)
	return cont

func _cerrar_modal():
	if not is_instance_valid(_modal):
		return
	var m := _modal
	_modal = null
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := m.create_tween()
	tw.tween_property(m, "modulate:a", 0.0, Config.t(0.14))
	tw.tween_callback(m.queue_free)

func _jugar():
	if _ocupado or is_instance_valid(_modal):
		return
	var r := CarreraDT.jugar_jornada()
	if r.is_empty():
		return
	if bool(r.get("descanso", false)):
		Config.aviso("Jornada %d: tu equipo descansa" % int(r["jornada"]))
		_armar_hub()
		return
	_ocupado = true
	Musica.amortiguar(true)
	_modal_resultado(r)

func _modal_resultado(r: Dictionary):
	var propio := str(CarreraDT.datos["equipo"])
	var rival := str(r["rival"])
	var local := propio if r["local"] else rival
	var visit := rival if r["local"] else propio
	var c := _abrir_modal("", 1160, 740)
	var w := c.size.x
	_en(_l("%s  ·  JORNADA %d" % [CarreraDT.liga_nombre(), int(r["jornada"])], 22, C_CYAN), 0, 0, w * 0.6, 40, c)
	var reloj := _l("0'", 30, C_V, HORIZONTAL_ALIGNMENT_RIGHT)
	_en(reloj, w * 0.6, 0, w, 40, c)
	for k in 2:
		var id := local if k == 0 else visit
		var x0 := 40.0 if k == 0 else w - 300.0
		_en(_escudo(id), x0 + 60, 60, x0 + 200, 200, c)
		_en(_l(Equipos.nombre(id).to_upper(), 22, C_CYAN if id == propio else Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER), x0, 204, x0 + 260, 240, c)
	var marcador := _l("0 - 0", 96, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_en(marcador, w / 2 - 220, 60, w / 2 + 220, 180, c)
	marcador.pivot_offset = marcador.size / 2.0
	var palabra := _l({"V": "VICTORIA", "E": "EMPATE", "D": "DERROTA"}.get(str(r["letra"]), ""), 30, C_V if r["letra"] == "V" else (C_D if r["letra"] == "D" else C_CLARO), HORIZONTAL_ALIGNMENT_CENTER)
	palabra.modulate.a = 0.0
	_en(palabra, w / 2 - 220, 182, w / 2 + 220, 226, c)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_en(sc, 0, 260, w, 500, c)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 8)
	sc.add_child(lista)
	var filas: Array = []
	for e in r["eventos"]:
		var icono := "⚽" if e["tipo"] == "gol" else ("■" if e["tipo"] in ["roja", "doble_amarilla"] else "✋")
		var l := _parrafo("%s   %s   %s" % [e["min"], icono, e["texto"]], 19, Color.WHITE if e["mio"] else C_GRIS)
		l.modulate.a = 0.0
		lista.add_child(l)
		filas.append([l, e])
	if filas.is_empty():
		var vacio := _parrafo("Partido sin goles ni incidencias destacadas.", 19, C_GRIS, HORIZONTAL_ALIGNMENT_CENTER)
		vacio.modulate.a = 0.0
		lista.add_child(vacio)
		filas.append([vacio, {"min": "90'", "tipo": "info", "mio": true}])
	var pie := HBoxContainer.new()
	pie.add_theme_constant_override("separation", 30)
	pie.modulate.a = 0.0
	_en(pie, 0, 510, w, 550, c)
	var conf: Array = r["confianza"]
	var dc := int(conf[1]) - int(conf[0])
	pie.add_child(_suelto("POSESIÓN %d%%" % int(r["posesion"]), 20, C_GRIS))
	pie.add_child(_suelto("TIROS %d-%d" % [int(r["tiros"][0]), int(r["tiros"][1])], 20, C_GRIS))
	pie.add_child(_suelto("+" + dinero(float(r["ingreso"])), 20, C_V))
	var lc := _suelto("CONFIANZA %d%% (%s%d)" % [int(conf[1]), "+" if dc >= 0 else "", dc], 20, C_V if dc >= 0 else C_D, HORIZONTAL_ALIGNMENT_RIGHT)
	lc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pie.add_child(lc)
	var cont := _boton("CONTINUAR", _fin_resultado, C_V, 30)
	cont.disabled = true
	_en(cont, w / 2 - 230, 566, w / 2 + 230, 636, c)
	var gl := 0
	var gv := 0
	var mostrados := 0
	var t := 0.0
	var dur := 3.4 if Config.animaciones else 0.3
	while t < dur:
		await get_tree().process_frame
		if not is_instance_valid(reloj):
			return
		t += get_process_delta_time()
		var minuto := int(90.0 * t / dur)
		reloj.text = "%d'" % minuto
		while mostrados < filas.size() and int(str(filas[mostrados][1]["min"]).replace("'", "").split("+")[0]) <= minuto:
			var fe: Array = filas[mostrados]
			fe[0].create_tween().tween_property(fe[0], "modulate:a", 1.0, 0.25)
			if fe[1]["tipo"] == "gol":
				if bool(fe[1]["mio"]) == bool(r["local"]):
					gl += 1
				else:
					gv += 1
				marcador.text = "%d - %d" % [gl, gv]
				marcador.scale = Vector2(1.35, 1.35)
				marcador.create_tween().tween_property(marcador, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK)
				Sonidos.tocar("gol")
				Config.vibrar(40)
			mostrados += 1
	reloj.text = "FINAL"
	marcador.text = "%d - %d" % [int(r["marcador"][0]), int(r["marcador"][1])]
	for fe in filas:
		fe[0].modulate.a = 1.0
	var color_final := C_V if r["letra"] == "V" else (C_D if r["letra"] == "D" else Color.WHITE)
	marcador.create_tween().tween_property(marcador, "theme_override_colors/font_color", color_final, 0.4)
	var tw := pie.create_tween()
	tw.tween_property(palabra, "modulate:a", 1.0, 0.25)
	tw.tween_property(pie, "modulate:a", 1.0, 0.3)
	tw.tween_callback(func():
		if is_instance_valid(cont):
			cont.disabled = false
		_ocupado = false)
	Sonidos.tocar("victoria" if r["letra"] == "V" else "silbato")

func _fin_resultado():
	Musica.amortiguar(false)
	_cerrar_modal()
	_armar_hub()

func _siguiente_temporada():
	if CarreraDT.despedido():
		CarreraDT.borrar()
		_armar_creacion()
		return
	CarreraDT.siguiente_temporada()
	_armar_hub()

func _modal_calendario():
	var d: Dictionary = CarreraDT.datos
	var c := _abrir_modal("CALENDARIO")
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_en(sc, 0, 76, c.size.x, c.size.y, c)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 6)
	sc.add_child(lista)
	var propio := str(d["equipo"])
	var res: Array = d.get("resultados_liga", [])
	for j in CarreraDT.jornadas_totales():
		var pa := Liga.partido_de(d["liga"], j, propio)
		if pa.is_empty():
			pa = {"rival": "", "local": true}
		var fila := PanelContainer.new()
		var actual := j == int(d["jornada"])
		fila.add_theme_stylebox_override("panel", _estilo(Color(C_AZUL, 0.3) if actual else Color(1, 1, 1, 0.03), Color(0, 0, 0, 0), 10, 0, 8))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 16)
		fila.add_child(h)
		var lj := _l("J%d" % (j + 1), 20, C_CYAN if actual else C_GRIS, HORIZONTAL_ALIGNMENT_LEFT, false)
		lj.custom_minimum_size = Vector2(60, 0)
		h.add_child(lj)
		var e := _escudo(str(pa["rival"]))
		e.custom_minimum_size = Vector2(34, 34)
		h.add_child(e)
		var n := _l(Equipos.nombre(str(pa["rival"])) if str(pa["rival"]) != "" else "JORNADA DE DESCANSO", 20, Color.WHITE if str(pa["rival"]) != "" else C_GRIS, HORIZONTAL_ALIGNMENT_LEFT, false)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(n)
		if str(pa["rival"]) != "":
			var lugar := PanelContainer.new()
			lugar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lugar.add_theme_stylebox_override("panel", _estilo(Color(C_V if pa["local"] else C_ORO, 0.18), C_V if pa["local"] else C_ORO, 8, 1, 4))
			lugar.add_child(_l("CASA" if pa["local"] else "FUERA", 14, C_V if pa["local"] else C_ORO, HORIZONTAL_ALIGNMENT_CENTER, false))
			lugar.custom_minimum_size = Vector2(82, 0)
			h.add_child(lugar)
		var txt := "PRÓXIMO" if actual else "—"
		var col := C_CYAN if actual else C_GRIS
		if j < res.size():
			for m in res[j]:
				if m[0] == propio or m[1] == propio:
					var gf := int(m[2]) if m[0] == propio else int(m[3])
					var gc := int(m[3]) if m[0] == propio else int(m[2])
					txt = "%d - %d" % [gf, gc]
					col = C_V if gf > gc else (C_D if gf < gc else Color.WHITE)
		var lr := _l(txt, 22, col, HORIZONTAL_ALIGNMENT_RIGHT)
		lr.custom_minimum_size = Vector2(140, 0)
		h.add_child(lr)
		lista.add_child(fila)

func _modal_entreno():
	var d: Dictionary = CarreraDT.datos
	var c := _abrir_modal("ENTRENAMIENTO", 1100, 600)
	if CarreraDT.temporada_terminada() or CarreraDT.despedido():
		_en(_l("No hay partidos pendientes esta temporada.", 24, C_GRIS, HORIZONTAL_ALIGNMENT_LEFT, false), 0, 90, c.size.x, 140, c)
		return
	_en(_l("Elige el foco de la semana. El efecto dura hasta el próximo partido.", 20, C_GRIS, HORIZONTAL_ALIGNMENT_LEFT, false), 0, 74, c.size.x, 110, c)
	var ids := CarreraDT.ENTRENOS.keys()
	var ancho := (c.size.x - 24.0) / 2.0
	for i in ids.size():
		var id: String = ids[i]
		var e: Dictionary = CarreraDT.ENTRENOS[id]
		var activo: bool = str(d.get("entreno", "")) == id
		var b := _boton("%s\n%s" % [e["nombre"], e["desc"]], func():
			CarreraDT.entrenar(id)
			Sonidos.tocar("victoria", false, -6.0)
			_cerrar_modal()
			_armar_hub(), C_V if activo else C_CYAN, 22)
		if activo:
			b.add_theme_stylebox_override("normal", _estilo(Color(0.05, 0.2, 0.1, 0.95), C_V, 30, 4))
		var x0 := (i % 2) * (ancho + 24.0)
		var y0 := 128.0 + (i / 2) * 170.0
		_en(b, x0, y0, x0 + ancho, y0 + 150, c)

func _modal_negociaciones():
	var c := _abrir_modal("NEGOCIACIONES", 1260, 720)
	var d: Dictionary = CarreraDT.datos
	var info := _l("Presupuesto: %s   ·   Fichajes: %d/%d   ·   Los jugadores mejoran la media de tu plantilla" % [dinero(float(d["presupuesto"])), (d.get("fichajes", []) as Array).size(), CarreraDT.MAX_FICHAJES], 20, C_V, HORIZONTAL_ALIGNMENT_LEFT, false)
	_en(info, 0, 70, c.size.x, 106, c)
	var objetivos := CarreraDT.objetivos_fichaje()
	var n := maxi(objetivos.size(), 1)
	var ancho := (c.size.x - (n - 1) * 18.0) / n
	for i in objetivos.size():
		var o: Dictionary = objetivos[i]
		var x0 := i * (ancho + 18.0)
		var img := TextureRect.new()
		var ruta := Partida.CARPETA_CARTAS + str(o["archivo"])
		img.texture = load(ruta) if ResourceLoader.exists(ruta) else null
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_en(img, x0, 118, x0 + ancho, 430, c)
		_en(_l("%s  ·  %d %s" % [str(o["nombre"]), int(o["val"]), str(o["pos"])], 17, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false), x0, 436, x0 + ancho, 466, c)
		_en(_l(dinero(float(o["precio"])), 26, C_ORO, HORIZONTAL_ALIGNMENT_CENTER), x0, 468, x0 + ancho, 506, c)
		var b := _boton("FICHAR", func():
			var err := CarreraDT.fichar(o)
			if err != "":
				Sonidos.tocar("error")
				info.text = err
				info.add_theme_color_override("font_color", C_D)
				return
			Sonidos.tocar("victoria")
			_cerrar_modal()
			_armar_hub(), C_V, 22)
		var falta := float(o["precio"]) - float(d["presupuesto"])
		b.disabled = falta > 0.0
		if falta > 0.0:
			b.text = "FALTAN " + dinero(falta)
			b.add_theme_font_size_override("font_size", 17)
		_en(b, x0 + 10, 514, x0 + ancho - 10, 574, c)

func _campos_dt(c: Control, y0: float, nombre: String, edad: int) -> Array:
	_en(_l("NOMBRE", 24), 0, y0, 180, y0 + 64, c)
	var le := LineEdit.new()
	le.text = nombre
	le.placeholder_text = "Tu nombre"
	le.max_length = 22
	le.add_theme_font_size_override("font_size", 26)
	le.add_theme_stylebox_override("normal", _estilo(Color(0.02, 0.04, 0.06), Color(0.6, 0.65, 0.7), 16, 3))
	le.add_theme_stylebox_override("focus", _estilo(Color(0.02, 0.05, 0.08), C_CYAN, 16, 3))
	_en(le, 190, y0, c.size.x, y0 + 64, c)
	_en(_l("EDAD", 24), 0, y0 + 90, 180, y0 + 154, c)
	var valor := _l(str(edad), 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	valor.set_meta("valor", edad)
	var caja := Panel.new()
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_theme_stylebox_override("panel", _estilo(Color(0.02, 0.04, 0.06), Color(0.6, 0.65, 0.7), 16, 3, 0))
	_en(caja, 262, y0 + 90, 382, y0 + 154, c)
	_en(valor, 262, y0 + 90, 382, y0 + 154, c)
	for k in 2:
		var paso := -1 if k == 0 else 1
		var b := _boton("−" if k == 0 else "+", func():
			var v := clampi(int(valor.get_meta("valor")) + paso, 28, 75)
			valor.set_meta("valor", v)
			valor.text = str(v), C_CYAN, 30)
		_en(b, 190.0 if k == 0 else 394.0, y0 + 90, 254.0 if k == 0 else 458.0, y0 + 154, c)
	_en(_l("años", 20, C_GRIS, HORIZONTAL_ALIGNMENT_LEFT, false), 472, y0 + 90, 578, y0 + 154, c)
	return [le, valor]

func _modal_editar():
	var d: Dictionary = CarreraDT.datos
	var c := _abrir_modal("EDITAR DT", 900, 480)
	var campos := _campos_dt(c, 90, str(d["nombre"]), int(d["edad"]))
	_en(_boton("GUARDAR", func():
		var n: String = campos[0].text.strip_edges()
		if n == "":
			Sonidos.tocar("error")
			return
		d["nombre"] = n
		d["edad"] = int(campos[1].get_meta("valor"))
		CarreraDT.guardar()
		_cerrar_modal()
		_armar_hub(), C_V, 28), c.size.x / 2 - 200, c.size.y - 76, c.size.x / 2 + 200, c.size.y, c)

func _modal_nueva():
	var c := _abrir_modal("¿NUEVA CARRERA?", 900, 420)
	var l := _parrafo("Se borrará tu carrera de director técnico. No se puede deshacer.", 22, C_GRIS)
	_en(l, 0, 90, c.size.x, 180, c)
	var mitad := c.size.x / 2.0
	_en(_boton("CANCELAR", _cerrar_modal), 0, c.size.y - 76, mitad - 12, c.size.y, c)
	_en(_boton("BORRAR Y EMPEZAR", func():
		CarreraDT.borrar()
		_cerrar_modal()
		_armar_creacion(), C_D), mitad + 12, c.size.y - 76, c.size.x, c.size.y, c)

func _armar_creacion():
	_nuevo_hub()
	var nodos: Array = []
	nodos.append(_en(_boton_img("volver", _volver), 16, 17, 153, 123))
	var cab: Control = _en(_panel("pastilla"), 188, 17, 1703, 125)
	nodos.append(cab)
	_en(_l("NUEVO DIRECTOR TÉCNICO", 40, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER), 60, 10, 1440, 98, cab)
	var izq: Control = _en(_panel(), 12, 134, 706, 891)
	nodos.append(izq)
	var ci := Control.new()
	ci.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_en(ci, 52, 48, 630, 700, izq)
	_en(_l("TUS DATOS", 30, C_CYAN), 0, 0, 578, 50, ci)
	var campos := _campos_dt(ci, 70, "", 38)
	var elegido := {"id": ""}
	var ficha := NinePatchRect.new()
	ficha.texture = _tex("pastilla")
	ficha.patch_margin_left = 40
	ficha.patch_margin_right = 50
	ficha.patch_margin_top = 30
	ficha.patch_margin_bottom = 30
	ficha.modulate = Color(1, 1, 1, 0.9)
	ficha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_en(ficha, 0, 250, 578, 540, ci)
	var resumen := VBoxContainer.new()
	resumen.alignment = BoxContainer.ALIGNMENT_CENTER
	resumen.add_theme_constant_override("separation", 6)
	resumen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_en(resumen, 204, 270, 552, 520, ci)
	var lineas: Array = []
	for k in 4:
		var lin := _l("", [26, 18, 17, 17][k], [Color.WHITE, C_CYAN, C_CLARO, C_V][k], HORIZONTAL_ALIGNMENT_LEFT, k == 0)
		lin.custom_minimum_size = Vector2(0, [38, 28, 26, 26][k])
		resumen.add_child(lin)
		lineas.append(lin)
	lineas[1].text = "Elige tu club en la lista"
	lineas[1].add_theme_color_override("font_color", C_GRIS)
	var escudo := _escudo("")
	_en(escudo, 28, 300, 188, 490, ci)
	_en(_boton("EMPEZAR CARRERA", func():
		var n: String = campos[0].text.strip_edges()
		if n == "" or elegido["id"] == "":
			Sonidos.tocar("error")
			lineas[1].text = "Escribe tu nombre y elige un club." if n == "" else "Elige un club para empezar."
			lineas[1].add_theme_color_override("font_color", C_D)
			return
		Sonidos.tocar("victoria")
		CarreraDT.nueva(n, int(campos[1].get_meta("valor")), elegido["id"])
		_armar_hub(), C_V, 32), 0, 560, 578, 650, ci)
	var der: Control = _en(_panel(), 719, 134, 1706, 891)
	nodos.append(der)
	_en(_l("ELIGE TU CLUB", 30, C_CYAN), 50, 44, 900, 94, der)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_en(sc, 44, 104, 930, 706, der)
	var g := GridContainer.new()
	g.columns = 5
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	sc.add_child(g)
	var botones: Array = []
	for e in Equipos.LISTA:
		var id := str(e["id"])
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(0, 170)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_stylebox_override("normal", _estilo(Color(0.02, 0.04, 0.06, 0.9), Color(1, 1, 1, 0.12), 16, 2))
		b.add_theme_stylebox_override("hover", _estilo(Color(0.04, 0.08, 0.12, 0.95), C_CYAN, 16, 3))
		b.add_theme_stylebox_override("pressed", _estilo(Color(0.03, 0.15, 0.25, 0.95), C_AZUL, 16, 4))
		b.add_theme_stylebox_override("hover_pressed", _estilo(Color(0.03, 0.15, 0.25, 0.95), C_AZUL, 16, 4))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var cv := VBoxContainer.new()
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 2)
		b.add_child(cv)
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
		var esc := _escudo(id)
		esc.custom_minimum_size = Vector2(0, 92)
		cv.add_child(esc)
		cv.add_child(_l(str(e["nombre"]), 17, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false))
		cv.add_child(_l("MEDIA %d" % int(e["media"]), 16, C_CYAN, HORIZONTAL_ALIGNMENT_CENTER, false))
		b.pressed.connect(func():
			for o in botones:
				o.set_pressed_no_signal(o == b)
			elegido["id"] = id
			escudo.texture = Equipos.logo(id)
			if Config.animaciones:
				escudo.pivot_offset = escudo.size / 2.0
				escudo.scale = Vector2(0.6, 0.6)
				escudo.create_tween().tween_property(escudo, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			var div := int(Liga.divisiones_iniciales().get(id, 1))
			lineas[0].text = str(e["nombre"]).to_upper()
			lineas[1].text = "MEDIA %d  ·  %s" % [int(e["media"]), Liga.nombre(div)]
			lineas[1].add_theme_color_override("font_color", C_CYAN)
			lineas[2].text = "Objetivo: " + CarreraDT.objetivo(id)
			lineas[3].text = "Presupuesto: " + dinero(maxf(4.0, (int(e["media"]) - 70) * 2.2)))
		botones.append(b)
		g.add_child(b)
	_entrada(nodos)
