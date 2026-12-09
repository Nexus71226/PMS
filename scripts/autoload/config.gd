extends Node

signal cambiado

const SECCION := "preferencias"
const CALIDADES := ["BAJA", "MEDIA", "ALTA"]
const LIMITES_FPS := [30, 60, 90, 120]

var animaciones := true
var calidad := 2
var fps := 60
var vibracion := true
var mostrar_fps := false

var _capa: CanvasLayer
var _lbl_fps: Label

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	var por_defecto := 2
	if OS.has_feature("mobile"):
		por_defecto = 1 if OS.get_processor_count() <= 6 else 2
	animaciones = bool(Ajustes.leer(SECCION, "animaciones", true))
	calidad = clampi(int(Ajustes.leer(SECCION, "calidad", por_defecto)), 0, 2)
	fps = int(Ajustes.leer(SECCION, "fps", 60))
	vibracion = bool(Ajustes.leer(SECCION, "vibracion", true))
	mostrar_fps = bool(Ajustes.leer(SECCION, "mostrar_fps", false))
	_capa = CanvasLayer.new()
	_capa.layer = 120
	add_child(_capa)
	_lbl_fps = Label.new()
	_lbl_fps.add_theme_font_size_override("font_size", 12)
	_lbl_fps.add_theme_color_override("font_color", Color("#9CF3F7"))
	_lbl_fps.add_theme_color_override("font_outline_color", Color.BLACK)
	_lbl_fps.add_theme_constant_override("outline_size", 4)
	_lbl_fps.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lbl_fps.position = Vector2(8, 4)
	_capa.add_child(_lbl_fps)
	aplicar()

func _process(_delta: float):
	if mostrar_fps:
		_lbl_fps.text = "%d FPS" % Engine.get_frames_per_second()

func cambiar(clave: String, valor: Variant):
	set(clave, valor)
	Ajustes.guardar(SECCION, clave, valor)
	aplicar()
	cambiado.emit()

func aplicar():
	Engine.max_fps = fps
	_lbl_fps.visible = mostrar_fps

func t(segundos: float) -> float:
	return segundos if animaciones else 0.001

func efectos_altos() -> bool:
	return calidad >= 2

func efectos_medios() -> bool:
	return calidad >= 1

func aviso(texto: String):
	var p := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.02, 0.08, 0.1, 0.95)
	st.border_color = EstiloPMS.C_ACENTO
	st.set_border_width_all(2)
	st.set_corner_radius_all(22)
	st.content_margin_left = 22
	st.content_margin_right = 22
	st.content_margin_top = 10
	st.content_margin_bottom = 10
	st.shadow_color = Color(EstiloPMS.C_ACENTO, 0.35)
	st.shadow_size = 14
	p.add_theme_stylebox_override("panel", st)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new()
	l.text = "★  " + texto
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", Color.WHITE)
	p.add_child(l)
	_capa.add_child(p)
	p.reset_size()
	var ancho := _capa.get_viewport().get_visible_rect().size.x
	var ocupados := 0
	for h in _capa.get_children():
		if h is PanelContainer and h != p:
			ocupados += 1
	var y := 16.0 + ocupados * 56.0
	p.position = Vector2((ancho - p.size.x) / 2.0, -70.0)
	Sonidos.tocar("foco", false, -3.0)
	vibrar(25)
	var tw := p.create_tween()
	tw.tween_property(p, "position:y", y, t(0.45)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(2.4)
	tw.tween_property(p, "modulate:a", 0.0, t(0.4))
	tw.tween_callback(p.queue_free)

func vibrar(ms := 12):
	if vibracion and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)
