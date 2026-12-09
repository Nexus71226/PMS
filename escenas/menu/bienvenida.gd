extends Control

signal terminado(destino: String)

const SHADER_VELO := "res://shaders/desenfoque_foco.gdshader"
const SHADER_RECORTE := "res://shaders/recorte_pantalla.gdshader"
const CARPETA_PERSONAJES := "res://recursos/imagenes/personajes/"
const FUENTE := "res://recursos/fuentes/Montserrat-SemiBold.ttf"
const VELOCIDAD_TEXTO := 50.0
const ALTO_CAJA := 136.0

const PERSONAJES := {
	"raphinha": {"nombre": "RAPHINHA", "archivo": "raphinha", "color": Color("#E8305A"), "rol": "EXTREMO  ·  BRASIL", "bandera": "res://recursos/tienda/banderas/br.png", "tono": 0.86},
	"cherki": {"nombre": "CHERKI", "archivo": "cherki", "color": Color("#5FB8F0"), "rol": "MEDIAPUNTA  ·  FRANCIA", "bandera": "res://recursos/tienda/banderas/fr.png", "tono": 1.18},
}

const OPCIONES := [
	{"id": "online", "titulo": "ONLINE", "desc": "Clasificación, cara a cara y torneos", "color": Color("#F5C400")},
	{"id": "carrera", "titulo": "MODO CARRERA", "desc": "Jugador, director técnico o árbitro", "color": Color("#E5182B")},
	{"id": "eventos", "titulo": "EVENTOS", "desc": "Rueda por el mundo, arcade y ruleta flashback", "color": Color("#8A38F2")},
]

const SUBMODOS := {
	"online": [
		{"titulo": "CLASIFICACIÓN", "desc": "Partidos limitados para llegar a lo más alto", "img": "res://recursos/imagenes/menu/tarjeta_online.png"},
		{"titulo": "CARA A CARA", "desc": "Sin frenos: sube como loco", "img": "res://recursos/imagenes/eventos/dibujo_vs.png"},
		{"titulo": "MODO COPAS", "desc": "Champions, Mundial y torneos personalizados", "img": "res://recursos/imagenes/menu/tarjeta_copa.png"},
	],
	"carrera": [
		{"titulo": "JUGADOR", "desc": "Crea tu jugador y sube de media", "img": "res://recursos/imagenes/carrera/jugador.png", "cubrir": true},
		{"titulo": "DIRECTOR TÉCNICO", "desc": "Haz explotar el potencial de tu equipo", "img": "res://recursos/imagenes/carrera/manager.png", "cubrir": true},
		{"titulo": "ÁRBITRO", "desc": "Decide bien o pierde tu trabajo", "img": "res://recursos/imagenes/carrera/arbitro.png"},
	],
	"eventos": [
		{"titulo": "RUEDA POR EL MUNDO", "desc": "8 países, 8 rivales cada vez más fuertes", "img": "res://recursos/imagenes/eventos/rueda_mundo.png"},
		{"titulo": "ARCADE", "desc": "Minijuegos retro como la tanda de penaltis", "img": "res://recursos/imagenes/eventos/arcade_pixel.png"},
		{"titulo": "RULETA FLASHBACK", "desc": "Giro gratis diario: tokens, gemas, sobres y más", "img": "res://recursos/tienda/sobres/sobre_flashback.png"},
	],
}

const GUION := {
	"inicio": [
		{"quien": "raphinha", "texto": "¡Olá, olá! Bienvenido a [color=#3FD8E2]PMS[/color], meu amigo.", "gesto": "salto"},
		{"quien": "raphinha", "texto": "Aquí juegas do jeito que más te guste: en el [color=#3FD8E2]modo online[/color], en el [color=#3FD8E2]modo carrera[/color] o aprovechando los [color=#3FD8E2]eventos[/color]. ¡Que maravilha!", "gesto": "inclina"},
		{"quien": "raphinha", "texto": "Bom... ¿por dónde empezamos, eh? ¡Escolhe uno!", "gesto": "salto", "opciones": true},
	],
	"online": [
		{"quien": "cherki", "texto": "Bonjour, mon ami! Soy Cherki. ¿El [color=#3FD8E2]modo online[/color]? Très bien, aquí tendrás muchas opciones.", "foco": "online", "gesto": "salto"},
		{"quien": "cherki", "texto": "[color=#FFD23F]Clasificación[/color]: juegas con un límite de partidos para quedar lo más alto posible. C'est simple, ¿no?", "sub": 0, "gesto": "inclina"},
		{"quien": "cherki", "texto": "[color=#FFD23F]Cara a cara[/color]: juegas sin frenos para subir como un loco. Allez, allez!", "sub": 1, "gesto": "pulso"},
		{"quien": "cherki", "texto": "Y los [color=#FFD23F]torneos[/color]: te enfrentas a gente en torneos clásicos o de ligas. Ganas puntos por tu puesto et voilà... ¡a disfrutar!", "sub": 2, "gesto": "salto", "final": true},
	],
	"carrera": [
		{"quien": "raphinha", "texto": "¡Boa! Elegiste el [color=#3FD8E2]modo carrera[/color]. ¡Que legal, parceiro!", "foco": "carrera", "gesto": "salto"},
		{"quien": "raphinha", "texto": "Aquí puedes ser un [color=#FFD23F]jugador[/color] e ir subiendo de media, igualzinho que yo cuando empecé...", "sub": 0, "gesto": "inclina"},
		{"quien": "raphinha", "texto": "...ser un [color=#FFD23F]director técnico[/color] y hacer que tus jugadores exploten su potencial rumbo a la fama...", "sub": 1, "gesto": "inclina"},
		{"quien": "raphinha", "texto": "...o ser un [color=#FFD23F]árbitro[/color] y pelear para no perder el trabajo con malas decisiones. ¡Cuidado, eh!", "sub": 2, "gesto": "pulso"},
		{"quien": "raphinha", "texto": "Tu partida, tu decisión, meu amigo. ¿Qué eliges?", "sub": -1, "gesto": "salto", "final": true},
	],
	"eventos": [
		{"quien": "cherki", "texto": "Oh là là! ¿Quieres aprovechar los recursos y las recompensas de los [color=#3FD8E2]eventos[/color]? Bonne idée!", "foco": "eventos", "gesto": "salto"},
		{"quien": "cherki", "texto": "En [color=#FFD23F]Rueda por el mundo[/color] viajas de país en país ganando partidos contra sus mejores clubes. Une aventure!", "sub": 0, "gesto": "inclina"},
		{"quien": "cherki", "texto": "En el [color=#FFD23F]Arcade[/color] tienes minijuegos retro, como la tanda de penaltis. ¡Afina la puntería!", "sub": 1, "gesto": "pulso"},
		{"quien": "cherki", "texto": "Y la [color=#FFD23F]Ruleta flashback[/color]: un giro gratis cada día con tokens, gemas, sobres 80+... ¡y hasta el pase premium! Magnifique!", "sub": 2, "gesto": "salto"},
		{"quien": "cherki", "texto": "Un modo para los más enérgicos y salvajes. ¿Qué esperas para jugar, mon ami?", "sub": -1, "gesto": "salto", "final": true},
	],
}

var menu: Node
var _fuente: FontVariation
var _mat_velo: ShaderMaterial
var _velo: ColorRect
var _halo: TextureRect
var _personaje: TextureRect
var _quien := ""
var _caja: Panel
var _placa: PanelContainer
var _lbl_nombre: Label
var _texto: RichTextLabel
var _seguir: HBoxContainer
var _saltar: Button
var _escenario: Control
var _opciones: Control
var _filas_opc: Array = []
var _btn_confirmar: Button
var _seleccion := ""
var _submodos: HBoxContainer
var _tarjetas_sub: Array = []
var _alzada: ColorRect
var _marco_alzada: Panel
var _rama := ""
var _lineas: Array = []
var _i := -1
var _escribiendo := false
var _caracteres := 0.0
var _esperando_toque := false
var _t := 0.0
var _tw_sub: Tween
var _cerrando := false
var _base_x := 0.0
var _gesto: Tween
var _pausa := 0.0
var _rayos: Control
var _puntos: Control
var _bandera: TextureRect
var _lbl_rol: Label

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 200
	_fuente = FontVariation.new()
	_fuente.base_font = load(FUENTE)
	_fuente.variation_embolden = 0.6
	_fuente.variation_transform = Transform2D(Vector2(1, 0), Vector2(-0.18, 1), Vector2.ZERO)
	_velo = ColorRect.new()
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat_velo = ShaderMaterial.new()
	_mat_velo.shader = load(SHADER_VELO)
	_mat_velo.set_shader_parameter("desenfoque", 0.0)
	_mat_velo.set_shader_parameter("oscuro", 0.0)
	_velo.material = _mat_velo
	add_child(_velo)
	_velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_crear_personaje()
	_escenario = Control.new()
	_escenario.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_escenario)
	_crear_alzada()
	_crear_opciones()
	_crear_submodos()
	_crear_caja()
	_crear_saltar()
	resized.connect(_recolocar)
	_recolocar()

func iniciar():
	Musica.amortiguar(true)
	Musica.ocultar_avisos(true)
	var tw := create_tween().set_parallel(true)
	tw.tween_method(func(v: float): _mat_velo.set_shader_parameter("desenfoque", v), 0.0, 3.0 if Config.efectos_medios() else 0.0, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_method(func(v: float): _mat_velo.set_shader_parameter("oscuro", v), 0.0, 0.5, 0.9).set_trans(Tween.TRANS_SINE)
	_saltar.modulate.a = 0.0
	tw.tween_property(_saltar, "modulate:a", 1.0, 0.4).set_delay(0.8)
	_empezar_rama("inicio")

func _process(delta: float):
	_t += delta
	if _escribiendo:
		if _pausa > 0.0:
			_pausa -= delta
		else:
			var antes := int(_caracteres)
			_caracteres += delta * VELOCIDAD_TEXTO
			var ahora := int(_caracteres)
			_texto.visible_characters = ahora
			var plano := _texto.get_parsed_text()
			if ahora != antes and ahora > 0 and ahora <= plano.length():
				var ch := plano[ahora - 1]
				if ch in ".!?":
					_pausa = 0.2
				elif ch in ",;:":
					_pausa = 0.08
				if ahora / 3 != antes / 3 and ahora < plano.length():
					Sonidos.tocar("texto", true, -6.0, float(PERSONAJES.get(_quien, {}).get("tono", 1.0)))
			if _caracteres >= _texto.get_total_character_count():
				_fin_escritura()
		if _personaje.texture and not _personaje.has_meta("gesto") and Config.animaciones:
			_personaje.scale = Vector2(1.0, 1.0 + 0.009 * absf(sin(_t * 15.0)))
	if is_instance_valid(_rayos) and _rayos.visible:
		_rayos.rotation += delta * 0.12
	if is_instance_valid(_puntos):
		_puntos.queue_redraw()
	_seguir.modulate.a = (0.6 + 0.4 * sin(_t * 5.0)) if _esperando_toque else 0.0
	if _personaje.texture and not _personaje.has_meta("gesto") and not _escribiendo:
		_personaje.scale = Vector2(1.0, 1.0 + 0.008 * sin(_t * 1.9))
	if not _cerrando:
		_halo.modulate.a = 0.55 + 0.15 * sin(_t * 2.4)
	if _marco_alzada.visible:
		_marco_alzada.modulate.a = 0.75 + 0.25 * sin(_t * 4.0)

func _crear_personaje():
	_rayos = Control.new()
	_rayos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rayos.draw.connect(func():
		var c := _rayos.size / 2.0
		var r := _rayos.size.x * 0.5
		for k in 12:
			var a := k * TAU / 12.0
			_rayos.draw_colored_polygon(PackedVector2Array([c, c + Vector2(cos(a - 0.09), sin(a - 0.09)) * r, c + Vector2(cos(a + 0.09), sin(a + 0.09)) * r]), Color(1, 1, 1, 0.05)))
	_rayos.visible = Config.efectos_altos()
	add_child(_rayos)
	_halo = TextureRect.new()
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	gt.width = 128
	gt.height = 128
	_halo.texture = gt
	_halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_halo.stretch_mode = TextureRect.STRETCH_SCALE
	_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_halo.self_modulate = Color(1, 1, 1, 0)
	add_child(_halo)
	_personaje = TextureRect.new()
	_personaje.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_personaje.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_personaje.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_personaje.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_personaje.modulate.a = 0.0
	add_child(_personaje)

func _estilo(bg: Color, borde: Color, radio := 16, grosor := 2, margen := 10.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borde
	s.set_border_width_all(grosor)
	s.set_corner_radius_all(radio)
	s.set_content_margin_all(margen)
	s.anti_aliasing = true
	return s

func _label(texto: String, tam: int, color := Color.WHITE, alinear := HORIZONTAL_ALIGNMENT_LEFT, italica := false) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = alinear
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	if italica:
		l.add_theme_font_override("font", _fuente)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _crear_caja():
	_caja = Panel.new()
	_caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := _estilo(Color(0.012, 0.045, 0.065, 0.95), Color(1, 1, 1, 0.14), 18, 1)
	st.border_width_top = 3
	st.border_color = EstiloPMS.C_ACENTO
	st.shadow_color = Color(0, 0, 0, 0.5)
	st.shadow_size = 18
	_caja.add_theme_stylebox_override("panel", st)
	_caja.modulate.a = 0.0
	add_child(_caja)
	_texto = RichTextLabel.new()
	_texto.bbcode_enabled = true
	_texto.scroll_active = false
	_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_texto.add_theme_font_size_override("normal_font_size", 22)
	_texto.add_theme_color_override("default_color", Color("#F2F6FF"))
	_texto.add_theme_constant_override("line_separation", 5)
	_caja.add_child(_texto)
	_texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_texto.offset_left = 28
	_texto.offset_top = 30
	_texto.offset_right = -28
	_texto.offset_bottom = -30
	_seguir = HBoxContainer.new()
	_seguir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_seguir.add_theme_constant_override("separation", 6)
	_seguir.add_child(_label("TOCA PARA SEGUIR", 11, Color(1, 1, 1, 0.65)))
	_seguir.add_child(_label("▶", 13, EstiloPMS.C_ACENTO))
	_caja.add_child(_seguir)
	_seguir.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_seguir.offset_left = -170
	_seguir.offset_top = -30
	_seguir.offset_right = -18
	_seguir.offset_bottom = -8
	_seguir.alignment = BoxContainer.ALIGNMENT_END
	_placa = PanelContainer.new()
	_placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_placa.modulate.a = 0.0
	add_child(_placa)
	var fp := HBoxContainer.new()
	fp.add_theme_constant_override("separation", 10)
	fp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_placa.add_child(fp)
	_bandera = TextureRect.new()
	_bandera.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bandera.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_bandera.custom_minimum_size = Vector2(36, 24)
	_bandera.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bandera.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fp.add_child(_bandera)
	var tn := VBoxContainer.new()
	tn.add_theme_constant_override("separation", -5)
	tn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fp.add_child(tn)
	_lbl_nombre = _label("", 19, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
	tn.add_child(_lbl_nombre)
	_lbl_rol = _label("", 10, Color(1, 1, 1, 0.75))
	tn.add_child(_lbl_rol)
	_puntos = Control.new()
	_puntos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_puntos.draw.connect(func():
		var n := _lineas.size()
		if n <= 1:
			return
		for k in n:
			var x := _puntos.size.x - (n - k) * 16.0
			_puntos.draw_circle(Vector2(x, 5), 4.0 if k == _i else 3.0, EstiloPMS.C_ACENTO if k <= _i else Color(1, 1, 1, 0.25)))
	_caja.add_child(_puntos)
	_puntos.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_puntos.offset_left = -150
	_puntos.offset_right = -14
	_puntos.offset_top = 12
	_puntos.offset_bottom = 22

func _crear_alzada():
	_marco_alzada = Panel.new()
	_marco_alzada.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.draw_center = false
	st.set_border_width_all(3)
	st.border_color = Color.WHITE
	st.set_corner_radius_all(12)
	st.shadow_color = Color(EstiloPMS.C_ACENTO, 0.7)
	st.shadow_size = 26
	st.anti_aliasing = true
	_marco_alzada.add_theme_stylebox_override("panel", st)
	_marco_alzada.visible = false
	_escenario.add_child(_marco_alzada)
	_alzada = ColorRect.new()
	_alzada.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load(SHADER_RECORTE)
	m.set_shader_parameter("brillo", -1.0)
	_alzada.material = m
	_alzada.visible = false
	_escenario.add_child(_alzada)

func _crear_opciones():
	_opciones = VBoxContainer.new()
	_opciones.add_theme_constant_override("separation", 10)
	_opciones.alignment = BoxContainer.ALIGNMENT_CENTER
	_opciones.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_opciones.visible = false
	_escenario.add_child(_opciones)
	var titulo := _label("ELIGE UN MODO", 13, Color(1, 1, 1, 0.6))
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_opciones.add_child(titulo)
	for o in OPCIONES:
		var fila := _fila_opcion(o)
		_opciones.add_child(fila)
		_filas_opc.append(fila)
	var sep := Control.new()
	sep.custom_minimum_size = Vector2(0, 6)
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_opciones.add_child(sep)
	_btn_confirmar = Button.new()
	_btn_confirmar.text = "CONFIRMAR"
	_btn_confirmar.focus_mode = Control.FOCUS_NONE
	_btn_confirmar.custom_minimum_size = Vector2(0, 54)
	_btn_confirmar.disabled = true
	_btn_confirmar.add_theme_font_override("font", _fuente)
	_btn_confirmar.add_theme_font_size_override("font_size", 20)
	_btn_confirmar.add_theme_color_override("font_color", Color("#04151C"))
	_btn_confirmar.add_theme_color_override("font_hover_color", Color("#04151C"))
	_btn_confirmar.add_theme_color_override("font_pressed_color", Color("#04151C"))
	_btn_confirmar.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.35))
	_btn_confirmar.add_theme_stylebox_override("normal", _estilo(EstiloPMS.C_ACENTO, EstiloPMS.C_ACENTO, 27, 0))
	_btn_confirmar.add_theme_stylebox_override("hover", _estilo(EstiloPMS.C_ACENTO_2, EstiloPMS.C_ACENTO_2, 27, 0))
	_btn_confirmar.add_theme_stylebox_override("pressed", _estilo(Color.WHITE, Color.WHITE, 27, 0))
	_btn_confirmar.add_theme_stylebox_override("disabled", _estilo(Color(1, 1, 1, 0.06), Color(1, 1, 1, 0.15), 27, 1))
	_btn_confirmar.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_btn_confirmar.set_meta("sonido", "victoria")
	_btn_confirmar.pressed.connect(_confirmar)
	_opciones.add_child(_btn_confirmar)

func _fila_opcion(o: Dictionary) -> Button:
	var color: Color = o["color"]
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 66)
	b.set_meta("id", str(o["id"]))
	b.set_meta("color", color)
	b.set_meta("sin_efecto", true)
	var st := _estilo(Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.12), 14, 1, 0)
	for e in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(e, st)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.set_meta("estilo", st)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 0
	h.offset_right = -18
	var barra := ColorRect.new()
	barra.color = color
	barra.custom_minimum_size = Vector2(5, 0)
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(barra)
	var textos := VBoxContainer.new()
	textos.alignment = BoxContainer.ALIGNMENT_CENTER
	textos.add_theme_constant_override("separation", -2)
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	textos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(textos)
	textos.add_child(_label(str(o["titulo"]), 21, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true))
	textos.add_child(_label(str(o["desc"]), 13, Color(1, 1, 1, 0.6)))
	if o.get("bloqueado", false):
		var tag := PanelContainer.new()
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var ts := _estilo(Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.25), 8, 1, 4)
		ts.content_margin_left = 10
		ts.content_margin_right = 10
		tag.add_theme_stylebox_override("panel", ts)
		tag.add_child(_label("PRÓXIMAMENTE", 11, Color(1, 1, 1, 0.7)))
		h.add_child(tag)
	var marca := _label("✓", 22, color, HORIZONTAL_ALIGNMENT_CENTER)
	marca.custom_minimum_size = Vector2(28, 0)
	marca.modulate.a = 0.0
	h.add_child(marca)
	b.set_meta("marca", marca)
	var destello := ColorRect.new()
	destello.color = Color(1, 1, 1, 0)
	destello.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(destello)
	destello.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.set_meta("destello", destello)
	b.clip_contents = true
	b.pressed.connect(_elegir.bind(str(o["id"])))
	b.resized.connect(func(): b.pivot_offset = b.size / 2.0)
	return b

func _tarjeta_imagen(titulo: String, desc: String, img: String, color: Color, cubrir: bool, boton: bool) -> Control:
	var raiz: Control
	if boton:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		for e in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			b.add_theme_stylebox_override(e, StyleBoxEmpty.new())
		b.set_meta("sonido", "aparecer")
		raiz = b
	else:
		raiz = Control.new()
		raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	raiz.clip_contents = true
	var fondo := Panel.new()
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := _estilo(Color(0.02, 0.05, 0.08, 0.97), color.lightened(0.1), 16, 2)
	st.shadow_color = Color(color, 0.0)
	st.shadow_size = 20
	fondo.add_theme_stylebox_override("panel", st)
	raiz.set_meta("estilo", st)
	raiz.add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var degradado := TextureRect.new()
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(color, 0.85), Color(color.darkened(0.5), 0.35)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0.3, 1)
	gt.width = 32
	gt.height = 32
	degradado.texture = gt
	degradado.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	degradado.stretch_mode = TextureRect.STRETCH_SCALE
	degradado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(degradado)
	degradado.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	degradado.offset_left = 3
	degradado.offset_top = 3
	degradado.offset_right = -3
	degradado.anchor_bottom = 0.68
	var foto := TextureRect.new()
	foto.texture = load(img) if ResourceLoader.exists(img) else null
	if img.contains("pixel"):
		foto.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cubrir else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	foto.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	foto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(foto)
	foto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	foto.anchor_bottom = 0.68
	if not cubrir:
		foto.offset_left = 12
		foto.offset_right = -12
		foto.offset_top = 10
		foto.offset_bottom = -4
	else:
		foto.offset_left = 3
		foto.offset_right = -3
		foto.offset_top = 3
		foto.clip_contents = true
	var barra := ColorRect.new()
	barra.color = color
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(barra)
	barra.anchor_left = 0.0
	barra.anchor_right = 1.0
	barra.anchor_top = 0.68
	barra.anchor_bottom = 0.68
	barra.offset_left = 3
	barra.offset_right = -3
	barra.offset_bottom = 3
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	raiz.add_child(v)
	v.anchor_right = 1.0
	v.anchor_top = 0.68
	v.anchor_bottom = 1.0
	v.offset_left = 12
	v.offset_right = -12
	v.offset_top = 4
	v.offset_bottom = -6
	var t := _label(titulo, 19, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
	t.clip_text = true
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(t)
	var d := _label(desc, 12, Color("#B8CCD6"), HORIZONTAL_ALIGNMENT_CENTER)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.max_lines_visible = 2
	d.custom_minimum_size = Vector2(60, 0)
	v.add_child(d)
	raiz.resized.connect(func(): raiz.pivot_offset = raiz.size / 2.0)
	return raiz

func _crear_submodos():
	_submodos = HBoxContainer.new()
	_submodos.add_theme_constant_override("separation", 14)
	_submodos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_submodos.visible = false
	_escenario.add_child(_submodos)

func _crear_saltar():
	_saltar = Button.new()
	_saltar.text = "SALTAR  ›"
	_saltar.focus_mode = Control.FOCUS_NONE
	_saltar.add_theme_font_size_override("font_size", 15)
	_saltar.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	_saltar.add_theme_stylebox_override("normal", _estilo(Color(0, 0, 0, 0.4), Color(1, 1, 1, 0.3), 20, 1))
	_saltar.add_theme_stylebox_override("hover", _estilo(Color(0, 0, 0, 0.55), EstiloPMS.C_ACENTO, 20, 1))
	_saltar.add_theme_stylebox_override("pressed", _estilo(Color(0, 0, 0, 0.65), EstiloPMS.C_ACENTO, 20, 2))
	_saltar.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_saltar.pressed.connect(_cerrar.bind(""))
	add_child(_saltar)

func _zona() -> Dictionary:
	var w := size.x
	var h := size.y
	var alto_p := h * 0.95
	var ancho_p := alto_p * 0.84
	var izq := maxf(ancho_p * 0.72, w * 0.33)
	var caja := Rect2(izq, h - ALTO_CAJA - 20.0, w - izq - 22.0, ALTO_CAJA)
	var esc := Rect2(izq, 70.0, caja.size.x, caja.position.y - 34.0 - 70.0)
	return {"personaje": Vector2(ancho_p, alto_p), "caja": caja, "escenario": esc}

func _recolocar():
	if size.x <= 0.0:
		return
	var z := _zona()
	var tp: Vector2 = z["personaje"]
	_base_x = -tp.x * 0.1
	_personaje.size = tp
	_personaje.pivot_offset = Vector2(tp.x * 0.5, tp.y)
	if not _personaje.has_meta("animando"):
		_personaje.position = Vector2(_base_x, size.y - tp.y)
	_halo.size = Vector2(tp.x * 1.3, tp.x * 1.3)
	_halo.position = Vector2(_base_x + tp.x * 0.5 - _halo.size.x * 0.5, size.y - tp.y * 0.78 - _halo.size.y * 0.5)
	_rayos.size = Vector2(tp.x * 1.6, tp.x * 1.6)
	_rayos.pivot_offset = _rayos.size / 2.0
	_rayos.position = _halo.position + _halo.size / 2.0 - _rayos.size / 2.0
	var c: Rect2 = z["caja"]
	_caja.position = c.position
	_caja.size = c.size
	_placa.position = Vector2(c.position.x + 24.0, c.position.y - 18.0)
	var e: Rect2 = z["escenario"]
	_escenario.position = e.position
	_escenario.size = e.size
	_escenario.pivot_offset = e.size / 2.0
	var ancho_opc := minf(e.size.x, 560.0)
	_opciones.position = Vector2((e.size.x - ancho_opc) / 2.0, 0)
	_opciones.size = Vector2(ancho_opc, e.size.y)
	_submodos.position = Vector2(0, 0)
	_submodos.size = Vector2(e.size.x, e.size.y - 74.0)
	_saltar.size = Vector2(120, 42)
	_saltar.position = Vector2(size.x - 120 - 22, 16)

func _empezar_rama(rama: String):
	_rama = rama
	_lineas = GUION[rama]
	_i = -1
	_siguiente()

func _siguiente():
	_i += 1
	if _i >= _lineas.size():
		if _rama != "inicio":
			_cerrar(_rama)
		return
	var l: Dictionary = _lineas[_i]
	await _poner_personaje(str(l["quien"]))
	if _cerrando:
		return
	_hacer_gesto(str(l.get("gesto", "")))
	if l.has("foco"):
		_alzar_tarjeta(str(l["foco"]))
	if l.has("sub"):
		await _mostrar_submodos()
		var s = l["sub"]
		if typeof(s) == TYPE_STRING:
			_recorrer_submodos()
		else:
			_iluminar_sub(int(s))
	if l.get("opciones", false):
		_mostrar_opciones()
	_decir(str(l["texto"]))
	_seguir.get_child(0).text = "TOCA PARA EMPEZAR" if l.get("final", false) else "TOCA PARA SEGUIR"

func _decir(texto: String):
	_texto.text = texto
	_texto.visible_characters = 0
	_caracteres = 0.0
	_escribiendo = true
	_esperando_toque = false
	if _caja.modulate.a < 0.99:
		var tw := create_tween().set_parallel(true)
		_caja.position.y += 20.0
		tw.tween_property(_caja, "modulate:a", 1.0, 0.3)
		tw.tween_property(_caja, "position:y", _caja.position.y - 20.0, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _fin_escritura():
	_escribiendo = false
	_texto.visible_characters = -1
	var l: Dictionary = _lineas[_i] if _i >= 0 and _i < _lineas.size() else {}
	_esperando_toque = not l.get("opciones", false)

func _gui_input(event: InputEvent):
	var toque: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
			or (event is InputEventScreenTouch and event.pressed)
	if not toque:
		return
	accept_event()
	if _escribiendo:
		_fin_escritura()
	elif _esperando_toque:
		_esperando_toque = false
		Sonidos.tocar("click", true, -4.0)
		_siguiente()

func _ruta_personaje(id: String) -> String:
	var base := CARPETA_PERSONAJES + str(PERSONAJES[id]["archivo"])
	for ext in ["png", "webp", "jpg"]:
		if ResourceLoader.exists(base + "." + ext):
			return base + "." + ext
	return ""

func _poner_personaje(id: String):
	if id == _quien:
		return
	var p: Dictionary = PERSONAJES[id]
	_personaje.set_meta("animando", true)
	if _quien != "":
		var tw := create_tween().set_parallel(true)
		tw.tween_property(_personaje, "position:x", _base_x - 180.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.tween_property(_personaje, "modulate:a", 0.0, 0.22)
		tw.tween_property(_placa, "modulate:a", 0.0, 0.18)
		tw.tween_property(_halo, "self_modulate:a", 0.0, 0.22)
		await tw.finished
	_quien = id
	var ruta := _ruta_personaje(id)
	_personaje.texture = load(ruta) if ruta != "" else null
	_lbl_nombre.text = str(p["nombre"])
	_lbl_rol.text = str(p.get("rol", ""))
	var rb := str(p["bandera"])
	_bandera.texture = load(rb) if rb != "" and ResourceLoader.exists(rb) else null
	var col: Color = p["color"]
	_rayos.modulate = Color(col.r, col.g, col.b, 1.0)
	_halo.self_modulate = Color(col.r, col.g, col.b, 0.0)
	var st := _estilo(col.darkened(0.2), col.lightened(0.35), 8, 2)
	st.content_margin_left = 18
	st.content_margin_right = 22
	st.content_margin_top = 3
	st.content_margin_bottom = 3
	st.skew = Vector2(0.25, 0)
	_placa.add_theme_stylebox_override("panel", st)
	var cst: StyleBoxFlat = _caja.get_theme_stylebox("panel")
	cst.border_color = col
	_personaje.position.x = _base_x - 220.0
	_personaje.scale = Vector2(0.96, 0.96)
	var tw2 := create_tween().set_parallel(true)
	tw2.tween_property(_personaje, "position:x", _base_x, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw2.tween_property(_personaje, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw2.tween_property(_personaje, "modulate:a", 1.0, 0.3)
	tw2.tween_property(_halo, "self_modulate:a", 1.0, 0.5)
	tw2.tween_property(_placa, "modulate:a", 1.0, 0.3).set_delay(0.2)
	Sonidos.tocar("aparecer", false, -3.0)
	await get_tree().create_timer(0.22).timeout
	_personaje.remove_meta("animando")

func _hacer_gesto(gesto: String):
	if _gesto and _gesto.is_valid():
		_gesto.kill()
	_personaje.set_meta("gesto", true)
	_gesto = create_tween()
	match gesto:
		"salto":
			_gesto.tween_property(_personaje, "scale", Vector2(1.04, 0.97), 0.09)
			_gesto.tween_property(_personaje, "scale", Vector2(0.98, 1.04), 0.12)
			_gesto.tween_property(_personaje, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"inclina":
			_gesto.tween_property(_personaje, "rotation_degrees", 2.2, 0.25).set_trans(Tween.TRANS_SINE)
			_gesto.tween_property(_personaje, "rotation_degrees", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
		"pulso":
			_gesto.tween_property(_personaje, "scale", Vector2(1.05, 1.05), 0.12)
			_gesto.tween_property(_personaje, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		_:
			_gesto.tween_interval(0.01)
	_gesto.tween_callback(func(): _personaje.remove_meta("gesto"))

func _alzar_tarjeta(id: String):
	_ocultar(_submodos)
	_ocultar(_opciones)
	if menu == null or not menu.has_method("rect_tarjeta"):
		return
	menu.mostrar_pestana(id != "eventos")
	await get_tree().create_timer(0.6).timeout
	if _cerrando:
		return
	var r: Rect2 = menu.rect_tarjeta(id)
	if r.size == Vector2.ZERO:
		return
	var vista := size
	var m: ShaderMaterial = _alzada.material
	m.set_shader_parameter("origen", Vector4(r.position.x / vista.x, r.position.y / vista.y, r.size.x / vista.x, r.size.y / vista.y))
	var e := _escenario.size
	var escala := minf(e.x * 0.8 / r.size.x, (e.y - 10.0) / r.size.y)
	var destino := Rect2((e - r.size * escala) / 2.0, r.size * escala)
	var desde := Rect2(r.position - _escenario.position, r.size)
	_alzada.visible = true
	_marco_alzada.visible = true
	_alzada.modulate.a = 1.0
	_marco_alzada.modulate.a = 1.0
	Sonidos.tocar("foco", false)
	var tw := create_tween().set_parallel(true)
	tw.tween_method(func(k: float):
		var rr := Rect2(desde.position.lerp(destino.position, k), desde.size.lerp(destino.size, k))
		_alzada.position = rr.position
		_alzada.size = rr.size
		_marco_alzada.position = rr.position
		_marco_alzada.size = rr.size, 0.0, 1.0, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(b: float): m.set_shader_parameter("brillo", b), -0.3, 1.4, 1.1).set_delay(0.5)

func _soltar_tarjeta():
	if not _alzada.visible:
		return
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_alzada, "modulate:a", 0.0, 0.25)
	tw.tween_property(_marco_alzada, "modulate:a", 0.0, 0.2)
	tw.tween_property(_alzada, "position:y", _alzada.position.y - 30.0, 0.25)
	await tw.finished
	_alzada.visible = false
	_marco_alzada.visible = false

func _ocultar(n: Control):
	if not n.visible:
		return
	var tw := n.create_tween()
	tw.tween_property(n, "modulate:a", 0.0, 0.2)
	tw.tween_callback(func():
		n.visible = false
		n.modulate.a = 1.0)

func _aparecer_hijos(c: Control, retraso := 0.0, final := 1.0):
	for i in c.get_child_count():
		var h: Control = c.get_child(i)
		h.pivot_offset = h.size / 2.0
		h.modulate.a = 0.0
		h.scale = Vector2(0.82, 0.82)
		var tw := h.create_tween().set_parallel(true)
		tw.tween_property(h, "modulate:a", final, 0.3).set_delay(retraso + i * 0.09)
		tw.tween_property(h, "scale", Vector2.ONE, 0.45).set_delay(retraso + i * 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_callback(Sonidos.tocar.bind("aparecer", true, -8.0)).set_delay(retraso + i * 0.09)

func _mostrar_submodos():
	if _submodos.visible and _submodos.get_meta("rama", "") == _rama:
		return
	_soltar_tarjeta()
	for h in _submodos.get_children():
		h.queue_free()
	_tarjetas_sub.clear()
	var col := _color_rama()
	for d in SUBMODOS.get(_rama, []):
		var t := _tarjeta_imagen(str(d["titulo"]), str(d["desc"]), str(d["img"]), col, bool(d.get("cubrir", false)), false)
		_submodos.add_child(t)
		_tarjetas_sub.append(t)
	_submodos.set_meta("rama", _rama)
	_submodos.visible = true
	_submodos.modulate.a = 1.0
	await get_tree().process_frame
	_aparecer_hijos(_submodos, 0.15, 0.45)
	await get_tree().create_timer(0.3).timeout

func _color_rama() -> Color:
	for o in OPCIONES:
		if o["id"] == _rama:
			return o["color"]
	return EstiloPMS.C_ACENTO

func _iluminar_sub(idx: int):
	if _tw_sub and _tw_sub.is_valid():
		_tw_sub.kill()
	var color := _color_rama()
	for i in _tarjetas_sub.size():
		var t: Control = _tarjetas_sub[i]
		var activo := idx == -1 or i == idx
		var destacado := activo and idx != -1
		var st: StyleBoxFlat = t.get_meta("estilo")
		st.shadow_color = Color(color, 0.7 if destacado else 0.0)
		st.border_color = Color.WHITE if destacado else color.lightened(0.1)
		var tw := t.create_tween().set_parallel(true)
		tw.tween_property(t, "modulate", Color(1, 1, 1, 1) if activo else Color(0.55, 0.55, 0.6, 0.75), 0.3)
		tw.tween_property(t, "scale", Vector2(1.05, 1.05) if destacado else (Vector2.ONE if activo else Vector2(0.95, 0.95)), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if idx >= 0:
		Sonidos.tocar("foco", false, -9.0)

func _recorrer_submodos():
	if _tw_sub and _tw_sub.is_valid():
		_tw_sub.kill()
	_tw_sub = create_tween()
	for i in _tarjetas_sub.size():
		_tw_sub.tween_callback(_iluminar_sub.bind(i)).set_delay(0.3 if i == 0 else 0.6)
	_tw_sub.tween_callback(_iluminar_sub.bind(-1)).set_delay(0.7)

func _mostrar_opciones():
	_soltar_tarjeta()
	_ocultar(_submodos)
	_seleccion = ""
	_btn_confirmar.disabled = true
	for f in _filas_opc:
		_pintar_fila(f, false, false)
	_opciones.visible = true
	_opciones.modulate.a = 1.0
	await get_tree().process_frame
	if Config.animaciones:
		for i in _opciones.get_child_count():
			var h: Control = _opciones.get_child(i)
			var destino := h.position.x
			h.modulate.a = 0.0
			h.position.x = destino + 40.0
			var tw := h.create_tween().set_parallel(true)
			tw.tween_property(h, "modulate:a", 1.0, 0.3).set_delay(0.08 + i * 0.07)
			tw.tween_property(h, "position:x", destino, 0.45).set_delay(0.08 + i * 0.07).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _pintar_fila(f: Button, elegida: bool, hay_eleccion: bool):
	var color: Color = f.get_meta("color")
	var st: StyleBoxFlat = f.get_meta("estilo")
	st.bg_color = Color(color, 0.18) if elegida else Color(1, 1, 1, 0.04)
	st.border_color = color.lightened(0.2) if elegida else Color(1, 1, 1, 0.12)
	st.set_border_width_all(2 if elegida else 1)
	f.queue_redraw()
	var marca: Label = f.get_meta("marca")
	var tw := f.create_tween().set_parallel(true)
	tw.tween_property(marca, "modulate:a", 1.0 if elegida else 0.0, Config.t(0.2))
	tw.tween_property(f, "modulate", Color(1, 1, 1, 1) if (elegida or not hay_eleccion) else Color(0.7, 0.7, 0.75, 0.8), Config.t(0.2))

func _elegir(id: String):
	if not _opciones.visible or _cerrando:
		return
	_seleccion = id
	for fila in _filas_opc:
		var f: Button = fila
		var esta: bool = f.get_meta("id") == id
		_pintar_fila(f, esta, true)
		if esta and Config.animaciones:
			var tw := f.create_tween()
			tw.tween_property(f, "scale", Vector2(0.96, 0.96), 0.06)
			tw.tween_property(f, "scale", Vector2(1.03, 1.03), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(f, "scale", Vector2.ONE, 0.15)
			var dest: ColorRect = f.get_meta("destello")
			dest.color.a = 0.28
			dest.create_tween().tween_property(dest, "color:a", 0.0, 0.35)
		elif not esta:
			f.scale = Vector2.ONE
	var estaba := _btn_confirmar.disabled
	_btn_confirmar.disabled = false
	if estaba and Config.animaciones:
		_btn_confirmar.pivot_offset = _btn_confirmar.size / 2.0
		_btn_confirmar.scale = Vector2(0.9, 0.9)
		_btn_confirmar.create_tween().tween_property(_btn_confirmar, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _confirmar():
	if _seleccion == "" or _cerrando:
		return
	var tw := _opciones.create_tween().set_parallel(true)
	tw.tween_property(_opciones, "modulate:a", 0.0, Config.t(0.25))
	tw.tween_property(_opciones, "position:y", _opciones.position.y - 20.0, Config.t(0.25))
	await tw.finished
	_opciones.visible = false
	_opciones.position.y += 20.0
	_empezar_rama(_seleccion)

func _cerrar(destino: String):
	if _cerrando:
		return
	_cerrando = true
	_escribiendo = false
	_esperando_toque = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Ajustes.guardar("tutorial", "visto", true)
	Misiones.registrar("tutorial")
	Musica.amortiguar(false)
	Musica.ocultar_avisos(false)
	var d := float(_mat_velo.get_shader_parameter("desenfoque"))
	var o := float(_mat_velo.get_shader_parameter("oscuro"))
	var dur := Config.t(0.55)
	var tw := create_tween().set_parallel(true)
	tw.tween_method(func(v: float):
		_mat_velo.set_shader_parameter("desenfoque", d * v)
		_mat_velo.set_shader_parameter("oscuro", o * v), 1.0, 0.0, dur).set_delay(dur * 0.3)
	tw.tween_property(_personaje, "position:x", _personaje.position.x - 260.0, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_property(_personaje, "modulate:a", 0.0, dur * 0.8)
	for n in [_halo, _rayos, _saltar, _escenario]:
		tw.tween_property(n, "modulate:a", 0.0, dur * 0.6)
	tw.tween_property(_escenario, "scale", Vector2(0.92, 0.92), dur)
	tw.tween_property(_caja, "position:y", size.y + 40.0, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_property(_placa, "position:y", size.y + 20.0, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_property(_caja, "modulate:a", 0.0, dur)
	tw.tween_property(_placa, "modulate:a", 0.0, dur)
	await tw.finished
	terminado.emit(destino)
	queue_free()
