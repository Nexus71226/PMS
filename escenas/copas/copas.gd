extends Control

const BASE := Vector2(1672, 941)
const ESCENA_TORNEO := "res://escenas/copas/torneo.tscn"
const ESCENA_OTROS := "res://escenas/copas/otros_torneos.tscn"
const TARJETAS := [
	["tarjeta_champions.png", Rect2(88, 199, 500, 572), "champions"],
	["tarjeta_mundial.png", Rect2(601, 199, 475, 572), "mundial"],
	["tarjeta_otros.png", Rect2(1090, 199, 482, 572), "otros"],
]

var _lienzo: Control

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	EstiloCopas.fondo(self, "fondo_copas.jpg")
	_lienzo = EstiloCopas.lienzo(self, BASE)
	EstiloCopas.cabecera(_lienzo, "Modo Copas", _volver)
	var nodos: Array = []
	for t in TARJETAS:
		var b := EstiloCopas.boton_imagen(EstiloCopas.tex(t[0]), t[1], _abrir.bind(t[2]))
		_lienzo.add_child(b)
		var r: Rect2 = t[1]
		var estado := EstiloCopas.label(_estado(t[2]), 25, Color("#2A1D05"), EstiloCopas.fuente_negrita(), HORIZONTAL_ALIGNMENT_CENTER)
		estado.position = Vector2(26, 497)
		estado.size = Vector2(r.size.x - 52, 58)
		b.add_child(estado)
		nodos.append(b)
	await get_tree().process_frame
	EstiloCopas.entrada(nodos)

func _estado(id: String) -> String:
	if id == "otros":
		var activos := 0
		for t in ["campodonico", "america", "europa", "personalizado"]:
			if Copas.activo(t):
				activos += 1
		return "%d EN JUEGO" % activos if activos > 0 else "4 TORNEOS"
	return Copas.texto_estado(id)

func _abrir(id: String):
	if id == "otros":
		Transicion.ir(ESCENA_OTROS)
		return
	Copas.actual = id
	Transicion.ir(ESCENA_TORNEO)

func _volver():
	Transicion.ir("res://escenas/menu/menu.tscn")

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_volver()
