class_name Partida

const ARCHIVO := "user://partida.json"
const CARPETA_CARTAS := "res://recursos/cartas/"
const EXTENSIONES := ["png", "webp", "jpg", "jpeg"]
const CARTAS_INICIALES := 15
const FICHAS_INICIALES := 200
const FICHAS_INFINITAS := true
const FICHAS_TOPE := 999999
const POSICIONES_PORTERO := ["POR", "GK", "PO"]

const CARPETA_ICONOS := "res://recursos/tienda/jugadores_iconos/"
const CARPETA_FLASHBACK := "res://recursos/tienda/jugadores_flashback/"
const CARPETA_LOGOS_EVENTOS := "res://recursos/tienda/logos_eventos/"

const LOGO_CATEGORIA := {
	"iconos": "iconos",
	"flashback": "flashback",
	"dorado": "dorado",
	"plata": "",
	"bronce": "",
}

const LOGO_EVENTO_CARTA := {}

const CARPETA_HERRAMIENTAS := "res://recursos/tienda/herramientas/"
const HERRAMIENTAS := [
	{"id": "barrida", "nombre": "Barrida", "img": "herramienta_barrida"},
	{"id": "fuerza", "nombre": "Fuerza animal", "img": "herramienta_fuerza_animal"},
	{"id": "velocidad", "nombre": "Velocidad", "img": "herramienta_velocidad"},
	{"id": "tiro", "nombre": "Tiro potente", "img": "herramienta_tiro_potente"},
	{"id": "pase", "nombre": "Pase con efecto", "img": "herramienta_pase_efecto"},
]
const VENTA := {
	"oro": {"formula": 5, "base": 78, "carpeta": "res://recursos/tienda/jugadores_iconos/"},
	"violeta": {"formula": 10, "base": 85, "carpeta": "res://recursos/tienda/jugadores_flashback/"},
}

const PRECIOS := {
	"Ronaldinho_91_ED": 100,
	"R. Carlos_90_LI": 75,
	"Busquets_89_MCD": 67,
	"Kaká_88_MCO": 60,
	"Batistuta_86_DEL": 40,
}
const PRECIOS_POR_MEDIA := {
	80: 25, 81: 30, 82: 35, 83: 40, 84: 45, 85: 50,
	86: 10, 87: 20, 88: 30, 89: 40, 90: 50,
	91: 100,
	92: 150,
}
const FRACCION_VENTA := 0.5

static var fichas := {"oro": FICHAS_INICIALES, "violeta": FICHAS_INICIALES, "monedas": 0}
static var cartas: Array = []
static var temporizadores := {}
static var herramientas := {}
static var copias := {}
static var inventario := {"token_rojo": 0, "token_azul": 0, "token_amarillo": 0, "gemas": 0}
static var cargada := false
static var volver_a_mi_club := false
static var _todas_cache: Array = []
static var _tex_herr := {}
static var _tex_logos := {}
static var _bases_cartas := {}
static var _bases_iconos := {}
static var _bases_flashback := {}
static var _bases_listas := false
const ESCENA_MENU := "res://escenas/menu/menu.tscn"
static var origen := ESCENA_MENU

static func volver_al_origen(_arbol: SceneTree = null):
	var destino := origen
	if destino == "" or not ResourceLoader.exists(destino):
		destino = ESCENA_MENU
	if destino == ESCENA_MENU:
		volver_a_mi_club = true
	origen = ESCENA_MENU
	Transicion.ir(destino)

static func base_de(nombre: String) -> String:
	if nombre.get_extension().to_lower() in EXTENSIONES:
		return nombre.get_basename()
	return nombre

static func parsear(archivo: String) -> Dictionary:
	var val := 0
	var pos := ""
	var nombre_partes: Array = []
	var partes := base_de(archivo).split("_")
	for i in partes.size():
		if partes[i].is_valid_int():
			val = int(partes[i])
			if i + 1 < partes.size():
				pos = partes[i + 1].to_upper()
			break
		nombre_partes.append(partes[i])
	return {"archivo": archivo, "val": val, "pos": pos, "nombre": " ".join(nombre_partes)}

static func todas() -> Array:
	if not _todas_cache.is_empty():
		return _todas_cache
	for archivo in ResourceLoader.list_directory(CARPETA_CARTAS):
		if archivo.get_extension().to_lower() not in EXTENSIONES:
			continue
		_todas_cache.append(parsear(archivo))
	return _todas_cache

static func asegurar_cargada():
	if cargada:
		return
	cargada = true
	if FileAccess.file_exists(ARCHIVO):
		var leido = JSON.parse_string(FileAccess.get_file_as_string(ARCHIVO))
		if typeof(leido) == TYPE_DICTIONARY:
			var d: Dictionary = leido
			var f: Dictionary = d.get("fichas", {})
			for k in fichas.keys():
				fichas[k] = int(f.get(k, fichas[k]))
			cartas = d.get("cartas", [])
			temporizadores = d.get("temporizadores", {})
			herramientas = d.get("herramientas", {})
			copias = d.get("copias", {})
			var inv: Dictionary = d.get("inventario", {})
			for k in inventario.keys():
				inventario[k] = int(inv.get(k, 0))
			return
	_regalo_inicial()
	guardar()

static func guardar():
	var f := FileAccess.open(ARCHIVO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"fichas": fichas, "cartas": cartas, "temporizadores": temporizadores,
			"herramientas": herramientas, "copias": copias, "inventario": inventario,
		}))

static func cartas_propias() -> Array:
	asegurar_cargada()
	return cartas.duplicate()

static func tiene(archivo: String) -> bool:
	asegurar_cargada()
	return cartas.has(archivo)

static func agregar_carta(archivo: String):
	asegurar_cargada()
	if not cartas.has(archivo):
		cartas.append(archivo)
		guardar()

static func _regalo_inicial():
	cartas = []
	var base: Array = todas().filter(func(c): return c["val"] <= 80)
	if base.size() < CARTAS_INICIALES:
		base = todas().duplicate()
	base.shuffle()
	var porteros: Array = base.filter(func(c): return c["pos"] in POSICIONES_PORTERO)
	for i in mini(2, porteros.size()):
		cartas.append(porteros[i]["archivo"])
	for c in base:
		if cartas.size() >= CARTAS_INICIALES:
			break
		if not cartas.has(c["archivo"]) and not (c["pos"] in POSICIONES_PORTERO):
			cartas.append(c["archivo"])

static func objeto(id: String) -> int:
	asegurar_cargada()
	return int(inventario.get(id, 0))

static func dar_objeto(id: String, cantidad: int):
	asegurar_cargada()
	inventario[id] = objeto(id) + cantidad
	guardar()

static func gastar_objeto(id: String, cantidad: int) -> bool:
	asegurar_cargada()
	if objeto(id) < cantidad:
		return false
	inventario[id] = objeto(id) - cantidad
	guardar()
	return true

static func cartas_minimo(media: int) -> Array:
	return todas().filter(func(c): return int(c["val"]) >= media)

static func fichas_de(moneda: String) -> int:
	asegurar_cargada()
	if FICHAS_INFINITAS:
		return FICHAS_TOPE
	return int(fichas.get(moneda, 0))

static func gastar_fichas(moneda: String, cantidad: int) -> bool:
	asegurar_cargada()
	if FICHAS_INFINITAS:
		return true
	if fichas_de(moneda) < cantidad:
		return false
	fichas[moneda] = fichas_de(moneda) - cantidad
	guardar()
	return true

static func ganar_fichas(moneda: String, cantidad: int):
	asegurar_cargada()
	if FICHAS_INFINITAS:
		return
	fichas[moneda] = fichas_de(moneda) + cantidad
	guardar()

static func _listar_bases(carpeta: String) -> Dictionary:
	var bases := {}
	for archivo in ResourceLoader.list_directory(carpeta):
		var limpio: String = str(archivo).trim_suffix(".import")
		if limpio.get_extension().to_lower() in EXTENSIONES:
			bases[limpio.get_basename()] = true
	return bases

static func _asegurar_bases():
	if _bases_listas:
		return
	_bases_listas = true
	_bases_cartas = _listar_bases(CARPETA_CARTAS)
	_bases_iconos = _listar_bases(CARPETA_ICONOS)
	_bases_flashback = _listar_bases(CARPETA_FLASHBACK)

static func categoria_de(archivo: String) -> String:
	_asegurar_bases()
	var base := base_de(archivo)
	if not _bases_cartas.has(base):
		return ""
	if _bases_flashback.has(base):
		return "flashback"
	if _bases_iconos.has(base):
		return "iconos"
	return "dorado"

static func logo_evento(archivo: String) -> Texture2D:
	var base := base_de(archivo)
	var nombre := str(LOGO_EVENTO_CARTA.get(base, ""))
	if nombre == "":
		nombre = str(LOGO_CATEGORIA.get(categoria_de(archivo), ""))
	if nombre == "":
		return null
	if _tex_logos.has(nombre):
		return _tex_logos[nombre]
	for ext in EXTENSIONES:
		var ruta: String = CARPETA_LOGOS_EVENTOS + nombre + "." + str(ext)
		if ResourceLoader.exists(ruta):
			var t := load(ruta) as Texture2D
			_tex_logos[nombre] = t
			return t
	return null

static func herramienta(id: String) -> Dictionary:
	for h in HERRAMIENTAS:
		if str(h["id"]) == id:
			return h
	return {}

static func herramientas_de(archivo: String) -> Array:
	asegurar_cargada()
	return herramientas.get(base_de(archivo), [])

static func dar_herramienta(archivo: String, id: String):
	asegurar_cargada()
	var base := base_de(archivo)
	var lista: Array = herramientas.get(base, [])
	if not lista.has(id):
		lista.append(id)
	herramientas[base] = lista
	guardar()

static func textura_herramienta(id: String) -> Texture2D:
	if _tex_herr.has(id):
		return _tex_herr[id]
	var h := herramienta(id)
	if h.is_empty():
		return null
	for ext in EXTENSIONES:
		var ruta: String = CARPETA_HERRAMIENTAS + str(h["img"]) + "." + str(ext)
		if ResourceLoader.exists(ruta):
			var t := load(ruta) as Texture2D
			_tex_herr[id] = t
			return t
	return null

static func copias_de(archivo: String) -> int:
	asegurar_cargada()
	return int(copias.get(archivo, 0))

static func agregar_copia(archivo: String):
	asegurar_cargada()
	copias[archivo] = copias_de(archivo) + 1
	guardar()

static func moneda_de(archivo: String) -> String:
	_asegurar_bases()
	return "violeta" if _bases_flashback.has(base_de(archivo)) else "oro"

static func precio_tienda(archivo: String) -> int:
	var base := base_de(archivo)
	if PRECIOS.has(base):
		return int(PRECIOS[base])
	var val := int(parsear(archivo)["val"])
	if PRECIOS_POR_MEDIA.has(val):
		return int(PRECIOS_POR_MEDIA[val])
	var v: Dictionary = VENTA[moneda_de(archivo)]
	var f := int(v["formula"])
	return maxi(f * (val - int(v["base"])), f)

static func valor_venta(archivo: String) -> int:
	return maxi(1, roundi(float(precio_tienda(archivo)) * FRACCION_VENTA))

static func vender_copia(archivo: String) -> int:
	if copias_de(archivo) <= 0:
		return 0
	var ganado := valor_venta(archivo)
	copias[archivo] = copias_de(archivo) - 1
	ganar_fichas(moneda_de(archivo), ganado)
	return ganado

static func tiempo_restante(clave: String, duracion: float) -> float:
	asegurar_cargada()
	var ahora := Time.get_unix_time_from_system()
	var fin := float(temporizadores.get(clave, 0.0))
	if fin <= ahora:
		fin = ahora + duracion
		temporizadores[clave] = fin
		guardar()
	return fin - ahora
