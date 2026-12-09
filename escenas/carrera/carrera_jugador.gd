extends CarreraBase

const PASOS := ["DATOS PERSONALES", "PERFIL DE JUGADOR", "APARIENCIA", "ELIGE TU EQUIPO"]
const CAMISETA := Color("#E53935")

var paso := 0
const DEFECTO := {
	"nombre": "", "apellido": "", "camiseta": "", "nacionalidad": "Argentina",
	"dia": 1, "mes": 1, "anio": 2005, "posicion": "DC", "pie": "Derecho",
	"altura": 178, "peso": 72, "dorsal": 9, "piel": 1, "pelo": 1, "equipo": "",
}

var d := {}
var contenido: VBoxContainer
var lbl_titulo: Label
var lbl_paso: Label
var btn_atras: Button
var btn_sig: Button
var avatar: Control
var grupo_equipos := ButtonGroup.new()

func _construir():
	Carrera.cargar()
	if Carrera.hay_jugador() and not Carrera.nueva:
		d = Carrera.jugador.duplicate(true)
		d.merge(DEFECTO)
		paso = PASOS.size()
	else:
		d = DEFECTO.duplicate(true)
	_armar_marco()
	_mostrar_paso()

func _armar_marco():
	var raiz := MarginContainer.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.add_theme_constant_override("margin_left", 70)
	raiz.add_theme_constant_override("margin_right", 70)
	raiz.add_theme_constant_override("margin_top", 18)
	raiz.add_theme_constant_override("margin_bottom", 22)
	add_child(raiz)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	raiz.add_child(vb)

	var cab := HBoxContainer.new()
	lbl_titulo = _etiqueta("", 34)
	lbl_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_paso = _etiqueta("", 20, C_CYAN, HORIZONTAL_ALIGNMENT_RIGHT)
	cab.add_child(lbl_titulo)
	cab.add_child(lbl_paso)
	vb.add_child(cab)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)
	contenido = VBoxContainer.new()
	contenido.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	contenido.add_theme_constant_override("separation", 12)
	scroll.add_child(contenido)

	var pie := HBoxContainer.new()
	btn_atras = _boton("‹  ATRÁS", _atras, 22)
	btn_sig = _boton("SIGUIENTE  ›", _siguiente, 22, Color("#1E9E2E"), Color("#C4FF6E"))
	var sep := Control.new()
	sep.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pie.add_child(btn_atras)
	pie.add_child(sep)
	pie.add_child(btn_sig)
	vb.add_child(pie)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		_atras()

func _mostrar_paso():
	for h in contenido.get_children():
		h.queue_free()
	var resumen := paso >= PASOS.size()
	lbl_titulo.text = "TU JUGADOR" if resumen else PASOS[paso]
	lbl_paso.text = "" if resumen else "Paso %d de %d" % [paso + 1, PASOS.size()]
	btn_atras.text = "‹  ATRÁS" if not resumen else "‹  MODOS"
	btn_sig.text = "FICHAR  ✔" if paso == PASOS.size() - 1 else "SIGUIENTE  ›"
	btn_sig.visible = not resumen
	match paso:
		0: _pagina_datos()
		1: _pagina_perfil()
		2: _pagina_apariencia()
		3: _pagina_equipo()
		_: _pagina_resumen()

func _atras():
	if paso == 0 or paso >= PASOS.size():
		Transicion.ir("res://escenas/carrera/carrera.tscn")
	else:
		paso -= 1
		_mostrar_paso()

func _siguiente():
	var error := _validar()
	if error != "":
		_aviso(error)
		return
	if paso == PASOS.size() - 1:
		_fichar()
		return
	paso += 1
	_mostrar_paso()

func _validar() -> String:
	match paso:
		0:
			if str(d["nombre"]).strip_edges() == "":
				return "Escribe tu nombre"
			if str(d["apellido"]).strip_edges() == "":
				return "Escribe tu apellido"
			var dias := _dias_del_mes(int(d["mes"]), int(d["anio"]))
			if int(d["dia"]) > dias:
				return "Esa fecha no existe"
		3:
			if str(d["equipo"]) == "":
				return "Elige un equipo"
	return ""

func _fichar():
	d["nombre"] = str(d["nombre"]).strip_edges()
	d["apellido"] = str(d["apellido"]).strip_edges()
	if str(d["camiseta"]).strip_edges() == "":
		d["camiseta"] = str(d["apellido"])
	d["camiseta"] = str(d["camiseta"]).to_upper()
	Carrera.iniciar_carrera(d.duplicate(true))
	d = Carrera.jugador.duplicate(true)
	d.merge(DEFECTO)
	paso = PASOS.size()
	_mostrar_paso()

func _dias_del_mes(mes: int, anio: int) -> int:
	if mes == 2:
		return 29 if (anio % 4 == 0 and (anio % 100 != 0 or anio % 400 == 0)) else 28
	return 30 if mes in [4, 6, 9, 11] else 31

func _fila(texto: String, control: Control) -> HBoxContainer:
	var f := HBoxContainer.new()
	f.add_theme_constant_override("separation", 16)
	var l := _etiqueta(texto, 22, C_BLANCO)
	l.custom_minimum_size = Vector2(340, 0)
	f.add_child(l)
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(control)
	contenido.add_child(f)
	return f

func _campo_texto(clave: String, hint: String) -> LineEdit:
	var le := LineEdit.new()
	le.text = str(d[clave])
	le.placeholder_text = hint
	le.max_length = 16
	le.custom_minimum_size = Vector2(0, 48)
	le.add_theme_font_size_override("font_size", 22)
	le.add_theme_stylebox_override("normal", _estilo(Color("#0B1E55"), Color("#2A78B8"), 10))
	le.add_theme_stylebox_override("focus", _estilo(Color("#0B1E55"), C_CYAN, 10, 3))
	le.text_changed.connect(func(t: String): d[clave] = t)
	return le

func _desplegable(opciones: Array, actual: String, alcambiar: Callable) -> OptionButton:
	var ob := OptionButton.new()
	ob.custom_minimum_size = Vector2(0, 48)
	ob.focus_mode = Control.FOCUS_NONE
	ob.add_theme_font_size_override("font_size", 22)
	_aplicar_estilos(ob, C_PANEL, Color("#2A78B8"), 10)
	var idx := 0
	for i in opciones.size():
		ob.add_item(str(opciones[i]))
		if str(opciones[i]) == actual:
			idx = i
	ob.select(idx)
	ob.get_popup().add_theme_font_size_override("font_size", 22)
	ob.item_selected.connect(func(i: int): alcambiar.call(i))
	return ob

func _numero(minimo: float, maximo: float, valor: float, sufijo: String, alcambiar: Callable) -> SpinBox:
	var sb := SpinBox.new()
	sb.min_value = minimo
	sb.max_value = maximo
	sb.value = valor
	sb.suffix = sufijo
	sb.custom_minimum_size = Vector2(0, 48)
	sb.get_line_edit().add_theme_font_size_override("font_size", 22)
	sb.get_line_edit().add_theme_stylebox_override("normal", _estilo(Color("#0B1E55"), Color("#2A78B8"), 10))
	sb.get_line_edit().add_theme_stylebox_override("focus", _estilo(Color("#0B1E55"), C_CYAN, 10, 3))
	sb.value_changed.connect(func(v: float): alcambiar.call(int(v)))
	return sb

func _pagina_datos():
	_fila("Nombre", _campo_texto("nombre", "Tu nombre"))
	_fila("Apellido", _campo_texto("apellido", "Tu apellido"))
	_fila("Nombre en la camiseta", _campo_texto("camiseta", "Vacío = tu apellido"))
	_fila("Nacionalidad", _desplegable(Carrera.NACIONALIDADES, str(d["nacionalidad"]), func(i: int): d["nacionalidad"] = Carrera.NACIONALIDADES[i]))
	var fecha := HBoxContainer.new()
	fecha.add_theme_constant_override("separation", 10)
	var dia := _numero(1, 31, int(d["dia"]), "", func(v: int): d["dia"] = v)
	var mes := _numero(1, 12, int(d["mes"]), "", func(v: int): d["mes"] = v)
	var anio := _numero(1985, 2011, int(d["anio"]), "", func(v: int): d["anio"] = v)
	for sb in [dia, mes, anio]:
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fecha.add_child(sb)
	_fila("Nacimiento (día / mes / año)", fecha)

func _pagina_perfil():
	var pos_txt: Array = []
	var pos_actual := ""
	for p in Carrera.POSICIONES:
		var t := "%s  -  %s" % [p[0], p[1]]
		pos_txt.append(t)
		if p[0] == d["posicion"]:
			pos_actual = t
	_fila("Posición", _desplegable(pos_txt, pos_actual, func(i: int): d["posicion"] = Carrera.POSICIONES[i][0]))
	_fila("Pie preferido", _desplegable(Carrera.PIES, str(d["pie"]), func(i: int): d["pie"] = Carrera.PIES[i]))
	_fila("Altura", _numero(150, 210, int(d["altura"]), " cm", func(v: int): d["altura"] = v))
	_fila("Peso", _numero(50, 110, int(d["peso"]), " kg", func(v: int): d["peso"] = v))
	_fila("Dorsal", _numero(1, 99, int(d["dorsal"]), "", func(v: int): d["dorsal"] = v))

func _pagina_apariencia():
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 40)
	contenido.add_child(fila)

	avatar = Control.new()
	avatar.custom_minimum_size = Vector2(300, 330)
	avatar.draw.connect(func():
		var fondo := Rect2(Vector2.ZERO, avatar.size)
		avatar.draw_rect(fondo, Color("#0B1E55"))
		avatar.draw_rect(fondo, C_BORDE, false, 2.0)
		dibujar_avatar(avatar, Rect2(30, 20, avatar.size.x - 60, avatar.size.y - 20), Carrera.PIELES[int(d["piel"])], Carrera.PELOS[int(d["pelo"])], CAMISETA)
		avatar.draw_string(avatar.get_theme_default_font(), Vector2(0, avatar.size.y - 14), str(d["dorsal"]), HORIZONTAL_ALIGNMENT_CENTER, avatar.size.x, 40, Color(1, 1, 1, 0.9))
	)
	fila.add_child(avatar)

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 14)
	fila.add_child(col)
	col.add_child(_etiqueta("Color de piel", 22))
	col.add_child(_muestras(Carrera.PIELES, "piel"))
	col.add_child(_etiqueta("Color de pelo", 22))
	col.add_child(_muestras(Carrera.PELOS, "pelo"))

func _muestras(colores: Array, clave: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var grupo := ButtonGroup.new()
	for i in colores.size():
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = grupo
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(58, 58)
		b.add_theme_stylebox_override("normal", _estilo(colores[i], C_BORDE, 29, 2))
		b.add_theme_stylebox_override("hover", _estilo(colores[i], C_CYAN, 29, 3))
		b.add_theme_stylebox_override("pressed", _estilo(colores[i], Color.WHITE, 29, 5))
		b.add_theme_stylebox_override("hover_pressed", _estilo(colores[i], Color.WHITE, 29, 5))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.button_pressed = (i == int(d[clave]))
		b.pressed.connect(func():
			d[clave] = i
			avatar.queue_redraw()
		)
		h.add_child(b)
	return h

func _pagina_equipo():
	contenido.add_child(_etiqueta("Estos son todos los clubes disponibles. ¿Dónde empieza tu carrera?", 20, Color("#B9D4FF")))
	var rejilla := GridContainer.new()
	rejilla.columns = 5
	rejilla.add_theme_constant_override("h_separation", 12)
	rejilla.add_theme_constant_override("v_separation", 12)
	contenido.add_child(rejilla)
	for e in Carrera.equipos():
		var id: String = e["id"]
		var nombre_eq: String = e["nombre"]
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = grupo_equipos
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 124)
		b.text = nombre_eq
		b.icon = Carrera.logo(id)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.add_theme_constant_override("icon_max_width", 64)
		b.add_theme_constant_override("h_separation", 0)
		b.add_theme_font_size_override("font_size", 16 if nombre_eq.length() <= 14 else 13)
		b.add_theme_color_override("font_color", C_BLANCO)
		b.add_theme_color_override("font_pressed_color", Color.WHITE)
		b.add_theme_color_override("font_hover_pressed_color", Color.WHITE)
		b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		b.add_theme_stylebox_override("normal", _estilo(C_PANEL, Color("#2A78B8"), 12))
		b.add_theme_stylebox_override("hover", _estilo(C_PANEL_CLARO, C_CYAN, 12))
		b.add_theme_stylebox_override("pressed", _estilo(Color("#2E6BD6"), C_VERDE, 12, 4))
		b.add_theme_stylebox_override("hover_pressed", _estilo(Color("#2E6BD6"), C_VERDE, 12, 4))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.button_pressed = (str(d["equipo"]) == id)
		b.pressed.connect(func(): d["equipo"] = id)
		rejilla.add_child(b)

func _pagina_resumen():
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 36)
	contenido.add_child(fila)

	var tarjeta := Control.new()
	tarjeta.custom_minimum_size = Vector2(260, 330)
	tarjeta.draw.connect(func():
		var r := Rect2(Vector2.ZERO, tarjeta.size)
		tarjeta.draw_rect(r, Color("#0B1E55"))
		tarjeta.draw_rect(r, C_BORDE, false, 2.0)
		dibujar_avatar(tarjeta, Rect2(25, 20, r.size.x - 50, r.size.y - 20), Carrera.PIELES[int(d["piel"])], Carrera.PELOS[int(d["pelo"])], CAMISETA)
		tarjeta.draw_string(tarjeta.get_theme_default_font(), Vector2(0, r.size.y - 14), str(d["dorsal"]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 40, Color(1, 1, 1, 0.9))
	)
	fila.add_child(tarjeta)

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 8)
	fila.add_child(col)

	var cabeza := HBoxContainer.new()
	cabeza.add_theme_constant_override("separation", 14)
	var logo := TextureRect.new()
	logo.texture = Carrera.logo(str(d["equipo"]))
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(76, 76)
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	cabeza.add_child(logo)
	var nombres := VBoxContainer.new()
	nombres.add_child(_etiqueta("%s %s" % [d["nombre"], d["apellido"]], 30))
	nombres.add_child(_etiqueta(Carrera.equipo_nombre(str(d["equipo"])), 20, C_CYAN))
	cabeza.add_child(nombres)
	col.add_child(cabeza)

	var datos := [
		["Posición", "%s - %s" % [d["posicion"], Carrera.nombre_posicion(str(d["posicion"]))]],
		["Edad", "%d años" % Carrera.edad_de(d)],
		["Nacionalidad", str(d["nacionalidad"])],
		["Pie", str(d["pie"])],
		["Altura / Peso", "%d cm  /  %d kg" % [int(d["altura"]), int(d["peso"])]],
		["Media / Potencial", "%d  /  %d" % [int(d.get("media", 62)), int(d.get("potencial", 84))]],
		["Temporada", str(int(d.get("temporada", 1)))],
	]
	for p in datos:
		var h := HBoxContainer.new()
		var a := _etiqueta(str(p[0]), 20, Color("#B9D4FF"))
		a.custom_minimum_size = Vector2(210, 0)
		h.add_child(a)
		h.add_child(_etiqueta(str(p[1]), 20))
		col.add_child(h)

	var botones := HBoxContainer.new()
	botones.add_theme_constant_override("separation", 16)
	botones.add_child(_boton("COMENZAR CARRERA", func(): Transicion.ir("res://escenas/carrera/carrera_hub.tscn"), 22, Color("#1E9E2E"), Color("#C4FF6E")))
	botones.add_child(_boton("NUEVA CARRERA", _nueva_carrera, 20))
	col.add_child(botones)

func _nueva_carrera():
	Carrera.nueva = true
	Carrera.borrar_jugador()
	Transicion.ir("res://escenas/carrera/carrera_jugador.tscn")
