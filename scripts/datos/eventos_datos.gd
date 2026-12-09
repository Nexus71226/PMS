class_name EventosDatos
extends RefCounted

const ARCHIVO := "user://eventos.json"

static var _d := {}
static var _cargado := false

static func _cargar():
	if _cargado:
		return
	_cargado = true
	if FileAccess.file_exists(ARCHIVO):
		var leido = JSON.parse_string(FileAccess.get_file_as_string(ARCHIVO))
		if leido is Dictionary:
			_d = leido

static func leer(clave: String, defecto: Variant) -> Variant:
	_cargar()
	return _d.get(clave, defecto)

static func guardar(clave: String, valor: Variant):
	_cargar()
	_d[clave] = valor
	var f := FileAccess.open(ARCHIVO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(_d))

static func borrar():
	_d = {}
	_cargado = false
	if FileAccess.file_exists(ARCHIVO):
		DirAccess.remove_absolute(ARCHIVO)

static func ruleta_gratis() -> bool:
	return str(leer("ruleta_dia", "")) != Time.get_date_string_from_system()

static func gastar_giro_gratis():
	guardar("ruleta_dia", Time.get_date_string_from_system())
