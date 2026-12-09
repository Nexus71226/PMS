extends CarreraBase

const SHADER_BRILLO := "res://shaders/brillo_simple.gdshader"

func _ruta_fondo() -> String:
	return "res://recursos/imagenes/carrera/fondo.png"

func _construir():
	var raiz := MarginContainer.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.add_theme_constant_override("margin_left", 48)
	raiz.add_theme_constant_override("margin_right", 48)
	raiz.add_theme_constant_override("margin_top", 10)
	raiz.add_theme_constant_override("margin_bottom", 22)
	add_child(raiz)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	raiz.add_child(vb)

	var cab := HBoxContainer.new()
	var volver := _boton("‹  Regresar", _regresar, 18, Color("#070F26E6"), Color("#2A78B8"))
	volver.custom_minimum_size = Vector2(170, 46)
	cab.add_child(volver)
	var titulo := _etiqueta("MODO CARRERA", 38, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(titulo)
	var relleno := Control.new()
	relleno.custom_minimum_size = Vector2(170, 0)
	cab.add_child(relleno)
	vb.add_child(cab)

	var marco := Panel.new()
	marco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	marco.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	marco.add_theme_stylebox_override("panel", _estilo(Color("#10285F"), Color("#10285F"), 28, 0))
	vb.add_child(marco)

	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 0)
	marco.add_child(fila)
	fila.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var roles := [
		["ENTRENADOR / DT", "Dirige al equipo y arma la táctica", "dt", 0.35],
		["JUGADOR", "Crea tu jugador y llega a la cima", "jugador", 0.30],
		["ÁRBITRO", "Controla el partido con la tarjeta", "arbitro", 0.40],
	]
	for i in roles.size():
		if i > 0:
			var linea := ColorRect.new()
			linea.color = Color(0.02, 0.05, 0.14, 0.55)
			linea.custom_minimum_size = Vector2(3, 0)
			linea.mouse_filter = Control.MOUSE_FILTER_IGNORE
			fila.add_child(linea)
		fila.add_child(_seccion(roles[i][0], roles[i][1], roles[i][2], roles[i][3]))

	if ResourceLoader.exists(SHADER_BRILLO):
		var brillo := ColorRect.new()
		brillo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat := ShaderMaterial.new()
		mat.shader = load(SHADER_BRILLO)
		mat.set_shader_parameter("color_brillo", Color(1, 1, 1, 1))
		mat.set_shader_parameter("velocidad", 0.30)
		mat.set_shader_parameter("ancho", 0.06)
		mat.set_shader_parameter("intensidad", 0.5)
		mat.set_shader_parameter("pausa", 1.0)
		brillo.material = mat
		marco.add_child(brillo)
		brillo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _seccion(titulo: String, sub: String, rol: String, vel_brillo: float) -> Control:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(200, 0)
	b.clip_contents = true
	var vacio := StyleBoxEmpty.new()
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(1, 1, 1, 0.07)
	b.add_theme_stylebox_override("normal", vacio)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("focus", vacio)
	b.pressed.connect(func(): _elegir(rol))

	var foto := "res://recursos/imagenes/carrera/%s.png" % ("manager" if rol == "dt" else rol)
	if ResourceLoader.exists(foto):
		var tr := TextureRect.new()
		tr.texture = load(foto)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if rol == "arbitro" else TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(tr)
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if rol == "arbitro":
			tr.offset_left = 40
			tr.offset_right = -40
			tr.offset_top = 50
			tr.offset_bottom = -120
	else:
		var dib := Control.new()
		dib.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dib.draw.connect(func(): _dibujar_rol(dib, rol))
		dib.resized.connect(dib.queue_redraw)
		b.add_child(dib)
		dib.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dib.offset_bottom = -90

	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0.02, 0.06, 0.18, 0.92)])
	g.offsets = PackedFloat32Array([0.0, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 8
	gt.height = 128
	var vel := TextureRect.new()
	vel.texture = gt
	vel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vel.stretch_mode = TextureRect.STRETCH_SCALE
	vel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(vel)
	vel.anchor_left = 0.0
	vel.anchor_right = 1.0
	vel.anchor_top = 0.6
	vel.anchor_bottom = 1.0
	vel.offset_left = 0
	vel.offset_right = 0
	vel.offset_top = 0
	vel.offset_bottom = 0

	var txt := VBoxContainer.new()
	txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt.add_theme_constant_override("separation", 2)
	b.add_child(txt)
	txt.anchor_left = 0.0
	txt.anchor_right = 1.0
	txt.anchor_top = 1.0
	txt.anchor_bottom = 1.0
	txt.offset_left = 10
	txt.offset_right = -10
	txt.offset_top = -92
	txt.offset_bottom = -14
	var t := _etiqueta(titulo, 26, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt.add_child(t)
	var s := _etiqueta(sub, 15, Color("#CFE2FF"), HORIZONTAL_ALIGNMENT_CENTER)
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt.add_child(s)
	b.set_meta("sin_efecto", true)
	return b

func _dibujar_rol(c: Control, rol: String):
	var r := Rect2(Vector2.ZERO, c.size)
	var lado := minf(r.size.x, r.size.y)
	var cuadro := Rect2(r.position.x + (r.size.x - lado) / 2.0, r.position.y + (r.size.y - lado) / 2.0, lado, lado)
	match rol:
		"dt":
			dibujar_pizarra(c, cuadro)
		"jugador":
			dibujar_avatar(c, cuadro, Carrera.PIELES[1], Carrera.PELOS[1], Color("#E53935"))
		"arbitro":
			dibujar_tarjetas_arbitro(c, cuadro)

func _elegir(rol: String):
	if rol == "jugador":
		Carrera.nueva = false
		Carrera.cargar()
		Transicion.ir("res://escenas/carrera/carrera_hub.tscn" if Carrera.hay_jugador() else "res://escenas/carrera/carrera_jugador.tscn")
	elif rol == "dt":
		Transicion.ir("res://escenas/carrera_dt/carrera_dt.tscn")
	else:
		_aviso("Próximamente")

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		_regresar()

func _regresar():
	Partida.origen = "res://escenas/menu/menu.tscn"
	Partida.volver_a_mi_club = false
	Transicion.ir("res://escenas/menu/menu.tscn")
