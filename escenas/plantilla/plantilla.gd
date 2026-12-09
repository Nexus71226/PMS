extends Control

const SLOT_ESCENA := preload("res://escenas/plantilla/slot_carta.tscn")
const SLOT_SCRIPT := preload("res://escenas/plantilla/slot_carta.gd")
const NOMBRE_MEDIA := "PODER"
const CARPETA_CARTAS := "res://recursos/cartas/"
const ARCHIVO_GUARDADO := "user://alineacion.json"
const ARCHIVO_CAPTURA := "user://captura_plantilla.png"
const REGION_CAPTURA := Rect2(216, 0, 936, 648)
const ANCHO_CAPTURA := 720

const C_PANEL := Color("#070F26E6")
const C_TARJETA := Color("#101E48")
const C_BORDE := Color("#1F3470")
const C_ACENTO := Color("#3CC8FF")
const C_TEXTO_SUAVE := Color("#7F93C4")

const FORMACIONES := {
	"4-3-3": [4, 3, 3],
	"4-4-2": [4, 4, 2],
	"3-5-2": [3, 5, 2],
	"4-2-3-1": [4, 2, 3, 1],
	"5-3-2": [5, 3, 2],
}
const ORDEN_FORMACIONES := ["4-3-3", "4-4-2", "3-5-2", "4-2-3-1", "5-3-2"]
const TACTICAS := ["CENTRO AL 9", "CONTRAATAQUE", "POSESIÓN", "PRESIÓN ALTA"]

const ROLES := {
	"POR": "POR", "GK": "POR", "PO": "POR",
	"DEF": "DEF", "DFC": "DEF",
	"LI": "LI", "LD": "LD", "LAT": "LAT",
	"DFI": "LI", "DFD": "LD", "CAI": "LI", "CAD": "LD", "LTI": "LI", "LTD": "LD",
	"MED": "MED", "MC": "MED", "CM": "MED", "MCO": "MED", "MCD": "MED", "MP": "MED", "MI": "MED", "MD": "MED",
	"DEL": "ATA", "ATA": "ATA", "DC": "ATA", "EXT": "ATA", "EI": "ATA", "ED": "ATA", "SD": "ATA",
}
const NOMBRES_POS := {
	"POR": "Portero", "DEF": "Defensa central", "LI": "Lateral izquierdo",
	"LD": "Lateral derecho", "LAT": "Lateral", "MED": "Mediocampista", "ATA": "Delantero",
}
const EXACTOS := {
	"POR": ["POR"],
	"LI": ["LI", "LAT"],
	"LD": ["LD", "LAT"],
	"DEF": ["DEF"],
	"MED": ["MED"],
	"ATA": ["ATA"],
}
const ALTERNOS := {
	"POR": [],
	"LI": ["LD", "DEF"],
	"LD": ["LI", "DEF"],
	"DEF": ["LI", "LD", "LAT"],
	"MED": [],
	"ATA": [],
}
const ROLES_CAMPO := ["DEF", "LI", "LD", "LAT", "MED", "ATA"]

const GRUPO := {"POR": 0, "DEF": 1, "LI": 1, "LD": 1, "LAT": 1, "MED": 2, "ATA": 3}
const PENAL_LATERAL := 4
const PENAL_LATERAL_OPUESTO := 5
const PENAL_LINEA_CERCANA := 8
const PENAL_LINEA_LEJANA := 15
const PENAL_POR_EN_CAMPO := 25
const AYUDA_EDICION := "EDICIÓN: toca un puesto · toca otro para intercambiar · clic derecho para quitar la carta"
const MSG_PORTERO := "Solo un portero (POR) puede jugar de portero"

const FONDO_POS := Vector2(216.0, 0.0)
const FONDO_TAM := Vector2(936.0, 648.0)
const Y_ARRIBA := 0.0556
const Y_ABAJO := 0.8333
const X_ARRIBA := Vector2(0.2063, 0.7937)
const X_ABAJO := Vector2(0.0104, 0.9896)
const R := 0.6
const TAM_SLOT := Vector2(64.0, 89.0)

var club: Array = []

var i_formacion := 0
var i_tactica := 0
var btn_formacion: Button
var btn_tactica: Button
var btn_edicion: Button
var lbl_media: Label
var lbl_ayuda: Label
var banca: Control

var media_mostrada := 0
var tween_media: Tween
var tween_aviso: Tween

var modo_edicion := false
var seleccionado = null
var carta_en_mano := -1

var velo: ColorRect
var panel_reservas: PanelContainer
var lbl_titulo_reservas: Label
var grid_reservas: GridContainer

var velo_info: ColorRect
var panel_info: PanelContainer
var info_img: TextureRect
var info_nombre: Label
var info_apellido: Label
var info_media: Label
var info_ajuste: Label
var info_pos: Label
var info_herr: HBoxContainer
var info_copias: Label
var btn_quitar: Button
var btn_vender: Button
var info_slot = null
var info_idx := -1
var saliendo := false

@onready var formacion: Control = $Formacion

func _ready():
	var fondo: TextureRect = $Fondo
	fondo.set_anchors_preset(Control.PRESET_TOP_LEFT)
	fondo.position = FONDO_POS
	fondo.size = FONDO_TAM
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.stretch_mode = TextureRect.STRETCH_SCALE

	_crear_barra_superior()
	_crear_lateral()
	_crear_banca()
	_preparar_slots()
	_cargar_cartas_de_carpeta()
	_crear_reservas()
	_crear_menu_carta()
	_aplicar_formacion(null)
	_cargar_alineacion()
	_actualizar_media()

func _volver():
	if saliendo:
		return
	saliendo = true
	await _guardar_captura()
	Partida.volver_al_origen(get_tree())

func _guardar_captura():
	_set_edicion(false)
	_cerrar_menu_carta()
	lbl_ayuda.visible = false
	await get_tree().process_frame
	await RenderingServer.frame_post_draw

	var img := get_viewport().get_texture().get_image()
	lbl_ayuda.visible = true
	if img == null or img.is_empty():
		return
	var trf := get_viewport().get_final_transform()
	var a: Vector2 = trf * REGION_CAPTURA.position
	var b: Vector2 = trf * REGION_CAPTURA.end
	var rect := Rect2i(Vector2i(a.round()), Vector2i((b - a).round()))
	rect = rect.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if rect.size.x < 10 or rect.size.y < 10:
		return
	var recorte := img.get_region(rect)
	var alto := roundi(float(ANCHO_CAPTURA) * float(recorte.get_height()) / float(recorte.get_width()))
	recorte.resize(ANCHO_CAPTURA, alto, Image.INTERPOLATE_LANCZOS)
	recorte.save_png(ARCHIVO_CAPTURA)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		if panel_info.visible:
			_cerrar_menu_carta()
		elif panel_reservas.visible:
			_cerrar_reservas()
		elif carta_en_mano != -1:
			_soltar_mano()
		elif seleccionado != null:
			_deseleccionar()
		elif modo_edicion:
			_set_edicion(false)

func _estilo(bg: Color, borde: Color, radio: int, margen: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borde
	s.set_border_width_all(1)
	s.set_corner_radius_all(radio)
	s.set_content_margin_all(margen)
	return s

func _estilo_boton(b: Button, bg: Color, borde: Color, radio: int):
	b.add_theme_stylebox_override("normal", _estilo(bg, borde, radio, 10))
	b.add_theme_stylebox_override("hover", _estilo(bg.lightened(0.08), C_ACENTO, radio, 10))
	b.add_theme_stylebox_override("pressed", _estilo(bg.darkened(0.15), C_ACENTO, radio, 10))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _marcar_boton(b: Button, activo: bool):
	if activo:
		_estilo_boton(b, Color("#1B3A7A"), C_ACENTO, 12)
	else:
		_estilo_boton(b, C_TARJETA, C_BORDE, 12)

func _etiqueta(texto: String) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", C_TEXTO_SUAVE)
	return l

func _linea() -> ColorRect:
	var r := ColorRect.new()
	r.color = C_BORDE
	r.custom_minimum_size = Vector2(0, 1)
	return r

func _boton_texto(texto: String, tam: int, color: Color) -> Button:
	var b := Button.new()
	b.text = texto
	b.flat = true
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", tam)
	b.add_theme_color_override("font_color", color)
	b.add_theme_color_override("font_hover_color", C_ACENTO if color == Color.WHITE else Color.WHITE)
	b.add_theme_color_override("font_pressed_color", C_ACENTO)
	return b

func _boton_pildora(texto: String, icono: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = " " + texto
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0, 44)
	b.focus_mode = Control.FOCUS_NONE
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.add_theme_font_size_override("font_size", 14)
	if ResourceLoader.exists(icono):
		b.icon = load(icono)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 20)
	_estilo_boton(b, C_TARJETA, C_BORDE, 12)
	b.pressed.connect(accion)
	return b

func _crear_barra_superior():
	var volver := Button.new()
	volver.position = Vector2(16, 12)
	volver.size = Vector2(40, 40)
	volver.focus_mode = Control.FOCUS_NONE
	if ResourceLoader.exists("res://recursos/imagenes/iconos/ico_volver.png"):
		volver.icon = load("res://recursos/imagenes/iconos/ico_volver.png")
		volver.expand_icon = true
		volver.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		volver.add_theme_constant_override("icon_max_width", 20)
	_estilo_boton(volver, C_PANEL, C_BORDE, 20)
	volver.pressed.connect(_volver)
	add_child(volver)

	var titulo := Label.new()
	titulo.text = "MI PLANTILLA"
	titulo.position = Vector2(68, 12)
	titulo.add_theme_font_size_override("font_size", 26)
	titulo.add_theme_color_override("font_color", Color.WHITE)
	add_child(titulo)

	lbl_ayuda = Label.new()
	lbl_ayuda.position = Vector2(340, 16)
	lbl_ayuda.custom_minimum_size = Vector2(560, 0)
	lbl_ayuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_ayuda.z_index = 300
	lbl_ayuda.add_theme_font_size_override("font_size", 12)
	lbl_ayuda.add_theme_color_override("font_color", C_ACENTO)
	lbl_ayuda.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl_ayuda.add_theme_constant_override("outline_size", 4)
	add_child(lbl_ayuda)

func _crear_lateral():
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 68)
	panel.custom_minimum_size = Vector2(186, 0)
	panel.add_theme_stylebox_override("panel", _estilo(C_PANEL, C_BORDE, 18, 14))
	add_child(panel)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 8)
	panel.add_child(caja)

	var cabecera := HBoxContainer.new()
	cabecera.add_theme_constant_override("separation", 12)
	caja.add_child(cabecera)

	var insignia := PanelContainer.new()
	insignia.custom_minimum_size = Vector2(64, 64)
	insignia.add_theme_stylebox_override("panel", _estilo(C_TARJETA, C_ACENTO, 16, 0))
	cabecera.add_child(insignia)

	lbl_media = Label.new()
	lbl_media.text = "--"
	lbl_media.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_media.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_media.add_theme_font_size_override("font_size", 32)
	lbl_media.add_theme_color_override("font_color", Color.WHITE)
	insignia.add_child(lbl_media)

	var textos := VBoxContainer.new()
	textos.alignment = BoxContainer.ALIGNMENT_CENTER
	textos.add_theme_constant_override("separation", 0)
	cabecera.add_child(textos)

	var nombre := Label.new()
	nombre.text = NOMBRE_MEDIA
	nombre.add_theme_font_size_override("font_size", 20)
	nombre.add_theme_color_override("font_color", C_ACENTO)
	textos.add_child(nombre)
	textos.add_child(_etiqueta("DEL EQUIPO"))

	caja.add_child(_linea())

	caja.add_child(_etiqueta("FORMACIÓN"))
	btn_formacion = _boton_texto(ORDEN_FORMACIONES[0], 34, Color.WHITE)
	btn_formacion.pressed.connect(_siguiente_formacion)
	caja.add_child(btn_formacion)

	caja.add_child(_linea())
	caja.add_child(_etiqueta("TÁCTICA"))
	btn_tactica = _boton_texto(TACTICAS[0], 17, C_ACENTO)
	btn_tactica.pressed.connect(_siguiente_tactica)
	caja.add_child(btn_tactica)
	caja.add_child(_linea())

	caja.add_child(_boton_pildora("Autocompletar", "res://recursos/imagenes/iconos/ico_auto.png", _completar_automaticamente))
	caja.add_child(_boton_pildora("Reservas", "res://recursos/imagenes/iconos/ico_reservas.png", _abrir_reservas))
	btn_edicion = _boton_pildora("Edición", "res://recursos/imagenes/iconos/ico_edicion.png", _toggle_edicion)
	caja.add_child(btn_edicion)

func _crear_banca():
	var titulo := _etiqueta("SUPLENTES")
	titulo.position = Vector2(481, 546)
	add_child(titulo)

	banca = Control.new()
	banca.position = Vector2(481, 566)
	add_child(banca)

	var ancho := 46.0
	var alto := 64.0
	var separacion := 14.0
	for i in 7:
		var s: Control = SLOT_ESCENA.instantiate()
		s.scale = Vector2(ancho / TAM_SLOT.x, alto / TAM_SLOT.y)
		s.position = Vector2(i * (ancho + separacion), 0)
		banca.add_child(s)

func _crear_reservas():
	velo = ColorRect.new()
	velo.color = Color(0, 0, 0, 0.55)
	velo.visible = false
	velo.z_index = 100
	velo.gui_input.connect(_on_velo_input)
	add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	panel_reservas = PanelContainer.new()
	panel_reservas.position = Vector2(364, 90)
	panel_reservas.z_index = 101
	panel_reservas.custom_minimum_size = Vector2(640, 460)
	panel_reservas.add_theme_stylebox_override("panel", _estilo(Color("#070F26"), C_ACENTO, 18, 16))
	panel_reservas.visible = false
	add_child(panel_reservas)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 10)
	panel_reservas.add_child(caja)

	lbl_titulo_reservas = Label.new()
	lbl_titulo_reservas.add_theme_font_size_override("font_size", 20)
	lbl_titulo_reservas.add_theme_color_override("font_color", C_ACENTO)
	caja.add_child(lbl_titulo_reservas)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 380)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	caja.add_child(scroll)

	grid_reservas = GridContainer.new()
	grid_reservas.columns = 8
	grid_reservas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_reservas.add_theme_constant_override("h_separation", 10)
	grid_reservas.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid_reservas)

func _caja_info(padre: Control, titulo: String) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _estilo(C_TARJETA, C_BORDE, 12, 10))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	padre.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	if titulo != "":
		v.add_child(_etiqueta(titulo))
	return v

func _crear_menu_carta():
	velo_info = ColorRect.new()
	velo_info.color = Color(0, 0, 0, 0.6)
	velo_info.visible = false
	velo_info.z_index = 200
	velo_info.gui_input.connect(_on_velo_info_input)
	add_child(velo_info)
	velo_info.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	panel_info = PanelContainer.new()
	panel_info.z_index = 201
	panel_info.add_theme_stylebox_override("panel", _estilo(Color("#070F26"), C_ACENTO, 18, 18))
	panel_info.visible = false
	add_child(panel_info)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 14)
	panel_info.add_child(caja)

	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 20)
	caja.add_child(fila)

	info_img = TextureRect.new()
	info_img.custom_minimum_size = Vector2(190, 266)
	info_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	info_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	info_img.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila.add_child(info_img)

	var datos := VBoxContainer.new()
	datos.custom_minimum_size = Vector2(340, 0)
	datos.add_theme_constant_override("separation", 8)
	fila.add_child(datos)

	var nombres := VBoxContainer.new()
	nombres.add_theme_constant_override("separation", -4)
	datos.add_child(nombres)
	info_nombre = Label.new()
	info_nombre.add_theme_font_size_override("font_size", 16)
	info_nombre.add_theme_color_override("font_color", C_TEXTO_SUAVE)
	nombres.add_child(info_nombre)
	info_apellido = Label.new()
	info_apellido.add_theme_font_size_override("font_size", 36)
	info_apellido.add_theme_color_override("font_color", Color.WHITE)
	nombres.add_child(info_apellido)

	var ovr := _caja_info(datos, "")
	var ovr_fila := HBoxContainer.new()
	ovr_fila.add_theme_constant_override("separation", 16)
	ovr.add_child(ovr_fila)
	var ovr_num := VBoxContainer.new()
	ovr_num.add_theme_constant_override("separation", -4)
	ovr_fila.add_child(ovr_num)
	ovr_num.add_child(_etiqueta("MEDIA"))
	info_media = Label.new()
	info_media.add_theme_font_size_override("font_size", 44)
	ovr_num.add_child(info_media)
	info_ajuste = Label.new()
	info_ajuste.add_theme_font_size_override("font_size", 13)
	info_ajuste.add_theme_color_override("font_color", Color("#FFB84D"))
	info_ajuste.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_ajuste.custom_minimum_size = Vector2(170, 0)
	info_ajuste.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ovr_fila.add_child(info_ajuste)

	var cp := _caja_info(datos, "POSICIÓN")
	info_pos = Label.new()
	info_pos.add_theme_font_size_override("font_size", 18)
	info_pos.add_theme_color_override("font_color", C_ACENTO)
	cp.add_child(info_pos)

	var ch := _caja_info(datos, "HERRAMIENTAS")
	info_herr = HBoxContainer.new()
	info_herr.add_theme_constant_override("separation", 10)
	ch.add_child(info_herr)

	var cc := _caja_info(datos, "COPIAS GUARDADAS")
	info_copias = Label.new()
	info_copias.add_theme_font_size_override("font_size", 16)
	info_copias.add_theme_color_override("font_color", Color.WHITE)
	cc.add_child(info_copias)

	var botones := HBoxContainer.new()
	botones.add_theme_constant_override("separation", 10)
	caja.add_child(botones)

	btn_quitar = Button.new()
	btn_quitar.text = "Quitar del equipo"
	btn_quitar.custom_minimum_size = Vector2(0, 42)
	btn_quitar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_quitar.focus_mode = Control.FOCUS_NONE
	_estilo_boton(btn_quitar, Color("#3A1020"), Color("#FF5C5C"), 12)
	btn_quitar.pressed.connect(_quitar_de_menu)
	botones.add_child(btn_quitar)

	btn_vender = Button.new()
	btn_vender.custom_minimum_size = Vector2(0, 42)
	btn_vender.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_vender.focus_mode = Control.FOCUS_NONE
	_estilo_boton(btn_vender, Color("#3A2A08"), Color("#F2B705"), 12)
	btn_vender.pressed.connect(_vender_copia_menu)
	botones.add_child(btn_vender)

	var cerrar := Button.new()
	cerrar.text = "Cerrar"
	cerrar.custom_minimum_size = Vector2(0, 42)
	cerrar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cerrar.focus_mode = Control.FOCUS_NONE
	_estilo_boton(cerrar, C_TARJETA, C_BORDE, 12)
	cerrar.pressed.connect(_cerrar_menu_carta)
	botones.add_child(cerrar)

func _on_velo_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed:
		_cerrar_reservas()

func _on_velo_info_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed:
		_cerrar_menu_carta()

func _aviso(texto: String):
	lbl_ayuda.text = texto
	lbl_ayuda.add_theme_color_override("font_color", Color("#FFB84D"))
	if tween_aviso:
		tween_aviso.kill()
	tween_aviso = create_tween()
	tween_aviso.tween_interval(2.5)
	tween_aviso.tween_callback(_fin_aviso)

func _fin_aviso():
	lbl_ayuda.add_theme_color_override("font_color", C_ACENTO)
	if carta_en_mano != -1:
		lbl_ayuda.text = "Toca un puesto para poner la carta (clic derecho o Esc cancela)"
	else:
		lbl_ayuda.text = AYUDA_EDICION if modo_edicion else ""

func _todos_los_slots() -> Array:
	return formacion.get_children() + banca.get_children()

func _preparar_slots():
	for slot in _todos_los_slots():
		if slot.get_script() == null:
			slot.set_script(SLOT_SCRIPT)
		slot.preparar()
		if not slot.clicado.is_connected(_on_slot_clicado):
			slot.clicado.connect(_on_slot_clicado)

func _slot_con_idx(idx: int):
	for slot in _todos_los_slots():
		if slot.idx == idx:
			return slot
	return null

func _colocar(slot, idx: int):
	if idx < 0:
		slot.quitar_carta()
	else:
		slot.poner_carta(club[idx]["tex"], idx, club[idx]["val"])
		_refrescar_slot(slot)

func _refrescar_slot(slot):
	if slot.idx == -1:
		return
	var c: Dictionary = club[slot.idx]
	var rol_puesto := _rol_de_slot(slot)
	var pen := _penalizacion(c["rol"], rol_puesto)
	slot.mostrar_ajuste(pen, maxi(int(c["val"]) - pen, 0), rol_puesto)

func _refrescar_todos():
	for slot in _todos_los_slots():
		_refrescar_slot(slot)

func _poner_en(slot, idx: int) -> bool:
	var previo: int = slot.idx
	var otro = _slot_con_idx(idx)
	if not _puede_ocupar(slot, idx):
		_aviso(MSG_PORTERO)
		return false
	if otro != null and otro != slot and not _puede_ocupar(otro, previo):
		_aviso(MSG_PORTERO)
		return false
	if otro != null and otro != slot:
		_colocar(otro, previo)
	_colocar(slot, idx)
	return true

func _rol_de_slot(slot) -> String:
	if slot.get_parent() != formacion:
		return ""
	var i: int = formacion.get_children().find(slot)
	if i <= 0:
		return "POR"
	var lineas: Array = FORMACIONES[ORDEN_FORMACIONES[i_formacion]]
	var acumulado := 1
	for n in lineas.size():
		var k: int = lineas[n]
		if i < acumulado + k:
			var j := i - acumulado
			if n == 0:
				if k >= 4:
					if j == 0:
						return "LI"
					if j == k - 1:
						return "LD"
				return "DEF"
			if n == lineas.size() - 1:
				return "ATA"
			return "MED"
		acumulado += k
	return ""

func _penalizacion(rol_carta: String, rol_puesto: String) -> int:
	if rol_puesto == "":
		return 0
	if rol_puesto == "POR":
		return 0 if rol_carta == "POR" else 99
	if rol_carta == "" or rol_carta == rol_puesto:
		return 0
	if rol_carta == "POR":
		return PENAL_POR_EN_CAMPO
	if rol_carta == "LAT" and (rol_puesto == "LI" or rol_puesto == "LD"):
		return 0
	var gc: int = GRUPO[rol_carta]
	var gp: int = GRUPO[rol_puesto]
	if gc == gp:
		if (rol_carta == "LI" and rol_puesto == "LD") or (rol_carta == "LD" and rol_puesto == "LI"):
			return PENAL_LATERAL_OPUESTO
		return PENAL_LATERAL
	return PENAL_LINEA_CERCANA if absi(gc - gp) == 1 else PENAL_LINEA_LEJANA

func _puede_ocupar(slot, idx: int) -> bool:
	if idx < 0:
		return true
	return _penalizacion(club[idx]["rol"], _rol_de_slot(slot)) < 99

func _clave_orden(rol_carta: String, rol_slot: String) -> int:
	if rol_slot == "":
		return 0
	if rol_carta == "" and rol_slot != "POR":
		return 1
	return _penalizacion(rol_carta, rol_slot)

func _cargar_cartas_de_carpeta():
	club.clear()
	for archivo in ResourceLoader.list_directory(CARPETA_CARTAS):
		if archivo.get_extension().to_lower() not in ["png", "webp", "jpg", "jpeg"]:
			continue
		if not Partida.tiene(archivo):
			continue
		var tex := load(CARPETA_CARTAS + archivo) as Texture2D
		if tex == null:
			continue
		var val := 0
		var rol := ""
		var nombre_partes: Array = []
		for p in archivo.get_basename().split("_"):
			if p.is_valid_int():
				val = int(p)
			elif ROLES.has(p.to_upper()):
				rol = str(ROLES[p.to_upper()])
			else:
				nombre_partes.append(p)
		club.append({"tex": tex, "val": val, "rol": rol, "nombre": " ".join(nombre_partes), "archivo": archivo})
	club.sort_custom(func(a, b): return a["val"] > b["val"])

func _iconos_herramientas(padre: Control, archivo: String):
	var viejo := padre.get_node_or_null("Herr")
	if viejo != null:
		padre.remove_child(viejo)
		viejo.queue_free()
	if archivo == "":
		return
	var ids: Array = Partida.herramientas_de(archivo)
	if ids.is_empty():
		return
	var col := VBoxContainer.new()
	col.name = "Herr"
	col.position = Vector2(TAM_SLOT.x - 16, 18)
	col.z_index = 5
	col.add_theme_constant_override("separation", 1)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(col)
	for id in ids:
		var t := TextureRect.new()
		t.texture = Partida.textura_herramienta(str(id))
		t.custom_minimum_size = Vector2(14, 20)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(t)

func _actualizar_media():
	_guardar_alineacion()
	for s in _todos_los_slots():
		_iconos_herramientas(s, str(club[s.idx]["archivo"]) if s.idx != -1 else "")
	var suma := 0
	var cuantos := 0
	for slot in formacion.get_children():
		if slot.idx != -1:
			suma += slot.valoracion
			cuantos += 1
	var objetivo := roundi(float(suma) / float(cuantos)) if cuantos > 0 else 0
	_animar_media(objetivo)

func _animar_media(objetivo: int):
	if tween_media:
		tween_media.kill()

	if objetivo == 0:
		media_mostrada = 0
		lbl_media.text = "--"
		lbl_media.add_theme_color_override("font_color", Color.WHITE)
		return

	var desde := media_mostrada
	if desde == 0:
		desde = maxi(objetivo - 15, 0)
	if desde == objetivo:
		lbl_media.text = str(objetivo)
		lbl_media.add_theme_color_override("font_color", Color.WHITE)
		return

	var color := Color("#4ADE80") if objetivo > desde else Color("#FF5C5C")
	lbl_media.add_theme_color_override("font_color", color)

	var duracion := clampf(absf(objetivo - desde) * 0.05, 0.15, 0.8)
	tween_media = create_tween()
	tween_media.tween_method(_mostrar_media, float(desde), float(objetivo), duracion)
	tween_media.tween_callback(func(): lbl_media.add_theme_color_override("font_color", Color.WHITE))

func _mostrar_media(v: float):
	media_mostrada = roundi(v)
	lbl_media.text = str(media_mostrada)

func _siguiente_tactica():
	i_tactica = (i_tactica + 1) % TACTICAS.size()
	btn_tactica.text = TACTICAS[i_tactica]
	_guardar_alineacion()

func _siguiente_formacion():
	i_formacion = (i_formacion + 1) % ORDEN_FORMACIONES.size()
	_aplicar_formacion(create_tween().set_parallel(true))
	_refrescar_todos()
	_actualizar_media()

func _aplicar_formacion(tween: Tween):
	var nombre: String = ORDEN_FORMACIONES[i_formacion]
	btn_formacion.text = nombre
	var lineas: Array = FORMACIONES[nombre]
	var slots := formacion.get_children()

	_mover(slots[0], 0.5, 0.95, tween)
	var i := 1
	for n in lineas.size():
		var v := lerpf(0.78, 0.20, float(n) / float(maxi(lineas.size() - 1, 1)))
		var k: int = lineas[n]
		var margen := 0.20 if k <= 3 else 0.12
		for j in k:
			var u := 0.5 if k == 1 else lerpf(margen, 1.0 - margen, float(j) / float(k - 1))
			_mover(slots[i], u, v, tween)
			i += 1

func _mover(slot: Control, u: float, v: float, tween: Tween):
	var destino := _punto(u, v) - TAM_SLOT / 2.0
	if tween:
		tween.tween_property(slot, "position", destino, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		slot.position = destino

func _punto(u: float, v: float) -> Vector2:
	var d := 1.0 / R - (1.0 / R - 1.0) * v
	var t := (1.0 / d - R) / (1.0 - R)
	var y := lerpf(Y_ARRIBA, Y_ABAJO, t)
	var izq := lerpf(X_ARRIBA.x, X_ABAJO.x, t)
	var der := lerpf(X_ARRIBA.y, X_ABAJO.y, t)
	return FONDO_POS + Vector2(lerpf(izq, der, u), y) * FONDO_TAM

func _indices_libres() -> Array:
	var usadas := {}
	for slot in _todos_los_slots():
		if slot.idx != -1:
			usadas[slot.idx] = true
	var libres: Array = []
	for i in club.size():
		if not usadas.has(i):
			libres.append(i)
	return libres

func _sacar_libre(libres: Array, roles: Array) -> int:
	for k in libres.size():
		if club[libres[k]]["rol"] in roles:
			return libres.pop_at(k)
	return -1

func _completar_automaticamente():
	var titulares := formacion.get_children()
	_deseleccionar()
	for slot in _todos_los_slots():
		slot.quitar_carta()

	var pares: Array = []
	for si in titulares.size():
		var rol := _rol_de_slot(titulares[si])
		for ci in club.size():
			var pen := _penalizacion(club[ci]["rol"], rol)
			if pen >= 99:
				continue
			pares.append({"s": si, "c": ci, "pts": int(club[ci]["val"]) - pen, "pen": pen})
	pares.sort_custom(func(a, b):
		if a["pts"] != b["pts"]:
			return a["pts"] > b["pts"]
		return a["pen"] < b["pen"])

	var puesto_usado := {}
	var carta_usada := {}
	for p in pares:
		if puesto_usado.has(p["s"]) or carta_usada.has(p["c"]):
			continue
		puesto_usado[p["s"]] = true
		carta_usada[p["c"]] = true
		_colocar(titulares[p["s"]], p["c"])

	var libres: Array = []
	for ci in club.size():
		if not carta_usada.has(ci):
			libres.append(ci)
	for slot in banca.get_children():
		if libres.is_empty():
			break
		_colocar(slot, libres.pop_front())

	_actualizar_media()

func _toggle_edicion():
	_set_edicion(not modo_edicion)

func _set_edicion(on: bool):
	modo_edicion = on
	_marcar_boton(btn_edicion, on)
	if not on:
		carta_en_mano = -1
		_deseleccionar()
		_cerrar_reservas()
	lbl_ayuda.text = AYUDA_EDICION if on else ""

func _seleccionar(slot):
	_deseleccionar()
	seleccionado = slot
	slot.elegido = true
	lbl_ayuda.text = "Puesto elegido: toca otro para intercambiar, o abre Reservas para cambiar la carta"

func _deseleccionar():
	if seleccionado != null:
		seleccionado.elegido = false
		seleccionado = null
	if modo_edicion:
		lbl_ayuda.text = AYUDA_EDICION

func _soltar_mano():
	carta_en_mano = -1
	if modo_edicion:
		lbl_ayuda.text = AYUDA_EDICION

func _on_slot_clicado(slot, boton: int):
	if not modo_edicion:
		if boton == MOUSE_BUTTON_LEFT:
			_abrir_menu_carta(slot)
		return

	if carta_en_mano != -1:
		if boton == MOUSE_BUTTON_LEFT:
			if _poner_en(slot, carta_en_mano):
				_soltar_mano()
				_actualizar_media()
		elif boton == MOUSE_BUTTON_RIGHT:
			_soltar_mano()
		return

	if boton == MOUSE_BUTTON_RIGHT:
		slot.quitar_carta()
		_deseleccionar()
		_actualizar_media()
		return
	if boton != MOUSE_BUTTON_LEFT:
		return
	if seleccionado == null:
		_seleccionar(slot)
	elif seleccionado == slot:
		_deseleccionar()
	else:
		var a = seleccionado
		var ia: int = a.idx
		var ib: int = slot.idx
		if not _puede_ocupar(a, ib) or not _puede_ocupar(slot, ia):
			_aviso(MSG_PORTERO)
			return
		_colocar(a, ib)
		_colocar(slot, ia)
		_deseleccionar()
		_actualizar_media()

func _abrir_menu_carta(slot):
	if slot.idx == -1:
		return
	_abrir_menu(slot.idx, slot)

func _abrir_menu(idx: int, slot):
	info_slot = slot
	info_idx = idx
	var c: Dictionary = club[idx]
	var archivo := str(c["archivo"])

	var partes: PackedStringArray = str(c["nombre"]).capitalize().split(" ", false)
	if partes.is_empty():
		info_nombre.text = ""
		info_apellido.text = "JUGADOR"
	else:
		info_apellido.text = partes[partes.size() - 1].to_upper()
		info_nombre.text = " ".join(partes.slice(0, partes.size() - 1)).to_upper()

	info_img.texture = c["tex"]

	var pen := 0
	var valor := int(c["val"])
	var rol_puesto := ""
	if slot != null:
		pen = int(slot.penalizacion)
		valor = int(slot.valoracion)
		rol_puesto = _rol_de_slot(slot)
	info_media.text = str(valor)
	info_media.add_theme_color_override("font_color", Color("#FF5C5C") if pen > 0 else Color.WHITE)
	if pen > 0:
		info_ajuste.text = "Media base %d\n-%d por jugar de %s" % [int(c["val"]), pen, str(NOMBRES_POS.get(rol_puesto, rol_puesto)).to_lower()]
	else:
		info_ajuste.text = ""
	info_pos.text = str(NOMBRES_POS.get(c["rol"], "Sin posición"))

	for h in info_herr.get_children():
		info_herr.remove_child(h)
		h.queue_free()
	var ids: Array = Partida.herramientas_de(archivo)
	if ids.is_empty():
		var vacio := _etiqueta("Sin herramientas")
		vacio.add_theme_font_size_override("font_size", 14)
		info_herr.add_child(vacio)
	for id in ids:
		var hd := Partida.herramienta(str(id))
		var col := VBoxContainer.new()
		col.custom_minimum_size = Vector2(72, 0)
		col.add_theme_constant_override("separation", 2)
		var ic := TextureRect.new()
		ic.texture = Partida.textura_herramienta(str(id))
		ic.custom_minimum_size = Vector2(36, 52)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		col.add_child(ic)
		var nm := _etiqueta(str(hd.get("nombre", id)))
		nm.add_theme_font_size_override("font_size", 11)
		nm.add_theme_color_override("font_color", Color.WHITE)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(nm)
		info_herr.add_child(col)

	var n := Partida.copias_de(archivo)
	info_copias.text = ("x%d" % n) if n > 0 else "Ninguna"
	btn_vender.visible = n > 0
	btn_vender.text = "Vender copia (+%d)" % Partida.valor_venta(archivo)
	btn_quitar.visible = slot != null

	velo_info.visible = true
	panel_info.visible = true
	panel_info.reset_size()
	await get_tree().process_frame
	panel_info.position = (get_viewport_rect().size - panel_info.size) / 2.0

func _vender_copia_menu():
	if info_idx == -1:
		return
	var ganado: int = Partida.vender_copia(str(club[info_idx]["archivo"]))
	if ganado > 0:
		_aviso("Copia vendida: +%d fichas" % ganado)
		_abrir_menu(info_idx, info_slot)

func _cerrar_menu_carta():
	velo_info.visible = false
	panel_info.visible = false
	info_slot = null
	info_idx = -1

func _quitar_de_menu():
	if info_slot != null:
		info_slot.quitar_carta()
		_actualizar_media()
	_cerrar_menu_carta()

func _abrir_reservas():
	if panel_reservas.visible:
		_cerrar_reservas()
		return
	_set_edicion(true)
	if club.is_empty():
		lbl_ayuda.text = "No hay cartas en " + CARPETA_CARTAS
		return
	_soltar_mano()
	_llenar_reservas()
	velo.visible = true
	panel_reservas.visible = true

func _cerrar_reservas():
	velo.visible = false
	panel_reservas.visible = false

func _llenar_reservas():
	for c in grid_reservas.get_children():
		c.queue_free()

	var rol_slot := ""
	if seleccionado != null:
		rol_slot = _rol_de_slot(seleccionado)
		lbl_titulo_reservas.text = "ELIGE UNA CARTA" + ("  ·  PUESTO: " + rol_slot if rol_slot != "" else "")
		if rol_slot == "POR":
			lbl_titulo_reservas.text += "  ·  solo porteros"
	else:
		lbl_titulo_reservas.text = "TUS CARTAS  ·  toca una y luego elige el puesto  ·  clic derecho: ver carta"

	var orden := range(club.size())
	orden.sort_custom(func(a, b):
		var pa := _clave_orden(club[a]["rol"], rol_slot)
		var pb := _clave_orden(club[b]["rol"], rol_slot)
		if pa != pb:
			return pa < pb
		return club[a]["val"] > club[b]["val"])

	for idx in orden:
		var pen := _penalizacion(club[idx]["rol"], rol_slot) if seleccionado != null else 0

		var celda := Control.new()
		celda.custom_minimum_size = TAM_SLOT
		grid_reservas.add_child(celda)

		var img := TextureRect.new()
		img.texture = club[idx]["tex"]
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		celda.add_child(img)
		img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

		if _slot_con_idx(idx) != null or pen >= 99:
			var dim := ColorRect.new()
			dim.color = Color(0, 0, 0, 0.6)
			dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
			celda.add_child(dim)
			dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

		if pen > 0 and pen < 99:
			var tag := Label.new()
			tag.text = "-" + str(pen)
			tag.add_theme_font_size_override("font_size", 13)
			tag.add_theme_color_override("font_color", Color("#FF5C5C"))
			tag.add_theme_color_override("font_outline_color", Color.BLACK)
			tag.add_theme_constant_override("outline_size", 4)
			tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			celda.add_child(tag)
			tag.position = Vector2(4, TAM_SLOT.y - 22)

		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_elegir_carta.bind(idx))
		b.gui_input.connect(_on_celda_input.bind(idx))
		celda.add_child(b)
		b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

		_iconos_herramientas(celda, str(club[idx]["archivo"]))
		var n_copias := Partida.copias_de(str(club[idx]["archivo"]))
		if n_copias > 0:
			var bd := Label.new()
			bd.text = "x%d" % (n_copias + 1)
			bd.add_theme_font_size_override("font_size", 12)
			bd.add_theme_color_override("font_color", Color("#F2B705"))
			bd.add_theme_color_override("font_outline_color", Color.BLACK)
			bd.add_theme_constant_override("outline_size", 4)
			bd.mouse_filter = Control.MOUSE_FILTER_IGNORE
			celda.add_child(bd)
			bd.position = Vector2(TAM_SLOT.x - 26, TAM_SLOT.y - 20)

func _on_celda_input(event: InputEvent, idx: int):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		_abrir_menu(idx, null)

func _elegir_carta(idx: int):
	if seleccionado != null:
		if _poner_en(seleccionado, idx):
			_cerrar_reservas()
			_deseleccionar()
			_actualizar_media()
	else:
		carta_en_mano = idx
		_cerrar_reservas()
		var nombre := str(club[idx]["nombre"]).capitalize()
		lbl_ayuda.text = "Toca un puesto para poner a " + nombre + " (clic derecho o Esc cancela)"

func _archivos_de(slots: Array) -> Array:
	var lista: Array = []
	for s in slots:
		if s.idx != -1:
			lista.append(club[s.idx]["archivo"])
		else:
			lista.append("")
	return lista

func _guardar_alineacion():
	Misiones.registrar("plantilla")
	var datos := {
		"formacion": i_formacion,
		"tactica": i_tactica,
		"titulares": _archivos_de(formacion.get_children()),
		"banca": _archivos_de(banca.get_children()),
	}
	var f := FileAccess.open(ARCHIVO_GUARDADO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(datos))

func _cargar_alineacion():
	if not FileAccess.file_exists(ARCHIVO_GUARDADO):
		return
	var leido = JSON.parse_string(FileAccess.get_file_as_string(ARCHIVO_GUARDADO))
	if typeof(leido) != TYPE_DICTIONARY:
		return
	var datos: Dictionary = leido
	i_formacion = clampi(int(datos.get("formacion", 0)), 0, ORDEN_FORMACIONES.size() - 1)
	i_tactica = clampi(int(datos.get("tactica", 0)), 0, TACTICAS.size() - 1)
	btn_tactica.text = TACTICAS[i_tactica]
	_aplicar_formacion(null)
	_poner_archivos(formacion.get_children(), datos.get("titulares", []))
	_poner_archivos(banca.get_children(), datos.get("banca", []))

func _poner_archivos(slots: Array, archivos: Array):
	for i in mini(slots.size(), archivos.size()):
		var idx := _idx_de_archivo(str(archivos[i]))
		if idx != -1:
			_colocar(slots[i], idx)

func _idx_de_archivo(archivo: String) -> int:
	for i in club.size():
		if club[i]["archivo"] == archivo:
			return i
	return -1
