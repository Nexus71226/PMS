class_name Misiones
extends RefCounted

const ARCHIVO := "user://misiones.json"
const SEMANA := 604800

const GRUPOS := {
	"diarias": [
		{"id": "d_partidos", "titulo": "Calentamiento", "desc": "Juega 2 partidos rápidos", "evento": "partido_rapido", "meta": 2, "moneda": "oro", "premio": 3},
		{"id": "d_goles", "titulo": "Lluvia de goles", "desc": "Vive 5 goles en partidos rápidos", "evento": "gol_rapido", "meta": 5, "moneda": "violeta", "premio": 2},
		{"id": "d_jornada", "titulo": "Día de partido", "desc": "Juega 1 jornada en cualquier modo carrera", "evento": "jornada", "meta": 1, "moneda": "oro", "premio": 2},
		{"id": "d_cofre", "titulo": "Ojeador", "desc": "Abre 1 cofre en la tienda", "evento": "cofre", "meta": 1, "moneda": "violeta", "premio": 2},
		{"id": "d_ruleta", "titulo": "Suerte flashback", "desc": "Gira la ruleta flashback", "evento": "ruleta", "meta": 1, "moneda": "oro", "premio": 2},
		{"id": "d_copa", "titulo": "Noche de copa", "desc": "Gana 1 partido del Modo Copas", "evento": "copa_victoria", "meta": 1, "moneda": "oro", "premio": 3},
		{"id": "d_rueda", "titulo": "Pasaporte", "desc": "Gana 1 parada de Rueda por el mundo", "evento": "rueda_parada", "meta": 1, "moneda": "violeta", "premio": 3},
	],
	"semanales": [
		{"id": "s_jornadas", "titulo": "Temporada intensa", "desc": "Juega 10 jornadas de modo carrera", "evento": "jornada", "meta": 10, "moneda": "oro", "premio": 10},
		{"id": "s_victorias_dt", "titulo": "Míster ganador", "desc": "Gana 5 partidos como director técnico", "evento": "victoria_dt", "meta": 5, "moneda": "violeta", "premio": 8},
		{"id": "s_cofres", "titulo": "Coleccionista", "desc": "Abre 5 cofres en la tienda", "evento": "cofre", "meta": 5, "moneda": "oro", "premio": 8},
		{"id": "s_entreno", "titulo": "Trabajo de campo", "desc": "Entrena 3 veces como jugador o como DT", "evento": "entreno", "meta": 3, "moneda": "violeta", "premio": 5},
		{"id": "s_penaltis", "titulo": "Especialista", "desc": "Marca 12 penaltis en el Arcade", "evento": "penalti", "meta": 12, "moneda": "oro", "premio": 8},
		{"id": "s_pase", "titulo": "Botín flashback", "desc": "Reclama 5 recompensas del Pase Flashback", "evento": "pase_reclamar", "meta": 5, "moneda": "violeta", "premio": 6},
	],
	"logros": [
		{"id": "l_tutorial", "titulo": "Bienvenido a PMS", "desc": "Completa el tutorial de bienvenida", "evento": "tutorial", "meta": 1, "moneda": "oro", "premio": 2},
		{"id": "l_plantilla", "titulo": "Once ideal", "desc": "Guarda tu alineación en Plantilla", "evento": "plantilla", "meta": 1, "moneda": "oro", "premio": 3},
		{"id": "l_fichaje", "titulo": "Primer bombazo", "desc": "Ficha a un jugador como director técnico", "evento": "fichaje_dt", "meta": 1, "moneda": "oro", "premio": 5},
		{"id": "l_goleador", "titulo": "Pichichi", "desc": "Marca 10 goles con tu jugador del modo carrera", "evento": "gol_carrera", "meta": 10, "moneda": "violeta", "premio": 10},
		{"id": "l_veterano", "titulo": "Veterano", "desc": "Juega 50 partidos rápidos", "evento": "partido_rapido", "meta": 50, "moneda": "violeta", "premio": 15},
		{"id": "l_mundo", "titulo": "Vuelta al mundo", "desc": "Completa las 8 paradas de Rueda por el mundo", "evento": "rueda_completa", "meta": 1, "moneda": "violeta", "premio": 20},
		{"id": "l_pase", "titulo": "Leyenda flashback", "desc": "Llega al nivel 10 del Pase Flashback", "evento": "pase_nivel", "meta": 10, "moneda": "violeta", "premio": 20},
		{"id": "l_copa", "titulo": "Levanta la copa", "desc": "Gana cualquier torneo del Modo Copas", "evento": "copa_campeon", "meta": 1, "moneda": "violeta", "premio": 25},
		{"id": "l_campeon", "titulo": "Campeón de liga", "desc": "Gana la liga como jugador o como DT", "evento": "campeon", "meta": 1, "moneda": "oro", "premio": 25},
	],
}

static var _d := {}
static var _cargadas := false

static func _cargar():
	if not _cargadas:
		_cargadas = true
		if FileAccess.file_exists(ARCHIVO):
			var leido = JSON.parse_string(FileAccess.get_file_as_string(ARCHIVO))
			if leido is Dictionary:
				_d = leido
		for k in ["prog", "hechas"]:
			if not (_d.get(k) is Dictionary):
				_d[k] = {}
	_renovar()

static func _renovar():
	var hoy := Time.get_date_string_from_system()
	var semana := int(Time.get_unix_time_from_system()) / SEMANA
	var cambio := false
	if str(_d.get("dia", "")) != hoy:
		_d["dia"] = hoy
		_reiniciar("diarias")
		cambio = true
	if int(_d.get("semana", -1)) != semana:
		_d["semana"] = semana
		_reiniciar("semanales")
		cambio = true
	if cambio:
		_guardar()

static func _reiniciar(grupo: String):
	for m in GRUPOS[grupo]:
		_d["prog"].erase(m["id"])
		_d["hechas"].erase(m["id"])

static func _guardar():
	var f := FileAccess.open(ARCHIVO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(_d))

static func borrar():
	_d = {}
	_cargadas = false
	if FileAccess.file_exists(ARCHIVO):
		DirAccess.remove_absolute(ARCHIVO)

static func registrar(evento: String, cantidad := 1):
	if cantidad <= 0:
		return
	_cargar()
	var completadas: Array = []
	for grupo in GRUPOS:
		for m in GRUPOS[grupo]:
			if m["evento"] != evento or reclamada(m["id"]):
				continue
			var antes := progreso(m["id"])
			if antes >= int(m["meta"]):
				continue
			var ahora := mini(antes + cantidad, int(m["meta"]))
			_d["prog"][m["id"]] = ahora
			if ahora >= int(m["meta"]):
				completadas.append(m["titulo"])
	_guardar()
	for t in completadas:
		Config.aviso("Misión completada: " + str(t))

static func progreso(id: String) -> int:
	_cargar()
	return int(_d["prog"].get(id, 0))

static func reclamada(id: String) -> bool:
	return bool(_d.get("hechas", {}).get(id, false))

static func completa(m: Dictionary) -> bool:
	return progreso(m["id"]) >= int(m["meta"])

static func reclamar(m: Dictionary) -> bool:
	_cargar()
	if not completa(m) or reclamada(m["id"]):
		return false
	_d["hechas"][m["id"]] = true
	Partida.ganar_fichas(str(m["moneda"]), int(m["premio"]))
	_guardar()
	return true

static func pendientes(grupo := "") -> int:
	_cargar()
	var n := 0
	for g in GRUPOS:
		if grupo != "" and g != grupo:
			continue
		for m in GRUPOS[g]:
			if completa(m) and not reclamada(m["id"]):
				n += 1
	return n

static func segundos_para_renovar(grupo: String) -> int:
	var ahora := int(Time.get_unix_time_from_system())
	if grupo == "semanales":
		return SEMANA - ahora % SEMANA
	var t := Time.get_time_dict_from_system()
	return 86400 - (int(t["hour"]) * 3600 + int(t["minute"]) * 60 + int(t["second"]))
