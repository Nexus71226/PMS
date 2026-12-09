class_name Premios
extends RefCounted

const TIPOS := {
	"token_amarillo": {"nombre": "Token amarillo", "plural": "Tokens amarillos", "img": "res://recursos/tienda/tokens/token_amarillo.png", "color": Color("#F2B705")},
	"token_rojo": {"nombre": "Token rojo", "plural": "Tokens rojos", "img": "res://recursos/tienda/tokens/token_rojo.png", "color": Color("#E5484D")},
	"token_azul": {"nombre": "Token azul", "plural": "Tokens azules", "img": "res://recursos/tienda/tokens/token_azul.png", "color": Color("#3B82F6")},
	"flashback": {"nombre": "Token flashback", "plural": "Tokens flashback", "img": "res://recursos/tienda/tokens/token_flashback.png", "color": Color("#A855F7")},
	"icono": {"nombre": "Ficha icono", "plural": "Fichas icono", "img": "res://recursos/tienda/tokens/token_icono.png", "color": Color("#F2B705")},
	"gemas": {"nombre": "Gema", "plural": "Gemas", "img": "res://recursos/imagenes/eventos/diamante_pms.png", "color": Color("#4FB3FF")},
	"xp": {"nombre": "XP del pase", "plural": "XP del pase", "img": "res://recursos/imagenes/eventos/icono_estrella.png", "color": Color("#C9A8FF")},
	"sobre80": {"nombre": "Sobre 80+", "plural": "Sobres 80+", "img": "res://recursos/tienda/sobres/sobre_dorado.png", "color": Color("#F2B705")},
	"jugador": {"nombre": "Jugador especial", "plural": "Jugadores especiales", "img": "res://recursos/tienda/sobres/sobre_flashback.png", "color": Color("#FF5A9E")},
	"premium": {"nombre": "Pase premium", "plural": "Pase premium", "img": "res://recursos/tienda/logos/logo_flashback.png", "color": Color("#3FD8E2")},
}
const GEMAS_POR_PREMIUM_REPETIDO := 150

static var _texturas := {}

static func textura(tipo: String) -> Texture2D:
	if not _texturas.has(tipo):
		var ruta := str(TIPOS.get(tipo, {}).get("img", ""))
		_texturas[tipo] = load(ruta) if ruta != "" and ResourceLoader.exists(ruta) else null
	return _texturas[tipo]

static func color(tipo: String) -> Color:
	return TIPOS.get(tipo, {}).get("color", Color.WHITE)

static func nombre(tipo: String, cantidad := 1) -> String:
	var d: Dictionary = TIPOS.get(tipo, {})
	if tipo in ["sobre80", "jugador", "premium"]:
		return str(d.get("nombre", tipo))
	if tipo == "xp":
		return "%d XP del pase" % cantidad
	var clave := "nombre" if cantidad == 1 else "plural"
	return "%d %s" % [cantidad, str(d.get(clave, tipo)).to_lower()]

static func corto(tipo: String, cantidad := 1) -> String:
	match tipo:
		"sobre80":
			return "80+"
		"jugador":
			return "ESPECIAL"
		"premium":
			return "PREMIUM"
		"xp":
			return "%d XP" % cantidad
	return "x%d" % cantidad

static func dar(tipo: String, cantidad := 1) -> Dictionary:
	var r := {"titulo": "¡PREMIO!", "texto": nombre(tipo, cantidad), "img": str(TIPOS.get(tipo, {}).get("img", "")), "carta": false}
	match tipo:
		"token_amarillo", "token_rojo", "token_azul", "gemas":
			Partida.dar_objeto(tipo, cantidad)
		"flashback":
			Partida.ganar_fichas("violeta", cantidad)
		"icono":
			Partida.ganar_fichas("oro", cantidad)
		"xp":
			var subidos := PaseEvento.ganar_xp(cantidad)
			if subidos > 0:
				r["texto"] += "  ·  ¡NIVEL %d!" % PaseEvento.nivel()
		"sobre80":
			var cartas: Array = Partida.cartas_minimo(80)
			if cartas.is_empty():
				return dar("gemas", 50)
			var c: Dictionary = cartas[randi() % cartas.size()]
			_guardar_carta(str(c["archivo"]))
			r["titulo"] = "¡SOBRE 80+!"
			r["texto"] = "%s  ·  %d %s" % [str(c["nombre"]), int(c["val"]), str(c["pos"])]
			r["img"] = Partida.CARPETA_CARTAS + str(c["archivo"])
			r["carta"] = true
		"jugador":
			var archivos: Array = []
			for f in ResourceLoader.list_directory(Partida.CARPETA_FLASHBACK):
				if str(f).get_extension().to_lower() in Partida.EXTENSIONES:
					archivos.append(str(f))
			if archivos.is_empty():
				return dar("flashback", 25)
			var a: String = archivos[randi() % archivos.size()]
			_guardar_carta(a)
			var datos := Partida.parsear(a)
			r["titulo"] = "¡JUGADOR ESPECIAL!"
			r["texto"] = "%s  ·  %d %s" % [str(datos["nombre"]), int(datos["val"]), str(datos["pos"])]
			r["img"] = Partida.CARPETA_FLASHBACK + a
			r["carta"] = true
		"premium":
			if PaseEvento.premium():
				Partida.dar_objeto("gemas", GEMAS_POR_PREMIUM_REPETIDO)
				r["titulo"] = "¡PASE PREMIUM!"
				r["texto"] = "Ya lo tenías: +%d gemas" % GEMAS_POR_PREMIUM_REPETIDO
			else:
				PaseEvento.activar_premium()
				r["titulo"] = "¡PASE PREMIUM!"
				r["texto"] = "Pase Flashback premium desbloqueado"
	return r

static func _guardar_carta(archivo: String):
	if Partida.tiene(archivo):
		Partida.agregar_copia(archivo)
	else:
		Partida.agregar_carta(archivo)
