class_name EstiloArcade
extends RefCounted

const FUENTE := "res://recursos/fuentes/pms_pixel.png"
const BASE := 11
const C_FONDO := Color("#07041F")
const C_PANEL := Color("#120A33")
const C_CIAN := Color("#3FD8E2")
const C_ROSA := Color("#FF5A9E")
const C_AMARILLO := Color("#F2B705")
const C_NARANJA := Color("#FF6B3D")
const C_VERDE := Color("#34D46A")
const C_ROJO := Color("#FF4D5E")
const C_LILA := Color("#C9A8FF")
const C_MORADO := Color("#8B5CF6")

static var _fuente: Font
static var _rayas: ImageTexture

static func fuente() -> Font:
	if _fuente == null:
		_fuente = load(FUENTE)
	return _fuente

static func label(t: String, escala := 2, color := Color.WHITE, alinear := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = t.to_upper()
	l.horizontal_alignment = alinear
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	l.add_theme_font_override("font", fuente())
	l.add_theme_font_size_override("font_size", BASE * escala)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("shadow_offset_x", escala)
	l.add_theme_constant_override("shadow_offset_y", escala)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func caja(fondo: Color, borde: Color, grosor := 4, margen := 12.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fondo
	s.border_color = borde
	s.set_border_width_all(grosor)
	s.set_corner_radius_all(grosor * 2)
	s.corner_detail = 1
	s.anti_aliasing = false
	s.set_content_margin_all(margen)
	s.shadow_color = Color(0, 0, 0, 0.6)
	s.shadow_size = 1
	s.shadow_offset = Vector2(grosor, grosor)
	return s

static func boton(t: String, color: Color, accion: Callable, escala := 2) -> Button:
	var b := Button.new()
	b.text = t.to_upper()
	b.focus_mode = Control.FOCUS_NONE
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.add_theme_font_override("font", fuente())
	b.add_theme_font_size_override("font_size", BASE * escala)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", C_FONDO)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.35))
	b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	b.add_theme_constant_override("shadow_offset_x", escala)
	b.add_theme_constant_override("shadow_offset_y", escala)
	b.add_theme_stylebox_override("normal", caja(Color(color, 0.22), color))
	b.add_theme_stylebox_override("hover", caja(Color(color, 0.4), color.lightened(0.3)))
	b.add_theme_stylebox_override("pressed", caja(color, Color.WHITE))
	b.add_theme_stylebox_override("disabled", caja(Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.2)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if accion.is_valid():
		b.pressed.connect(accion)
	return b

static func rayas() -> ImageTexture:
	if _rayas == null:
		var img := Image.create(2, 4, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		for x in 2:
			img.set_pixel(x, 3, Color(0, 0, 0, 0.32))
		_rayas = ImageTexture.create_from_image(img)
	return _rayas

static func capa_crt(padre: Control) -> TextureRect:
	var t := TextureRect.new()
	t.texture = rayas()
	t.stretch_mode = TextureRect.STRETCH_TILE
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(t)
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return t

static func fondo(padre: Control) -> Control:
	var base := ColorRect.new()
	base.color = C_FONDO
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(base)
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cielo := Control.new()
	cielo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(cielo)
	cielo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var estrellas: Array = []
	var azar := RandomNumberGenerator.new()
	azar.seed = 27
	for i in 70:
		estrellas.append(Vector3(azar.randf(), azar.randf(), azar.randf() * TAU))
	cielo.draw.connect(func():
		var s := cielo.size
		var t := Time.get_ticks_msec() / 1000.0 if Config.animaciones else 0.0
		for e in estrellas:
			var brillo := 0.35 + 0.65 * absf(sin(t * 1.3 + e.z))
			var p := Vector2(floorf(e.x * s.x / 4.0) * 4.0, floorf(e.y * s.y / 4.0) * 4.0)
			var col := C_LILA if int(e.z * 10.0) % 3 else C_CIAN
			cielo.draw_rect(Rect2(p, Vector2(4, 4)), Color(col, brillo * 0.8))
		var suelo := s.y * 0.82
		var paso := 24.0
		var desfase := fmod(t * 18.0, paso)
		for k in 14:
			var y := suelo + k * k * 1.4 + desfase * (k + 1) * 0.12
			if y > s.y:
				break
			cielo.draw_rect(Rect2(0, floorf(y / 4.0) * 4.0, s.x, 4), Color(C_MORADO, 0.18))
		for k in 25:
			var x0 := s.x / 2.0 + (k - 12) * 60.0
			var x1 := s.x / 2.0 + (k - 12) * 260.0
			cielo.draw_line(Vector2(x0, suelo), Vector2(x1, s.y), Color(C_MORADO, 0.14), 4.0))
	cielo.set_meta("animado", true)
	capa_crt(padre)
	return cielo

static func raiz(padre: Control, titulo: String, sub: String, volver: Callable) -> VBoxContainer:
	var margen := MarginContainer.new()
	margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in [["margin_left", 28], ["margin_right", 28], ["margin_top", 14], ["margin_bottom", 16]]:
		margen.add_theme_constant_override(k[0], k[1])
	padre.add_child(margen)
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	margen.add_child(v)
	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 14)
	v.add_child(barra)
	var bv := boton("‹ SALIR", C_CIAN, volver, 2)
	bv.custom_minimum_size = Vector2(150, 48)
	bv.set_meta("sonido", "atras")
	barra.add_child(bv)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 4)
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var t := label(titulo, 4, C_AMARILLO, HORIZONTAL_ALIGNMENT_CENTER)
	t.add_theme_color_override("font_shadow_color", C_ROSA)
	t.add_theme_constant_override("shadow_offset_x", 4)
	t.add_theme_constant_override("shadow_offset_y", 4)
	t.name = "Titulo"
	tv.add_child(t)
	var st := label(sub, 1, C_CIAN, HORIZONTAL_ALIGNMENT_CENTER)
	st.name = "Sub"
	tv.add_child(st)
	barra.add_child(tv)
	var hueco := Control.new()
	hueco.custom_minimum_size = Vector2(150, 0)
	barra.add_child(hueco)
	return v
