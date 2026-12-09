class_name CarreraBase
extends Control

const C_BLANCO := Color("#F2F6FF")
const C_CYAN := EstiloPMS.C_ACENTO
const C_PANEL := Color("#0C2A33")
const C_PANEL_CLARO := Color("#145361")
const C_BORDE := Color("#9FD9DE")
const C_VERDE := Color("#58F24E")

var lbl_aviso: Label
var tween_aviso: Tween

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_crear_fondo()
	_construir()
	_crear_aviso()

func _construir():
	pass

func _ruta_fondo() -> String:
	return ""

func _crear_fondo():
	var ruta := _ruta_fondo()
	if ruta != "" and ResourceLoader.exists(ruta):
		var fondo := TextureRect.new()
		fondo.texture = load(ruta)
		fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fondo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		fondo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(fondo)
		fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		return
	EstiloPMS.poner_fondo(self, true)

func _estilo(bg: Color, borde: Color, radio := 14, grosor := 2) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = borde
	st.set_border_width_all(grosor)
	st.set_corner_radius_all(radio)
	st.set_content_margin_all(10)
	return st

func _aplicar_estilos(b: Button, bg: Color, borde: Color, radio := 14):
	b.add_theme_stylebox_override("normal", _estilo(bg, borde, radio))
	b.add_theme_stylebox_override("hover", _estilo(bg.lightened(0.12), C_CYAN, radio))
	b.add_theme_stylebox_override("pressed", _estilo(bg.darkened(0.1), C_CYAN, radio, 3))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("disabled", _estilo(bg.darkened(0.4), borde.darkened(0.4), radio))

func _boton(texto: String, accion: Callable, tam := 22, bg := C_PANEL, borde := C_BORDE) -> Button:
	var b := Button.new()
	b.text = texto
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(190, 52)
	b.add_theme_font_size_override("font_size", tam)
	b.add_theme_color_override("font_color", C_BLANCO)
	_aplicar_estilos(b, bg, borde, 26)
	b.pressed.connect(accion)
	return b

func _etiqueta(texto: String, tam := 22, color := C_BLANCO, alinear := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = alinear
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color("#03141A"))
	l.add_theme_constant_override("outline_size", 7)
	return l

func _crear_aviso():
	lbl_aviso = Label.new()
	lbl_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_aviso.z_index = 300
	lbl_aviso.modulate.a = 0.0
	lbl_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl_aviso.add_theme_font_size_override("font_size", 18)
	lbl_aviso.add_theme_color_override("font_color", Color("#FFB84D"))
	lbl_aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl_aviso.add_theme_constant_override("outline_size", 6)
	add_child(lbl_aviso)
	lbl_aviso.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	lbl_aviso.grow_horizontal = Control.GROW_DIRECTION_BOTH
	lbl_aviso.offset_bottom = -40
	lbl_aviso.offset_top = -70

func _aviso(texto: String):
	lbl_aviso.text = texto
	lbl_aviso.modulate.a = 1.0
	if tween_aviso:
		tween_aviso.kill()
	tween_aviso = create_tween()
	tween_aviso.tween_interval(1.6)
	tween_aviso.tween_property(lbl_aviso, "modulate:a", 0.0, 0.4)

func dibujar_avatar(c: Control, r: Rect2, piel: Color, pelo: Color, camiseta: Color):
	var cx := r.position.x + r.size.x / 2.0
	var base := r.end.y
	var tw := r.size.x * 0.85
	var h := r.size.y
	c.draw_colored_polygon(PackedVector2Array([
		Vector2(cx - tw / 2.0, base), Vector2(cx - tw * 0.44, base - h * 0.28), Vector2(cx - tw * 0.14, base - h * 0.35),
		Vector2(cx + tw * 0.14, base - h * 0.35), Vector2(cx + tw * 0.44, base - h * 0.28), Vector2(cx + tw / 2.0, base)]), camiseta)
	c.draw_rect(Rect2(cx - r.size.x * 0.07, base - h * 0.46, r.size.x * 0.14, h * 0.14), piel.darkened(0.12))
	var hr := r.size.x * 0.24
	var hc := Vector2(cx, base - h * 0.60)
	c.draw_circle(hc, hr, piel)
	var cap := PackedVector2Array()
	for i in 21:
		var a := PI + PI * float(i) / 20.0
		cap.append(Vector2(hc.x + cos(a) * hr * 1.06, hc.y - hr * 0.22 + sin(a) * hr * 1.1))
	c.draw_colored_polygon(cap, pelo)
	c.draw_circle(Vector2(hc.x - hr * 0.35, hc.y + hr * 0.05), hr * 0.07, Color("#1A1A1A"))
	c.draw_circle(Vector2(hc.x + hr * 0.35, hc.y + hr * 0.05), hr * 0.07, Color("#1A1A1A"))
	c.draw_arc(Vector2(hc.x, hc.y + hr * 0.30), hr * 0.28, 0.2, PI - 0.2, 10, Color("#1A1A1A").lerp(piel, 0.3), 2.0)

func dibujar_pizarra(c: Control, r: Rect2):
	var p := Rect2(r.position.x + r.size.x * 0.08, r.position.y + r.size.y * 0.12, r.size.x * 0.84, r.size.y * 0.76)
	c.draw_rect(p, Color("#2E7D32"))
	c.draw_rect(p, Color("#D7B98A"), false, 5.0)
	var l := Color(1, 1, 1, 0.9)
	c.draw_line(p.position + p.size * Vector2(0.5, 0.08), p.position + p.size * Vector2(0.5, 0.92), l, 2.0)
	c.draw_arc(p.position + p.size * 0.5, p.size.y * 0.16, 0, TAU, 24, l, 2.0)
	for q in [Vector2(0.22, 0.3), Vector2(0.22, 0.7), Vector2(0.36, 0.5)]:
		c.draw_circle(p.position + p.size * q, 6.0, l)
	for q in [Vector2(0.72, 0.32), Vector2(0.72, 0.68), Vector2(0.62, 0.5)]:
		var o: Vector2 = p.position + p.size * q
		c.draw_line(o + Vector2(-5, -5), o + Vector2(5, 5), Color("#FFD54F"), 2.5)
		c.draw_line(o + Vector2(-5, 5), o + Vector2(5, -5), Color("#FFD54F"), 2.5)

func dibujar_tarjetas_arbitro(c: Control, r: Rect2):
	var cx := r.position.x + r.size.x / 2.0
	var cy := r.position.y + r.size.y / 2.0
	var w := r.size.x * 0.30
	var h := r.size.y * 0.52
	c.draw_set_transform(Vector2(cx - w * 0.55, cy), -0.22, Vector2.ONE)
	c.draw_rect(Rect2(-w / 2.0, -h / 2.0, w, h), Color("#FFD400"))
	c.draw_set_transform(Vector2(cx + w * 0.55, cy), 0.22, Vector2.ONE)
	c.draw_rect(Rect2(-w / 2.0, -h / 2.0, w, h), Color("#E53935"))
	c.draw_set_transform_matrix(Transform2D.IDENTITY)
