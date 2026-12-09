class_name PaseEvento
extends RefCounted

const NOMBRE := "PASE FLASHBACK"
const NIVELES := 30
const XP_NIVEL := 100
const PRECIO_PREMIUM := 300
const XP_RUEDA_PARADA := 40
const XP_RUEDA_VUELTA := 150
const XP_GOL_ARCADE := 8
const XP_GIRO := 10
const CICLO_GRATIS := [["flashback", 5], ["token_amarillo", 1], ["icono", 5], ["token_azul", 1]]
const CICLO_PREMIUM := [["gemas", 20], ["token_rojo", 1], ["flashback", 12], ["token_azul", 2]]

static func xp() -> int:
	return int(EventosDatos.leer("pase_xp", 0))

static func nivel() -> int:
	return mini(NIVELES, xp() / XP_NIVEL)

static func completo() -> bool:
	return nivel() >= NIVELES

static func progreso() -> float:
	if completo():
		return 1.0
	return float(xp() % XP_NIVEL) / XP_NIVEL

static func premium() -> bool:
	return bool(EventosDatos.leer("pase_premium", false))

static func activar_premium() -> bool:
	if premium():
		return false
	EventosDatos.guardar("pase_premium", true)
	return true

static func comprar_premium() -> bool:
	if premium() or not Partida.gastar_objeto("gemas", PRECIO_PREMIUM):
		return false
	return activar_premium()

static func ganar_xp(cantidad: int) -> int:
	var antes := nivel()
	EventosDatos.guardar("pase_xp", mini(xp() + cantidad, NIVELES * XP_NIVEL))
	var subidos := nivel() - antes
	if subidos > 0:
		Misiones.registrar("pase_nivel", subidos)
		Config.aviso("%s · ¡Nivel %d!" % [NOMBRE.capitalize(), nivel()])
	return subidos

static func recompensa(n: int, de_premium: bool) -> Array:
	if de_premium:
		if n % 10 == 0:
			return ["jugador", 1]
		if n % 5 == 0:
			return ["sobre80", 1]
		return CICLO_PREMIUM[n % 5 - 1]
	if n == NIVELES:
		return ["jugador", 1]
	if n % 10 == 0:
		return ["sobre80", 1]
	if n % 5 == 0:
		return ["gemas", 25]
	return CICLO_GRATIS[n % 5 - 1]

static func _clave(de_premium: bool) -> String:
	return "pase_premium_reclamado" if de_premium else "pase_gratis_reclamado"

static func reclamada(n: int, de_premium: bool) -> bool:
	var lista: Array = EventosDatos.leer(_clave(de_premium), [])
	return lista.has(float(n)) or lista.has(n)

static func disponible(n: int, de_premium: bool) -> bool:
	return n <= nivel() and not reclamada(n, de_premium) and (premium() or not de_premium)

static func reclamar(n: int, de_premium: bool) -> Dictionary:
	if not disponible(n, de_premium):
		return {}
	var lista: Array = EventosDatos.leer(_clave(de_premium), []).duplicate()
	lista.append(n)
	EventosDatos.guardar(_clave(de_premium), lista)
	var r: Array = recompensa(n, de_premium)
	return Premios.dar(str(r[0]), int(r[1]))

static func pendientes() -> int:
	var total := 0
	for n in range(1, nivel() + 1):
		if disponible(n, false):
			total += 1
		if disponible(n, true):
			total += 1
	return total
