extends Control

@export_file("*.tscn") var siguiente_escena := "res://escenas/menu/menu.tscn"
@export var fondo_imagen: Texture2D = preload("res://recursos/imagenes/fondos/fondo_carga_pms.jpg")
@export var duracion_minima := 3.6

const FASES := [
	["Iniciando motor", 0.06],
	["Cargando tu club", 0.12],
	["Preparando las cartas", 0.17],
	["Montando el estadio", 0.45],
	["Afinando la música", 0.15],
	["Saltando al campo", 0.05],
]
const CONSEJOS := [
	"Completa los desafíos diarios para conseguir tokens y sobres.",
	"En Mi Club puedes armar tu mejor plantilla con tus cartas.",
	"Los jugadores Icono y Flashback se consiguen en la Tienda.",
	"En el Modo Carrera tu nota en cada partido hace crecer tu media.",
	"Entrena entre jornadas, pero vigila la energía de tu jugador.",
	"En Partido Rápido puedes simular en vivo o ver el resultado al instante.",
	"Los Eventos traen retos, modificadores y minijuegos por tiempo limitado.",
]

var _tiempo := 0.0
var _mostrado := 0.0
var _fase := 0
var _fase_iniciada := -1
var _terminada := false
var _escena: PackedScene
var _barra: Control
var _girador: Control
var _lbl_pct: Label
var _lbl_estado: Label
var _lbl_consejo: Label
var _fondo: TextureRect
var _destello: TextureRect
var _velo: ColorRect
var _consejo_i := 0

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_construir()
	_consejo_i = randi() % CONSEJOS.size()
	_lbl_consejo.text = CONSEJOS[_consejo_i]
	if ResourceLoader.load_threaded_get_status(siguiente_escena) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		ResourceLoader.load_threaded_request(siguiente_escena)
	var tw := create_tween()
	tw.tween_property(_velo, "color:a", 0.0, 0.7).set_trans(Tween.TRANS_SINE)
	_rotar_consejos()

func _construir():
	var negro := ColorRect.new()
	negro.color = EstiloPMS.C_OSCURO
	add_child(negro)
	negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_fondo = TextureRect.new()
	_fondo.texture = fondo_imagen
	_fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fondo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_fondo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_fondo)
	_fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fondo.resized.connect(func(): _fondo.pivot_offset = _fondo.size * Vector2(0.5, 0.4))
	_fondo.scale = Vector2(1.08, 1.08)
	create_tween().tween_property(_fondo, "scale", Vector2(1.0, 1.0), 9.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	_destello = TextureRect.new()
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.22), Color(1, 1, 1, 0)])
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 128
	gt.height = 4
	_destello.texture = gt
	_destello.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_destello.stretch_mode = TextureRect.STRETCH_SCALE
	_destello.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_destello.material = mat
	_destello.rotation_degrees = 18.0
	add_child(_destello)

	var sombra := TextureRect.new()
	var g2 := Gradient.new()
	g2.colors = PackedColorArray([Color(0.01, 0.06, 0.08, 0.0), Color(0.01, 0.05, 0.07, 0.75), Color(0.01, 0.04, 0.06, 0.96)])
	g2.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	var gt2 := GradientTexture2D.new()
	gt2.gradient = g2
	gt2.fill_from = Vector2(0, 0)
	gt2.fill_to = Vector2(0, 1)
	gt2.width = 4
	gt2.height = 64
	sombra.texture = gt2
	sombra.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sombra.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(sombra)
	sombra.anchor_right = 1.0
	sombra.anchor_top = 0.58
	sombra.anchor_bottom = 1.0

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 8)
	add_child(caja)
	caja.anchor_right = 1.0
	caja.anchor_top = 1.0
	caja.anchor_bottom = 1.0
	caja.offset_left = 56
	caja.offset_right = -56
	caja.offset_top = -132
	caja.offset_bottom = -22

	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 12)
	caja.add_child(fila)
	_girador = Control.new()
	_girador.custom_minimum_size = Vector2(26, 26)
	_girador.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_girador.draw.connect(_dibujar_girador)
	fila.add_child(_girador)
	var textos := VBoxContainer.new()
	textos.add_theme_constant_override("separation", 0)
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(textos)
	_lbl_estado = _texto("", 17, Color.WHITE)
	textos.add_child(_lbl_estado)
	_lbl_consejo = _texto("", 13, Color(0.75, 0.92, 0.95, 0.85))
	_lbl_consejo.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_lbl_consejo.clip_text = true
	textos.add_child(_lbl_consejo)
	_lbl_pct = _texto("0%", 30, Color.WHITE)
	_lbl_pct.size_flags_vertical = Control.SIZE_SHRINK_END
	fila.add_child(_lbl_pct)

	_barra = Control.new()
	_barra.custom_minimum_size = Vector2(0, 6)
	_barra.draw.connect(_dibujar_barra)
	caja.add_child(_barra)

	var pie := HBoxContainer.new()
	caja.add_child(pie)
	var nombre := _texto(EstiloPMS.NOMBRE, 11, EstiloPMS.C_ACENTO_2)
	nombre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pie.add_child(nombre)
	var version := str(ProjectSettings.get_setting("application/config/version", "1.0"))
	pie.add_child(_texto("v%s   ·   © Zero Studios" % version, 11, Color(1, 1, 1, 0.5)))

	_velo = ColorRect.new()
	_velo.color = Color(0, 0, 0, 1)
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_velo)
	_velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _texto(t: String, tam: int, color: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("outline_size", 4)
	return l

func _rotar_consejos():
	while is_inside_tree() and not _terminada:
		await get_tree().create_timer(3.2).timeout
		if _terminada or not is_inside_tree():
			return
		var tw := create_tween()
		tw.tween_property(_lbl_consejo, "modulate:a", 0.0, 0.25)
		await tw.finished
		_consejo_i = (_consejo_i + 1) % CONSEJOS.size()
		_lbl_consejo.text = CONSEJOS[_consejo_i]
		create_tween().tween_property(_lbl_consejo, "modulate:a", 1.0, 0.35)

func _dibujar_girador():
	var c := _girador.size / 2.0
	var r := minf(c.x, c.y) - 2.0
	_girador.draw_arc(c, r, 0.0, TAU, 32, Color(1, 1, 1, 0.15), 2.5, true)
	var a := _tiempo * 5.0
	_girador.draw_arc(c, r, a, a + PI * 0.65, 24, EstiloPMS.C_ACENTO, 2.5, true)
	_girador.draw_circle(c, r * 0.32, Color(1, 1, 1, 0.9))

func _dibujar_barra():
	var s := _barra.size
	var r := s.y / 2.0
	_barra.draw_rect(Rect2(Vector2.ZERO, s), Color(1, 1, 1, 0.12))
	var w := s.x * _mostrado
	if w <= 1.0:
		return
	for i in 3:
		var e := float(i + 1) * 2.5
		_barra.draw_rect(Rect2(0, -e, w, s.y + e * 2.0), Color(EstiloPMS.C_ACENTO, 0.09 - i * 0.025))
	var pasos := 24
	for k in pasos:
		var x0 := w * k / pasos
		var c := EstiloPMS.C_ACENTO.lerp(Color.WHITE, float(k) / pasos * 0.65)
		_barra.draw_rect(Rect2(x0, 0, w / pasos + 1.0, s.y), c)
	var bx := fmod(_tiempo * 0.7, 1.4) * w - 80.0
	var ini := clampf(bx, 0.0, w)
	var fin := clampf(bx + 80.0, 0.0, w)
	if fin > ini:
		_barra.draw_rect(Rect2(ini, 0, fin - ini, s.y), Color(1, 1, 1, 0.35))
	_barra.draw_circle(Vector2(w, r), r * 1.5, Color(1, 1, 1, 0.95))
	_barra.draw_circle(Vector2(w, r), r * 3.2, Color(EstiloPMS.C_ACENTO, 0.22))

func _base_fase(i: int) -> float:
	var b := 0.0
	for k in i:
		b += float(FASES[k][1])
	return b

func _avance_fase() -> float:
	match _fase:
		0:
			return 1.0 if _tiempo > 0.35 else _tiempo / 0.35
		1:
			if _fase_iniciada != 1:
				_fase_iniciada = 1
				Partida.asegurar_cargada()
				Carrera.cargar()
			return 1.0
		2:
			if _fase_iniciada != 2:
				_fase_iniciada = 2
				Partida.todas()
				Partida.categoria_de("")
			return 1.0
		3:
			var p := [0.0]
			var estado := ResourceLoader.load_threaded_get_status(siguiente_escena, p)
			if estado == ResourceLoader.THREAD_LOAD_LOADED:
				if _escena == null:
					_escena = ResourceLoader.load_threaded_get(siguiente_escena) as PackedScene
				return 1.0
			if estado == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				return float(p[0])
			return 1.0
		4:
			if _fase_iniciada != 4:
				_fase_iniciada = 4
				Musica.preparar()
			return Musica.progreso_preparada()
	return 1.0

func _process(delta: float):
	_tiempo += delta
	_girador.queue_redraw()
	_destello.size = Vector2(size.x * 0.22, size.y * 2.2)
	_destello.position = Vector2(lerpf(-size.x * 0.4, size.x * 1.2, fmod(_tiempo / 3.8, 1.0)), -size.y * 0.6)
	if _terminada:
		_barra.queue_redraw()
		return
	var avance := _avance_fase()
	if avance >= 1.0 and _fase < FASES.size() - 1:
		_fase += 1
		avance = 0.0
	var real := _base_fase(_fase) + float(FASES[_fase][1]) * clampf(avance, 0.0, 1.0)
	if _fase == FASES.size() - 1:
		real = 1.0
	var por_tiempo := clampf(_tiempo / duracion_minima, 0.0, 1.0)
	var objetivo := minf(real, por_tiempo)
	_mostrado = lerpf(_mostrado, objetivo, clampf(delta * 4.0, 0.0, 1.0))
	_lbl_pct.text = "%d%%" % roundi(_mostrado * 100.0)
	var fase_vista := 0
	for i in FASES.size():
		if _mostrado >= _base_fase(i) - 0.001:
			fase_vista = i
	_lbl_estado.text = str(FASES[fase_vista][0]) + ".".repeat(1 + int(_tiempo * 2.5) % 3)
	_barra.queue_redraw()
	if real >= 1.0 and _mostrado > 0.997:
		_mostrado = 1.0
		_terminar()

func _terminar():
	_terminada = true
	_lbl_pct.text = "100%"
	_lbl_estado.text = "¡Listo!"
	Musica.iniciar()
	await get_tree().create_timer(0.35).timeout
	if _escena == null:
		_escena = load(siguiente_escena)
	Transicion.ir_escena(_escena)
