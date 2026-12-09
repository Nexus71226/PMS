class_name Equipos
extends RefCounted

const CARPETA_LOGOS := "res://recursos/equipos/"

const LISTA := [
	{"id": "ars", "nombre": "ARS", "media": 85, "color": "#C8102E", "color2": "#F5F5F5"},
	{"id": "bayerns", "nombre": "FC Bayerns Muncheis", "media": 86, "color": "#DC052D", "color2": "#F5F5F5"},
	{"id": "barca", "nombre": "Barca", "media": 87, "color": "#A50044", "color2": "#1D3F9A"},
	{"id": "cabj", "nombre": "CABJ", "media": 79, "color": "#0B3C8C", "color2": "#F2C200"},
	{"id": "fmc", "nombre": "F.M.C", "media": 75, "color": "#2B2B2B", "color2": "#E68FB5"},
	{"id": "fsc", "nombre": "FSC", "media": 75, "color": "#4A4A4A", "color2": "#D9D9D9"},
	{"id": "inters", "nombre": "Inters F.C.", "media": 85, "color": "#0A4FA0", "color2": "#151515"},
	{"id": "juventurin", "nombre": "Juventurin", "media": 84, "color": "#F2F2F2", "color2": "#151515"},
	{"id": "la_coruna", "nombre": "La Coruña", "media": 76, "color": "#8E1B8E", "color2": "#F0F0B0"},
	{"id": "leevart", "nombre": "Leevart", "media": 75, "color": "#B01030", "color2": "#1050A0"},
	{"id": "leverkusen", "nombre": "Leverkusen", "media": 83, "color": "#D8231E", "color2": "#151515"},
	{"id": "madrid", "nombre": "Madrid Atlethic", "media": 84, "color": "#D01030", "color2": "#F5F5F5"},
	{"id": "mallorca", "nombre": "Mallorca", "media": 77, "color": "#B5121B", "color2": "#151515"},
	{"id": "milan", "nombre": "Club Milan A.C.", "media": 83, "color": "#D01010", "color2": "#151515"},
	{"id": "monacu", "nombre": "Monacu S.C.", "media": 80, "color": "#E0103A", "color2": "#F5F5F5"},
	{"id": "napolitano", "nombre": "Napolitano F.C.", "media": 81, "color": "#1E6FC2", "color2": "#F5F5F5"},
	{"id": "nassar", "nombre": "Nassar", "media": 77, "color": "#F0C419", "color2": "#1F3A6B"},
	{"id": "pgs", "nombre": "PGS", "media": 89, "color": "#0F2F6E", "color2": "#E30613"},
	{"id": "rials", "nombre": "Rials FC", "media": 88, "color": "#F5F5F5", "color2": "#1E2A5A"},
	{"id": "river_plate", "nombre": "River Plate", "media": 82, "color": "#F2F2F2", "color2": "#D0101B"},
	{"id": "sociedad", "nombre": "Sociedad", "media": 79, "color": "#F07010", "color2": "#103090"},
	{"id": "alvz", "nombre": "ALVZ FC", "media": 72, "color": "#1B5577", "color2": "#F0F0F0"},
	{"id": "fenix", "nombre": "Fénix Real", "media": 74, "color": "#1E22B8", "color2": "#8EA0FF"},
	{"id": "diablos_rojos", "nombre": "Diablos Rojos FC", "media": 76, "color": "#D60A1E", "color2": "#F5F5F5"},
	{"id": "ffc", "nombre": "F.F.C.", "media": 78, "color": "#1A1A1A", "color2": "#D7263D"},
	{"id": "ehv", "nombre": "EHV", "media": 80, "color": "#D21F26", "color2": "#F5F5F5"},
	{"id": "fenerbachko", "nombre": "Fenerbachko", "media": 80, "color": "#1B2F6B", "color2": "#F2D21B"},
	{"id": "arjax", "nombre": "Arjax", "media": 81, "color": "#F5F5F5", "color2": "#C8102E"},
	{"id": "galats", "nombre": "Galats", "media": 82, "color": "#C8102E", "color2": "#F2B705"},
	{"id": "gallos", "nombre": "Gallos F.C.", "media": 83, "color": "#F5F5F5", "color2": "#4F5B92"},
	{"id": "ciudad_roja", "nombre": "Ciudad Roja FC", "media": 86, "color": "#D7191C", "color2": "#151515"},
	{"id": "villareal", "nombre": "Villareal C.F.", "media": 80, "color": "#F5D90A", "color2": "#0C3B7C"},
]

static var _logos := {}

static func cantidad() -> int:
	return LISTA.size()

static func datos(id: String) -> Dictionary:
	for e in LISTA:
		if e["id"] == id:
			return e
	return {}

static func indice(id: String) -> int:
	for i in LISTA.size():
		if LISTA[i]["id"] == id:
			return i
	return -1

static func nombre(id: String) -> String:
	var d := datos(id)
	return str(d.get("nombre", id))

static func media(id: String) -> int:
	return int(datos(id).get("media", 75))

static func color(id: String) -> Color:
	return Color(str(datos(id).get("color", "#3CC8FF")))

static func color2(id: String) -> Color:
	return Color(str(datos(id).get("color2", "#F5F5F5")))

static func logo(id: String) -> Texture2D:
	if _logos.has(id):
		return _logos[id]
	var ruta := CARPETA_LOGOS + id + ".png"
	var tex: Texture2D = load(ruta) if ResourceLoader.exists(ruta) else null
	_logos[id] = tex
	return tex
