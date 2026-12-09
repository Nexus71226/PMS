class_name Liga
extends RefCounted

const EQUIPOS_POR_LIGA := 10
const PLAZAS_CAMBIO := 2

static var _cache_eq := {}

static func nombre(division: int) -> String:
	return "LIGA %d" % division

static func ids_clubes() -> Array:
	var ids: Array = []
	for e in Equipos.LISTA:
		ids.append(str(e["id"]))
	return ids

static func num_divisiones() -> int:
	return maxi(1, ids_clubes().size() / EQUIPOS_POR_LIGA)

static func tamanos() -> Array:
	return tamanos_para(ids_clubes().size())

static func tamanos_para(total: int) -> Array:
	var n := maxi(1, total / EQUIPOS_POR_LIGA)
	var t: Array = []
	for i in n:
		t.append(total / n if total < EQUIPOS_POR_LIGA else EQUIPOS_POR_LIGA)
	var resto := total - n * int(t[0])
	var div := n
	while resto > 0:
		t[div - 1] = int(t[div - 1]) + 1
		resto -= 1
		div -= 1
		if div < 1:
			div = n
	return t

static func divisiones_iniciales() -> Dictionary:
	var ids := ids_clubes()
	ids.sort_custom(func(a, b):
		var ma := Equipos.media(a)
		var mb := Equipos.media(b)
		return ma < mb if ma != mb else a < b)
	var t := tamanos()
	var d := {}
	var i := 0
	for div in range(t.size(), 0, -1):
		for k in int(t[div - 1]):
			d[ids[i]] = div
			i += 1
	return d

static func estructura_valida(d: Dictionary) -> bool:
	var base := divisiones_iniciales()
	if d.size() != base.size():
		return false
	var conteo := {}
	for id in d:
		if not base.has(id):
			return false
		var div := int(d[id])
		conteo[div] = int(conteo.get(div, 0)) + 1
	var t := tamanos()
	if conteo.size() != t.size():
		return false
	for div in conteo:
		if div < 1 or div > t.size() or int(conteo[div]) != int(t[div - 1]):
			return false
	return true

static func asegurar_divisiones(d: Dictionary) -> Dictionary:
	if not estructura_valida(d):
		return divisiones_iniciales()
	for id in d.keys():
		d[id] = int(d[id])
	return d

static func clubes_de(divisiones: Dictionary, division: int) -> Array:
	var r: Array = []
	for id in divisiones:
		if int(divisiones[id]) == division:
			r.append(id)
	r.sort()
	return r

static func calendario(ids: Array) -> Array:
	ids = ids.duplicate()
	ids.shuffle()
	if ids.size() % 2 == 1:
		ids.append("")
	var n := ids.size()
	var ida: Array = []
	var rot := ids.duplicate()
	for r in n - 1:
		var ronda: Array = []
		for k in n / 2:
			var a: String = rot[k]
			var b: String = rot[n - 1 - k]
			if a != "" and b != "":
				ronda.append([a, b] if r % 2 == 0 else [b, a])
		ida.append(ronda)
		rot.insert(1, rot.pop_back())
	var vuelta: Array = []
	for ronda in ida:
		var v: Array = []
		for m in ronda:
			v.append([m[1], m[0]])
		vuelta.append(v)
	return ida + vuelta

static func tabla_vacia(ids: Array) -> Dictionary:
	var t := {}
	for id in ids:
		t[id] = [0, 0, 0, 0, 0, 0, 0]
	return t

static func sumar(tabla: Dictionary, local: String, visit: String, gl: int, gv: int):
	for lado in 2:
		var id := local if lado == 0 else visit
		var a := gl if lado == 0 else gv
		var b := gv if lado == 0 else gl
		var v: Array = tabla[id]
		v[0] += 1
		if a > b:
			v[1] += 1
			v[6] += 3
		elif a == b:
			v[2] += 1
			v[6] += 1
		else:
			v[3] += 1
		v[4] += a
		v[5] += b
		tabla[id] = v

static func clasificacion(tabla: Dictionary) -> Array:
	var filas: Array = []
	for id in tabla:
		filas.append([id] + (tabla[id] as Array))
	filas.sort_custom(func(a, b):
		if a[7] != b[7]:
			return a[7] > b[7]
		if (a[5] - a[6]) != (b[5] - b[6]):
			return (a[5] - a[6]) > (b[5] - b[6])
		if a[5] != b[5]:
			return a[5] > b[5]
		return str(a[0]) < str(b[0]))
	return filas

static func posicion(tabla: Dictionary, id: String) -> int:
	var c := clasificacion(tabla)
	for i in c.size():
		if c[i][0] == id:
			return i + 1
	return 0

static func partido_de(liga: Array, jornada: int, propio: String) -> Dictionary:
	if jornada < 0 or jornada >= liga.size():
		return {}
	for m in liga[jornada]:
		if m[0] == propio:
			return {"rival": m[1], "local": true, "jornada": jornada}
		if m[1] == propio:
			return {"rival": m[0], "local": false, "jornada": jornada}
	return {}

static func poisson(r: RandomNumberGenerator, lam: float) -> int:
	var l := exp(-lam)
	var k := 0
	var p := r.randf()
	while p > l:
		p *= r.randf()
		k += 1
	return mini(k, SimuladorPartido.MAX_GOLES)

static func equipo(id: String) -> Dictionary:
	if not _cache_eq.has(id):
		_cache_eq[id] = SimuladorPartido.crear_equipo(id)
	return _cache_eq[id]

static func resultado_rapido(r: RandomNumberGenerator, local: String, visit: String) -> Vector2i:
	var xg := SimuladorPartido.goles_esperados(equipo(local), equipo(visit))
	return Vector2i(poisson(r, xg.x), poisson(r, xg.y))

static func jugar_ronda(tabla: Dictionary, ronda: Array, propio: String, goles_propios: Array) -> Array:
	var r := RandomNumberGenerator.new()
	r.randomize()
	var res: Array = []
	for m in ronda:
		var g: Vector2i
		if m[0] == propio or m[1] == propio:
			g = Vector2i(int(goles_propios[0]), int(goles_propios[1]))
		else:
			g = resultado_rapido(r, m[0], m[1])
		sumar(tabla, m[0], m[1], g.x, g.y)
		res.append([m[0], m[1], g.x, g.y])
	return res

static func simular_temporada(ids: Array) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.randomize()
	var tabla := tabla_vacia(ids)
	for ronda in calendario(ids):
		for m in ronda:
			var g := resultado_rapido(r, m[0], m[1])
			sumar(tabla, m[0], m[1], g.x, g.y)
	return tabla

static func zona(division: int, puesto: int, total: int) -> String:
	if division > 1 and puesto <= PLAZAS_CAMBIO:
		return "ascenso"
	if division == 1 and puesto == 1:
		return "campeon"
	if division < num_divisiones() and puesto > total - PLAZAS_CAMBIO:
		return "descenso"
	return ""

static func cerrar_temporada(divisiones: Dictionary, division_propia: int, tabla_propia: Dictionary) -> Dictionary:
	var finales := {}
	for div in range(1, num_divisiones() + 1):
		var t := tabla_propia if div == division_propia else simular_temporada(clubes_de(divisiones, div))
		finales[div] = clasificacion(t)
	var nuevas := divisiones.duplicate()
	var movimientos := {}
	for div in finales:
		var c: Array = finales[div]
		for i in c.size():
			var z := zona(div, i + 1, c.size())
			var id := str(c[i][0])
			if z == "ascenso":
				nuevas[id] = div - 1
				movimientos[id] = "asciende"
			elif z == "descenso":
				nuevas[id] = div + 1
				movimientos[id] = "desciende"
	return {"divisiones": nuevas, "movimientos": movimientos, "campeones": finales}

static func rango_media(divisiones: Dictionary, id: String) -> int:
	var ids := clubes_de(divisiones, int(divisiones.get(id, num_divisiones())))
	ids.sort_custom(func(a, b): return Equipos.media(a) > Equipos.media(b))
	return ids.find(id) + 1
