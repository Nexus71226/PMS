class_name EstiloCopas
extends RefCounted

const DIR := "res://recursos/imagenes/copas/"
const FUENTE := "res://recursos/fuentes/Montserrat-SemiBold.ttf"
const FUENTE_TITULOS := "res://recursos/fuentes/Montserrat-Titulos.ttf"
const C_ORO := Color("#C99A2E")
const C_ORO_CLARO := Color("#F2CC6B")
const C_TINTA := Color("#111111")
const C_MORADO := Color("#7A1FD1")
const C_MORADO_OSC := Color("#1E1027")

static var _titulo: FontVariation
static var _negrita: FontVariation
static var _texturas := {}

static func tex(nombre: String) -> Texture2D:
	if not _texturas.has(nombre):
		var ruta := DIR + nombre
		_texturas[nombre] = load(ruta) if ResourceLoader.exists(ruta) else null
	return _texturas[nombre]

static func fuente_titulo() -> FontVariation:
	if _titulo == null:
		_titulo = FontVariation.new()
		_titulo.base_font = load(FUENTE_TITULOS)
		_titulo.variation_embolden = 1.25
		_titulo.variation_transform = Transform2D(Vector2(1, 0), Vector2(-0.2, 1), Vector2.ZERO)
	return _titulo

static func fuente_negrita() -> FontVariation:
	if _negrita == null:
		_negrita = FontVariation.new()
		_negrita.base_font = load(FUENTE)
		_negrita.variation_embolden = 0.7
	return _negrita

static func label(t: String, tam: int, color := C_TINTA, fuente: Font = null, alinear := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = alinear
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_override("font", fuente if fuente else fuente_negrita())
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func fondo(padre: Control, nombre: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex(nombre)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(t)
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return t

static func lienzo(padre: Control, base: Vector2) -> Control:
	var l := Control.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.size = base
	padre.add_child(l)
	var ajustar := func(): EstiloPMS.encajar(l, base, 4.0)
	padre.resized.connect(ajustar)
	ajustar.call_deferred()
	return l

static func imagen(nombre: String, rect: Rect2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex(nombre)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.position = rect.position
	t.size = rect.size
	return t

static func boton_imagen(textura: Texture2D, rect: Rect2, accion: Callable, brillo := true) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.position = rect.position
	b.size = rect.size
	b.pivot_offset = rect.size / 2.0
	for k in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
	var img := TextureRect.new()
	img.name = "Imagen"
	img.texture = textura
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_SCALE
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	img.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	b.add_child(img)
	img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if brillo and Config.efectos_medios():
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
		g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.width = 64
		gt.height = 8
		var luz := TextureRect.new()
		luz.texture = gt
		luz.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		luz.stretch_mode = TextureRect.STRETCH_SCALE
		luz.mouse_filter = Control.MOUSE_FILTER_IGNORE
		luz.size = Vector2(rect.size.x * 0.35, rect.size.y * 1.6)
		luz.rotation = 0.35
		luz.position = Vector2(-rect.size.x * 0.6, -rect.size.y * 0.3)
		img.add_child(luz)
		if Config.animaciones:
			var tw := luz.create_tween().set_loops()
			tw.tween_interval(randf_range(1.5, 3.5))
			tw.tween_property(luz, "position:x", rect.size.x * 1.25, 1.1).from(-rect.size.x * 0.6).set_trans(Tween.TRANS_SINE)
	b.mouse_entered.connect(func():
		if Config.animaciones:
			b.create_tween().tween_property(b, "scale", Vector2(1.03, 1.03), 0.15))
	b.mouse_exited.connect(func():
		if Config.animaciones:
			b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.15))
	if accion.is_valid():
		b.pressed.connect(accion)
	return b

static func cabecera(lienzo_base: Control, titulo: String, volver: Callable):
	var v := boton_imagen(tex("boton_volver.png"), Rect2(6, 8, 194, 94), volver, false)
	v.set_meta("sonido", "atras")
	lienzo_base.add_child(v)
	var t := label(titulo, 66, C_TINTA, fuente_titulo())
	t.position = Vector2(226, 12)
	t.size = Vector2(1100, 86)
	lienzo_base.add_child(t)

static func entrada(nodos: Array):
	if not Config.animaciones:
		return
	for i in nodos.size():
		var n: Control = nodos[i]
		n.pivot_offset = n.size / 2.0
		n.modulate.a = 0.0
		var destino := n.position
		n.position.y += 40.0
		var tw := n.create_tween().set_parallel(true)
		tw.tween_property(n, "modulate:a", 1.0, 0.35).set_delay(0.06 + i * 0.08)
		tw.tween_property(n, "position:y", destino.y, 0.55).set_delay(0.06 + i * 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
