class_name Carrera
extends RefCounted

const ARCHIVO := "user://carrera.json"

const POSICIONES := [
	["POR", "Portero"], ["DFC", "Defensa central"], ["LD", "Lateral derecho"], ["LI", "Lateral izquierdo"],
	["MCD", "Mediocentro defensivo"], ["MC", "Mediocentro"], ["MCO", "Mediapunta"],
	["ED", "Extremo derecho"], ["EI", "Extremo izquierdo"], ["DC", "Delantero centro"],
]

const PIES := ["Derecho", "Izquierdo", "Ambidiestro"]

const NACIONALIDADES := [
	"Argentina", "Bolivia", "Brasil", "Chile", "Colombia", "Costa Rica", "Ecuador", "El Salvador", "España",
	"Guatemala", "Honduras", "México", "Nicaragua", "Panamá", "Paraguay", "Perú", "Uruguay", "Venezuela",
	"Alemania", "Francia", "Inglaterra", "Italia", "Portugal", "Países Bajos", "Bélgica", "Croacia",
	"Estados Unidos", "Japón", "Corea del Sur", "Marruecos", "Nigeria", "Senegal",
]

const PIELES := [Color("#FFE0C4"), Color("#F1C27D"), Color("#D9A066"), Color("#B97A4B"), Color("#8D5524"), Color("#5C3A21")]
const PELOS := [Color("#1A1A1A"), Color("#4A2C17"), Color("#8B5A2B"), Color("#D9B25F"), Color("#B5371F"), Color("#C9CED6")]

const DIAS := ["Dom", "Lun", "Mar", "Mié", "Jue", "Vie", "Sáb"]
const MESES := ["Ene", "Feb", "Mar", "Abr", "May", "Jun", "Jul", "Ago", "Sep", "Oct", "Nov", "Dic"]

const ATRIBUTOS := ["RIT", "TIR", "PAS", "REG", "DEF", "FIS"]
const NOMBRES_ATRIB := {"RIT": "Ritmo", "TIR": "Tiro", "PAS": "Pase", "REG": "Regate", "DEF": "Defensa", "FIS": "Físico"}
const PESOS_POS := {
	"POR": {"DEF": 0.5, "FIS": 0.3, "PAS": 0.2},
	"DFC": {"DEF": 0.55, "FIS": 0.3, "RIT": 0.1, "PAS": 0.05},
	"LI": {"DEF": 0.35, "RIT": 0.3, "PAS": 0.2, "FIS": 0.15},
	"LD": {"DEF": 0.35, "RIT": 0.3, "PAS": 0.2, "FIS": 0.15},
	"MCD": {"DEF": 0.4, "PAS": 0.3, "FIS": 0.3},
	"MC": {"PAS": 0.4, "DEF": 0.2, "REG": 0.15, "FIS": 0.15, "TIR": 0.1},
	"MCO": {"PAS": 0.35, "REG": 0.3, "TIR": 0.2, "RIT": 0.15},
	"EI": {"RIT": 0.3, "REG": 0.3, "TIR": 0.2, "PAS": 0.2},
	"ED": {"RIT": 0.3, "REG": 0.3, "TIR": 0.2, "PAS": 0.2},
	"DC": {"TIR": 0.4, "RIT": 0.2, "REG": 0.15, "FIS": 0.15, "PAS": 0.1},
}
const COSTE_PARTIDO := 20
const COSTE_ENTRENAR := 20
const RECUPERA_SEMANA := 35
const PROB_ENTRA_SUPLENTE := 0.65
const DIFERENCIA_PLANTILLA := 8
const POTENCIAL_MAX := 94
const UMBRAL_TITULAR := 65.0
const UMBRAL_SUPLENTE := 35.0
const APORTE_POS := {
	"POR": [0.0, 0.01], "DFC": [0.05, 0.03], "LD": [0.04, 0.1], "LI": [0.04, 0.1], "MCD": [0.05, 0.06],
	"MC": [0.1, 0.15], "MCO": [0.18, 0.22], "EI": [0.25, 0.2], "ED": [0.25, 0.2], "DC": [0.38, 0.12],
}

static var jugador := {}
static var nueva := false
static var _cargada := false

static func cargar():
	if _cargada:
		return
	_cargada = true
	if FileAccess.file_exists(ARCHIVO):
		var leido = JSON.parse_string(FileAccess.get_file_as_string(ARCHIVO))
		if leido is Dictionary and leido.has("jugador") and leido["jugador"] is Dictionary:
			jugador = leido["jugador"]

static func guardar():
	var f := FileAccess.open(ARCHIVO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"jugador": jugador}))

static func hay_jugador() -> bool:
	cargar()
	return jugador.has("equipo") and str(jugador["equipo"]) != ""

static func borrar_jugador():
	jugador = {}
	guardar()

static func equipos() -> Array:
	return Equipos.LISTA

static func equipo_nombre(id: String) -> String:
	return Equipos.nombre(id)

static func logo(id: String) -> Texture2D:
	return Equipos.logo(id)

static func edad_de(j: Dictionary) -> int:
	var hoy := Time.get_date_dict_from_system()
	var edad: int = int(hoy["year"]) - int(j.get("anio", 2005))
	var mes := int(j.get("mes", 1))
	var dia := int(j.get("dia", 1))
	if int(hoy["month"]) < mes or (int(hoy["month"]) == mes and int(hoy["day"]) < dia):
		edad -= 1
	return edad

static func nombre_posicion(sigla: String) -> String:
	for p in POSICIONES:
		if p[0] == sigla:
			return str(p[1])
	return sigla

static func nombre_corto() -> String:
	var n := str(jugador.get("nombre", "")).strip_edges()
	var a := str(jugador.get("apellido", "")).strip_edges()
	return ("%s. %s" % [n.left(1).to_upper(), a]) if n != "" else a

static func noticia(texto: String, tipo := "info"):
	var lista: Array = jugador.get("noticias", [])
	lista.push_front({"t": texto, "tipo": tipo, "temp": int(jugador.get("temporada", 1)), "jor": int(jugador.get("jornada", 0))})
	if lista.size() > 25:
		lista.resize(25)
	jugador["noticias"] = lista

static func _stats_vacias() -> Dictionary:
	return {"pj": 0, "goles": 0, "asist": 0, "nota_total": 0.0, "amarillas": 0, "rojas": 0, "mvp": 0}

static func iniciar_carrera(d: Dictionary):
	var r := RandomNumberGenerator.new()
	r.randomize()
	var pos := str(d.get("posicion", "DC"))
	var pesos: Dictionary = PESOS_POS.get(pos, PESOS_POS["DC"])
	var atr := {}
	for a in ATRIBUTOS:
		var w := float(pesos.get(a, 0.0))
		atr[a] = clampi(roundi(56.0 + w * 22.0 + r.randf_range(-3.0, 3.0)), 40, 75)
	d["atributos"] = atr
	d["xp"] = {}
	d["potencial"] = r.randi_range(82, 90)
	d["media"] = calcular_media(d)
	d["energia"] = 100
	d["temporada"] = 1
	d["stats_total"] = _stats_vacias()
	d["historial"] = []
	d["noticias"] = []
	d.erase("partido")
	jugador = d
	jugador["confianza"] = _confianza_inicial()
	_nueva_temporada()
	noticia("¡Bienvenido! %s presenta a %s como su nuevo fichaje." % [equipo_nombre(str(d["equipo"])), nombre_corto()], "fichaje")
	guardar()

static func asegurar_temporada():
	cargar()
	if hay_jugador() and not jugador.has("atributos"):
		iniciar_carrera(jugador)
	elif hay_jugador() and not jugador.has("divisiones"):
		jugador["resultados_liga"] = []
		_nueva_temporada()
		noticia("Nueva estructura de ligas: %s juega en la %s." % [equipo_nombre(str(jugador["equipo"])), liga_nombre()], "liga")
		guardar()
	elif hay_jugador() and not Liga.estructura_valida(jugador.get("divisiones", {})):
		jugador["resultados_liga"] = []
		_nueva_temporada()
		noticia("Las ligas se reorganizan: %d divisiones ordenadas por media. %s juega en la %s." % [Liga.num_divisiones(), equipo_nombre(str(jugador["equipo"])), liga_nombre()], "liga")
		guardar()
	if hay_jugador() and not jugador.has("confianza"):
		jugador["confianza"] = _confianza_inicial()
		_decidir_rol()
		guardar()

static func referencia_equipo() -> int:
	return Equipos.media(str(jugador.get("equipo", ""))) - DIFERENCIA_PLANTILLA

static func _confianza_inicial() -> float:
	return clampf(55.0 + (float(jugador.get("media", 60)) - referencia_equipo()) * 3.0, 25.0, 85.0)

static func confianza() -> int:
	return roundi(float(jugador.get("confianza", 50.0)))

static func _cambiar_confianza(delta: float):
	jugador["confianza"] = clampf(float(jugador.get("confianza", 50.0)) + delta, 0.0, 100.0)

static func prob_titular() -> float:
	var c := float(jugador.get("confianza", 50.0))
	var p := clampf((c - UMBRAL_SUPLENTE) / (UMBRAL_TITULAR - UMBRAL_SUPLENTE), 0.0, 1.0)
	if int(jugador.get("energia", 100)) < 35:
		p *= 0.6
	return clampf(p, 0.04, 0.98)

static func zona_titularidad(valor := -1.0) -> String:
	var c := float(jugador.get("confianza", 50.0)) if valor < 0.0 else valor
	if c >= UMBRAL_TITULAR:
		return "titular"
	if c >= UMBRAL_SUPLENTE:
		return "rotacion"
	return "suplente"

static func estado_titularidad() -> String:
	var c := float(jugador.get("confianza", 50.0))
	if c >= 85.0:
		return "TITULAR INDISCUTIBLE"
	return {"titular": "TITULAR", "rotacion": "ROTACIÓN", "suplente": "SUPLENTE"}[zona_titularidad(c)]

static func _decidir_rol():
	jugador["rol"] = "titular" if randf() < prob_titular() else "suplente"

static func rol() -> String:
	if not jugador.has("rol"):
		_decidir_rol()
	return str(jugador["rol"])

static func media_precisa() -> float:
	var pesos: Dictionary = PESOS_POS.get(str(jugador.get("posicion", "DC")), PESOS_POS["DC"])
	var atr: Dictionary = jugador.get("atributos", {})
	var xp: Dictionary = jugador.get("xp", {})
	var s := 0.0
	for a in pesos:
		s += float(pesos[a]) * (float(atr.get(a, 60)) + float(xp.get(a, 0.0)))
	return s

static func progreso_media() -> float:
	var m := int(jugador.get("media", 60))
	if m >= int(jugador.get("potencial", 85)):
		return 1.0
	return clampf(media_precisa() - (m - 0.5), 0.0, 1.0)

static func division() -> int:
	return int(jugador.get("divisiones", {}).get(str(jugador.get("equipo", "")), Liga.num_divisiones()))

static func liga_nombre() -> String:
	return Liga.nombre(division())

static func calcular_media(d: Dictionary) -> int:
	var pesos: Dictionary = PESOS_POS.get(str(d.get("posicion", "DC")), PESOS_POS["DC"])
	var atr: Dictionary = d.get("atributos", {})
	var s := 0.0
	for a in pesos:
		s += float(pesos[a]) * float(atr.get(a, 60))
	return clampi(roundi(s), 40, 99)

static func _nueva_temporada():
	jugador["divisiones"] = Liga.asegurar_divisiones(jugador.get("divisiones", {}))
	var ids := Liga.clubes_de(jugador["divisiones"], division())
	var rondas := Liga.calendario(ids)
	jugador["liga"] = rondas
	jugador["tabla"] = Liga.tabla_vacia(ids)
	jugador["jornada"] = 0
	jugador["resultados"] = []
	jugador["stats_temp"] = _stats_vacias()
	jugador["entrenado"] = false
	jugador["forma"] = []
	jugador["ultimo"] = {}
	if jugador.has("confianza"):
		_decidir_rol()

static func jornadas_totales() -> int:
	return (jugador.get("liga", []) as Array).size()

static func temporada_terminada() -> bool:
	return int(jugador.get("jornada", 0)) >= jornadas_totales()

static func partido_de(jornada: int) -> Dictionary:
	var propio := str(jugador.get("equipo", ""))
	var liga: Array = jugador.get("liga", [])
	if jornada < 0 or jornada >= liga.size():
		return {}
	for m in liga[jornada]:
		if m[0] == propio:
			return {"rival": m[1], "local": true, "jornada": jornada}
		if m[1] == propio:
			return {"rival": m[0], "local": false, "jornada": jornada}
	return {}

static func partido_actual() -> Dictionary:
	asegurar_temporada()
	var p := partido_de(int(jugador.get("jornada", 0)))
	if p.is_empty():
		return p
	var ahora := int(Time.get_unix_time_from_system())
	var dia_sem := int(Time.get_date_dict_from_unix_time(ahora)["weekday"])
	var falta := (7 - dia_sem) % 7
	if falta == 0:
		falta = 7
	var f := Time.get_date_dict_from_unix_time(ahora + falta * 86400)
	p["fecha"] = "%s %d %s  ·  20:30" % [DIAS[int(f["weekday"])], int(f["day"]), MESES[int(f["month"]) - 1]]
	p["estadio"] = SimuladorPartido.ESTADIO if p["local"] else "Estadio de " + equipo_nombre(str(p["rival"]))
	return p

static func clasificacion() -> Array:
	return Liga.clasificacion(jugador.get("tabla", {}))

static func posicion_en_liga(id: String) -> int:
	var c := clasificacion()
	for i in c.size():
		if c[i][0] == id:
			return i + 1
	return 0

static func forma_de(id: String) -> Array:
	var f: Array = []
	for ronda in jugador.get("resultados_liga", []):
		for m in ronda:
			if m[0] == id or m[1] == id:
				var a: int = m[2] if m[0] == id else m[3]
				var b: int = m[3] if m[0] == id else m[2]
				f.append("V" if a > b else ("E" if a == b else "D"))
	return f.slice(maxi(0, f.size() - 5))

static func _sumar_tabla(local: String, visit: String, gl: int, gv: int):
	Liga.sumar(jugador["tabla"], local, visit, gl, gv)

static func equipo_con_jugador() -> Dictionary:
	var eq := SimuladorPartido.crear_equipo(str(jugador["equipo"]))
	var plantilla: Array = eq["plantilla"]
	var pos := str(jugador.get("posicion", "DC"))
	var idx := 9
	for i in SimuladorPartido.PUESTOS.size():
		if SimuladorPartido.PUESTOS[i]["rol"] == pos:
			idx = i
			break
	var val := int(jugador.get("media", 62))
	if int(jugador.get("energia", 100)) < 35:
		val -= 4
	plantilla[idx] = {"idx": idx, "archivo": "", "nombre": nombre_corto(), "val": val, "val_carta": val,
			"rol": SimuladorPartido.PUESTOS[idx]["rol"], "dorsal": int(jugador.get("dorsal", 9)), "es_tu": true}
	eq["fuerza"] = SimuladorPartido._fuerza(plantilla, int(eq["media"]))
	eq["mi_idx"] = idx
	return eq

static func _poisson(r: RandomNumberGenerator, lam: float) -> int:
	return Liga.poisson(r, lam)

static func _equipo_cache(id: String) -> Dictionary:
	return Liga.equipo(id)

static func _minuto(texto: String) -> int:
	return int(texto.replace("'", "").split("+")[0])

static func descansa() -> bool:
	return not temporada_terminada() and partido_de(int(jugador.get("jornada", 0))).is_empty()

static func _jornada_descanso(j: int) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.randomize()
	var ronda: Array = []
	for m in jugador["liga"][j]:
		var g := Liga.resultado_rapido(r, m[0], m[1])
		_sumar_tabla(m[0], m[1], g.x, g.y)
		ronda.append([m[0], m[1], g.x, g.y])
	var rl: Array = jugador.get("resultados_liga", [])
	rl.append(ronda)
	jugador["resultados_liga"] = rl
	var resultados: Array = jugador.get("resultados", [])
	resultados.append({"descanso": true})
	jugador["resultados"] = resultados
	jugador["jornada"] = j + 1
	jugador["energia"] = clampi(int(jugador.get("energia", 100)) + RECUPERA_SEMANA, 0, 100)
	jugador["entrenado"] = false
	noticia("Jornada %d de descanso para %s: el equipo recarga energía." % [j + 1, equipo_nombre(str(jugador["equipo"]))], "info")
	if temporada_terminada():
		_cerrar_temporada()
	else:
		_decidir_rol()
	guardar()
	return {"descanso": true, "jornada": j + 1}

static func jugar_jornada() -> Dictionary:
	asegurar_temporada()
	if temporada_terminada():
		return {}
	var j := int(jugador["jornada"])
	var partido := partido_de(j)
	if partido.is_empty():
		return _jornada_descanso(j)
	var propio := str(jugador["equipo"])
	var rival := str(partido["rival"])
	var mi_rol := rol()
	var titular := mi_rol == "titular"
	var mio: Dictionary
	if titular:
		mio = equipo_con_jugador()
	else:
		mio = SimuladorPartido.crear_equipo(propio)
		mio["mi_idx"] = -1
	var excl := {}
	for p in mio["plantilla"]:
		if str(p["archivo"]) != "":
			excl[p["archivo"]] = true
	var otro := SimuladorPartido.crear_equipo(rival, excl)
	var soy_local: bool = partido["local"]
	var sim := SimuladorPartido.new(mio if soy_local else otro, otro if soy_local else mio)
	var res := sim.simular()
	var lado := 0 if soy_local else 1
	var mi_idx: int = mio["mi_idx"]
	var g: Array = (res["goles"] as Array).duplicate()

	var goles := 0
	var asist := 0
	var amarilla := false
	var roja := false
	var minuto_roja := 90
	var momentos: Array = []
	for e in res["eventos"]:
		var tipo := str(e["tipo"])
		if not (tipo in ["gol", "amarilla", "roja", "doble_amarilla", "penal_fallado"]):
			continue
		var mia := int(e["lado"]) == lado
		var yo: bool = titular and mia and e.has("jugador") and int(e["jugador"]["idx"]) == mi_idx
		var asisti: bool = titular and mia and tipo == "gol" and not (e.get("asistente", {}) as Dictionary).is_empty() \
				and int(e["asistente"]["idx"]) == mi_idx
		if yo and tipo == "gol":
			goles += 1
		if asisti:
			asist += 1
		if yo and tipo == "amarilla":
			amarilla = true
		if yo and tipo in ["roja", "doble_amarilla"]:
			roja = true
			minuto_roja = _minuto(str(e.get("minuto_texto", "90")))
		momentos.append({"min": str(e.get("minuto_texto", "")), "tipo": tipo, "texto": str(e["texto"]),
				"mio": mia, "yo": yo or asisti})
	var mvp := false
	var nota := 0.0
	var minutos := 0
	var entrada := 0
	var yo_txt := nombre_corto()
	if titular:
		var mvp_d: Dictionary = res["mvp"]
		mvp = not mvp_d.is_empty() and int(mvp_d["lado"]) == lado and int(mvp_d["jugador"]["idx"]) == mi_idx
		nota = snappedf(float(sim.notas()[lado].get(mi_idx, 6.0)), 0.1)
		minutos = 90
		if roja:
			minutos = clampi(minuto_roja, 1, 90)
		elif nota < 5.8 and goles == 0 and asist == 0:
			minutos = randi_range(58, 75)
			momentos.append({"min": "%d'" % minutos, "tipo": "cambio", "texto": "%s es sustituido." % yo_txt, "mio": true, "yo": true})
	elif randf() < PROB_ENTRA_SUPLENTE:
		entrada = randi_range(55, 80)
		minutos = 90 - entrada
		momentos.append({"min": "%d'" % entrada, "tipo": "cambio", "texto": "Entra %s desde el banquillo." % yo_txt, "mio": true, "yo": true})
		var aporte: Array = APORTE_POS.get(str(jugador.get("posicion", "DC")), [0.1, 0.1])
		var factor := minutos / 90.0 * clampf(1.0 + (int(jugador.get("media", 60)) - referencia_equipo()) / 40.0, 0.5, 1.6)
		if randf() < float(aporte[0]) * factor * 1.4:
			goles = 1
			g[lado] = int(g[lado]) + 1
			momentos.append({"min": "%d'" % randi_range(entrada + 1, 90), "tipo": "gol", "texto": "¡GOL de %s! El revulsivo la manda a la red." % yo_txt, "mio": true, "yo": true})
		if randf() < float(aporte[1]) * factor * 1.4:
			asist = 1
			g[lado] = int(g[lado]) + 1
			momentos.append({"min": "%d'" % randi_range(entrada + 1, 90), "tipo": "gol", "texto": "¡GOL! Asistencia de %s recién entrado." % yo_txt, "mio": true, "yo": true})
		nota = snappedf(clampf(6.1 + randf_range(-0.5, 0.6) + goles * 1.0 + asist * 0.6, 4.5, 9.5), 0.1)
	momentos.sort_custom(func(a, b): return _minuto(str(a["min"])) < _minuto(str(b["min"])))
	var gf: int = g[lado]
	var gc: int = g[1 - lado]

	var r := RandomNumberGenerator.new()
	r.randomize()
	var liga: Array = jugador["liga"]
	var ronda: Array = []
	for m in liga[j]:
		var a := 0
		var b := 0
		if m[0] == propio or m[1] == propio:
			a = g[0]
			b = g[1]
		else:
			var xg := SimuladorPartido.goles_esperados(_equipo_cache(m[0]), _equipo_cache(m[1]))
			a = _poisson(r, xg.x)
			b = _poisson(r, xg.y)
		_sumar_tabla(m[0], m[1], a, b)
		ronda.append([m[0], m[1], a, b])
	var rl: Array = jugador.get("resultados_liga", [])
	rl.append(ronda)
	jugador["resultados_liga"] = rl

	if minutos > 0:
		for clave in ["stats_temp", "stats_total"]:
			var st: Dictionary = jugador.get(clave, _stats_vacias())
			st["pj"] = int(st["pj"]) + 1
			st["goles"] = int(st["goles"]) + goles
			st["asist"] = int(st["asist"]) + asist
			st["nota_total"] = float(st["nota_total"]) + nota
			st["amarillas"] = int(st["amarillas"]) + (1 if amarilla else 0)
			st["rojas"] = int(st["rojas"]) + (1 if roja else 0)
			st["mvp"] = int(st["mvp"]) + (1 if mvp else 0)
			st["titular"] = int(st.get("titular", 0)) + (1 if titular else 0)
			st["minutos"] = int(st.get("minutos", 0)) + minutos
			jugador[clave] = st

	var letra := "V" if gf > gc else ("E" if gf == gc else "D")
	var forma: Array = jugador.get("forma", [])
	forma.append(letra)
	jugador["forma"] = forma.slice(maxi(0, forma.size() - 5))

	var media_antes := int(jugador["media"])
	var progreso_antes := progreso_media()
	var valor := 0.18
	if minutos > 0:
		valor = minutos / 90.0 * (0.55 + maxf(0.0, nota - 6.0) * 0.35) + goles * 0.22 + asist * 0.14 + (0.35 if mvp else 0.0)
	var pesos: Dictionary = PESOS_POS.get(str(jugador["posicion"]), PESOS_POS["DC"])
	for at in pesos:
		_dar_xp(str(at), valor * (0.35 + float(pesos[at])))

	var confianza_antes := confianza()
	if titular:
		_cambiar_confianza((nota - 6.2) * 5.0 + goles * 3.0 + asist * 2.0 + (5.0 if mvp else 0.0) - (12.0 if roja else 0.0))
	elif minutos > 0:
		_cambiar_confianza(1.5 + (nota - 6.1) * 4.0 + goles * 5.0 + asist * 3.0)
	else:
		_cambiar_confianza(0.5)
	_cambiar_confianza((_confianza_inicial() - float(jugador["confianza"])) * 0.12)

	var resumen := {
		"jornada": j + 1, "rival": rival, "local": soy_local, "gf": gf, "gc": gc,
		"marcador": [int(g[0]), int(g[1])], "nota": nota, "goles": goles, "asist": asist,
		"amarilla": amarilla, "roja": roja, "mvp": mvp, "momentos": momentos,
		"media_antes": media_antes, "media_nueva": int(jugador["media"]),
		"progreso_antes": progreso_antes, "progreso": progreso_media(),
		"posesion": int(res["stats"][lado]["posesion"]), "tiros": [int(res["stats"][lado]["tiros"]), int(res["stats"][1 - lado]["tiros"])],
		"letra": letra, "rol": mi_rol, "minutos": minutos, "entrada": entrada,
		"confianza_antes": confianza_antes, "confianza": confianza(),
	}
	var resultados: Array = jugador.get("resultados", [])
	resultados.append({"rival": rival, "local": soy_local, "gf": gf, "gc": gc, "nota": nota, "goles": goles, "asist": asist, "minutos": minutos, "rol": mi_rol})
	jugador["resultados"] = resultados

	jugador["jornada"] = j + 1
	_noticias_partido(resumen)
	jugador["energia"] = clampi(int(jugador.get("energia", 100)) - (COSTE_PARTIDO if minutos > 0 else 5) + RECUPERA_SEMANA, 0, 100)
	jugador["entrenado"] = false
	if temporada_terminada():
		_cerrar_temporada()
	else:
		_decidir_rol()
	resumen["rol_siguiente"] = str(jugador.get("rol", "titular"))
	jugador["ultimo"] = resumen
	guardar()
	Misiones.registrar("jornada")
	Misiones.registrar("gol_carrera", goles)
	return resumen

static func _noticias_partido(r: Dictionary):
	var rival := equipo_nombre(str(r["rival"]))
	var propio := equipo_nombre(str(jugador["equipo"]))
	var marc := "%d-%d" % [r["gf"], r["gc"]]
	var yo := nombre_corto()
	if int(r.get("minutos", 90)) == 0:
		if randf() < 0.4:
			noticia("%s se queda en el banquillo ante %s (%s). Toca seguir trabajando." % [yo, rival, marc], "info")
		return
	if str(r.get("rol", "titular")) == "suplente" and int(r["goles"]) > 0:
		noticia("¡Revulsivo! %s sale desde el banquillo y marca ante %s." % [yo, rival], "gol")
	elif int(r["goles"]) >= 3:
		noticia("¡HAT-TRICK de %s! Exhibición en el %s ante %s." % [yo, marc, rival], "estrella")
	elif int(r["goles"]) > 0:
		noticia("%s marca en el %s de %s contra %s." % [yo, marc, propio, rival], "gol")
	elif int(r["asist"]) > 0:
		noticia("%s reparte una asistencia en el %s ante %s." % [yo, marc, rival], "info")
	if int(r.get("confianza", 0)) >= 80 and int(r.get("confianza_antes", 0)) < 80:
		noticia("El míster confía plenamente en %s: ya es indiscutible." % yo, "mejora")
	if bool(r["mvp"]):
		noticia("La afición elige a %s jugador del partido (%.1f)." % [yo, float(r["nota"])], "estrella")
	elif float(r["nota"]) < 5.5:
		noticia("Tarde para olvidar: la prensa critica a %s (%.1f)." % [yo, float(r["nota"])], "mala")
	if bool(r["roja"]):
		noticia("%s se marcha expulsado. El míster no está contento." % yo, "mala")
	if int(r["media_nueva"]) > int(r["media_antes"]):
		noticia("¡%s sube a %d de media! Su progresión no para." % [yo, int(r["media_nueva"])], "mejora")
	var pos := posicion_en_liga(str(jugador["equipo"]))
	if pos == 1:
		noticia("%s es líder de la %s tras la jornada %d." % [propio, liga_nombre(), int(r["jornada"])], "liga")
	elif r["letra"] == "D" and pos > (jugador["tabla"] as Dictionary).size() - Liga.PLAZAS_CAMBIO and division() < Liga.num_divisiones():
		noticia("Crisis en %s: el equipo cae al %dº puesto." % [propio, pos], "mala")

static func _cerrar_temporada():
	var propio := str(jugador["equipo"])
	var pos := posicion_en_liga(propio)
	var campeon := str(clasificacion()[0][0])
	var st: Dictionary = jugador["stats_temp"]
	var historial: Array = jugador.get("historial", [])
	historial.append({
		"temporada": int(jugador["temporada"]), "equipo": propio, "posicion": pos, "campeon": campeon,
		"pj": st["pj"], "goles": st["goles"], "asist": st["asist"],
		"nota": float(st["nota_total"]) / maxf(1.0, float(st["pj"])), "media": int(jugador["media"]),
	})
	jugador["historial"] = historial
	var nota_media := float(st["nota_total"]) / maxf(1.0, float(st["pj"]))
	if int(st["pj"]) >= 8 and nota_media >= 7.2 and int(jugador.get("potencial", 85)) < POTENCIAL_MAX:
		jugador["potencial"] = int(jugador["potencial"]) + 1
		noticia("Temporada brillante (%.1f de nota): el potencial de %s sube a %d." % [nota_media, nombre_corto(), int(jugador["potencial"])], "mejora")
	var div := division()
	if campeon == propio:
		Misiones.registrar("campeon")
		noticia("¡¡CAMPEONES!! %s gana la %s. Temporada histórica de %s." % [equipo_nombre(propio), liga_nombre(), nombre_corto()], "estrella")
	else:
		noticia("Fin de la temporada %d: %s campeón. Tu equipo terminó %dº." % [int(jugador["temporada"]), equipo_nombre(campeon), pos], "liga")
	var cierre := Liga.cerrar_temporada(jugador["divisiones"], div, jugador["tabla"])
	jugador["divisiones"] = cierre["divisiones"]
	var mov := str(cierre["movimientos"].get(propio, ""))
	if mov == "asciende":
		noticia("¡ASCENSO! %s jugará en la %s la próxima temporada." % [equipo_nombre(propio), Liga.nombre(div - 1)], "estrella")
	elif mov == "desciende":
		noticia("Descenso: %s bajará a la %s." % [equipo_nombre(propio), Liga.nombre(div + 1)], "mala")

static func siguiente_temporada():
	jugador["temporada"] = int(jugador.get("temporada", 1)) + 1
	jugador["energia"] = 100
	jugador["resultados_liga"] = []
	_nueva_temporada()
	noticia("Arranca la temporada %d. ¡A por todas!" % int(jugador["temporada"]), "liga")
	guardar()

static func puede_entrenar() -> String:
	if temporada_terminada():
		return "La temporada ha terminado"
	if bool(jugador.get("entrenado", false)):
		return "Ya entrenaste esta semana: juega la jornada"
	if int(jugador.get("energia", 0)) < COSTE_ENTRENAR:
		return "Sin energía suficiente"
	return ""

static func entrenar(atributo: String) -> Dictionary:
	var antes := int(jugador["atributos"].get(atributo, 60))
	var media_antes := int(jugador["media"])
	_dar_xp(atributo, randf_range(0.9, 1.4))
	Misiones.registrar("entreno")
	jugador["energia"] = int(jugador["energia"]) - COSTE_ENTRENAR
	jugador["entrenado"] = true
	_cambiar_confianza(5.0)
	var gana_puesto := false
	if rol() == "suplente" and (zona_titularidad() == "titular" or randf() < prob_titular() * 0.5):
		jugador["rol"] = "titular"
		gana_puesto = true
		noticia("¡%s se gana el puesto en el entrenamiento! Será titular en la próxima jornada." % nombre_corto(), "mejora")
	var despues := int(jugador["atributos"][atributo])
	if despues > antes:
		noticia("Gran semana de entrenamiento: %s mejora su %s (%d)." % [nombre_corto(), str(NOMBRES_ATRIB[atributo]).to_lower(), despues], "mejora")
	guardar()
	return {"antes": antes, "despues": despues, "media_antes": media_antes, "media": int(jugador["media"]), "gana_puesto": gana_puesto}

static func _dar_xp(atributo: String, cantidad: float):
	var xp: Dictionary = jugador.get("xp", {})
	var atr: Dictionary = jugador["atributos"]
	var total := float(xp.get(atributo, 0.0)) + cantidad * clampf(1.6 - (float(atr[atributo]) - 55.0) / 30.0, 0.35, 1.6)
	var tope := int(jugador.get("potencial", 85)) + 6
	while total >= 1.0 and int(atr[atributo]) < tope:
		atr[atributo] = int(atr[atributo]) + 1
		total -= 1.0
	xp[atributo] = minf(total, 0.99)
	jugador["xp"] = xp
	jugador["atributos"] = atr
	jugador["media"] = mini(calcular_media(jugador), int(jugador.get("potencial", 85)))
