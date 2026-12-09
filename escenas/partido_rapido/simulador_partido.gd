class_name SimuladorPartido
extends RefCounted
const MAX_GOLES := 5
const BASE_GOLES := 1.22
const K_FUERZA := 0.042
const PARTE_JUGADA := 0.84
const CALIBRACION := 0.83
const VENTAJA_LOCAL := 1.10
const FACTOR_VISITANTE := 0.92
const ESTADIO := "Estadio Libertadores"

const ROL_DE_POS := {
	"POR": "POR", "GK": "POR", "PO": "POR",
	"DEF": "DFC", "DFC": "DFC", "CB": "DFC",
	"LI": "LI", "LD": "LD", "LAT": "LD",
	"MCD": "MCD", "MC": "MC", "CM": "MC", "MED": "MC", "MCO": "MCO", "MP": "MCO",
	"DEL": "DC", "DC": "DC", "SD": "DC", "EI": "EI", "ED": "ED", "EXT": "ED",
}

const PUESTOS := [
	{"rol": "POR", "acepta": ["POR"], "dorsal": 1, "x": 0.04, "y": 0.50},
	{"rol": "LI", "acepta": ["LI", "LD", "DFC"], "dorsal": 3, "x": 0.24, "y": 0.14},
	{"rol": "DFC", "acepta": ["DFC", "LI", "LD", "MCD"], "dorsal": 4, "x": 0.19, "y": 0.38},
	{"rol": "DFC", "acepta": ["DFC", "LD", "LI", "MCD"], "dorsal": 5, "x": 0.19, "y": 0.62},
	{"rol": "LD", "acepta": ["LD", "LI", "DFC"], "dorsal": 2, "x": 0.24, "y": 0.86},
	{"rol": "MCD", "acepta": ["MCD", "MC", "DFC"], "dorsal": 6, "x": 0.34, "y": 0.50},
	{"rol": "MC", "acepta": ["MC", "MCO", "MCD"], "dorsal": 8, "x": 0.43, "y": 0.30},
	{"rol": "MCO", "acepta": ["MCO", "MC", "ED", "EI"], "dorsal": 10, "x": 0.45, "y": 0.70},
	{"rol": "EI", "acepta": ["EI", "ED", "DC", "MCO"], "dorsal": 11, "x": 0.60, "y": 0.18},
	{"rol": "DC", "acepta": ["DC", "EI", "ED"], "dorsal": 9, "x": 0.64, "y": 0.50},
	{"rol": "ED", "acepta": ["ED", "EI", "DC", "MCO"], "dorsal": 7, "x": 0.60, "y": 0.82},
]

const PESO_GOL := {"POR": 0.0, "DFC": 0.35, "LI": 0.35, "LD": 0.35, "MCD": 0.45, "MC": 0.9, "MCO": 1.6, "EI": 2.1, "ED": 2.1, "DC": 3.2}
const PESO_ASIST := {"POR": 0.05, "DFC": 0.25, "LI": 0.9, "LD": 0.9, "MCD": 0.6, "MC": 1.3, "MCO": 2.0, "EI": 1.7, "ED": 1.7, "DC": 1.0}
const PESO_FALTA := {"POR": 0.1, "DFC": 1.5, "LI": 1.2, "LD": 1.2, "MCD": 1.7, "MC": 1.1, "MCO": 0.7, "EI": 0.6, "ED": 0.6, "DC": 0.7}
const PESO_TIRO := {"POR": 0.0, "DFC": 0.4, "LI": 0.5, "LD": 0.5, "MCD": 0.6, "MC": 1.0, "MCO": 1.6, "EI": 1.9, "ED": 1.9, "DC": 2.6}

const MI_CLUB := "mi_club"
const ARCHIVO_ALINEACION := "user://alineacion.json"
const ICONO_MI_CLUB := "res://recursos/imagenes/iconos/icono_app.png"

var rng := RandomNumberGenerator.new()
var local: Dictionary
var visitante: Dictionary

static func opciones() -> Array:
	var lista: Array = []
	if Partida.cartas_propias().size() >= 11:
		lista.append(MI_CLUB)
	for e in Equipos.LISTA:
		lista.append(str(e["id"]))
	return lista

static func nombre_equipo(id: String) -> String:
	return "MI CLUB" if id == MI_CLUB else Equipos.nombre(id)

static func logo_equipo(id: String) -> Texture2D:
	if id == MI_CLUB:
		return load(ICONO_MI_CLUB) if ResourceLoader.exists(ICONO_MI_CLUB) else null
	return Equipos.logo(id)

static func colores_equipo(id: String) -> Array:
	if id == MI_CLUB:
		return [Color("#3CC8FF"), Color("#0B1E55")]
	return [Equipos.color(id), Equipos.color2(id)]

static func crear_equipo(id: String, excluir: Dictionary = {}) -> Dictionary:
	var plantilla: Array = _plantilla_mi_club() if id == MI_CLUB else _plantilla_club(id, excluir)
	var media_club := _media_plantilla(plantilla) if id == MI_CLUB else Equipos.media(id)
	var col: Array = colores_equipo(id)
	var eq := {
		"id": id,
		"nombre": nombre_equipo(id),
		"logo": logo_equipo(id),
		"color": col[0],
		"color2": col[1],
		"media": media_club,
		"plantilla": plantilla,
	}
	eq["fuerza"] = _fuerza(plantilla, media_club)
	return eq

static var _por_rol_cache := {}

static func _cartas_por_rol() -> Dictionary:
	if not _por_rol_cache.is_empty():
		return _por_rol_cache
	for c in Partida.todas():
		var rol := str(ROL_DE_POS.get(str(c["pos"]), ""))
		if rol == "":
			continue
		if not _por_rol_cache.has(rol):
			_por_rol_cache[rol] = []
		_por_rol_cache[rol].append({"archivo": c["archivo"], "nombre": c["nombre"], "val": int(c["val"]), "rol_natural": rol})
	return _por_rol_cache

static func crear_equipo_virtual(id: String, nombre: String, media: int, colores: Array, logo: Texture2D) -> Dictionary:
	var plantilla := _plantilla_media(hash("plantilla_" + id), media, {})
	var eq := {
		"id": id,
		"nombre": nombre,
		"logo": logo,
		"color": colores[0],
		"color2": colores[1],
		"media": media,
		"plantilla": plantilla,
	}
	eq["fuerza"] = _fuerza(plantilla, media)
	return eq

static func _plantilla_club(id: String, excluir: Dictionary) -> Array:
	return _plantilla_media(hash("plantilla_" + id), Equipos.media(id), excluir)

static func _plantilla_media(semilla: int, media: int, excluir: Dictionary) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = semilla
	var por_rol := _cartas_por_rol()
	var usados := excluir.duplicate()
	var plantilla: Array = []
	for i in PUESTOS.size():
		var p: Dictionary = PUESTOS[i]
		var objetivo := float(media) + (1.5 if p["rol"] in ["DC", "MCO", "ED", "EI"] else -0.5) + r.randf_range(-2.0, 2.0)
		var candidatos: Array = []
		var pesos: Array = []
		var aceptados: Array = p["acepta"]
		for k in aceptados.size():
			for c in por_rol.get(aceptados[k], []):
				if usados.has(c["archivo"]):
					continue
				candidatos.append(c)
				pesos.append(exp(-absf(float(c["val"]) - objetivo) / 2.2) * (1.0 if k == 0 else 0.3))
		var elegido: Dictionary
		if candidatos.is_empty():
			elegido = {"archivo": "", "nombre": "Jugador %d" % p["dorsal"], "val": media - 3, "rol_natural": p["rol"]}
		else:
			elegido = candidatos[_elegir_peso(r, pesos)]
			usados[elegido["archivo"]] = true
		plantilla.append(_jugador(elegido, i))
	return plantilla

static func _plantilla_mi_club() -> Array:
	var propias: Array = Partida.cartas_propias()
	var titulares := {}
	if FileAccess.file_exists(ARCHIVO_ALINEACION):
		var leido = JSON.parse_string(FileAccess.get_file_as_string(ARCHIVO_ALINEACION))
		if leido is Dictionary:
			for a in leido.get("titulares", []):
				if str(a) != "":
					titulares[str(a)] = true
	var pool: Array = []
	for archivo in propias:
		var info := Partida.parsear(str(archivo))
		var rol := str(ROL_DE_POS.get(str(info["pos"]), "MC"))
		pool.append({"archivo": archivo, "nombre": info["nombre"], "val": int(info["val"]), "rol_natural": rol,
				"prioridad": 5 if titulares.has(archivo) else 0})
	var usados := {}
	var plantilla: Array = []
	for i in PUESTOS.size():
		var p: Dictionary = PUESTOS[i]
		var mejor: Dictionary = {}
		var mejor_pts := -9999.0
		for c in pool:
			if usados.has(c["archivo"]):
				continue
			var k: int = p["acepta"].find(c["rol_natural"])
			if k == -1 and p["rol"] == "POR":
				continue
			if k != -1 and c["rol_natural"] == "POR" and p["rol"] != "POR":
				continue
			var pts := float(c["val"]) + float(c["prioridad"]) - (0.0 if k == 0 else (3.0 if k > 0 else 9.0))
			if pts > mejor_pts:
				mejor_pts = pts
				mejor = c
		if mejor.is_empty():
			mejor = {"archivo": "", "nombre": "Juvenil %d" % p["dorsal"], "val": 65, "rol_natural": p["rol"]}
		else:
			usados[mejor["archivo"]] = true
		plantilla.append(_jugador(mejor, i))
	return plantilla

static func _jugador(c: Dictionary, i: int) -> Dictionary:
	var p: Dictionary = PUESTOS[i]
	var val := int(c["val"])
	if not (c["rol_natural"] in p["acepta"]):
		val -= 6
	elif c["rol_natural"] != p["rol"]:
		val -= 2
	return {
		"idx": i, "archivo": c["archivo"], "nombre": str(c["nombre"]), "val": val, "val_carta": int(c["val"]),
		"rol": p["rol"], "dorsal": int(p["dorsal"]),
	}

static func _media_plantilla(plantilla: Array) -> int:
	var s := 0.0
	for j in plantilla:
		s += float(j["val"])
	return roundi(s / maxf(plantilla.size(), 1.0))

static func _prom(plantilla: Array, roles: Array) -> float:
	var s := 0.0
	var n := 0
	for j in plantilla:
		if j["rol"] in roles:
			s += float(j["val"])
			n += 1
	return s / float(n) if n > 0 else 70.0

static func _fuerza(plantilla: Array, media_club: int) -> Dictionary:
	var por := _prom(plantilla, ["POR"])
	var def := _prom(plantilla, ["DFC", "LI", "LD"])
	var med := _prom(plantilla, ["MCD", "MC", "MCO"])
	var ata := _prom(plantilla, ["EI", "ED", "DC"])
	var m := float(media_club)
	return {
		"ataque": 0.5 * (0.65 * ata + 0.35 * med) + 0.5 * m,
		"medio": 0.5 * med + 0.5 * m,
		"defensa": 0.5 * (0.6 * def + 0.25 * med + 0.15 * por) + 0.5 * m,
		"portero": por,
	}

static func figura(eq: Dictionary) -> Dictionary:
	var mejor: Dictionary = {}
	for j in eq["plantilla"]:
		if mejor.is_empty() or int(j["val_carta"]) > int(mejor["val_carta"]):
			mejor = j
	return mejor

static func goles_esperados(l: Dictionary, v: Dictionary) -> Vector2:
	var fl: Dictionary = l["fuerza"]
	var fv: Dictionary = v["fuerza"]
	var med_l := 1.0 + 0.005 * (float(fl["medio"]) - float(fv["medio"]))
	var gl := BASE_GOLES * exp(K_FUERZA * (float(fl["ataque"]) - float(fv["defensa"]))) * VENTAJA_LOCAL * med_l
	var gv := BASE_GOLES * exp(K_FUERZA * (float(fv["ataque"]) - float(fl["defensa"]))) * FACTOR_VISITANTE / med_l
	return Vector2(clampf(gl, 0.2, 3.4), clampf(gv, 0.2, 3.4))

static func _poisson(lam: float, k: int) -> float:
	var f := 1.0
	for i in range(2, k + 1):
		f *= float(i)
	return exp(-lam) * pow(lam, k) / f

static func _distribucion(lam: float) -> Array:
	var d: Array = []
	var acum := 0.0
	for k in MAX_GOLES:
		var p := _poisson(lam, k)
		d.append(p)
		acum += p
	d.append(maxf(1.0 - acum, 0.0))
	return d

static func prediccion(l: Dictionary, v: Dictionary) -> Dictionary:
	var xg := goles_esperados(l, v)
	var dl := _distribucion(xg.x)
	var dv := _distribucion(xg.y)
	var pl := 0.0
	var pe := 0.0
	var pv := 0.0
	var mejor := Vector2i.ZERO
	var mejor_p := -1.0
	for a in dl.size():
		for b in dv.size():
			var p: float = dl[a] * dv[b]
			if a > b:
				pl += p
			elif a == b:
				pe += p
			else:
				pv += p
			if p > mejor_p:
				mejor_p = p
				mejor = Vector2i(a, b)
	return {"local": pl, "empate": pe, "visitante": pv, "marcador": mejor, "xg": xg}

func _init(eq_local: Dictionary, eq_visitante: Dictionary, semilla: int = 0):
	local = eq_local
	visitante = eq_visitante
	if semilla == 0:
		rng.randomize()
	else:
		rng.seed = semilla

static func _stats_vacias() -> Dictionary:
	return {"goles": 0, "tiros": 0, "a_puerta": 0, "corners": 0, "faltas": 0, "amarillas": 0,
			"rojas": 0, "fueras_juego": 0, "paradas": 0, "posesion": 50}

static func _elegir_peso(r: RandomNumberGenerator, pesos: Array) -> int:
	var total := 0.0
	for p in pesos:
		total += float(p)
	if total <= 0.0:
		return r.randi() % maxi(pesos.size(), 1)
	var x := r.randf() * total
	for i in pesos.size():
		x -= float(pesos[i])
		if x <= 0.0:
			return i
	return pesos.size() - 1

var _eq: Array = []
var _st: Array = []
var _expulsados: Array = [{}, {}]
var _amarillas: Array = [{}, {}]
var _notas: Array = [{}, {}]
var _goles_jug: Array = [{}, {}]
var _asist_jug: Array = [{}, {}]
var _eventos_min: Array = []
var _todos: Array = []
var _pos_acum := [0.0, 0.0]

func simular() -> Dictionary:
	_eq = [local, visitante]
	_st = [_stats_vacias(), _stats_vacias()]
	_expulsados = [{}, {}]
	_amarillas = [{}, {}]
	_goles_jug = [{}, {}]
	_asist_jug = [{}, {}]
	_notas = [{}, {}]
	_todos = []
	_pos_acum = [0.0, 0.0]
	for lado in 2:
		for j in _eq[lado]["plantilla"]:
			_notas[lado][j["idx"]] = 6.0 + (float(j["val"]) - 80.0) * 0.03 + rng.randf_range(-0.35, 0.35)

	var xg := goles_esperados(local, visitante)
	var lam := [xg.x, xg.y]
	var lam_tiros := [5.0 + 5.5 * pow(lam[0], 0.8), 5.0 + 5.5 * pow(lam[1], 0.8)]
	var xg_tiro := [lam[0] * PARTE_JUGADA * CALIBRACION / lam_tiros[0], lam[1] * PARTE_JUGADA * CALIBRACION / lam_tiros[1]]
	var dif_medio := float(local["fuerza"]["medio"]) - float(visitante["fuerza"]["medio"])
	var pos_base := clampf(0.52 + 0.022 * dif_medio, 0.28, 0.72)
	var lam_faltas := [11.0 + 8.0 * (pos_base - 0.5) * -1.0, 11.0 + 8.0 * (pos_base - 0.5)]
	var lam_corners := [1.9 + 0.17 * lam_tiros[0], 1.9 + 0.17 * lam_tiros[1]]
	var lam_penal := [0.13 * lam[0], 0.13 * lam[1]]

	var anadido1 := rng.randi_range(1, 3)
	var anadido2 := rng.randi_range(2, 5)
	var minutos: Array = []
	var linea: Array = []
	for m in range(1, 46):
		linea.append([m, 0, 1])
	for e in range(1, anadido1 + 1):
		linea.append([45, e, 1])
	for m in range(46, 91):
		linea.append([m, 0, 2])
	for e in range(1, anadido2 + 1):
		linea.append([90, e, 2])

	var total_min := float(linea.size())
	for n in linea.size():
		var m: int = linea[n][0]
		var extra: int = linea[n][1]
		var parte: int = linea[n][2]
		_eventos_min = []

		if n == 0:
			_ev("inicio", -1, {}, "¡Rueda el balón en el %s! %s recibe a %s." % [ESTADIO, local["nombre"], visitante["nombre"]])
		if m == 46 and extra == 0:
			_ev("inicio_2", -1, {}, "¡Arranca la segunda parte! %s %d-%d %s." % [local["nombre"], _st[0]["goles"], _st[1]["goles"], visitante["nombre"]])
		if m == 45 and extra == 0:
			_ev("anadido", -1, {}, "El cuarto árbitro indica %d %s de añadido." % [anadido1, "minuto" if anadido1 == 1 else "minutos"])
		if m == 90 and extra == 0:
			_ev("anadido", -1, {}, "Se jugarán %d minutos de añadido." % anadido2)

		var p_l := pos_base
		p_l += 0.035 * (_n_expulsados(1) - _n_expulsados(0))
		if m >= 60:
			var dif: int = int(_st[0]["goles"]) - int(_st[1]["goles"])
			if dif < 0:
				p_l += 0.06
			elif dif > 0:
				p_l -= 0.06
		p_l = clampf(p_l, 0.2, 0.8)
		var sub := 0
		for _k in 10:
			if rng.randf() < p_l:
				sub += 1
		_pos_acum[0] += float(sub)
		_pos_acum[1] += float(10 - sub)
		var dueno := 0 if sub >= 5 else 1
		if sub == 5:
			dueno = rng.randi() % 2

		for lado in 2:
			var rival := 1 - lado
			var mod := 1.0
			mod *= 1.0 - 0.16 * _n_expulsados(lado)
			mod *= 1.0 + 0.12 * _n_expulsados(rival)
			if m >= 60:
				var dif2: int = int(_st[lado]["goles"]) - int(_st[rival]["goles"])
				if dif2 < 0:
					mod *= 1.15
				elif dif2 > 0:
					mod *= 0.9
			mod *= 1.25 if dueno == lado else 0.75
			var p_tiro := float(lam_tiros[lado]) / 90.0 * mod
			if rng.randf() < p_tiro:
				_tiro(lado, float(xg_tiro[lado]), "juego")
			if rng.randf() < float(lam_corners[lado]) / 90.0 * (1.2 if dueno == lado else 0.8):
				_corner(lado, float(xg_tiro[lado]))
			if rng.randf() < float(lam_faltas[lado]) / 90.0:
				_falta(lado)
			if rng.randf() < float(lam_penal[lado]) / 90.0 * mod:
				_penal(lado)
			if rng.randf() < 2.0 / 90.0 * (1.3 if dueno == lado else 0.7):
				_fuera_de_juego(lado)

		if _eventos_min.is_empty() and rng.randf() < 0.12:
			_relleno(dueno)

		if m == 45 and extra == anadido1:
			_ev("descanso", -1, {}, "Descanso: %s %d-%d %s." % [local["nombre"], _st[0]["goles"], _st[1]["goles"], visitante["nombre"]])
		if m == 90 and extra == anadido2:
			_ev("final", -1, {}, "¡Final del partido! %s %d-%d %s." % [local["nombre"], _st[0]["goles"], _st[1]["goles"], visitante["nombre"]])

		var tot: float = _pos_acum[0] + _pos_acum[1]
		_st[0]["posesion"] = roundi(100.0 * _pos_acum[0] / tot)
		_st[1]["posesion"] = 100 - int(_st[0]["posesion"])

		var zona := rng.randf_range(0.35, 0.7)
		for e in _eventos_min:
			if e["tipo"] in ["gol", "parada", "fuera", "palo", "penal_fallado"]:
				zona = 0.92
		var texto_min := "%d'" % m if extra == 0 else "%d+%d'" % [m, extra]
		minutos.append({
			"minuto": m, "extra": extra, "parte": parte, "texto": texto_min,
			"progreso": float(n + 1) / total_min,
			"dueno": dueno, "zona": zona,
			"eventos": _eventos_min,
			"marcador": [int(_st[0]["goles"]), int(_st[1]["goles"])],
			"stats": [_st[0].duplicate(), _st[1].duplicate()],
			"expulsados": [_expulsados[0].duplicate(), _expulsados[1].duplicate()],
		})
		for e in _eventos_min:
			e["minuto_texto"] = texto_min
			_todos.append(e)

	return {
		"local": local, "visitante": visitante,
		"minutos": minutos, "eventos": _todos,
		"goles": [int(_st[0]["goles"]), int(_st[1]["goles"])],
		"stats": [_st[0].duplicate(), _st[1].duplicate()],
		"mvp": _calcular_mvp(),
		"goleadores": [_goles_jug[0].duplicate(), _goles_jug[1].duplicate()],
		"asistencias": [_asist_jug[0].duplicate(), _asist_jug[1].duplicate()],
		"amarillas": [_amarillas[0].duplicate(), _amarillas[1].duplicate()],
		"expulsados": [_expulsados[0].duplicate(), _expulsados[1].duplicate()],
		"xg": xg,
	}

func _ev(tipo: String, lado: int, datos: Dictionary, texto: String) -> Dictionary:
	var e := {"tipo": tipo, "lado": lado, "texto": texto,
			"marcador": [int(_st[0]["goles"]), int(_st[1]["goles"])]}
	e.merge(datos)
	_eventos_min.append(e)
	return e

func _n_expulsados(lado: int) -> int:
	return _expulsados[lado].size()

func _en_campo(lado: int) -> Array:
	var l: Array = []
	for j in _eq[lado]["plantilla"]:
		if not _expulsados[lado].has(j["idx"]):
			l.append(j)
	return l

func _portero(lado: int) -> Dictionary:
	var campo := _en_campo(lado)
	for j in campo:
		if j["rol"] == "POR":
			return j
	for j in campo:
		if j["rol"] in ["DFC", "LI", "LD"]:
			return j
	return campo[0] if not campo.is_empty() else _eq[lado]["plantilla"][0]

func _elegir_jugador(lado: int, pesos_rol: Dictionary, excepto: Dictionary = {}, cuidar_amonestados := false) -> Dictionary:
	var lista := _en_campo(lado)
	var cand: Array = []
	var pesos: Array = []
	for j in lista:
		if not excepto.is_empty() and j["idx"] == excepto["idx"]:
			continue
		var w := float(pesos_rol.get(j["rol"], 0.5)) * exp((float(j["val"]) - 80.0) / 12.0)
		if j.get("es_tu", false):
			w *= 1.8
		if cuidar_amonestados and _amarillas[lado].has(j["idx"]):
			w *= 0.4
		if w <= 0.0:
			continue
		cand.append(j)
		pesos.append(w)
	if cand.is_empty():
		return lista[0] if not lista.is_empty() else _eq[lado]["plantilla"][0]
	return cand[_elegir_peso(rng, pesos)]

func _nota(lado: int, j: Dictionary, d: float):
	_notas[lado][j["idx"]] = float(_notas[lado].get(j["idx"], 6.0)) + d

func _al_azar(textos: Array) -> String:
	return str(textos[rng.randi() % textos.size()])

func _f(t: String, d: Dictionary) -> String:
	return t.format(d)

func _tiro(lado: int, xg_medio: float, origen: String, tirador: Dictionary = {}):
	var rival := 1 - lado
	var eq: Dictionary = _eq[lado]
	var jug := tirador if not tirador.is_empty() else _elegir_jugador(lado, PESO_TIRO)
	var por := _portero(rival)
	var tipos := [[0.3, 35.0, "lejos"], [0.8, 40.0, "normal"], [2.2, 20.0, "area"], [4.0, 5.0, "clara"]]
	if origen == "cabeza":
		tipos = [[0.8, 60.0, "cabeza"], [2.0, 40.0, "cabeza"]]
	var pesos: Array = []
	for t in tipos:
		pesos.append(t[1])
	var tipo: Array = tipos[_elegir_peso(rng, pesos)]
	var xg := clampf(xg_medio * float(tipo[0]), 0.01, 0.85)
	xg *= clampf(1.0 + (float(jug["val"]) - float(por["val"])) * 0.015, 0.75, 1.3)
	var calidad := str(tipo[2])
	_st[lado]["tiros"] += 1
	var d := {"jugador": jug, "portero": por, "eq": eq["nombre"], "jug": jug["nombre"], "por": por["nombre"], "xg": xg}
	if rng.randf() < xg and int(_st[lado]["goles"]) < MAX_GOLES:
		_gol(lado, jug, por, calidad, false)
		return
	var r := rng.randf()
	if r < 0.05:
		_ev("palo", lado, d, _f(_al_azar([
			"¡AL PALO! {jug} estuvo a centímetros del gol.",
			"¡Uyyy! El disparo de {jug} se estrella en el poste.",
			"¡El travesaño salva a {eq_r}! Remate de {jug}.",
		]), {"jug": jug["nombre"], "eq_r": _eq[rival]["nombre"]}))
		_nota(lado, jug, 0.15)
	elif r < 0.31 or int(_st[lado]["goles"]) >= MAX_GOLES:
		_st[lado]["a_puerta"] += 1
		_st[rival]["paradas"] += 1
		_nota(rival, por, 0.35 if xg > 0.25 else 0.18)
		_nota(lado, jug, 0.1)
		var t: String
		if xg > 0.3:
			t = _al_azar(["¡PARADÓN de {por}! Le saca el gol a {jug}.", "¡Qué atajada de {por}! {jug} ya cantaba el gol.", "¡{por} vuela y evita el gol de {jug}!"])
		else:
			t = _al_azar(["Disparo de {jug} y {por} atrapa sin problemas.", "{jug} prueba suerte; buena parada de {por}.", "Tiro de {jug} a las manos de {por}."])
		var e := _ev("parada", lado, d, _f(t, d))
		e["importante"] = xg > 0.3
		if rng.randf() < 0.25:
			_corner(lado, xg_medio, true)
	else:
		var t2: String
		match calidad:
			"clara":
				t2 = _al_azar(["¡Increíble lo que se perdió {jug}! Solo ante {por} la mandó fuera.", "¡Qué ocasión! {jug} falla el mano a mano."])
			"lejos":
				t2 = _al_azar(["{jug} lo intenta desde lejos, pero se va desviado.", "Disparo lejano de {jug} que se marcha por encima."])
			"cabeza":
				t2 = _al_azar(["Cabezazo de {jug} que se va rozando el palo.", "{jug} remata de cabeza, pero sin dirección."])
			_:
				t2 = _al_azar(["Remate de {jug} que se va desviado.", "{jug} dispara y el balón sale por encima del travesaño.", "Tiro cruzado de {jug}... ¡fuera por poco!"])
		var e2 := _ev("fuera", lado, d, _f(t2, d))
		e2["importante"] = calidad == "clara"
		if calidad == "clara":
			_nota(lado, jug, -0.2)

func _gol(lado: int, jug: Dictionary, por: Dictionary, calidad: String, de_penal: bool):
	var rival := 1 - lado
	_st[lado]["goles"] += 1
	_st[lado]["a_puerta"] += 1
	var asis: Dictionary = {}
	if not de_penal and rng.randf() < 0.72:
		asis = _elegir_jugador(lado, PESO_ASIST, jug)
	_goles_jug[lado][jug["idx"]] = int(_goles_jug[lado].get(jug["idx"], 0)) + 1
	_nota(lado, jug, 1.1 if int(_goles_jug[lado][jug["idx"]]) == 1 else 0.8)
	_nota(rival, por, -0.35)
	for d in _en_campo(rival):
		if d["rol"] in ["DFC", "LI", "LD"]:
			_nota(rival, d, -0.12)
	if not asis.is_empty():
		_asist_jug[lado][asis["idx"]] = int(_asist_jug[lado].get(asis["idx"], 0)) + 1
		_nota(lado, asis, 0.7)
	var datos := {"jug": jug["nombre"], "por": por["nombre"], "eq": _eq[lado]["nombre"],
			"asis": asis.get("nombre", ""), "n": _st[lado]["goles"]}
	var t: String
	if de_penal:
		t = _al_azar(["¡GOL de penal! {jug} engaña a {por} y no falla.", "¡GOOOL! {jug} cambia el penal por gol con mucha calma."])
	else:
		match calidad:
			"lejos":
				t = _al_azar(["¡GOLAZO de {jug} desde fuera del área! Imparable para {por}.", "¡Qué misil de {jug}! La clava en la escuadra desde lejos."])
			"cabeza":
				t = _al_azar(["¡GOL de cabeza de {jug}! Se eleva más que nadie.", "¡GOOOL! Cabezazo perfecto de {jug} tras el centro."])
			"clara":
				t = _al_azar(["¡GOL! {jug} define con frialdad el mano a mano ante {por}.", "¡GOOOL de {jug}! Se queda solo y no perdona."])
			_:
				t = _al_azar(["¡GOOOL de {jug}! Definición perfecta para {eq}.", "¡GOL! {jug} no perdona y la manda a guardar.", "¡GOL de {eq}! {jug} aparece en el área y marca."])
		if not asis.is_empty():
			t += " Asistencia de {asis}."
	_ev("gol", lado, {"jugador": jug, "asistente": asis, "penal": de_penal, "importante": true}, _f(t, datos))

func _corner(lado: int, xg_medio: float, tras_parada := false):
	_st[lado]["corners"] += 1
	if not tras_parada and rng.randf() < 0.35:
		_ev("corner", lado, {}, _al_azar(["Córner para %s.", "Saque de esquina a favor de %s.", "%s gana un córner."]) % _eq[lado]["nombre"])
	if rng.randf() < 0.16:
		var cabeceador := _elegir_jugador(lado, {"DFC": 2.2, "DC": 2.0, "MCD": 1.0, "MC": 0.8, "MCO": 0.5, "LI": 0.5, "LD": 0.5, "EI": 0.6, "ED": 0.6})
		_tiro(lado, xg_medio, "cabeza", cabeceador)

func _falta(lado: int):
	var rival := 1 - lado
	_st[lado]["faltas"] += 1
	var jug := _elegir_jugador(lado, PESO_FALTA, {}, true)
	var amonestado: bool = _amarillas[lado].has(jug["idx"])
	var r := rng.randf()
	if r < 0.003:
		_roja(lado, jug, false)
	elif r < (0.07 if amonestado else 0.16):
		_amarilla(lado, jug)
	elif rng.randf() < 0.08:
		var victima := _elegir_jugador(rival, PESO_TIRO)
		_ev("falta", lado, {"jugador": jug}, _f(_al_azar([
			"Falta de {jug} sobre {vic}.", "{jug} corta el avance de {vic} con falta.",
		]), {"jug": jug["nombre"], "vic": victima["nombre"]}))

func _amarilla(lado: int, jug: Dictionary):
	var idx: int = jug["idx"]
	if _amarillas[lado].has(idx):
		_roja(lado, jug, true)
		return
	_amarillas[lado][idx] = true
	_st[lado]["amarillas"] += 1
	_nota(lado, jug, -0.4)
	_ev("amarilla", lado, {"jugador": jug, "importante": true}, _f(_al_azar([
		"Tarjeta amarilla para {jug} por una entrada dura.",
		"Amarilla a {jug} ({eq}) por cortar el contragolpe.",
		"{jug} ve la amarilla por protestar al árbitro.",
		"El árbitro amonesta a {jug} por una falta táctica.",
	]), {"jug": jug["nombre"], "eq": _eq[lado]["nombre"]}))

func _roja(lado: int, jug: Dictionary, doble: bool):
	var idx: int = jug["idx"]
	if _expulsados[lado].has(idx):
		return
	_expulsados[lado][idx] = true
	_st[lado]["rojas"] += 1
	if doble:
		_st[lado]["amarillas"] += 1
	_nota(lado, jug, -1.5)
	var quedan := 11 - _n_expulsados(lado)
	var cifra: String = ["", "uno", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve", "diez"][clampi(quedan, 0, 10)]
	var t: String
	if doble:
		t = "¡Segunda amarilla para {jug}! Expulsado: {eq} se queda con {n}."
	else:
		t = _al_azar(["¡ROJA DIRECTA para {jug}! Entrada temeraria y {eq} se queda con {n}.", "¡Expulsión! {jug} ve la roja directa; {eq} jugará con {n}."])
	_ev("doble_amarilla" if doble else "roja", lado, {"jugador": jug, "importante": true},
			_f(t, {"jug": jug["nombre"], "eq": _eq[lado]["nombre"], "n": cifra}))

func _penal(lado: int):
	var rival := 1 - lado
	var infractor := _elegir_jugador(rival, {"DFC": 2.0, "LI": 1.2, "LD": 1.2, "MCD": 1.0, "POR": 0.4})
	var lanzador := _elegir_jugador(lado, {"DC": 3.0, "MCO": 2.0, "EI": 1.2, "ED": 1.2, "MC": 0.6})
	var por := _portero(rival)
	_st[rival]["faltas"] += 1
	_ev("penal", lado, {"jugador": lanzador, "importante": true}, "¡PENAL para %s! Falta de %s dentro del área." % [_eq[lado]["nombre"], infractor["nombre"]])
	if rng.randf() < 0.4:
		_amarilla(rival, infractor)
	_st[lado]["tiros"] += 1
	if rng.randf() < 0.77 and int(_st[lado]["goles"]) < MAX_GOLES:
		_gol(lado, lanzador, por, "penal", true)
	elif rng.randf() < 0.6:
		_st[lado]["a_puerta"] += 1
		_st[rival]["paradas"] += 1
		_nota(rival, por, 0.8)
		_nota(lado, lanzador, -0.6)
		_ev("penal_fallado", lado, {"jugador": lanzador, "importante": true},
				"¡LO PARA %s! Adivina el palo y le detiene el penal a %s." % [por["nombre"].to_upper(), lanzador["nombre"]])
	else:
		_nota(lado, lanzador, -0.7)
		_ev("penal_fallado", lado, {"jugador": lanzador, "importante": true},
				"¡%s manda el penal fuera! Increíble." % lanzador["nombre"])

func _fuera_de_juego(lado: int):
	_st[lado]["fueras_juego"] += 1
	if rng.randf() < 0.3:
		var jug := _elegir_jugador(lado, {"DC": 3.0, "EI": 1.5, "ED": 1.5, "MCO": 0.6})
		_ev("fuera_juego", lado, {"jugador": jug}, "Fuera de juego de %s." % jug["nombre"])

func _relleno(dueno: int):
	var jug := _elegir_jugador(dueno, PESO_ASIST)
	var t := _al_azar([
		"{eq} mueve el balón con paciencia buscando el hueco.",
		"Presión alta de {eq}, que no deja salir al rival.",
		"{jug} conduce por la banda y busca el desmarque.",
		"Buena combinación de {eq} en el medio campo.",
		"{jug} pide el balón y organiza el ataque de {eq}.",
	])
	_ev("info", dueno, {}, _f(t, {"eq": _eq[dueno]["nombre"], "jug": jug["nombre"]}))

func _calcular_mvp() -> Dictionary:
	var g := [int(_st[0]["goles"]), int(_st[1]["goles"])]
	var mejor: Dictionary = {}
	var mejor_nota := -99.0
	for lado in 2:
		var rival := 1 - lado
		for j in _eq[lado]["plantilla"]:
			var n := float(_notas[lado].get(j["idx"], 6.0))
			if g[rival] == 0 and j["rol"] in ["POR", "DFC", "LI", "LD"]:
				n += 0.9 if j["rol"] == "POR" else 0.45
			if g[lado] > g[rival]:
				n += 0.3
			elif g[lado] < g[rival]:
				n -= 0.2
			n = clampf(n, 3.0, 10.0)
			_notas[lado][j["idx"]] = n
			if n > mejor_nota:
				mejor_nota = n
				mejor = {"jugador": j, "lado": lado, "nota": snappedf(n, 0.1)}
	return mejor

func notas() -> Array:
	return _notas
