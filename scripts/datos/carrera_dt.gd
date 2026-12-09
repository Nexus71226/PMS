class_name CarreraDT
extends RefCounted

const ARCHIVO := "user://carrera_dt.json"
const ENTRENOS := {
	"ataque": {"nombre": "ATAQUE", "desc": "Finalización y llegada al área", "ataque": 3.0, "medio": 0.0, "defensa": 0.0},
	"defensa": {"nombre": "DEFENSA", "desc": "Presión, repliegue y balón parado", "ataque": 0.0, "medio": 0.0, "defensa": 3.0},
	"fisico": {"nombre": "FÍSICO", "desc": "Intensidad durante los 90 minutos", "ataque": 1.0, "medio": 1.5, "defensa": 1.0},
	"tactica": {"nombre": "TÁCTICA", "desc": "Dominio del centro del campo", "ataque": 0.5, "medio": 3.0, "defensa": 0.5},
}
const MAX_FICHAJES := 5

static var datos := {}
static var _cargada := false

static func cargar():
	if _cargada:
		return
	_cargada = true
	if FileAccess.file_exists(ARCHIVO):
		var leido = JSON.parse_string(FileAccess.get_file_as_string(ARCHIVO))
		if leido is Dictionary and str(leido.get("equipo", "")) != "":
			datos = leido

static func guardar():
	var f := FileAccess.open(ARCHIVO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(datos))

static func hay_partida() -> bool:
	cargar()
	if str(datos.get("equipo", "")) != "" and not datos.has("divisiones"):
		_nueva_temporada()
		noticia("Nueva estructura de ligas: %s juega en la %s." % [Equipos.nombre(str(datos["equipo"])), liga_nombre()], "liga")
		guardar()
	elif str(datos.get("equipo", "")) != "" and not Liga.estructura_valida(datos.get("divisiones", {})):
		_nueva_temporada()
		noticia("Las ligas se reorganizan: %d divisiones ordenadas por media. %s juega en la %s." % [Liga.num_divisiones(), Equipos.nombre(str(datos["equipo"])), liga_nombre()], "liga")
		guardar()
	return str(datos.get("equipo", "")) != ""

static func division(equipo := "") -> int:
	var id := equipo if equipo != "" else str(datos.get("equipo", ""))
	var divs: Dictionary = datos.get("divisiones", {})
	if divs.is_empty():
		divs = Liga.divisiones_iniciales()
	return int(divs.get(id, Liga.num_divisiones()))

static func liga_nombre() -> String:
	return Liga.nombre(division())

static func _divs() -> Dictionary:
	var divs: Dictionary = datos.get("divisiones", {})
	return divs if not divs.is_empty() else Liga.divisiones_iniciales()

static func borrar():
	datos = {}
	guardar()

static func nueva(nombre: String, edad: int, equipo: String):
	var media := Equipos.media(equipo)
	datos = {
		"nombre": nombre, "edad": edad, "equipo": equipo, "temporada": 1,
		"presupuesto": snappedf(maxf(4.0, (media - 70) * 2.2), 0.1),
		"confianza": 60, "fichajes": [], "entreno": "", "noticias": [], "historial": [],
	}
	_nueva_temporada()
	noticia("%s presenta a %s como nuevo director técnico." % [Equipos.nombre(equipo), nombre], "fichaje")
	noticia("La directiva pide %s esta temporada." % objetivo().to_lower(), "info")
	guardar()

static func _nueva_temporada():
	datos["divisiones"] = Liga.asegurar_divisiones(datos.get("divisiones", {}))
	var ids := Liga.clubes_de(datos["divisiones"], division())
	datos["liga"] = Liga.calendario(ids)
	datos["tabla"] = Liga.tabla_vacia(ids)
	datos["jornada"] = 0
	datos["forma"] = []
	datos["resultados_liga"] = []
	datos["ultimo"] = {}
	datos["entreno"] = ""

static func noticia(texto: String, tipo := "info"):
	var lista: Array = datos.get("noticias", [])
	lista.push_front({"t": texto, "tipo": tipo, "jor": int(datos.get("jornada", 0))})
	if lista.size() > 20:
		lista.resize(20)
	datos["noticias"] = lista

static func jornadas_totales() -> int:
	return (datos.get("liga", []) as Array).size()

static func temporada_terminada() -> bool:
	return int(datos.get("jornada", 0)) >= jornadas_totales()

static func despedido() -> bool:
	return int(datos.get("confianza", 50)) <= 0

static func partido_actual() -> Dictionary:
	return Liga.partido_de(datos.get("liga", []), int(datos.get("jornada", 0)), str(datos["equipo"]))

static func posicion() -> int:
	return Liga.posicion(datos.get("tabla", {}), str(datos["equipo"]))

static func objetivo_puesto(equipo := "") -> int:
	var id := equipo if equipo != "" else str(datos["equipo"])
	var divs := _divs()
	var div := int(divs.get(id, Liga.num_divisiones()))
	var n := Liga.clubes_de(divs, div).size()
	var rango := Liga.rango_media(divs, id)
	if rango <= 2:
		return 1 if div == 1 else Liga.PLAZAS_CAMBIO
	if rango <= n / 2:
		return n / 2
	return n - Liga.PLAZAS_CAMBIO if div < Liga.num_divisiones() else n - 1

static func objetivo(equipo := "") -> String:
	var id := equipo if equipo != "" else str(datos["equipo"])
	var div := int(_divs().get(id, Liga.num_divisiones()))
	var p := objetivo_puesto(id)
	if p == 1:
		return "Ganar la liga"
	if p == Liga.PLAZAS_CAMBIO:
		return "Ascender a la " + Liga.nombre(div - 1)
	if p <= 5:
		return "Terminar entre los %d primeros" % p
	if div < Liga.num_divisiones():
		return "Evitar el descenso"
	var n := Liga.clubes_de(_divs(), div).size()
	return "No quedar último" if p >= n - 1 else "Terminar entre los %d primeros" % p

static func equipo_propio() -> Dictionary:
	var eq := SimuladorPartido.crear_equipo(str(datos["equipo"]))
	var plantilla: Array = eq["plantilla"]
	for archivo in datos.get("fichajes", []):
		var info := Partida.parsear(str(archivo))
		var rol := str(SimuladorPartido.ROL_DE_POS.get(str(info["pos"]), "MC"))
		var peor := -1
		for i in plantilla.size():
			var p: Dictionary = plantilla[i]
			if rol in SimuladorPartido.PUESTOS[i]["acepta"] and int(p["val"]) < int(info["val"]):
				if peor == -1 or int(p["val"]) < int(plantilla[peor]["val"]):
					peor = i
		if peor != -1:
			plantilla[peor] = SimuladorPartido._jugador({"archivo": archivo, "nombre": info["nombre"], "val": int(info["val"]), "rol_natural": rol}, peor)
	var f := SimuladorPartido._fuerza(plantilla, int(eq["media"]))
	var e: Dictionary = ENTRENOS.get(str(datos.get("entreno", "")), {})
	for k in ["ataque", "medio", "defensa"]:
		f[k] = float(f[k]) + float(e.get(k, 0.0))
	eq["fuerza"] = f
	eq["plantilla"] = plantilla
	return eq

static func entrenar(id: String):
	datos["entreno"] = id
	Misiones.registrar("entreno")
	noticia("Semana de entrenamiento centrada en %s." % str(ENTRENOS[id]["nombre"]).to_lower(), "info")
	guardar()

static func objetivos_fichaje() -> Array:
	var eq := equipo_propio()
	var media := int(eq["media"])
	var tengo := {}
	for p in eq["plantilla"]:
		tengo[str(p["archivo"])] = true
	var r := RandomNumberGenerator.new()
	r.seed = hash("%s_%d_%d" % [datos["equipo"], int(datos["temporada"]), int(datos["jornada"]) / 4])
	var lista: Array = []
	var usados := {}
	for franja in [[media - 7, media - 2, 2], [media - 1, media + 3, 2], [media + 4, media + 9, 1]]:
		var cand: Array = []
		for c in Partida.todas():
			if tengo.has(str(c["archivo"])) or usados.has(c["archivo"]) or (datos.get("fichajes", []) as Array).has(c["archivo"]):
				continue
			var v := int(c["val"])
			if v >= int(franja[0]) and v <= int(franja[1]):
				cand.append(c)
		for k in mini(int(franja[2]), cand.size()):
			var i := r.randi() % cand.size()
			var c: Dictionary = cand[i]
			cand.remove_at(i)
			usados[c["archivo"]] = true
			lista.append({"archivo": c["archivo"], "nombre": c["nombre"], "val": int(c["val"]), "pos": c["pos"], "precio": precio(int(c["val"]))})
	lista.sort_custom(func(a, b): return int(a["val"]) > int(b["val"]))
	return lista

static func precio(val: int) -> float:
	return snappedf(pow(maxf(val - 70, 1), 1.55) * 0.45, 0.1)

static func fichar(c: Dictionary) -> String:
	var lista: Array = datos.get("fichajes", [])
	if lista.size() >= MAX_FICHAJES:
		return "Ya tienes el máximo de %d fichajes" % MAX_FICHAJES
	if float(datos["presupuesto"]) < float(c["precio"]):
		return "No tienes presupuesto suficiente"
	datos["presupuesto"] = snappedf(float(datos["presupuesto"]) - float(c["precio"]), 0.1)
	lista.append(c["archivo"])
	datos["fichajes"] = lista
	noticia("¡BOMBAZO! %s ficha a %s por %s M€." % [Equipos.nombre(str(datos["equipo"])), c["nombre"], ("%.1f" % float(c["precio"])).replace(".", ",")], "fichaje")
	guardar()
	Misiones.registrar("fichaje_dt")
	return ""

static func descansa() -> bool:
	return not temporada_terminada() and partido_actual().is_empty()

static func jugar_jornada() -> Dictionary:
	if temporada_terminada() or despedido():
		return {}
	var j := int(datos["jornada"])
	var p := partido_actual()
	if p.is_empty():
		var ronda_d := Liga.jugar_ronda(datos["tabla"], datos["liga"][j], "", [0, 0])
		var rl_d: Array = datos.get("resultados_liga", [])
		rl_d.append(ronda_d)
		datos["resultados_liga"] = rl_d
		datos["jornada"] = j + 1
		datos["entreno"] = ""
		noticia("Jornada %d de descanso: %s no juega esta semana." % [j + 1, Equipos.nombre(str(datos["equipo"]))], "info")
		if temporada_terminada():
			_cerrar_temporada()
		guardar()
		return {"descanso": true, "jornada": j + 1}
	var propio := str(datos["equipo"])
	var rival := str(p["rival"])
	var mio := equipo_propio()
	var excl := {}
	for jj in mio["plantilla"]:
		if str(jj["archivo"]) != "":
			excl[jj["archivo"]] = true
	var otro := SimuladorPartido.crear_equipo(rival, excl)
	var local: bool = p["local"]
	var sim := SimuladorPartido.new(mio if local else otro, otro if local else mio)
	var res := sim.simular()
	var lado := 0 if local else 1
	var g: Array = res["goles"]
	var gf := int(g[lado])
	var gc := int(g[1 - lado])
	var ronda := Liga.jugar_ronda(datos["tabla"], datos["liga"][j], propio, g)
	var rl: Array = datos.get("resultados_liga", [])
	rl.append(ronda)
	datos["resultados_liga"] = rl
	var letra := "V" if gf > gc else ("E" if gf == gc else "D")
	var forma: Array = datos.get("forma", [])
	forma.append(letra)
	datos["forma"] = forma.slice(maxi(0, forma.size() - 5))
	var ingreso := 1.6 if letra == "V" else (0.6 if letra == "E" else 0.2)
	datos["presupuesto"] = snappedf(float(datos["presupuesto"]) + ingreso, 0.1)
	var antes := int(datos["confianza"])
	var dif_media := Equipos.media(propio) - Equipos.media(rival)
	var delta := (6 if letra == "V" else (1 if letra == "E" else -7)) - clampi(roundi(dif_media / 3.0), -3, 3) * (1 if letra != "V" else 0)
	datos["confianza"] = clampi(antes + delta, 0, 100)
	var eventos: Array = []
	for e in res["eventos"]:
		if str(e["tipo"]) in ["gol", "roja", "doble_amarilla", "penal_fallado"]:
			eventos.append({"min": str(e.get("minuto_texto", "")), "tipo": str(e["tipo"]), "texto": str(e["texto"]), "mio": int(e["lado"]) == lado})
	var resumen := {
		"jornada": j + 1, "rival": rival, "local": local, "gf": gf, "gc": gc, "letra": letra,
		"marcador": [int(g[0]), int(g[1])], "eventos": eventos,
		"posesion": int(res["stats"][lado]["posesion"]),
		"tiros": [int(res["stats"][lado]["tiros"]), int(res["stats"][1 - lado]["tiros"])],
		"confianza": [antes, int(datos["confianza"])], "ingreso": ingreso, "entreno": str(datos.get("entreno", "")),
	}
	datos["ultimo"] = resumen
	datos["jornada"] = j + 1
	datos["entreno"] = ""
	_noticias(resumen)
	if despedido():
		noticia("La directiva destituye a %s tras una racha de malos resultados." % str(datos["nombre"]), "mala")
	elif temporada_terminada():
		_cerrar_temporada()
	guardar()
	Misiones.registrar("jornada")
	if letra == "V":
		Misiones.registrar("victoria_dt")
	return resumen

static func _noticias(r: Dictionary):
	var propio := Equipos.nombre(str(datos["equipo"]))
	var rival := Equipos.nombre(str(r["rival"]))
	var marc := "%d-%d" % [r["gf"], r["gc"]]
	if r["letra"] == "V" and int(r["gf"]) - int(r["gc"]) >= 3:
		noticia("¡Exhibición! %s golea %s a %s." % [propio, marc, rival], "estrella")
	elif r["letra"] == "V":
		noticia("%s gana %s a %s. La afición celebra." % [propio, marc, rival], "gol")
	elif r["letra"] == "E":
		noticia("Reparto de puntos: %s %s ante %s." % [propio, marc, rival], "info")
	else:
		noticia("Derrota de %s (%s) ante %s. Hay críticas al DT." % [propio, marc, rival], "mala")
	var pos := posicion()
	if pos == 1:
		noticia("%s es líder de la %s." % [propio, liga_nombre()], "liga")
	if int(datos["confianza"]) <= 20 and not despedido():
		noticia("El banquillo de %s, en el aire: la directiva pierde la paciencia." % propio, "mala")

static func _cerrar_temporada():
	var propio := str(datos["equipo"])
	var pos := posicion()
	var div := division()
	var campeon := str(Liga.clasificacion(datos["tabla"])[0][0])
	var cumplido := pos <= objetivo_puesto()
	var hist: Array = datos.get("historial", [])
	hist.append({"temporada": int(datos["temporada"]), "equipo": propio, "division": div, "posicion": pos, "campeon": campeon, "objetivo": cumplido})
	datos["historial"] = hist
	var premio := snappedf(maxf(2.0, (12.0 - pos) * (5 - div) * 0.8), 0.1)
	datos["presupuesto"] = snappedf(float(datos["presupuesto"]) + premio, 0.1)
	datos["confianza"] = clampi(int(datos["confianza"]) + (20 if cumplido else -25), 0, 100)
	if campeon == propio:
		Misiones.registrar("campeon")
		noticia("¡¡CAMPEONES!! %s gana la %s con %s en el banquillo." % [Equipos.nombre(propio), Liga.nombre(div), datos["nombre"]], "estrella")
	else:
		noticia("Fin de temporada: %s termina %dº. Objetivo %s." % [Equipos.nombre(propio), pos, "cumplido" if cumplido else "no cumplido"], "liga")
	var cierre := Liga.cerrar_temporada(datos["divisiones"], div, datos["tabla"])
	datos["divisiones"] = cierre["divisiones"]
	var mov := str(cierre["movimientos"].get(propio, ""))
	if mov == "asciende":
		noticia("¡ASCENSO! %s jugará en la %s la próxima temporada." % [Equipos.nombre(propio), Liga.nombre(div - 1)], "estrella")
	elif mov == "desciende":
		noticia("Descenso: %s bajará a la %s." % [Equipos.nombre(propio), Liga.nombre(div + 1)], "mala")

static func siguiente_temporada():
	datos["temporada"] = int(datos.get("temporada", 1)) + 1
	_nueva_temporada()
	noticia("Arranca la temporada %d. Objetivo: %s." % [int(datos["temporada"]), objetivo().to_lower()], "liga")
	guardar()
