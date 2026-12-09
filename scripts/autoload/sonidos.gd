extends Node

const CARPETA := "res://recursos/audio/efectos/"
const BUS := "Efectos"
const VOLUMEN_DB := -4.0
const VOCES := 6
const PALABRAS_ATRAS := ["regresar", "volver", "cerrar", "cancelar", "saltar"]

var _sonidos := {}
var _voces: Array[AudioStreamPlayer] = []
var _siguiente := 0
var _volumen := 1.0
var _ultimo := {}

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	if AudioServer.get_bus_index(BUS) == -1:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, BUS)
		AudioServer.set_bus_send(i, "Master")
	for archivo in ResourceLoader.list_directory(CARPETA):
		var a := str(archivo)
		if a.get_extension().to_lower() in ["wav", "ogg", "mp3"]:
			_sonidos[a.get_basename()] = load(CARPETA + a)
	for k in VOCES:
		var p := AudioStreamPlayer.new()
		p.bus = BUS
		add_child(p)
		_voces.append(p)
	_volumen = clampf(float(Ajustes.leer("audio", "efectos", 1.0)), 0.0, 1.0)
	get_tree().node_added.connect(_nuevo_nodo)

func tocar(nombre: String, variar := true, volumen_db := 0.0, tono := 1.0):
	if _volumen <= 0.001 or not _sonidos.has(nombre):
		return
	var ahora := Time.get_ticks_msec()
	if ahora - int(_ultimo.get(nombre, -1000)) < 35:
		return
	_ultimo[nombre] = ahora
	var p := _voces[_siguiente]
	_siguiente = (_siguiente + 1) % _voces.size()
	p.stream = _sonidos[nombre]
	p.pitch_scale = tono * (randf_range(0.95, 1.06) if variar else 1.0)
	p.volume_db = VOLUMEN_DB + volumen_db + linear_to_db(_volumen)
	p.play()

func set_volumen(v: float):
	_volumen = clampf(v, 0.0, 1.0)
	Ajustes.guardar("audio", "efectos", _volumen)

func get_volumen() -> float:
	return _volumen

func _nuevo_nodo(n: Node):
	if n is BaseButton and not n.has_meta("sin_sonido") and not n.has_meta("_con_sonido"):
		n.set_meta("_con_sonido", true)
		n.pressed.connect(_al_pulsar.bind(n))

func _al_pulsar(b: BaseButton):
	Config.vibrar()
	if b.has_meta("sonido"):
		tocar(str(b.get_meta("sonido")))
		return
	var texto := ""
	if b is Button:
		texto = (b as Button).text.to_lower()
	for p in PALABRAS_ATRAS:
		if texto.contains(p):
			tocar("atras")
			return
	tocar("click")
