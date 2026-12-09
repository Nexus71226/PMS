class_name EstiloEventos
extends RefCounted

const C_MORADO := Color("#8B5CF6")
const C_MORADO_OSC := Color("#2A0F5C")
const C_AZUL_OSC := Color("#0B1240")
const C_LILA := Color("#C9A8FF")
const C_ORO := Color("#F2B705")
const C_V := Color("#34D46A")
const C_D := Color("#FF5A64")
const FUENTE := "res://recursos/fuentes/Montserrat-SemiBold.ttf"
const ICO_VOLVER := "res://recursos/imagenes/iconos/ico_volver.png"

static var _fuente: FontVariation

static func fuente() -> FontVariation:
	if _fuente == null:
		_fuente = FontVariation.new()
		_fuente.base_font = load(FUENTE)
		_fuente.variation_embolden = 0.6
		_fuente.variation_transform = Transform2D(Vector2(1, 0), Vector2(-0.18, 1), Vector2.ZERO)
	return _fuente

static func fondo(padre: Control):
	var f := EstiloPMS.poner_fondo(padre)
	var mat: ShaderMaterial = f.get_meta("material_animado")
	mat.set_shader_parameter("color_oscuro", Color("#0A0B2E"))
	mat.set_shader_parameter("color_claro", Color("#3B1478"))
	mat.set_shader_parameter("color_puntos", Color("#8B5CF6"))
	mat.set_shader_parameter("intensidad_puntos", 0.32)
	for h in f.get_children():
		if h is TextureRect:
			h.modulate = Color(0.55, 0.35, 1.0)
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.04, 0.06, 0.25, 0.55), Color(0.2, 0.05, 0.4, 0.0), Color(0.03, 0.03, 0.15, 0.7)])
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0.35, 1)
	gt.width = 64
	gt.height = 64
	var capa := TextureRect.new()
	capa.texture = gt
	capa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	capa.stretch_mode = TextureRect.STRETCH_SCALE
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(capa)
	padre.move_child(capa, 1)
	capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

static func estilo(bg: Color, borde: Color, radio := 16, grosor := 1, margen := 10.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borde
	s.set_border_width_all(grosor)
	s.set_corner_radius_all(radio)
	s.set_content_margin_all(margen)
	s.anti_aliasing = true
	return s

static func label(t: String, tam: int, color := Color.WHITE, italica := false, alinear := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = alinear
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	if italica:
		l.add_theme_font_override("font", fuente())
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func boton(t: String, color: Color, accion: Callable, tam := 17) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", fuente())
	b.add_theme_font_size_override("font_size", tam)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.4))
	var st := estilo(Color(color, 0.3), color, 26, 2, 10)
	st.shadow_color = Color(color, 0.35)
	st.shadow_size = 10
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", estilo(Color(color, 0.45), color.lightened(0.25), 26, 2, 10))
	b.add_theme_stylebox_override("pressed", estilo(Color(color, 0.6), Color.WHITE, 26, 2, 10))
	b.add_theme_stylebox_override("disabled", estilo(Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.15), 26, 1, 10))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if accion.is_valid():
		b.pressed.connect(accion)
	return b

static func imagen(ruta: String, tam := Vector2.ZERO) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(ruta) if ResourceLoader.exists(ruta) else null
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.custom_minimum_size = tam
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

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
	var bv := boton("  Regresar", C_MORADO, volver, 16)
	bv.custom_minimum_size = Vector2(160, 46)
	bv.set_meta("sonido", "atras")
	if ResourceLoader.exists(ICO_VOLVER):
		bv.icon = load(ICO_VOLVER)
		bv.expand_icon = true
		bv.add_theme_constant_override("icon_max_width", 18)
	barra.add_child(bv)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", -4)
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_child(label(titulo, 32, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER))
	tv.add_child(label(sub, 12, C_LILA, false, HORIZONTAL_ALIGNMENT_CENTER))
	barra.add_child(tv)
	var hueco := HBoxContainer.new()
	hueco.custom_minimum_size = Vector2(160, 0)
	hueco.alignment = BoxContainer.ALIGNMENT_END
	hueco.name = "Derecha"
	barra.add_child(hueco)
	return v

static func monedero(v: VBoxContainer) -> Label:
	var hueco: HBoxContainer = v.get_child(0).get_node("Derecha")
	var p := PanelContainer.new()
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", estilo(Color(0.04, 0.05, 0.16, 0.92), Color(Premios.color("gemas"), 0.75), 22, 2, 8))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(h)
	h.add_child(imagen(str(Premios.TIPOS["gemas"]["img"]), Vector2(26, 26)))
	var l := label(str(Partida.objeto("gemas")), 17, Color.WHITE, true)
	l.custom_minimum_size = Vector2(44, 0)
	h.add_child(l)
	hueco.add_child(p)
	return l

static func entrada(nodos: Array):
	if not Config.animaciones:
		return
	for i in nodos.size():
		var n: Control = nodos[i]
		n.pivot_offset = n.size / 2.0
		n.modulate.a = 0.0
		n.scale = Vector2(0.9, 0.9)
		var tw := n.create_tween().set_parallel(true)
		tw.tween_property(n, "modulate:a", 1.0, 0.35).set_delay(0.08 + i * 0.09)
		tw.tween_property(n, "scale", Vector2.ONE, 0.5).set_delay(0.08 + i * 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

static func barra(valor: float, color: Color, alto := 12.0) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.min_value = 0.0
	b.max_value = 1.0
	b.value = valor
	b.custom_minimum_size = Vector2(0, alto)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fondo := estilo(Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.12), int(alto / 2.0), 1, 0)
	var lleno := estilo(color, color.lightened(0.3), int(alto / 2.0), 1, 0)
	lleno.shadow_color = Color(color, 0.5)
	lleno.shadow_size = 6
	b.add_theme_stylebox_override("background", fondo)
	b.add_theme_stylebox_override("fill", lleno)
	return b

static func modal_premio(padre: Control, r: Dictionary, col: Color, extra := "", raro := false):
	var capa := Control.new()
	capa.mouse_filter = Control.MOUSE_FILTER_STOP
	padre.add_child(capa)
	capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var velo := ColorRect.new()
	velo.color = Color(0.02, 0.01, 0.08, 0.82)
	capa.add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centro := CenterContainer.new()
	capa.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(470, 0)
	var st := estilo(Color(0.06, 0.03, 0.16, 0.98), col, 24, 3 if raro else 2, 26)
	st.shadow_color = Color(col, 0.45)
	st.shadow_size = 26 if raro else 12
	p.add_theme_stylebox_override("panel", st)
	centro.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	v.add_child(label(str(r.get("titulo", "¡PREMIO!")), 30, C_ORO, true, HORIZONTAL_ALIGNMENT_CENTER))
	if extra != "":
		v.add_child(label(extra, 12, C_LILA, false, HORIZONTAL_ALIGNMENT_CENTER))
	var carta := bool(r.get("carta", false))
	v.add_child(imagen(str(r.get("img", "")), Vector2(0, 250 if carta else 150)))
	var txt := label(str(r.get("texto", "")), 20, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.custom_minimum_size = Vector2(420, 0)
	v.add_child(txt)
	var b := boton("RECOGER", C_V, Callable(), 18)
	b.custom_minimum_size = Vector2(0, 54)
	v.add_child(b)
	if Config.animaciones:
		p.pivot_offset = Vector2(235, 230)
		p.scale = Vector2(0.6, 0.6)
		p.modulate.a = 0.0
		var tw := p.create_tween().set_parallel(true)
		tw.tween_property(p, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(p, "modulate:a", 1.0, 0.2)
	await b.pressed
	capa.queue_free()
