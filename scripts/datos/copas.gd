class_name Copas
extends RefCounted

const ARCHIVO := "user://copas.json"
const BANDERAS := "res://recursos/tienda/banderas/"
const PREFIJO_SELECCION := "sel_"
const TAM := 8
const RONDAS := ["CUARTOS DE FINAL", "SEMIFINALES", "FINAL"]
const DIFICULTADES := [["FÁCIL", -4.0], ["NORMAL", 0.0], ["DIFÍCIL", 4.0], ["LEYENDA", 8.0]]

const SELECCIONES := {
	"ar": ["Argentina", 88, "#75AADB", "#FFFFFF"], "br": ["Brasil", 87, "#F7D417", "#1A8A3A"],
	"uy": ["Uruguay", 82, "#5EB6E4", "#FFFFFF"], "co": ["Colombia", 81, "#FCD116", "#003893"],
	"mx": ["México", 79, "#0B6E3C", "#FFFFFF"], "us": ["Estados Unidos", 79, "#FFFFFF", "#0A3161"],
	"ec": ["Ecuador", 77, "#FFDD00", "#034EA2"], "cl": ["Chile", 76, "#D52B1E", "#0039A6"],
	"ca": ["Canadá", 76, "#D52B1E", "#FFFFFF"], "py": ["Paraguay", 75, "#D52B1E", "#FFFFFF"],
	"pe": ["Perú", 74, "#FFFFFF", "#D91023"], "ve": ["Venezuela", 72, "#7A1E2C", "#FFCC00"],
	"fr": ["Francia", 88, "#0A2A6B", "#FFFFFF"], "es": ["España", 88, "#C60B1E", "#FFC400"],
	"gb-eng": ["Inglaterra", 87, "#FFFFFF", "#CF142B"], "de": ["Alemania", 86, "#FFFFFF", "#151515"],
	"pt": ["Portugal", 86, "#B7152B", "#046A38"], "it": ["Italia", 85, "#1A57A8", "#FFFFFF"],
	"nl": ["Países Bajos", 84, "#F36C21", "#151515"], "be": ["Bélgica", 83, "#D80027", "#151515"],
	"hr": ["Croacia", 82, "#FFFFFF", "#D2262A"], "dk": ["Dinamarca", 79, "#C8102E", "#FFFFFF"],
	"ch": ["Suiza", 79, "#D52B1E", "#FFFFFF"], "pl": ["Polonia", 77, "#FFFFFF", "#DC143C"],
	"ma": ["Marruecos", 81, "#C1272D", "#006233"], "sn": ["Senegal", 78, "#FFFFFF", "#00853F"],
	"jp": ["Japón", 79, "#0B1F5C", "#FFFFFF"], "kr": ["Corea del Sur", 78, "#C60C30", "#FFFFFF"],
	"ng": ["Nigeria", 77, "#008751", "#FFFFFF"], "au": ["Australia", 74, "#FFCD00", "#00843D"],
}
const AMERICA := ["ar", "br", "uy", "co", "mx", "us", "ec", "cl", "ca", "py", "pe", "ve"]
const EUROPA := ["fr", "es", "gb-eng", "de", "pt", "it", "nl", "be", "hr", "dk", "ch", "pl"]
const RESTO_MUNDO := ["ma", "sn", "jp", "kr", "ng", "au"]

const TORNEOS := {
	"champions": {"nombre": "CHAMPIONS LEAGUE", "tipo": "clubes", "desc": "Los 8 mejores clubes de Europa",
		"premios": [[["icono", 5]], [["gemas", 20], ["token_rojo", 1]], [["sobre80", 1], ["gemas", 40]]]},
	"mundial": {"nombre": "MUNDIAL", "tipo": "selecciones", "desc": "Las mejores selecciones del planeta",
		"premios": [[["flashback", 5]], [["gemas", 25], ["token_azul", 2]], [["jugador", 1], ["gemas", 50]]]},
	"campodonico": {"nombre": "TORNEO CAMPODÓNICO", "tipo": "clubes", "desc": "La gran copa de clubes de Sudamérica", "preferidos": ["river_plate", "cabj"],
		"premios": [[["icono", 4]], [["gemas", 15], ["token_amarillo", 2]], [["sobre80", 1], ["gemas", 30]]]},
	"america": {"nombre": "AMERICA CUP", "tipo": "selecciones", "desc": "Las selecciones del continente americano",
		"premios": [[["icono", 4]], [["gemas", 15], ["token_azul", 1]], [["sobre80", 1], ["gemas", 30]]]},
	"europa": {"nombre": "EUROPA CUP", "tipo": "selecciones", "desc": "Las selecciones de Europa",
		"premios": [[["icono", 4]], [["gemas", 15], ["token_rojo", 1]], [["sobre80", 1], ["gemas", 30]]]},
	"personalizado": {"nombre": "TORNEO PERSONALIZADO", "tipo": "libre", "desc": "Elige 8 equipos y crea tu propia copa",
		"premios": [[["icono", 2]], [["gemas", 8]], [["gemas", 20], ["token_amarillo", 1]]]},
}

static var actual := "champions"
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
	for k in ["torneos", "titulos", "dificultad"]:
		if not (_d.get(k) is Dictionary):
			_d[k] = {}

static func guardar():
	_cargar()
	var f := FileAccess.open(ARCHIVO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(_d))

static func borrar():
	_d = {}
	_cargado = false
	if FileAccess.file_exists(ARCHIVO):
		DirAccess.remove_absolute(ARCHIVO)

static func info(torneo: String) -> Dictionary:
	return TORNEOS.get(torneo, TORNEOS["champions"])

static func es_seleccion(id: String) -> bool:
	return id.begins_with(PREFIJO_SELECCION)

static func codigo(id: String) -> String:
	return id.trim_prefix(PREFIJO_SELECCION)

static func nombre(id: String) -> String:
	if es_seleccion(id):
		return str(SELECCIONES.get(codigo(id), ["?"])[0])
	return SimuladorPartido.nombre_equipo(id)

static func media(id: String) -> int:
	if es_seleccion(id):
		return int(SELECCIONES.get(codigo(id), ["", 75])[1])
	if id == SimuladorPartido.MI_CLUB:
		return int(SimuladorPartido.crear_equipo(id)["media"])
	return Equipos.media(id)

static func logo(id: String) -> Texture2D:
	if es_seleccion(id):
		var ruta := BANDERAS + codigo(id) + ".png"
		return load(ruta) if ResourceLoader.exists(ruta) else null
	return SimuladorPartido.logo_equipo(id)

static func equipo(id: String, ajuste := 0.0) -> Dictionary:
	var eq: Dictionary
	if es_seleccion(id):
		var s: Array = SELECCIONES[codigo(id)]
		eq = SimuladorPartido.crear_equipo_virtual(id, str(s[0]), int(s[1]), [Color(str(s[2])), Color(str(s[3]))], logo(id))
	else:
		eq = SimuladorPartido.crear_equipo(id)
	if ajuste != 0.0:
		var f: Dictionary = eq["fuerza"]
		for k in ["ataque", "medio", "defensa"]:
			f[k] = float(f[k]) + ajuste
	return eq

static func candidatos(torneo: String) -> Array:
	var t := info(torneo)
	var lista: Array = []
	match torneo:
		"mundial":
			for c in AMERICA + EUROPA + RESTO_MUNDO:
				lista.append(PREFIJO_SELECCION + c)
		"america":
			for c in AMERICA:
				lista.append(PREFIJO_SELECCION + c)
		"europa":
			for c in EUROPA:
				lista.append(PREFIJO_SELECCION + c)
		"campodonico":
			lista = (t.get("preferidos", []) as Array).duplicate()
			var resto: Array = []
			for e in Equipos.LISTA:
				if not lista.has(str(e["id"])):
					resto.append(str(e["id"]))
			resto.sort_custom(func(a, b): return absi(Equipos.media(a) - 79) < absi(Equipos.media(b) - 79))
			lista.append_array(resto.slice(0, 10))
		_:
			for e in Equipos.LISTA:
				lista.append(str(e["id"]))
			lista.sort_custom(func(a, b): return Equipos.media(a) > Equipos.media(b))
			if torneo == "champions":
				lista = lista.slice(0, 12)
	if t["tipo"] != "selecciones" and Partida.cartas_propias().size() >= 11:
		lista.push_front(SimuladorPartido.MI_CLUB)
	return lista

static func estado(torneo: String) -> Dictionary:
	_cargar()
	var e = _d["torneos"].get(torneo, {})
	return e if e is Dictionary else {}

static func activo(torneo: String) -> bool:
	return str(estado(torneo).get("estado", "")) == "jugando"

static func titulos(torneo: String) -> int:
	_cargar()
	return int(_d["titulos"].get(torneo, 0))

static func dificultad(torneo: String) -> int:
	_cargar()
	return int(_d["dificultad"].get(torneo, 1))

static func cambiar_dificultad(torneo: String, nivel: int):
	_cargar()
	_d["dificultad"][torneo] = clampi(nivel, 0, DIFICULTADES.size() - 1)
	guardar()

static func empezar(torneo: String, mio: String, elegidos: Array = [], nombre_torneo := "") -> Dictionary:
	_cargar()
	var r := RandomNumberGenerator.new()
	r.randomize()
	var equipos: Array = []
	if elegidos.size() >= TAM:
		equipos = elegidos.slice(0, TAM)
		if not equipos.has(mio):
			equipos[TAM - 1] = mio
	else:
		var pool: Array = candidatos(torneo).filter(func(x): return x != mio and x != SimuladorPartido.MI_CLUB)
		var puntuados: Array = []
		for id in pool:
			puntuados.append([id, media(id) + r.randf_range(0.0, 9.0)])
		puntuados.sort_custom(func(a, b): return a[1] > b[1])
		var preferidos: Array = info(torneo).get("preferidos", [])
		for id in preferidos:
			if id != mio and equipos.size() < TAM - 1:
				equipos.append(id)
		for p in puntuados:
			if equipos.size() >= TAM - 1:
				break
			if not equipos.has(p[0]):
				equipos.append(p[0])
		equipos.append(mio)
	var orden := equipos.duplicate()
	for i in range(orden.size() - 1, 0, -1):
		var j := r.randi_range(0, i)
		var tmp = orden[i]
		orden[i] = orden[j]
		orden[j] = tmp
	var e := {
		"equipos": orden, "mio": mio, "ronda": 0, "estado": "jugando",
		"ganadores": [], "marcadores": [], "premios": [], "dificultad": dificultad(torneo),
		"nombre": nombre_torneo if nombre_torneo != "" else str(info(torneo)["nombre"]),
	}
	_d["torneos"][torneo] = e
	guardar()
	return e

static func abandonar(torneo: String):
	_cargar()
	_d["torneos"].erase(torneo)
	guardar()

static func participantes(e: Dictionary, ronda: int) -> Array:
	if ronda == 0:
		return e.get("equipos", [])
	var g: Array = e.get("ganadores", [])
	return g[ronda - 1] if ronda - 1 < g.size() else []

static func rival(torneo: String) -> String:
	var e := estado(torneo)
	if str(e.get("estado", "")) != "jugando":
		return ""
	var p := participantes(e, int(e["ronda"]))
	var i := p.find(e["mio"])
	if i < 0:
		return ""
	return str(p[i + 1 if i % 2 == 0 else i - 1])

static func _penaltis(r: RandomNumberGenerator, ma: int, mb: int) -> Array:
	var a := 0
	var b := 0
	var pa := clampf(0.74 + (ma - mb) * 0.006, 0.6, 0.88)
	var pb := clampf(0.74 + (mb - ma) * 0.006, 0.6, 0.88)
	for k in 5:
		if r.randf() < pa:
			a += 1
		if r.randf() < pb:
			b += 1
	while a == b:
		if r.randf() < pa:
			a += 1
		if r.randf() < pb:
			b += 1
	return [a, b]

static func _partido_rapido(r: RandomNumberGenerator, a: String, b: String) -> Dictionary:
	var xg := SimuladorPartido.goles_esperados(equipo(a), equipo(b))
	var ga := mini(Liga.poisson(r, xg.x), SimuladorPartido.MAX_GOLES)
	var gb := mini(Liga.poisson(r, xg.y), SimuladorPartido.MAX_GOLES)
	return _cerrar_partido(r, a, b, ga, gb)

static func _cerrar_partido(r: RandomNumberGenerator, a: String, b: String, ga: int, gb: int) -> Dictionary:
	var pen: Array = []
	var gana_a := ga > gb
	if ga == gb:
		pen = _penaltis(r, media(a), media(b))
		gana_a = int(pen[0]) > int(pen[1])
	var txt := "%d-%d" % [ga, gb] + (" (%d-%d p)" % [pen[0], pen[1]] if not pen.is_empty() else "")
	return {"a": a, "b": b, "ga": ga, "gb": gb, "pen": pen, "ganador": a if gana_a else b, "texto": txt}

static func _completar_ronda(e: Dictionary, r: RandomNumberGenerator, propio: Dictionary) -> Array:
	var ronda := int(e["ronda"])
	var p := participantes(e, ronda)
	var ganadores: Array = []
	var marcas: Array = []
	for k in range(0, p.size(), 2):
		var res: Dictionary
		if not propio.is_empty() and (p[k] == propio["a"] or p[k] == propio["b"]):
			res = propio
		else:
			res = _partido_rapido(r, str(p[k]), str(p[k + 1]))
		ganadores.append(res["ganador"])
		marcas.append([res["ga"], res["gb"]] + (res["pen"] as Array))
	var g: Array = e["ganadores"]
	g.append(ganadores)
	var m: Array = e["marcadores"]
	m.append(marcas)
	e["ronda"] = ronda + 1
	return ganadores

static func simular_mi_partido(torneo: String) -> Dictionary:
	var e := estado(torneo)
	var rv := rival(torneo)
	if rv == "":
		return {}
	var mio := str(e["mio"])
	var ajuste := float(DIFICULTADES[clampi(int(e.get("dificultad", 1)), 0, DIFICULTADES.size() - 1)][1])
	var mi_eq := equipo(mio)
	var su_eq := equipo(rv, ajuste)
	var sim := SimuladorPartido.new(mi_eq, su_eq)
	var res := sim.simular()
	var g: Array = res["goles"]
	var r := RandomNumberGenerator.new()
	r.randomize()
	var p := _cerrar_partido(r, mio, rv, int(g[0]), int(g[1]))
	var minutos_a: Array = []
	var minutos_b: Array = []
	for ev in res["eventos"]:
		if str(ev["tipo"]) == "gol":
			(minutos_a if int(ev["lado"]) == 0 else minutos_b).append(int(str(ev.get("minuto_texto", "45")).replace("'", "").split("+")[0]))
	p["minutos"] = [minutos_a, minutos_b]
	return p

static func registrar_resultado(torneo: String, partido: Dictionary) -> Dictionary:
	var e := estado(torneo)
	if e.is_empty() or partido.is_empty():
		return {}
	var r := RandomNumberGenerator.new()
	r.randomize()
	var ronda := int(e["ronda"])
	var mio := str(e["mio"])
	_completar_ronda(e, r, partido)
	var gano: bool = partido["ganador"] == mio
	var obtenidos: Array = []
	if gano:
		Misiones.registrar("copa_victoria")
		var t := info(torneo)
		for pr in t["premios"][ronda]:
			obtenidos.append(Premios.dar(str(pr[0]), int(pr[1])))
		var lista: Array = e.get("premios", [])
		lista.append(ronda)
		e["premios"] = lista
	if not gano:
		e["estado"] = "eliminado"
		while int(e["ronda"]) < RONDAS.size():
			_completar_ronda(e, r, {})
	elif int(e["ronda"]) >= RONDAS.size():
		e["estado"] = "campeon"
		_d["titulos"][torneo] = titulos(torneo) + 1
		Misiones.registrar("copa_campeon")
	e["campeon"] = str(e["ganadores"][RONDAS.size() - 1][0]) if int(e["ronda"]) >= RONDAS.size() else ""
	_d["torneos"][torneo] = e
	guardar()
	return {"gano": gano, "ronda": ronda, "premios": obtenidos, "estado": e["estado"], "campeon": e.get("campeon", "")}

static func texto_estado(torneo: String) -> String:
	var e := estado(torneo)
	match str(e.get("estado", "")):
		"jugando":
			return RONDAS[int(e["ronda"])]
		"campeon":
			return "¡CAMPEÓN!"
		"eliminado":
			return "ELIMINADO EN %s" % RONDAS[_ronda_eliminado(e)]
	var n := titulos(torneo)
	return "%d TÍTULO%s" % [n, "S" if n != 1 else ""] if n > 0 else "JUGAR"

static func _ronda_eliminado(e: Dictionary) -> int:
	var mio := str(e.get("mio", ""))
	var g: Array = e.get("ganadores", [])
	for k in g.size():
		if not (g[k] as Array).has(mio):
			return k
	return RONDAS.size() - 1
