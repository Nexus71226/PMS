extends Control

signal clicado(slot, boton)

const TAM := Vector2(64, 89)

const MAX_ANCHO := 1.3

const OV_POS := Vector2(0.38, 0.06)
const OV_TAM := Vector2(0.36, 0.32)

var carta: Texture2D = null
var idx: int = -1
var valoracion: int = 0
var valoracion_base: int = 0
var penalizacion: int = 0
var elegido := false : set = _set_elegido

var _imagen: TextureRect
var _marco: Panel
var _ov: Panel
var _ov_media: Label
var _ov_pos: Label

func _ready():
	preparar()

func preparar():
	if _imagen:
		return
	var pos := position
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = pos
	size = TAM
	mouse_filter = Control.MOUSE_FILTER_STOP
	for hijo in get_children():
		if hijo is Control:
			hijo.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_imagen = TextureRect.new()
	_imagen.name = "ImagenCarta"
	_imagen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_imagen.stretch_mode = TextureRect.STRETCH_SCALE
	_imagen.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_imagen.z_index = 10
	_imagen.visible = false
	add_child(_imagen)

	_ov = Panel.new()
	_ov.name = "Ajuste"
	_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ov.z_index = 15
	_ov.clip_contents = true
	var so := StyleBoxFlat.new()
	so.bg_color = Color(0.04, 0.07, 0.19, 0.96)
	so.border_color = Color("#FF5C5C")
	so.set_border_width_all(1)
	so.set_corner_radius_all(3)
	_ov.add_theme_stylebox_override("panel", so)
	_ov.visible = false
	add_child(_ov)

	var caja := VBoxContainer.new()
	caja.alignment = BoxContainer.ALIGNMENT_CENTER
	caja.add_theme_constant_override("separation", 0)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ov.add_child(caja)
	caja.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_ov_media = Label.new()
	_ov_media.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ov_media.add_theme_color_override("font_color", Color("#FF5C5C"))
	_ov_media.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(_ov_media)

	_ov_pos = Label.new()
	_ov_pos.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ov_pos.add_theme_color_override("font_color", Color("#CFE8FF"))
	_ov_pos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(_ov_pos)

	_marco = Panel.new()
	_marco.name = "Marco"
	_marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marco.z_index = 20
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = Color("#3CC8FF")
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(6)
	_marco.add_theme_stylebox_override("panel", sb)
	_marco.visible = false
	add_child(_marco)

	_ajustar()

func _ajustar():
	var r := Rect2(Vector2.ZERO, TAM)
	if carta != null:
		var t := carta.get_size()
		if t.x < 1.0 or t.y < 1.0:
			t = TAM
		var aspecto := t.x / t.y
		var h := TAM.y
		var w := h * aspecto
		var w_max := TAM.x * MAX_ANCHO
		if w > w_max:
			w = w_max
			h = w / aspecto
		r = Rect2((TAM.x - w) / 2.0, (TAM.y - h) / 2.0, w, h)

	_imagen.position = r.position
	_imagen.size = r.size
	_marco.position = r.position
	_marco.size = r.size

	_ov.position = r.position + OV_POS * r.size
	_ov.size = OV_TAM * r.size
	_ov_media.add_theme_font_size_override("font_size", maxi(roundi(r.size.x * 0.19), 6))
	_ov_pos.add_theme_font_size_override("font_size", maxi(roundi(r.size.x * 0.11), 5))

func _set_elegido(v: bool):
	elegido = v
	preparar()
	_marco.visible = v

func _fondo_visible(v: bool):
	for hijo in get_children():
		if hijo != _imagen and hijo != _marco and hijo != _ov and hijo is CanvasItem:
			hijo.visible = v

func poner_carta(textura: Texture2D, indice: int, val: int):
	preparar()
	carta = textura
	idx = indice
	valoracion_base = val
	valoracion = val
	penalizacion = 0
	_imagen.texture = textura
	_imagen.visible = true
	_ov.visible = false
	_fondo_visible(false)
	_ajustar()

func mostrar_ajuste(pen: int, val_efectiva: int, rol_puesto: String):
	preparar()
	penalizacion = pen
	valoracion = val_efectiva
	_ov.visible = pen > 0 and idx != -1
	_ov_media.text = str(val_efectiva)
	_ov_pos.text = rol_puesto

func quitar_carta():
	preparar()
	carta = null
	idx = -1
	valoracion = 0
	valoracion_base = 0
	penalizacion = 0
	_imagen.texture = null
	_imagen.visible = false
	_ov.visible = false
	_fondo_visible(true)
	_ajustar()

func _gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed:
		clicado.emit(self, event.button_index)
