extends Control

const BASE := Vector2(1672, 941)
const ESCENA_TORNEO := "res://escenas/copas/torneo.tscn"
const ANCHO := 362.0
const ALTO := 468.0
const TORNEOS := [
	["campodonico", "TORNEO\nCAMPODÓNICO", "icono_campodonico.png"],
	["america", "AMERICA\nCUP", "icono_america.png"],
	["europa", "EUROPA\nCUP", "icono_europa.png"],
	["personalizado", "TORNEOS\nPERSONALIZADOS", "icono_personalizado.png"],
]

var _lienzo: Control

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	EstiloCopas.fondo(self, "fondo_copas.jpg")
	_lienzo = EstiloCopas.lienzo(self, BASE)
	EstiloCopas.cabecera(_lienzo, "Otros Torneos", _volver)
	var sep := (BASE.x - ANCHO * TORNEOS.size()) / (TORNEOS.size() + 1)
	var nodos: Array = []
	for i in TORNEOS.size():
		var t: Array = TORNEOS[i]
		var rect := Rect2(sep + i * (ANCHO + sep), 236, ANCHO, ALTO)
		var b := EstiloCopas.boton_imagen(EstiloCopas.tex("marco_tarjeta.png"), rect, _abrir.bind(t[0]))
		_lienzo.add_child(b)
		var icono := EstiloCopas.imagen(t[2], Rect2(30, 28, ANCHO - 60, 230))
		b.add_child(icono)
		var titulo := EstiloCopas.label(t[1], 31, Color.WHITE, EstiloCopas.fuente_negrita(), HORIZONTAL_ALIGNMENT_CENTER)
		titulo.position = Vector2(14, 262)
		titulo.size = Vector2(ANCHO - 28, 96)
		titulo.add_theme_constant_override("line_spacing", -6)
		b.add_child(titulo)
		var desc := EstiloCopas.label(str(Copas.info(t[0])["desc"]), 14, Color(1, 1, 1, 0.6), null, HORIZONTAL_ALIGNMENT_CENTER)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.position = Vector2(28, 352)
		desc.size = Vector2(ANCHO - 56, 42)
		b.add_child(desc)
		var estado := EstiloCopas.label(Copas.texto_estado(t[0]) if t[0] != "personalizado" or Copas.activo(t[0]) else "CREAR TORNEO", 19, Color("#2A1D05"), EstiloCopas.fuente_negrita(), HORIZONTAL_ALIGNMENT_CENTER)
		estado.position = Vector2(20, ALTO * 0.865)
		estado.size = Vector2(ANCHO - 40, ALTO * 0.12)
		b.add_child(estado)
		nodos.append(b)
	await get_tree().process_frame
	EstiloCopas.entrada(nodos)

func _abrir(id: String):
	Copas.actual = id
	Transicion.ir(ESCENA_TORNEO)

func _volver():
	Transicion.ir("res://escenas/copas/copas.tscn")

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_volver()
