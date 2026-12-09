class_name EstiloPMS
extends RefCounted

const NOMBRE := "PROFESIONAL MASTER SOCCER"
const LOGO := "res://recursos/imagenes/menu/logo_pms.png"
const SHADER_FONDO := "res://shaders/fondo_pms.gdshader"

const C_ACENTO := Color("#3FD8E2")
const C_ACENTO_2 := Color("#9CF3F7")
const C_OSCURO := Color("#04151C")
const C_PANEL := Color(0.02, 0.09, 0.12, 0.86)
const C_BORDE := Color("#1F5A66")

static var _tex_estatica: Texture2D

static func poner_fondo(padre: Control, oscuro := false) -> ColorRect:
	var f := ColorRect.new()
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADER_FONDO)
	if oscuro:
		mat.set_shader_parameter("color_oscuro", Color("#020A0E"))
		mat.set_shader_parameter("color_claro", Color("#0B2F37"))
		mat.set_shader_parameter("color_puntos", Color("#2B8A94"))
		mat.set_shader_parameter("intensidad_puntos", 0.35)
	f.set_meta("material_animado", mat)
	f.set_meta("oscuro", oscuro)
	padre.add_child(f)
	padre.move_child(f, 0)
	f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var estatico := TextureRect.new()
	estatico.texture = _textura_estatica()
	estatico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	estatico.stretch_mode = TextureRect.STRETCH_SCALE
	estatico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if oscuro:
		estatico.modulate = Color(0.55, 0.6, 0.62)
	f.add_child(estatico)
	estatico.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_aplicar_calidad(f, mat, estatico)
	var cb := func(): _aplicar_calidad(f, mat, estatico)
	Config.cambiado.connect(cb)
	f.tree_exiting.connect(func():
		if Config.cambiado.is_connected(cb):
			Config.cambiado.disconnect(cb))
	return f

static func _aplicar_calidad(f: ColorRect, mat: ShaderMaterial, estatico: TextureRect):
	if not is_instance_valid(f):
		return
	var animado := Config.efectos_medios()
	f.material = mat if animado else null
	f.color = Color.WHITE
	estatico.visible = not animado
	mat.set_shader_parameter("velocidad", 0.06 if Config.animaciones else 0.0)

static func _textura_estatica() -> Texture2D:
	if _tex_estatica:
		return _tex_estatica
	var g := Gradient.new()
	g.colors = PackedColorArray([Color("#04151C"), Color("#0E3B44"), Color("#1B5A63")])
	g.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 1)
	gt.fill_to = Vector2(1, 0)
	gt.width = 64
	gt.height = 64
	_tex_estatica = gt
	return gt

static func logo() -> Texture2D:
	return load(LOGO) if ResourceLoader.exists(LOGO) else null

static func zona_segura(control: Control) -> Rect2:
	var vista := control.get_viewport_rect().size
	if not OS.has_feature("mobile"):
		return Rect2(Vector2.ZERO, vista)
	var segura := DisplayServer.get_display_safe_area()
	var ventana := DisplayServer.window_get_size()
	if ventana.x <= 0 or ventana.y <= 0 or segura.size.x <= 0:
		return Rect2(Vector2.ZERO, vista)
	var k := vista / Vector2(ventana)
	var r := Rect2(Vector2(segura.position) * k, Vector2(segura.size) * k)
	return r.intersection(Rect2(Vector2.ZERO, vista))

static func encajar(lienzo: Control, base: Vector2, margen := 0.0):
	var padre := lienzo.get_parent() as Control
	if padre == null:
		return
	var zona := zona_segura(padre)
	zona = zona.grow(-margen)
	var s := minf(zona.size.x / base.x, zona.size.y / base.y)
	lienzo.size = base
	lienzo.scale = Vector2(s, s)
	lienzo.position = zona.position + (zona.size - base * s) / 2.0
