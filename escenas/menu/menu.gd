extends Control

const ESCENA_PARTIDO_RAPIDO := "res://escenas/partido_rapido/partido_rapido.tscn"
const ESCENA_CARRERA := "res://escenas/carrera/carrera.tscn"
const ESCENA_ONLINE := "res://escenas/online/online.tscn"
const ESCENA_MISIONES := "res://escenas/misiones/misiones.tscn"
const ESCENA_EVENTOS := "res://escenas/eventos/eventos.tscn"
const ESCENA_PLANTILLA := "res://escenas/plantilla/plantilla.tscn"
const ESCENA_TIENDA := "res://escenas/tienda/tienda.tscn"
const ESCENA_MENU := "res://escenas/menu/menu.tscn"
const BIENVENIDA := preload("res://escenas/menu/bienvenida.gd")

const DESTINOS_TUTORIAL := {
	"online": ESCENA_ONLINE,
	"carrera": ESCENA_CARRERA,
	"eventos": ESCENA_EVENTOS,
}

@onready var principal: Control = $Principal
@onready var mi_club: Control = $MiClub
@onready var btn_principal: Button = $Pestanas/BtnPrincipal
@onready var btn_mi_club: Button = $Pestanas/BtnMiClub

var _lbl_aviso: Label
var _tw_aviso: Tween
var _btn_ayuda: Button
var _btn_ajustes: Button
var _lienzo: Control
var _destello_logo: ColorRect
var _brillos: Array = []
var _tutorial: Control
var _t := 0.0

func _ready():
	Musica.iniciar()
	_aplicar_estilo()
	btn_principal.pressed.connect(_mostrar.bind(true))
	btn_mi_club.pressed.connect(_mostrar.bind(false))
	_mostrar(not Partida.volver_a_mi_club)
	Partida.volver_a_mi_club = false
	$Principal/PartidoRapido.pressed.connect(_ir.bind(ESCENA_PARTIDO_RAPIDO))
	$Principal/ModoCarrera.pressed.connect(_ir.bind(ESCENA_CARRERA))
	$Principal/Online.pressed.connect(_ir.bind(ESCENA_ONLINE))
	$Principal/Copa.pressed.connect(_ir.bind("res://escenas/copas/copas.tscn"))
	$MiClub/Desafios.pressed.connect(_ir.bind(ESCENA_MISIONES))
	$MiClub/Eventos.pressed.connect(_ir.bind(ESCENA_EVENTOS))
	$MiClub/Plantilla.pressed.connect(_ir.bind(ESCENA_PLANTILLA))
	$MiClub/Tienda.pressed.connect(_ir.bind(ESCENA_TIENDA))
	for grupo in [principal, mi_club]:
		for c in grupo.get_children():
			if c is Button:
				c.mouse_entered.connect(_flotar.bind(c, true))
				c.mouse_exited.connect(_flotar.bind(c, false))
	_crear_ayuda()
	_crear_lienzo()
	_crear_aviso()
	_aplicar_calidad()
	Config.cambiado.connect(_aplicar_calidad)
	_entrada()
	if not bool(Ajustes.leer("tutorial", "visto", false)):
		get_tree().create_timer(1.1).timeout.connect(abrir_tutorial)

func _crear_lienzo():
	_lienzo = Control.new()
	_lienzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_lienzo)
	_lienzo.size = Vector2(1152, 648)
	for n in [$Jugador, $Logo, $Principal, $MiClub, $Pestanas, _btn_ayuda, _btn_ajustes]:
		n.reparent(_lienzo, false)
	_destello_logo = ColorRect.new()
	_destello_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/brillo_simple.gdshader")
	m.set_shader_parameter("color_brillo", Color(1, 1, 1, 1))
	m.set_shader_parameter("velocidad", 0.18)
	m.set_shader_parameter("ancho", 0.08)
	m.set_shader_parameter("intensidad", 0.5)
	m.set_shader_parameter("pausa", 2.5)
	_destello_logo.material = m
	var logo: TextureRect = _lienzo.get_node("Logo")
	logo.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	logo.add_child(_destello_logo)
	_destello_logo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for ruta in ["Principal/Copa/Brillo", "MiClub/Tienda/Brillo", "MiClub/Eventos/Brillo"]:
		if _lienzo.has_node(ruta):
			_brillos.append(_lienzo.get_node(ruta))
	resized.connect(_encajar)
	_encajar()
	_insignia_desafios()

func _insignia_desafios():
	var c: Control = _lienzo.get_node("MiClub/Desafios")
	c.get_node("Titulo").text = "MISIONES"
	c.get_node("Descripcion").text = "completa objetivos
y gana fichas"
	_lienzo.get_node("MiClub/Eventos/Descripcion").text = "rueda por el mundo,
arcade y ruleta"
	var n := Misiones.pendientes()
	if n <= 0:
		return
	var badge := Label.new()
	badge.text = str(n)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_theme_font_size_override("font_size", 16)
	badge.add_theme_color_override("font_color", Color.WHITE)
	var st := StyleBoxFlat.new()
	st.bg_color = Color("#FF3B4E")
	st.border_color = Color.WHITE
	st.set_border_width_all(2)
	st.set_corner_radius_all(16)
	badge.add_theme_stylebox_override("normal", st)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.size = Vector2(32, 32)
	badge.position = Vector2(c.size.x - 40, 8)
	badge.pivot_offset = Vector2(16, 16)
	c.add_child(badge)
	if Config.animaciones:
		var tw := badge.create_tween().set_loops()
		tw.tween_property(badge, "scale", Vector2(1.15, 1.15), 0.5).set_trans(Tween.TRANS_SINE)
		tw.tween_property(badge, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_SINE)

func _encajar():
	if _lienzo:
		EstiloPMS.encajar(_lienzo, Vector2(1152, 648))

func _aplicar_calidad():
	for b in _brillos:
		b.visible = Config.efectos_altos()
	if _destello_logo:
		_destello_logo.visible = Config.efectos_altos()

func _process(delta: float):
	_t += delta
	if Config.animaciones and _tutorial == null:
		var j: Control = _lienzo.get_node("Jugador")
		j.pivot_offset = Vector2(j.size.x * 0.35, j.size.y)
		j.scale = Vector2(1.0, 1.0 + 0.006 * sin(_t * 1.7))

func _ir(ruta: String):
	if _tutorial != null or Transicion.ocupado():
		return
	Partida.origen = ESCENA_MENU
	Transicion.ir(ruta)

func _mostrar(es_principal: bool):
	var cambia := principal.visible != es_principal
	principal.visible = es_principal
	mi_club.visible = not es_principal
	btn_principal.set_pressed_no_signal(es_principal)
	btn_mi_club.set_pressed_no_signal(not es_principal)
	if cambia and is_node_ready():
		_animar_tarjetas(principal if es_principal else mi_club, 0.0)

func mostrar_pestana(es_principal: bool):
	_mostrar(es_principal)

func rect_tarjeta(id: String) -> Rect2:
	var rutas := {"online": "Principal/Online", "carrera": "Principal/ModoCarrera", "eventos": "MiClub/Eventos"}
	if not rutas.has(id):
		return Rect2()
	var c: Control = _lienzo.get_node(rutas[id])
	var base: Vector2 = c.get_meta("_pos_base", c.position)
	var s := _lienzo.scale.x
	return Rect2(c.get_parent().global_position + base * s - global_position, c.size * s)

func abrir_tutorial():
	if _tutorial != null or not is_inside_tree() or Transicion.ocupado():
		return
	_tutorial = BIENVENIDA.new()
	_tutorial.menu = self
	_tutorial.terminado.connect(_fin_tutorial)
	add_child(_tutorial)
	_tutorial.iniciar()
	create_tween().tween_property(_lienzo.get_node("Jugador"), "modulate:a", 0.0, 0.4)

func _fin_tutorial(destino: String):
	_tutorial = null
	create_tween().tween_property(_lienzo.get_node("Jugador"), "modulate:a", 1.0, 0.4)
	if DESTINOS_TUTORIAL.has(destino):
		_ir(DESTINOS_TUTORIAL[destino])

func _entrada():
	if not Config.animaciones:
		return
	var jugador: Control = _lienzo.get_node("Jugador")
	var x := jugador.position.x
	jugador.position.x = x - 140
	jugador.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(jugador, "position:x", x, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(jugador, "modulate:a", 1.0, 0.45)
	var logo: Control = _lienzo.get_node("Logo")
	var y := logo.position.y
	logo.position.y = y - 30
	logo.modulate.a = 0.0
	tw.tween_property(logo, "position:y", y, 0.55).set_delay(0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(logo, "modulate:a", 1.0, 0.4).set_delay(0.15)
	for n in [_lienzo.get_node("Pestanas"), _btn_ayuda, _btn_ajustes]:
		n.modulate.a = 0.0
		tw.tween_property(n, "modulate:a", 1.0, 0.35).set_delay(0.25)
	_animar_tarjetas(principal if principal.visible else mi_club, 0.18)

func _animar_tarjetas(grupo: Control, retraso: float):
	if not Config.animaciones:
		return
	var i := 0
	for t in grupo.get_children():
		if not (t is Control):
			continue
		var c: Control = t
		if c.has_meta("_tw_entrada"):
			var viejo = c.get_meta("_tw_entrada")
			if viejo is Tween and viejo.is_valid():
				viejo.kill()
		if not c.has_meta("_pos_base"):
			c.set_meta("_pos_base", c.position)
		var base: Vector2 = c.get_meta("_pos_base")
		c.position = base + Vector2(70, 0)
		c.modulate.a = 0.0
		var tw := c.create_tween().set_parallel(true)
		tw.tween_property(c, "position", base, 0.5).set_delay(retraso + i * 0.07).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(c, "modulate:a", 1.0, 0.32).set_delay(retraso + i * 0.07)
		c.set_meta("_tw_entrada", tw)
		i += 1

func _flotar(c: Control, dentro: bool):
	if c.has_meta("_tw_flotar"):
		var viejo = c.get_meta("_tw_flotar")
		if viejo is Tween and viejo.is_valid():
			viejo.kill()
	c.pivot_offset = c.size / 2.0
	var tw := c.create_tween()
	tw.tween_property(c, "scale", Vector2(1.025, 1.025) if dentro else Vector2.ONE, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	c.set_meta("_tw_flotar", tw)

func _aplicar_estilo():
	$Fondo.visible = false
	EstiloPMS.poner_fondo(self)
	$Logo.texture = EstiloPMS.logo()
	$Logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	for b in [btn_principal, btn_mi_club]:
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
		b.add_theme_color_override("font_pressed_color", EstiloPMS.C_OSCURO)
		b.add_theme_color_override("font_hover_pressed_color", EstiloPMS.C_OSCURO)
		b.add_theme_stylebox_override("normal", _pastilla(Color(0.02, 0.09, 0.12, 0.65), Color(1, 1, 1, 0.25)))
		b.add_theme_stylebox_override("hover", _pastilla(Color(0.04, 0.16, 0.2, 0.8), EstiloPMS.C_ACENTO))
		b.add_theme_stylebox_override("pressed", _pastilla(EstiloPMS.C_ACENTO, EstiloPMS.C_ACENTO_2))
		b.add_theme_stylebox_override("hover_pressed", _pastilla(EstiloPMS.C_ACENTO_2, Color.WHITE))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _pastilla(bg: Color, borde: Color, radio := 20) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borde
	s.set_border_width_all(1)
	s.set_corner_radius_all(radio)
	s.set_content_margin_all(6)
	s.anti_aliasing = true
	return s

func _crear_ayuda():
	_btn_ayuda = Button.new()
	_btn_ayuda.text = "?"
	_btn_ayuda.tooltip_text = "Ver la bienvenida"
	_btn_ayuda.focus_mode = Control.FOCUS_NONE
	_btn_ayuda.add_theme_font_size_override("font_size", 22)
	_btn_ayuda.add_theme_color_override("font_color", Color.WHITE)
	_btn_ayuda.add_theme_stylebox_override("normal", _pastilla(Color(0.02, 0.09, 0.12, 0.65), Color(1, 1, 1, 0.25), 24))
	_btn_ayuda.add_theme_stylebox_override("hover", _pastilla(Color(0.04, 0.16, 0.2, 0.8), EstiloPMS.C_ACENTO, 24))
	_btn_ayuda.add_theme_stylebox_override("pressed", _pastilla(EstiloPMS.C_ACENTO, EstiloPMS.C_ACENTO_2, 24))
	_btn_ayuda.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_btn_ayuda.position = Vector2(728, 100)
	_btn_ayuda.size = Vector2(48, 48)
	_btn_ayuda.pressed.connect(abrir_tutorial)
	_btn_ayuda.visible = false
	add_child(_btn_ayuda)
	_btn_ajustes = Button.new()
	_btn_ajustes.text = "⚙"
	_btn_ajustes.tooltip_text = "Ajustes"
	_btn_ajustes.focus_mode = Control.FOCUS_NONE
	_btn_ajustes.add_theme_font_size_override("font_size", 24)
	_btn_ajustes.add_theme_color_override("font_color", Color.WHITE)
	for e in [["normal", _pastilla(Color(0.02, 0.09, 0.12, 0.65), Color(1, 1, 1, 0.25), 24)], ["hover", _pastilla(Color(0.04, 0.16, 0.2, 0.8), EstiloPMS.C_ACENTO, 24)],
			["pressed", _pastilla(EstiloPMS.C_ACENTO, EstiloPMS.C_ACENTO_2, 24)], ["focus", StyleBoxEmpty.new()]]:
		_btn_ajustes.add_theme_stylebox_override(e[0], e[1])
	_btn_ajustes.position = Vector2(728, 100)
	_btn_ajustes.size = Vector2(48, 48)
	_btn_ajustes.pressed.connect(func(): PanelAjustes.abrir())
	add_child(_btn_ajustes)

func _crear_aviso():
	_lbl_aviso = Label.new()
	_lbl_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_aviso.z_index = 300
	_lbl_aviso.modulate.a = 0.0
	_lbl_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lbl_aviso.add_theme_font_size_override("font_size", 20)
	_lbl_aviso.add_theme_color_override("font_color", Color("#FFB84D"))
	_lbl_aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	_lbl_aviso.add_theme_constant_override("outline_size", 6)
	add_child(_lbl_aviso)
	_lbl_aviso.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_lbl_aviso.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_lbl_aviso.offset_bottom = -30
	_lbl_aviso.offset_top = -62

func _aviso(texto: String):
	Config.aviso(texto)
