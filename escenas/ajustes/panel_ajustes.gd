class_name PanelAjustes
extends Control

const SHADER_VELO := "res://shaders/desenfoque_foco.gdshader"
const FUENTE := "res://recursos/fuentes/Montserrat-SemiBold.ttf"
const C_FONDO := Color(0.012, 0.05, 0.07, 0.97)
const C_LATERAL := Color(0.008, 0.035, 0.05, 1.0)
const C_ACENTO := Color("#3FD8E2")
const C_SUAVE := Color("#8FB8C2")
const C_TEXTO := Color("#EAF4F7")
const ARCHIVOS_DATOS := ["user://partida.json", "user://carrera.json", "user://carrera_dt.json", "user://alineacion.json", "user://garantias.cfg", "user://captura_plantilla.png"]

const PESTANAS := [
	["SONIDO", "_pestana_sonido"],
	["MÚSICA", "_pestana_musica"],
	["GRÁFICOS", "_pestana_graficos"],
	["JUEGO", "_pestana_juego"],
	["REGLAS", "_pestana_reglas"],
	["CRÉDITOS", "_pestana_creditos"],
	["LICENCIAS", "_pestana_licencias"],
	["TÉRMINOS", "_pestana_terminos"],
	["PRIVACIDAD", "_pestana_privacidad"],
	["ACERCA DE", "_pestana_acerca"],
]

static var _abierto: PanelAjustes

var _capa: CanvasLayer
var _fuente: FontVariation
var _mat: ShaderMaterial
var _panel: PanelContainer
var _botones: Array = []
var _indicador: ColorRect
var _titulo: Label
var _contenido: ScrollContainer
var _actual := -1
var _barra_musica: Control
var _lbl_tiempo: Label
var _lbl_cancion: Label
var _lista_canciones: VBoxContainer
var _ecualizador: Control
var _btn_pausa: Button
var _t := 0.0
var _cerrando := false

static func abrir(pestana := 0) -> PanelAjustes:
	if is_instance_valid(_abierto):
		_abierto._mostrar_pestana(pestana)
		return _abierto
	var capa := CanvasLayer.new()
	capa.layer = 95
	var p := PanelAjustes.new()
	p._capa = capa
	capa.add_child(p)
	(Engine.get_main_loop() as SceneTree).root.add_child(capa)
	_abierto = p
	p._mostrar_pestana(pestana)
	return p

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_fuente = FontVariation.new()
	_fuente.base_font = load(FUENTE)
	_fuente.variation_embolden = 0.6
	_fuente.variation_transform = Transform2D(Vector2(1, 0), Vector2(-0.18, 1), Vector2.ZERO)
	var velo := ColorRect.new()
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if Config.efectos_medios():
		_mat = ShaderMaterial.new()
		_mat.shader = load(SHADER_VELO)
		_mat.set_shader_parameter("desenfoque", 0.0)
		_mat.set_shader_parameter("oscuro", 0.0)
		velo.material = _mat
	else:
		velo.color = Color(0, 0.02, 0.03, 0.85)
	add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			cerrar())
	velo.mouse_filter = Control.MOUSE_FILTER_STOP
	_construir()
	Musica.amortiguar(true)
	Musica.cancion_cambiada.connect(_al_cambiar_cancion)
	var tw := create_tween().set_parallel(true)
	if _mat:
		tw.tween_method(func(v: float): _mat.set_shader_parameter("desenfoque", v), 0.0, 2.6, Config.t(0.4))
		tw.tween_method(func(v: float): _mat.set_shader_parameter("oscuro", v), 0.0, 0.55, Config.t(0.4))
	_panel.modulate.a = 0.0
	_panel.scale = Vector2(0.94, 0.94)
	tw.tween_property(_panel, "modulate:a", 1.0, Config.t(0.25))
	tw.tween_property(_panel, "scale", Vector2.ONE, Config.t(0.4)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sonidos.tocar("aparecer", false, -4.0)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		cerrar()

func _process(delta: float):
	_t += delta
	if is_instance_valid(_barra_musica):
		var p := Musica.progreso()
		_barra_musica.set_meta("k", p.x / p.y if p.y > 0.0 else 0.0)
		_barra_musica.queue_redraw()
		_lbl_tiempo.text = "%s / %s" % [_mmss(p.x), _mmss(p.y)]
	if is_instance_valid(_ecualizador):
		_ecualizador.queue_redraw()

func _mmss(s: float) -> String:
	return "%d:%02d" % [int(s) / 60, int(s) % 60]

func cerrar():
	if _cerrando:
		return
	_cerrando = true
	Musica.amortiguar(false)
	Sonidos.tocar("atras", false)
	var tw := create_tween().set_parallel(true)
	if _mat:
		tw.tween_method(func(v: float): _mat.set_shader_parameter("desenfoque", v), 2.6, 0.0, Config.t(0.25))
		tw.tween_method(func(v: float): _mat.set_shader_parameter("oscuro", v), 0.55, 0.0, Config.t(0.25))
	tw.tween_property(self, "modulate:a", 0.0, Config.t(0.25))
	tw.tween_property(_panel, "scale", Vector2(0.95, 0.95), Config.t(0.25))
	await tw.finished
	_capa.queue_free()

func _estilo(bg: Color, borde: Color, radio := 14, grosor := 1, margen := 12.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borde
	s.set_border_width_all(grosor)
	s.set_corner_radius_all(radio)
	s.set_content_margin_all(margen)
	s.anti_aliasing = true
	return s

func _label(t: String, tam := 15, color := C_TEXTO, italica := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	if italica:
		l.add_theme_font_override("font", _fuente)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _boton(t: String, accion: Callable, color := C_ACENTO, alto := 46.0) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, alto)
	b.add_theme_font_override("font", _fuente)
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_stylebox_override("normal", _estilo(Color(color, 0.12), Color(color, 0.7), 23, 2))
	b.add_theme_stylebox_override("hover", _estilo(Color(color, 0.22), color, 23, 2))
	b.add_theme_stylebox_override("pressed", _estilo(Color(color, 0.32), Color.WHITE, 23, 2))
	b.add_theme_stylebox_override("disabled", _estilo(Color(0.2, 0.2, 0.2, 0.3), Color(0.4, 0.4, 0.4), 23, 1))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if accion.is_valid():
		b.pressed.connect(accion)
	return b

func _construir():
	var centro := CenterContainer.new()
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	var st := _estilo(C_FONDO, Color(C_ACENTO, 0.45), 22, 1, 0)
	st.shadow_color = Color(0, 0, 0, 0.6)
	st.shadow_size = 30
	_panel.add_theme_stylebox_override("panel", st)
	_panel.custom_minimum_size = Vector2(minf(get_viewport_rect().size.x - 48.0, 1100.0), get_viewport_rect().size.y - 40.0)
	_panel.resized.connect(func(): _panel.pivot_offset = _panel.size / 2.0)
	centro.add_child(_panel)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 0)
	_panel.add_child(fila)
	var lateral := PanelContainer.new()
	var sl := _estilo(C_LATERAL, Color(0, 0, 0, 0), 22, 0, 0)
	sl.corner_radius_top_right = 0
	sl.corner_radius_bottom_right = 0
	lateral.add_theme_stylebox_override("panel", sl)
	lateral.custom_minimum_size = Vector2(210, 0)
	fila.add_child(lateral)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 2)
	lateral.add_child(lv)
	var marca := MarginContainer.new()
	for k in [["margin_left", 18], ["margin_top", 16], ["margin_bottom", 10], ["margin_right", 18]]:
		marca.add_theme_constant_override(k[0], k[1])
	lv.add_child(marca)
	var logo := TextureRect.new()
	logo.texture = EstiloPMS.logo()
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(0, 40)
	marca.add_child(logo)
	var lista := Control.new()
	lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_child(lista)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lista.add_child(sc)
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var botones := VBoxContainer.new()
	botones.add_theme_constant_override("separation", 2)
	botones.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(botones)
	_indicador = ColorRect.new()
	_indicador.color = C_ACENTO
	_indicador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_indicador.size = Vector2(4, 30)
	for i in PESTANAS.size():
		var b := Button.new()
		b.text = "   " + str(PESTANAS[i][0])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 40)
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_color_override("font_color", C_SUAVE)
		b.add_theme_color_override("font_hover_color", Color.WHITE)
		b.add_theme_color_override("font_pressed_color", Color.WHITE)
		for e in ["normal", "focus"]:
			b.add_theme_stylebox_override(e, StyleBoxEmpty.new())
		b.add_theme_stylebox_override("hover", _estilo(Color(1, 1, 1, 0.04), Color(0, 0, 0, 0), 0, 0, 0))
		b.add_theme_stylebox_override("pressed", _estilo(Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 0, 0, 0))
		b.set_meta("sin_efecto", true)
		b.pressed.connect(_mostrar_pestana.bind(i))
		botones.add_child(b)
		_botones.append(b)
	lista.add_child(_indicador)
	var ver := _label("v%s  ·  Zero Studios" % str(ProjectSettings.get_setting("application/config/version", "1.0")), 11, Color(1, 1, 1, 0.35))
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var mv := MarginContainer.new()
	mv.add_theme_constant_override("margin_bottom", 12)
	mv.add_child(ver)
	lv.add_child(mv)
	var der := VBoxContainer.new()
	der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	der.add_theme_constant_override("separation", 10)
	var md := MarginContainer.new()
	md.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k in [["margin_left", 26], ["margin_top", 18], ["margin_bottom", 18], ["margin_right", 22]]:
		md.add_theme_constant_override(k[0], k[1])
	fila.add_child(md)
	md.add_child(der)
	var cab := HBoxContainer.new()
	der.add_child(cab)
	var barra := ColorRect.new()
	barra.color = C_ACENTO
	barra.custom_minimum_size = Vector2(5, 28)
	barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(barra)
	_titulo = _label("", 26, Color.WHITE, true)
	_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(_titulo)
	var x := _boton("CERRAR", cerrar, Color("#9FB3C2"), 40)
	x.custom_minimum_size = Vector2(120, 40)
	cab.add_child(x)
	_contenido = ScrollContainer.new()
	_contenido.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_contenido.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	der.add_child(_contenido)

func _mostrar_pestana(i: int):
	if i == _actual or i < 0 or i >= PESTANAS.size():
		return
	_actual = i
	for k in _botones.size():
		_botones[k].add_theme_color_override("font_color", Color.WHITE if k == i else C_SUAVE)
	_titulo.text = str(PESTANAS[i][0])
	for h in _contenido.get_children():
		h.queue_free()
	_barra_musica = null
	_ecualizador = null
	_lista_canciones = null
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 14)
	_contenido.add_child(v)
	call(str(PESTANAS[i][1]), v)
	_contenido.scroll_vertical = 0
	v.modulate.a = 0.0
	var tw := v.create_tween().set_parallel(true)
	tw.tween_property(v, "modulate:a", 1.0, Config.t(0.22))
	_mover_indicador.call_deferred(i)

func _mover_indicador(i: int):
	if i >= _botones.size():
		return
	var b: Button = _botones[i]
	var destino := Vector2(0, b.position.y + 5)
	_indicador.size = Vector2(4, b.size.y - 10)
	if Config.animaciones:
		create_tween().tween_property(_indicador, "position", destino, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		_indicador.position = destino

func _tarjeta(v: VBoxContainer, titulo: String, desc := "") -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _estilo(Color(1, 1, 1, 0.035), Color(1, 1, 1, 0.07), 16, 1, 16))
	v.add_child(p)
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 10)
	p.add_child(c)
	if titulo != "":
		c.add_child(_label(titulo, 16, Color.WHITE, true))
	if desc != "":
		var d := _label(desc, 13, C_SUAVE)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		c.add_child(d)
	return c

func _deslizador(padre: Control, titulo: String, valor: float, accion: Callable):
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	padre.add_child(h)
	var l := _label(titulo, 15)
	l.custom_minimum_size = Vector2(120, 0)
	h.add_child(l)
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.01
	s.value = valor
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.custom_minimum_size = Vector2(0, 34)
	var pista := _estilo(Color(1, 1, 1, 0.12), Color(0, 0, 0, 0), 4, 0, 0)
	pista.content_margin_top = 4
	pista.content_margin_bottom = 4
	var lleno := _estilo(C_ACENTO, Color(0, 0, 0, 0), 4, 0, 0)
	lleno.content_margin_top = 4
	lleno.content_margin_bottom = 4
	s.add_theme_stylebox_override("slider", pista)
	s.add_theme_stylebox_override("grabber_area", lleno)
	s.add_theme_stylebox_override("grabber_area_highlight", lleno)
	h.add_child(s)
	var pct := _label("%d%%" % roundi(valor * 100.0), 15, C_ACENTO)
	pct.custom_minimum_size = Vector2(52, 0)
	pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(pct)
	s.value_changed.connect(func(x: float):
		pct.text = "%d%%" % roundi(x * 100.0)
		accion.call(x))
	s.drag_ended.connect(func(_c): Sonidos.tocar("click"))

func _interruptor(padre: Control, titulo: String, desc: String, valor: bool, accion: Callable):
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	padre.add_child(h)
	var textos := VBoxContainer.new()
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	textos.add_theme_constant_override("separation", 0)
	textos.add_child(_label(titulo, 15))
	if desc != "":
		var d := _label(desc, 12, C_SUAVE)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		textos.add_child(d)
	h.add_child(textos)
	var b := Button.new()
	b.toggle_mode = true
	b.button_pressed = valor
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(64, 34)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for e in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		b.add_theme_stylebox_override(e, StyleBoxEmpty.new())
	b.set_meta("k", 1.0 if valor else 0.0)
	b.draw.connect(func():
		var k := float(b.get_meta("k", 0.0))
		var r := Rect2(Vector2(0, 3), b.size - Vector2(0, 6))
		var fondo := _estilo(Color(0.2, 0.26, 0.3).lerp(C_ACENTO, k), Color(0, 0, 0, 0), int(r.size.y / 2.0), 0, 0)
		b.draw_style_box(fondo, r)
		var rad := r.size.y / 2.0 - 4.0
		b.draw_circle(Vector2(lerpf(r.position.x + rad + 4.0, r.end.x - rad - 4.0, k), r.get_center().y), rad, Color.WHITE))
	b.toggled.connect(func(on: bool):
		var tw := b.create_tween()
		tw.tween_method(func(x: float):
			b.set_meta("k", x)
			b.queue_redraw(), float(b.get_meta("k", 0.0)), 1.0 if on else 0.0, Config.t(0.18))
		accion.call(on))
	h.add_child(b)

func _segmentado(padre: Control, titulo: String, opciones: Array, indice: int, accion: Callable):
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	padre.add_child(h)
	var l := _label(titulo, 15)
	l.custom_minimum_size = Vector2(150, 0)
	h.add_child(l)
	var g := HBoxContainer.new()
	g.add_theme_constant_override("separation", 6)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(g)
	var botones: Array = []
	for i in opciones.size():
		var b := Button.new()
		b.text = str(opciones[i])
		b.toggle_mode = true
		b.button_pressed = i == indice
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 40)
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_color_override("font_pressed_color", Color("#04151C"))
		b.add_theme_color_override("font_hover_pressed_color", Color("#04151C"))
		b.add_theme_stylebox_override("normal", _estilo(Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.15), 12, 1, 6))
		b.add_theme_stylebox_override("hover", _estilo(Color(1, 1, 1, 0.1), C_ACENTO, 12, 1, 6))
		b.add_theme_stylebox_override("pressed", _estilo(C_ACENTO, C_ACENTO, 12, 1, 6))
		b.add_theme_stylebox_override("hover_pressed", _estilo(C_ACENTO.lightened(0.2), C_ACENTO, 12, 1, 6))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.pressed.connect(func():
			for o in botones:
				o.set_pressed_no_signal(o == b)
			accion.call(i))
		botones.append(b)
		g.add_child(b)

func _pestana_sonido(v: VBoxContainer):
	var c := _tarjeta(v, "Volumen")
	_deslizador(c, "Música", Musica.get_volumen(), func(x: float): Musica.set_volumen(x))
	_deslizador(c, "Efectos", Sonidos.get_volumen(), func(x: float): Sonidos.set_volumen(x))
	var c2 := _tarjeta(v, "Respuesta táctil")
	_interruptor(c2, "Vibración", "Vibra suavemente al pulsar botones (solo en móvil).", Config.vibracion, func(on: bool): Config.cambiar("vibracion", on))
	var probar := _boton("PROBAR SONIDOS", func():
		for k in 3:
			get_tree().create_timer(k * 0.25).timeout.connect(Sonidos.tocar.bind(["click", "aparecer", "victoria"][k], false)))
	probar.custom_minimum_size = Vector2(220, 44)
	probar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	c2.add_child(probar)

func _pestana_musica(v: VBoxContainer):
	var c := _tarjeta(v, "")
	var f := HBoxContainer.new()
	f.add_theme_constant_override("separation", 14)
	c.add_child(f)
	var eq := Control.new()
	_ecualizador = eq
	eq.custom_minimum_size = Vector2(54, 54)
	eq.draw.connect(func():
		var s := eq.size
		for k in 5:
			var alto := 0.25 + 0.75 * absf(sin(_t * (3.0 + k * 1.3) + k)) if Musica.sonando() else 0.2
			var w := s.x / 5.0
			eq.draw_rect(Rect2(k * w + 2, s.y * (1.0 - alto), w - 4, s.y * alto), C_ACENTO.lerp(Color.WHITE, k / 6.0)))
	f.add_child(eq)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	f.add_child(info)
	info.add_child(_label("SONANDO AHORA", 11, C_SUAVE))
	_lbl_cancion = _label("", 20, Color.WHITE, true)
	_lbl_cancion.clip_text = true
	_lbl_cancion.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	info.add_child(_lbl_cancion)
	var bm := Control.new()
	_barra_musica = bm
	bm.custom_minimum_size = Vector2(0, 8)
	bm.draw.connect(func():
		var s := bm.size
		var k := float(bm.get_meta("k", 0.0))
		bm.draw_rect(Rect2(0, s.y / 2 - 2, s.x, 4), Color(1, 1, 1, 0.12))
		bm.draw_rect(Rect2(0, s.y / 2 - 2, s.x * k, 4), C_ACENTO)
		bm.draw_circle(Vector2(s.x * k, s.y / 2), 5, Color.WHITE))
	info.add_child(bm)
	_lbl_tiempo = _label("", 11, C_SUAVE)
	info.add_child(_lbl_tiempo)
	var controles := HBoxContainer.new()
	controles.add_theme_constant_override("separation", 8)
	controles.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_child(controles)
	var ant := _boton("◀◀", func(): Musica.anterior())
	ant.custom_minimum_size = Vector2(70, 46)
	controles.add_child(ant)
	_btn_pausa = _boton("PAUSA" if Musica.sonando() else "PLAY", func():
		Musica.alternar_pausa()
		_btn_pausa.text = "PAUSA" if Musica.sonando() else "PLAY")
	_btn_pausa.custom_minimum_size = Vector2(120, 46)
	controles.add_child(_btn_pausa)
	var sig := _boton("▶▶", func(): Musica.siguiente_suave())
	sig.custom_minimum_size = Vector2(70, 46)
	controles.add_child(sig)
	_interruptor(c, "Repetir la canción actual", "Si está desactivado, las canciones suenan en orden aleatorio sin repetirse.", Musica.get_repetir(), func(on: bool): Musica.set_repetir(on))
	var c2 := _tarjeta(v, "Banda sonora original", "Toca una canción para escucharla.")
	_lista_canciones = VBoxContainer.new()
	_lista_canciones.add_theme_constant_override("separation", 4)
	c2.add_child(_lista_canciones)
	var titulos := Musica.lista()
	for i in titulos.size():
		var b := Button.new()
		b.text = "  %02d    %s" % [i + 1, titulos[i].replace("Zero Studios - ", "")]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 42)
		b.add_theme_font_size_override("font_size", 15)
		b.add_theme_stylebox_override("normal", _estilo(Color(1, 1, 1, 0.03), Color(0, 0, 0, 0), 10, 0, 6))
		b.add_theme_stylebox_override("hover", _estilo(Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 10, 0, 6))
		b.add_theme_stylebox_override("pressed", _estilo(Color(C_ACENTO, 0.2), Color(0, 0, 0, 0), 10, 0, 6))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.pressed.connect(func(): Musica.reproducir_indice(i))
		_lista_canciones.add_child(b)
	_al_cambiar_cancion("")

func _al_cambiar_cancion(_t2: String):
	if not is_instance_valid(_lbl_cancion):
		return
	var titulos := Musica.lista()
	var i := Musica.indice_actual()
	_lbl_cancion.text = titulos[i].replace("Zero Studios - ", "") if i >= 0 else "—"
	if is_instance_valid(_btn_pausa):
		_btn_pausa.text = "PAUSA" if Musica.sonando() else "PLAY"
	if is_instance_valid(_lista_canciones):
		for k in _lista_canciones.get_child_count():
			var b: Button = _lista_canciones.get_child(k)
			b.add_theme_color_override("font_color", C_ACENTO if k == i else C_TEXTO)

func _pestana_graficos(v: VBoxContainer):
	var c := _tarjeta(v, "Rendimiento", "Si tu móvil se calienta o va lento, baja la calidad, desactiva las animaciones o limita los FPS.")
	_segmentado(c, "Calidad gráfica", Config.CALIDADES, Config.calidad, func(i: int): Config.cambiar("calidad", i))
	var idx := Config.LIMITES_FPS.find(Config.fps)
	_segmentado(c, "Límite de FPS", Config.LIMITES_FPS.map(func(x): return str(x)), idx if idx >= 0 else 1, func(i: int): Config.cambiar("fps", Config.LIMITES_FPS[i]))
	var c2 := _tarjeta(v, "Efectos visuales")
	_interruptor(c2, "Animaciones", "Transiciones, entradas de pantalla y efectos animados.", Config.animaciones, func(on: bool): Config.cambiar("animaciones", on))
	_interruptor(c2, "Mostrar FPS", "Muestra los fotogramas por segundo en la esquina.", Config.mostrar_fps, func(on: bool): Config.cambiar("mostrar_fps", on))
	var c3 := _tarjeta(v, "Qué cambia cada calidad")
	var d := RichTextLabel.new()
	d.bbcode_enabled = true
	d.fit_content = true
	d.scroll_active = false
	d.add_theme_font_size_override("normal_font_size", 13)
	d.add_theme_color_override("default_color", C_SUAVE)
	d.text = "[b][color=#ffffff]BAJA:[/color][/b] fondos estáticos, sin desenfoque ni brillos. Máximo ahorro de batería.\n[b][color=#ffffff]MEDIA:[/color][/b] fondos animados y desenfoques, sin brillos decorativos.\n[b][color=#ffffff]ALTA:[/color][/b] todos los efectos, brillos y destellos."
	c3.add_child(d)

func _pestana_juego(v: VBoxContainer):
	var c := _tarjeta(v, "Bienvenida", "Vuelve a ver el tutorial de Raphinha y Cherki o la intro de Zero Studios.")
	var f := HBoxContainer.new()
	f.add_theme_constant_override("separation", 10)
	c.add_child(f)
	var bt := _boton("VER TUTORIAL", func():
		Ajustes.guardar("tutorial", "visto", false)
		var e := get_tree().current_scene
		cerrar()
		if e and e.has_method("abrir_tutorial"):
			get_tree().create_timer(0.35).timeout.connect(e.abrir_tutorial)
		else:
			Transicion.ir("res://escenas/menu/menu.tscn"))
	bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(bt)
	var bi := _boton("VER LA INTRO", func():
		Ajustes.guardar("intro", "vista", false)
		cerrar()
		Transicion.ir("res://escenas/intro/intro_estudio.tscn"))
	bi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(bi)
	var c2 := _tarjeta(v, "Borrar datos", "Elimina tus cartas, fichas, alineación y carreras de jugador y de DT. Tus ajustes se conservan. No se puede deshacer.")
	var borrar := _boton("BORRAR TODOS LOS DATOS", Callable(), Color("#FF5A64"))
	borrar.pressed.connect(func():
		if not borrar.has_meta("confirmar"):
			borrar.set_meta("confirmar", true)
			borrar.text = "TOCA OTRA VEZ PARA CONFIRMAR"
			Sonidos.tocar("error")
			return
		_borrar_datos())
	c2.add_child(borrar)

func _borrar_datos():
	for a in ARCHIVOS_DATOS:
		if FileAccess.file_exists(a):
			DirAccess.remove_absolute(a)
	Partida.cargada = false
	Partida.cartas = []
	Partida.copias = {}
	Partida.herramientas = {}
	Partida.temporizadores = {}
	Partida.fichas = {"oro": Partida.FICHAS_INICIALES, "violeta": Partida.FICHAS_INICIALES, "monedas": 0}
	Carrera.jugador = {}
	Carrera._cargada = false
	CarreraDT.datos = {}
	CarreraDT._cargada = false
	Misiones.borrar()
	EventosDatos.borrar()
	Copas.borrar()
	cerrar()
	Transicion.ir("res://escenas/menu/menu.tscn")

func _md(ruta: String) -> String:
	if not FileAccess.file_exists(ruta):
		return "[color=#FF5A64]No se encontró " + ruta + "[/color]"
	var out := PackedStringArray()
	for linea in FileAccess.get_file_as_string(ruta).split("\n"):
		var l := linea.strip_edges(false, true).replace("[", "[lb]")
		var partes := l.split("**")
		var con_negrita := ""
		for k in partes.size():
			con_negrita += partes[k] if k % 2 == 0 else "[b][color=#ffffff]" + partes[k] + "[/color][/b]"
		l = con_negrita
		if l.begins_with("# "):
			out.append("[font_size=26][b][color=#ffffff]" + l.substr(2) + "[/color][/b][/font_size]")
		elif l.begins_with("### "):
			out.append("[font_size=16][b][color=#F2B705]" + l.substr(4) + "[/color][/b][/font_size]")
		elif l.begins_with("## "):
			out.append("\n[font_size=19][b][color=#3FD8E2]" + l.substr(3) + "[/color][/b][/font_size]")
		elif l.begins_with("- "):
			out.append("   [color=#3FD8E2]•[/color]  " + l.substr(2))
		else:
			out.append(l)
	return "\n".join(out)

func _documento(v: VBoxContainer, ruta: String):
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.selection_enabled = false
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_theme_font_size_override("normal_font_size", 15)
	r.add_theme_font_size_override("bold_font_size", 15)
	var negrita := FontVariation.new()
	negrita.base_font = load(FUENTE)
	negrita.variation_embolden = 0.45
	r.add_theme_font_override("bold_font", negrita)
	r.add_theme_color_override("default_color", Color("#C9DDE3"))
	r.add_theme_constant_override("line_separation", 6)
	r.text = _md(ruta)
	v.add_child(r)

func _pestana_reglas(v: VBoxContainer):
	_documento(v, "res://docs/REGLAS_DEL_JUEGO.md")

func _pestana_creditos(v: VBoxContainer):
	var logo := TextureRect.new()
	logo.texture = EstiloPMS.logo()
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(0, 90)
	v.add_child(logo)
	_documento(v, "res://docs/CREDITOS.md")

func _pestana_terminos(v: VBoxContainer):
	_documento(v, "res://docs/TERMINOS_DE_SERVICIO.md")

func _pestana_privacidad(v: VBoxContainer):
	_documento(v, "res://docs/POLITICA_DE_PRIVACIDAD.md")

func _pestana_licencias(v: VBoxContainer):
	var c := _tarjeta(v, "Godot Engine", "Este juego está hecho con Godot Engine, distribuido bajo licencia MIT.")
	var g := _label(Engine.get_license_text(), 12, C_SUAVE)
	g.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c.add_child(g)
	var c2 := _tarjeta(v, "Montserrat", "Tipografía bajo SIL Open Font License 1.1. Copyright The Montserrat Project Authors.")
	var c3 := _tarjeta(v, "Componentes de terceros del motor")
	var txt := PackedStringArray()
	for info in Engine.get_copyright_info():
		var lic := PackedStringArray()
		for parte in info.get("parts", []):
			lic.append(str(parte.get("license", "")))
		txt.append("• %s  —  %s" % [str(info.get("name", "")), ", ".join(lic)])
	var l := _label("\n".join(txt), 12, C_SUAVE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c3.add_child(l)
	var c4 := _tarjeta(v, "Textos de las licencias")
	var licencias := Engine.get_license_info()
	for nombre in licencias:
		c4.add_child(_label(str(nombre), 13, Color.WHITE))
		var t := _label(str(licencias[nombre]), 11, C_SUAVE)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		c4.add_child(t)

func _pestana_acerca(v: VBoxContainer):
	var logo := TextureRect.new()
	logo.texture = EstiloPMS.logo()
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(0, 80)
	v.add_child(logo)
	var nombre := _label(EstiloPMS.NOMBRE, 16, C_ACENTO, true)
	nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(nombre)
	var c := _tarjeta(v, "Información")
	var vi := Engine.get_version_info()
	var datos := [
		["Versión del juego", str(ProjectSettings.get_setting("application/config/version", "1.0"))],
		["Estudio", "Zero Studios"],
		["Motor", "Godot %s" % str(vi.get("string", ""))],
		["Lenguajes", "GDScript  ·  Godot Shading Language"],
		["Diseño y vídeo", "HyperEZ  ·  Canva  ·  CapCut"],
		["Sistema", "%s  ·  %s" % [OS.get_name(), OS.get_model_name()]],
		["Renderizado", RenderingServer.get_current_rendering_method()],
		["Pantalla", "%d × %d" % [DisplayServer.screen_get_size().x, DisplayServer.screen_get_size().y]],
		["Procesadores", str(OS.get_processor_count())],
	]
	for d in datos:
		var h := HBoxContainer.new()
		var a := _label(d[0], 14, C_SUAVE)
		a.custom_minimum_size = Vector2(190, 0)
		h.add_child(a)
		h.add_child(_label(d[1], 14, Color.WHITE))
		c.add_child(h)
	var aviso := _label("© 2026 Zero Studios. Todos los derechos reservados.", 12, Color(1, 1, 1, 0.45))
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(aviso)
