class_name Ajustes
extends RefCounted

const ARCHIVO := "user://ajustes.cfg"

static var _cfg: ConfigFile

static func _asegurar():
	if _cfg != null:
		return
	_cfg = ConfigFile.new()
	_cfg.load(ARCHIVO)

static func leer(seccion: String, clave: String, defecto: Variant = null) -> Variant:
	_asegurar()
	return _cfg.get_value(seccion, clave, defecto)

static var _pendiente := false

static func guardar(seccion: String, clave: String, valor: Variant):
	_asegurar()
	_cfg.set_value(seccion, clave, valor)
	if _pendiente:
		return
	_pendiente = true
	var arbol := Engine.get_main_loop() as SceneTree
	if arbol:
		arbol.process_frame.connect(_volcar, CONNECT_ONE_SHOT)
	else:
		_volcar()

static func _volcar():
	_pendiente = false
	_cfg.save(ARCHIVO)
