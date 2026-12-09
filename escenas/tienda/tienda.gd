extends Control

const MODO_PRUEBAS := false
const CARPETA_CARTAS := "res://recursos/cartas/"
const ARCHIVO_GARANTIAS := "user://garantias.cfg"
const EXTENSIONES := ["png", "webp", "jpg", "jpeg"]

const VIDEO_COFRE := "res://recursos/video/cofre.ogv"
const ICO_VOLVER := "res://recursos/imagenes/iconos/ico_volver.png"
const MEDIA_VIDEO := 80

const CARPETAS_SOBRES := ["res://recursos/tienda/sobres/"]
const CARPETAS_FONDOS := ["res://recursos/tienda/fondos/"]
const CARPETAS_TOKENS := ["res://recursos/tienda/tokens/"]
const CARPETAS_LOGOS := ["res://recursos/tienda/logos/"]

const MOSTRAR_PAIS := false
const MOSTRAR_POSICION := false
const MOSTRAR_LOGO := false

const CARPETAS_BANDERAS := ["res://recursos/tienda/banderas/"]

const PAISES := {
	"A.Arnold_86_LD": "gb-eng",
	"A. Martinez_80_DEL": "ar",
	"Acheampong_75_DEF": "gb-eng",
	"Adeyemi_85_EI": "de",
	"Aguero_87_DEL": "ar",
	"Alexis Sanchez_86_DEL": "cl",
	"Alvarez_86_DEL": "ar",
	"Arboleda_76_DEF": "ec",
	"ArdaGuler_83_ED": "tr",
	"Arshavin_86_DEL": "ru",
	"Aumbameyan_86_DEL": "ga",
	"Baena_83_MCO": "es",
	"Balde_81_LI": "es",
	"Barco_78_MC": "ar",
	"Batistuta_86_DEL": "ar",
	"Busquets_89_MCD": "es",
	"C. Ronaldo_90_DEL": "pt",
	"Cafú_89_LD": "br",
	"Cambeses_77_POR": "uy",
	"Capdevilla_86_LI": "es",
	"Cristensen_78_DEF": "dk",
	"Cruyff_92_MCO": "nl",
	"Cubarsi_87_DEF": "es",
	"Córdoba_86_DEF": "co",
	"De Gea_87_POR": "es",
	"De Jong_84_MCD": "nl",
	"De Paul_86_MC": "ar",
	"Dele Ali_88_ED": "gb-eng",
	"Devecchi_75_POR": "ar",
	"Di Cesare_76_DEF": "ar",
	"Di Maria_88_ED": "ar",
	"Estevao_75_ED": "br",
	"Ferdinand_89_DEF": "gb-eng",
	"Fermin_85_MCO": "es",
	"Fofana_78_DEF": "fr",
	"G. Montiel_76_LD": "ar",
	"Gabriel Jesus_80_DEL": "br",
	"Gavi_82_MC": "es",
	"Gerard Martin_84_DEF": "es",
	"Gerd Muller_90_DEL": "de",
	"Gerrard_86_CM": "gb-eng",
	"Gordon_85_EI": "gb-eng",
	"Hancko_83_DEF": "sk",
	"Hato_80_LI": "nl",
	"Hierro_86_DEF": "es",
	"Hjulmand_83_MCD": "dk",
	"Iniesta_91_MC": "es",
	"Insurralde_76_MCD": "ar",
	"J. Cancelo_87_LD": "pt",
	"James_83_LD": "gb-eng",
	"Joan Garcia_88_POR": "es",
	"Joao Pedro_89_DEL": "br",
	"Johnny_79_MC": "us",
	"Juan Barinaga_75_LD": "ar",
	"Kaká_88_MCO": "br",
	"Koke_80_MC": "es",
	"Koke_86_MC": "es",
	"Konate_83_DEF": "fr",
	"Kounde_83_LD": "fr",
	"Kroos_89_MC": "de",
	"L. Messi_90_ED": "ar",
	"L. Suarez_89_DEL": "uy",
	"Lacroix_78_DEF": "fr",
	"Lamine Yamal_92_ED": "es",
	"Le Normand_81_DEF": "es",
	"Livakovic_80_POR": "hr",
	"Llorente_84_LD": "es",
	"Lookman_84_EI": "ng",
	"M. Panders_76_POR": "be",
	"M. Salah_89_ED": "eg",
	"M. Zaracho_78_EI": "ar",
	"Maldini_91_DEF": "it",
	"Malo Gusto_82_LD": "fr",
	"Mane_89_EI": "sn",
	"Maradona_92_MCO": "ar",
	"Marc Bernal_79_MCD": "es",
	"Militao_84_DEF": "br",
	"Milito_87_DEL": "ar",
	"Montero_78_POR": "co",
	"Musso_82_POR": "ar",
	"N'Golo Kante_88_MCD": "fr",
	"Nahuel Barrios_79_MCO": "ar",
	"Neymar Jr_90_EI": "br",
	"O. Dembele_91_ED": "fr",
	"Okocha_86_MCO": "ng",
	"Paco Gento_90_EI": "es",
	"Palmer_88_MCO": "gb-eng",
	"Paul Pogba_88_MC": "fr",
	"Paulo Dybala_88_MCO": "ar",
	"Pedri_88_MC": "es",
	"Pedro Neto_85_ED": "pt",
	"Perisic_86_EI": "hr",
	"Pubill_81_DEF": "es",
	"Puskás_90_DEL": "hu",
	"R. Carlos_90_LI": "br",
	"Raphina_90_DEL": "br",
	"Robben_90_ED": "nl",
	"Rodri_89_MCD": "es",
	"Rogers_85_MCO": "gb-eng",
	"Ronaldinho_91_ED": "br",
	"Rudiger_81_DEF": "de",
	"S. Beltrán_76_POR": "ar",
	"Sczesni_80_POR": "pl",
	"Simeone_79_ED": "ar",
	"Sorloth_83_DEL": "no",
	"Sweinsteiger_87_MC": "de",
	"T. Conechy_77_DEL": "ar",
	"Tévez_87_DEL": "ar",
	"V. Carboni_78_DEL": "ar",
	"Valverde_85_MC": "uy",
	"Van Basten_91_DEL": "nl",
	"Walter_86_DEF": "ar",
	"Xabi Alonso_88_MCD": "es",
	"Xapi Spart_77_LI": "es",
	"Zidane_91_MCO": "fr",
}

const MAX_TOKENS := 3
const TOKENS := [
	{"id": "rojo", "nombre": "Token rojo", "prob": 0.50, "color": "#E5484D", "costo": 0},
	{"id": "azul", "nombre": "Token azul", "prob": 0.30, "color": "#3B82F6", "costo": 0},
	{"id": "amarillo", "nombre": "Token amarillo", "prob": 0.15, "color": "#F2B705", "costo": 0},
]

const VIDEO_T_PAIS := Vector2(0.3, 2.3)
const VIDEO_T_POS := Vector2(3.0, 5.8)
const VIDEO_T_LOGO := Vector2(7.0, 10.0)
const VIDEO_T_HERR := Vector2(10.8, 15.4)
const VIDEO_CORTE_SIN_HERR := 10.8
const VIDEO_FUNDIDO := 0.35
const VIDEO_TAM_BANDERA := Vector2(300, 200)
const VIDEO_Y_BANDERA := 0.40
const VIDEO_TAM_POS := Vector2(560, 220)
const VIDEO_FUENTE_POS := 150
const VIDEO_Y_POS := 0.45
const VIDEO_TAM_LOGO := Vector2(300, 300)
const VIDEO_Y_LOGO := 0.45
const VIDEO_TAM_HERR := Vector2(200, 290)
const VIDEO_FUENTE_HERR := 28
const VIDEO_Y_HERR := 0.50

const PESOS_MEDIA := {
	75: 100.0, 76: 90.0, 77: 80.0, 78: 70.0, 79: 60.0, 80: 50.0,
	81: 30.0, 82: 15.0, 83: 8.5, 84: 5.0, 85: 3.0, 86: 2.0,
	87: 1.0, 88: 0.7, 89: 0.5, 90: 0.08, 91: 0.05, 92: 0.02,
}
const PESO_MEDIA_NO_LISTADA := 0.01

const C_PANEL := Color("#070F26E6")
const C_TARJETA := Color("#101E48")
const C_BORDE := Color("#1F3470")
const C_TEXTO_SUAVE := Color("#7F93C4")

const TABS := [
	{
		"nombre": "ICONOS", "clave": "iconos", "color": "#F2B705", "moneda": "oro",
		"carpeta": "res://recursos/tienda/jugadores_iconos/", "formula": 5, "base": 78,
		"fondo": "fondo_iconos.png", "token": "token_icono_mini.png", "logo": "logo_icono.webp",
		"en_venta": ["Batistuta_86_DEL", "Kaká_88_MCO", "Busquets_89_MCD", "R. Carlos_90_LI", "Ronaldinho_91_ED"],
		"cofres": [
			{"id": "basico", "nombre": "Cofre básico", "precio": 3, "cartas": 5, "min": 75, "img": "sobre_basico.png", "gar_cada": 25, "gar_media": 86},
			{"id": "comun", "nombre": "Cofre común", "precio": 5, "cartas": 5, "min": 78, "img": "sobre_comun.png", "gar_cada": 15, "gar_media": 86},
			{"id": "icono", "nombre": "Cofre icono", "precio": 25, "cartas": 7, "min": 80, "img": "sobre_icono.png", "gar_cada": 6, "gar_media": 86},
			{"id": "asegurado", "nombre": "Icono asegurado", "precio": 50, "cartas": 1, "min": 86, "solo_tab": true, "img": "sobre_icono_asegurado.png"},
		],
	},
	{
		"nombre": "FLASHBACK", "clave": "flashback", "color": "#A855F7", "moneda": "violeta",
		"carpeta": "res://recursos/tienda/jugadores_flashback/", "formula": 10, "base": 85,
		"fondo": "fondo_flashback.png", "token": "token_flashback_mini.png", "logo": "logo_flashback.png",
		"en_venta": ["Koke_86_MC", "Aumbameyan_86_DEL", "De Gea_87_POR", "Dele Ali_88_ED", "Mane_89_EI", "L. Messi_90_ED"],
		"cofres": [
			{"id": "comun", "nombre": "Cofre común", "precio": 3, "cartas": 7, "min": 75, "img": "sobre_comun.png", "gar_cada": 20, "gar_media": 86},
			{"id": "flashback", "nombre": "Cofre flashback", "precio": 15, "cartas": 1, "min": 86, "solo_tab": true, "img": "sobre_flashback.png"},
			{"id": "dorado", "nombre": "Cofre dorado", "precio": 7, "cartas": 3, "min": 83, "img": "sobre_dorado.png", "gar_cada": 8, "gar_media": 88},
		],
	},
]

var tab_actual := 0
var botones_tab: Array = []
var paneles: Array = []
var chips: Array = []
var trazos: Array = []
var fondo_img: TextureRect
var lbl_tiempo_1: Label
var lbl_tiempo_2: Label
var cont_fichas: PanelContainer
var icono_ficha: TextureRect
var lbl_fichas: Label
var lbl_titulo_cofres: Label
var lbl_titulo_jugadores: Label
var grid_cofres: GridContainer
var grid_jugadores: GridContainer
var lbl_aviso: Label

var fichas_mostradas := 0
var tween_fichas: Tween
var tween_aviso: Tween
var acum := 1.0
var video_activo := false
var video_nodo: VideoStreamPlayer
var lbl_video_t: Label
var revelados: Array = []
var corte_video := -1.0
var cortando_video := false

var velo: ColorRect
var panel_resultado: PanelContainer
var fila_resultado: HBoxContainer
var btn_continuar: Button

var panel_detalle: PanelContainer
var det_titulo: Label
var det_info: Label
var det_tabla: GridContainer
var det_grid: GridContainer
var det_garantia: Label
var det_btn_abrir: Button
var det_cofre: Dictionary = {}
var tokens_elegidos := {}
var lbl_tk_cant := {}
var lbl_tk_inv := {}
var lbl_tk_total: Label

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Partida.asegurar_cargada()
	_crear_fondo()
	_crear_barra_superior()
	_crear_info()
	_crear_paneles()
	_crear_resultado()
	_crear_detalle()
	_crear_aviso()
	_cambiar_tab(0)
	if MODO_PRUEBAS:
		_listar_sin_pais()

func _volver():
	Partida.volver_al_origen(get_tree())

func _process(delta: float):
	if video_nodo != null and is_instance_valid(video_nodo):
		_sincronizar_video(video_nodo.stream_position if video_nodo.is_playing() else -1.0)
		if lbl_video_t != null and is_instance_valid(lbl_video_t):
			lbl_video_t.text = "t = %.2f s" % video_nodo.stream_position
	acum += delta
	if acum < 1.0:
		return
	acum = 0.0
	_actualizar_tiempos()

func _unhandled_input(event):
	if video_activo:
		return
	if MODO_PRUEBAS and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		Partida.ganar_fichas(str(TABS[tab_actual]["moneda"]), 100)
		_animar_fichas()
		_construir_tab()
	elif event.is_action_pressed("ui_cancel"):
		if panel_resultado.visible and not btn_continuar.disabled:
			_cerrar_resultado()
		elif panel_detalle.visible:
			_cerrar_detalle()

func _estilo(bg: Color, borde: Color, radio: int, margen: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borde
	s.set_border_width_all(1)
	s.set_corner_radius_all(radio)
	s.set_content_margin_all(margen)
	return s

func _estilo_boton(b: Button, bg: Color, borde: Color, radio: int):
	b.add_theme_stylebox_override("normal", _estilo(bg, borde, radio, 10))
	b.add_theme_stylebox_override("hover", _estilo(bg.lightened(0.08), borde.lightened(0.3), radio, 10))
	b.add_theme_stylebox_override("pressed", _estilo(bg.darkened(0.15), borde.lightened(0.3), radio, 10))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _etiqueta(texto: String) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", C_TEXTO_SUAVE)
	return l

func _texto(t: String, tam: int, color: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	return l

func _vaciar(n: Node):
	for h in n.get_children():
		n.remove_child(h)
		h.queue_free()

func _color_tab() -> Color:
	return Color(str(TABS[tab_actual]["color"]))

func _buscar_textura(carpetas: Array, archivo: String) -> Texture2D:
	for carpeta in carpetas:
		var ruta: String = str(carpeta) + archivo
		if ResourceLoader.exists(ruta):
			return load(ruta) as Texture2D
	return null

func _buscar_textura_sin_ext(carpetas: Array, nombre: String) -> Texture2D:
	for ext in EXTENSIONES:
		var t := _buscar_textura(carpetas, nombre + "." + str(ext))
		if t != null:
			return t
	return null

func _token_tab() -> Texture2D:
	return _buscar_textura(CARPETAS_TOKENS, str(TABS[tab_actual]["token"]))

func _icono_pequeno(tex: Texture2D, tam: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.custom_minimum_size = tam
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

func _poner_iconos(img: TextureRect, base: String):
	var col := VBoxContainer.new()
	col.position = Vector2(4, 4)
	col.z_index = 5
	col.add_theme_constant_override("separation", 2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	img.add_child(col)

	if MOSTRAR_PAIS:
		var pais := str(PAISES.get(base, ""))
		if pais != "":
			var bandera := _buscar_textura_sin_ext(CARPETAS_BANDERAS, pais)
			if bandera != null:
				col.add_child(_icono_pequeno(bandera, Vector2(22, 16)))

	if MOSTRAR_POSICION:
		var partes := base.split("_")
		if partes.size() >= 3:
			var pos := _texto(partes[2], 11, Color.WHITE)
			pos.add_theme_color_override("font_outline_color", Color.BLACK)
			pos.add_theme_constant_override("outline_size", 4)
			pos.mouse_filter = Control.MOUSE_FILTER_IGNORE
			col.add_child(pos)

	if MOSTRAR_LOGO:
		var logo: Texture2D = Partida.logo_evento(base)
		if logo != null:
			col.add_child(_icono_pequeno(logo, Vector2(22, 22)))

	for id in Partida.herramientas_de(base):
		var tex := Partida.textura_herramienta(str(id))
		if tex != null:
			col.add_child(_icono_pequeno(tex, Vector2(22, 32)))

func _listar_sin_pais():
	var faltan: Array = []
	for c in Partida.todas():
		var base := str(c["archivo"]).get_basename()
		if not PAISES.has(base):
			faltan.append(base)
	faltan.sort()
	print("--- CARTAS SIN PAIS (%d) ---" % faltan.size())
	for b in faltan:
		print(b)

func _herramienta(id: String) -> Dictionary:
	return Partida.herramienta(id)

func _total_tokens() -> int:
	var t := 0
	for tk in TOKENS:
		t += int(tokens_elegidos.get(str(tk["id"]), 0))
	return t

func _costo_tokens() -> int:
	var t := 0
	for tk in TOKENS:
		t += int(tokens_elegidos.get(str(tk["id"]), 0)) * int(tk["costo"])
	return t

func _prob_tokens() -> float:
	var p := 0.0
	for tk in TOKENS:
		p += float(tk["prob"]) * float(tokens_elegidos.get(str(tk["id"]), 0))
	return minf(p, 1.0)

func _aplicar_tokens(resultado: Array):
	if _total_tokens() == 0:
		return
	var p := _prob_tokens()
	if p < 0.999 and randf() >= p:
		return
	for i in range(resultado.size() - 1, -1, -1):
		var entrada: Dictionary = resultado[i]
		var carta: Dictionary = entrada["carta"]
		var archivo := str(carta["archivo"])
		var tiene: Array = Partida.herramientas_de(archivo)
		var libres: Array = []
		for h in Partida.HERRAMIENTAS:
			if not tiene.has(str(h["id"])):
				libres.append(str(h["id"]))
		if libres.is_empty():
			continue
		var nueva := str(libres.pick_random())
		Partida.dar_herramienta(archivo, nueva)
		entrada["herr"].append(nueva)
		return

func _info_video(r: Dictionary) -> Dictionary:
	var c: Dictionary = r["carta"]
	var archivo := str(c["archivo"])
	var base := Partida.base_de(archivo)
	var partes := base.split("_")
	var pos := str(partes[2]) if partes.size() >= 3 else ""
	var pais := str(PAISES.get(base, ""))
	var bandera: Texture2D = null
	if pais != "":
		bandera = _buscar_textura_sin_ext(CARPETAS_BANDERAS, pais)
	var logo: Texture2D = Partida.logo_evento(archivo)
	var herr: Array = []
	for id in r.get("herr", []):
		var h := _herramienta(str(id))
		if h.is_empty():
			continue
		var tex := Partida.textura_herramienta(str(id))
		if tex != null:
			herr.append({"tex": tex, "nombre": str(h["nombre"])})
	return {"pos": pos, "pais": bandera, "logo": logo, "herr": herr}

func _anclar(n: Control, ax: float, ay: float, tam: Vector2):
	n.anchor_left = ax
	n.anchor_right = ax
	n.anchor_top = ay
	n.anchor_bottom = ay
	n.offset_left = -tam.x / 2.0
	n.offset_right = tam.x / 2.0
	n.offset_top = -tam.y / 2.0
	n.offset_bottom = tam.y / 2.0
	n.pivot_offset = tam / 2.0

func _anclar_en(n: Control, ax: float, ay: float, tam: Vector2, dx: float):
	_anclar(n, ax, ay, tam)
	n.offset_left += dx
	n.offset_right += dx

func _revelar(n: Control, t: Vector2):
	n.modulate.a = 0.0
	n.scale = Vector2(0.6, 0.6)
	revelados.append({"n": n, "t": t})

const REV_ENTRADA := 0.22
const REV_SALIDA := 0.22

func _sincronizar_video(pos: float):
	for r in revelados:
		var n: Control = r["n"]
		if not is_instance_valid(n):
			continue
		var t: Vector2 = r["t"]
		if pos < 0.0 or pos < t.x or pos > t.y:
			n.modulate.a = 0.0
			n.scale = Vector2(0.6, 0.6) if pos < t.x else Vector2.ONE
			continue
		var k_in := clampf((pos - t.x) / REV_ENTRADA, 0.0, 1.0)
		var k_out := clampf((t.y - pos) / REV_SALIDA, 0.0, 1.0)
		n.modulate.a = minf(k_in, k_out)
		var e := 1.0 - pow(1.0 - clampf((pos - t.x) / (REV_ENTRADA + 0.08), 0.0, 1.0), 3.0)
		var sobre := 1.0 + 0.12 * sin(e * PI)
		n.scale = Vector2.ONE * lerpf(0.6, 1.0, e) * (sobre if e < 1.0 else 1.0)
	if corte_video >= 0.0 and not cortando_video and pos >= corte_video and is_instance_valid(video_nodo):
		cortando_video = true
		var v := video_nodo
		var tf := v.create_tween()
		tf.tween_property(v, "modulate:a", 0.0, VIDEO_FUNDIDO)
		tf.tween_callback(func():
			if is_instance_valid(v):
				v.finished.emit())

func _reproducir_video(info: Dictionary):
	if not ResourceLoader.exists(VIDEO_COFRE):
		_aviso("No se encontró " + VIDEO_COFRE, true)
		return
	var stream = load(VIDEO_COFRE)
	if stream == null:
		_aviso("El video no se pudo cargar (¿es .ogv?)", true)
		return
	video_activo = true
	Musica.bajar()
	var v := VideoStreamPlayer.new()
	v.stream = stream
	v.expand = true
	v.z_index = 150
	v.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var pais = info.get("pais")
	if pais != null:
		var b := _icono_pequeno(pais, VIDEO_TAM_BANDERA)
		v.add_child(b)
		_anclar(b, 0.5, VIDEO_Y_BANDERA, VIDEO_TAM_BANDERA)
		_revelar(b, VIDEO_T_PAIS)
	var pos := str(info.get("pos", ""))
	if pos != "":
		var l := _texto(pos, VIDEO_FUENTE_POS, Color("#F2B705"))
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 18)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
		_anclar(l, 0.5, VIDEO_Y_POS, VIDEO_TAM_POS)
		_revelar(l, VIDEO_T_POS)
	var logo = info.get("logo")
	if logo != null:
		var g := _icono_pequeno(logo, VIDEO_TAM_LOGO)
		v.add_child(g)
		_anclar(g, 0.5, VIDEO_Y_LOGO, VIDEO_TAM_LOGO)
		_revelar(g, VIDEO_T_LOGO)
	var herrs: Array = info.get("herr", [])
	var tam_col := Vector2(VIDEO_TAM_HERR.x, VIDEO_TAM_HERR.y + 60.0)
	var paso := tam_col.x + 40.0
	for k in herrs.size():
		var h: Dictionary = herrs[k]
		var col := VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 8)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(_icono_pequeno(h["tex"], VIDEO_TAM_HERR))
		var nombre := _texto(str(h["nombre"]), VIDEO_FUENTE_HERR, Color.WHITE)
		nombre.add_theme_color_override("font_outline_color", Color.BLACK)
		nombre.add_theme_constant_override("outline_size", 10)
		nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(nombre)
		v.add_child(col)
		var dx := (float(k) - float(herrs.size() - 1) / 2.0) * paso
		_anclar_en(col, 0.5, VIDEO_Y_HERR, tam_col, dx)
		_revelar(col, VIDEO_T_HERR)

	corte_video = VIDEO_CORTE_SIN_HERR if herrs.is_empty() else -1.0
	cortando_video = false

	var lbl_t: Label = null
	if MODO_PRUEBAS:
		lbl_t = _texto("", 18, Color("#4ADE80"))
		lbl_t.add_theme_color_override("font_outline_color", Color.BLACK)
		lbl_t.add_theme_constant_override("outline_size", 6)
		lbl_t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(lbl_t)
		lbl_t.position = Vector2(16, 12)
		lbl_t.z_index = 5

	v.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: v.finished.emit())
	video_nodo = v
	lbl_video_t = lbl_t
	_sincronizar_video(-1.0)
	v.play()
	await v.finished
	video_nodo = null
	lbl_video_t = null
	revelados.clear()
	corte_video = -1.0
	v.stop()
	v.queue_free()
	video_activo = false
	Musica.restaurar()

func _crear_fondo():
	var base := ColorRect.new()
	base.color = Color("#060B1E")
	add_child(base)
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	fondo_img = TextureRect.new()
	fondo_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo_img.stretch_mode = TextureRect.STRETCH_SCALE
	fondo_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fondo_img.visible = false
	add_child(fondo_img)
	fondo_img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var formas := [
		[Vector2(-60, 648), Vector2(160, 0), Vector2(330, 0), Vector2(110, 648)],
		[Vector2(380, 648), Vector2(560, 0), Vector2(640, 0), Vector2(460, 648)],
		[Vector2(820, 648), Vector2(980, 0), Vector2(1100, 0), Vector2(940, 648)],
	]
	for f in formas:
		var p := Polygon2D.new()
		p.polygon = PackedVector2Array(f)
		add_child(p)
		trazos.append(p)

func _crear_barra_superior():
	var volver := Button.new()
	volver.position = Vector2(16, 12)
	volver.size = Vector2(40, 40)
	volver.focus_mode = Control.FOCUS_NONE
	if ResourceLoader.exists(ICO_VOLVER):
		volver.icon = load(ICO_VOLVER)
		volver.expand_icon = true
		volver.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		volver.add_theme_constant_override("icon_max_width", 20)
	_estilo_boton(volver, C_PANEL, C_BORDE, 20)
	volver.pressed.connect(_volver)
	add_child(volver)

	var titulo := Label.new()
	titulo.text = "TIENDA"
	titulo.position = Vector2(68, 8)
	titulo.add_theme_font_size_override("font_size", 26)
	titulo.add_theme_color_override("font_color", Color.WHITE)
	add_child(titulo)

	var x := 250.0
	for i in TABS.size():
		var b := Button.new()
		b.text = " " + str(TABS[i]["nombre"])
		b.position = Vector2(x, 14)
		b.size = Vector2(140, 38)
		b.focus_mode = Control.FOCUS_NONE
		b.clip_text = true
		b.add_theme_font_size_override("font_size", 14)
		var logo := _buscar_textura(CARPETAS_LOGOS, str(TABS[i]["logo"]))
		if logo != null:
			b.icon = logo
			b.expand_icon = true
			b.add_theme_constant_override("icon_max_width", 20)
		b.pressed.connect(_cambiar_tab.bind(i))
		add_child(b)
		botones_tab.append(b)
		x += 152.0

	cont_fichas = PanelContainer.new()
	cont_fichas.position = Vector2(900, 12)
	add_child(cont_fichas)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	cont_fichas.add_child(fila)
	icono_ficha = TextureRect.new()
	icono_ficha.custom_minimum_size = Vector2(16, 28)
	icono_ficha.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono_ficha.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono_ficha.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila.add_child(icono_ficha)
	lbl_fichas = Label.new()
	lbl_fichas.add_theme_font_size_override("font_size", 22)
	lbl_fichas.add_theme_color_override("font_color", Color.WHITE)
	fila.add_child(lbl_fichas)

func _crear_info():
	lbl_tiempo_1 = _crear_chip(Vector2(16, 62), 430.0, "CULMINA EN")
	lbl_tiempo_2 = _crear_chip(Vector2(462, 62), 674.0, "NUEVA TIENDA EN")

func _crear_chip(pos: Vector2, ancho: float, titulo: String) -> Label:
	var chip := PanelContainer.new()
	chip.position = pos
	chip.custom_minimum_size = Vector2(ancho, 0)
	add_child(chip)
	chips.append(chip)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 0)
	chip.add_child(caja)
	caja.add_child(_etiqueta(titulo))
	var tiempo := Label.new()
	tiempo.add_theme_font_size_override("font_size", 22)
	tiempo.add_theme_color_override("font_color", Color.WHITE)
	caja.add_child(tiempo)
	return tiempo

func _crear_paneles():
	var p1 := PanelContainer.new()
	p1.position = Vector2(16, 142)
	p1.custom_minimum_size = Vector2(430, 490)
	add_child(p1)
	paneles.append(p1)
	var c1 := VBoxContainer.new()
	c1.add_theme_constant_override("separation", 10)
	p1.add_child(c1)
	lbl_titulo_cofres = Label.new()
	lbl_titulo_cofres.text = "COFRES"
	lbl_titulo_cofres.add_theme_font_size_override("font_size", 22)
	c1.add_child(lbl_titulo_cofres)
	var sc1 := ScrollContainer.new()
	sc1.custom_minimum_size = Vector2(0, 416)
	sc1.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	c1.add_child(sc1)
	grid_cofres = GridContainer.new()
	grid_cofres.columns = 2
	grid_cofres.add_theme_constant_override("h_separation", 12)
	grid_cofres.add_theme_constant_override("v_separation", 12)
	sc1.add_child(grid_cofres)

	var p2 := PanelContainer.new()
	p2.position = Vector2(462, 142)
	p2.custom_minimum_size = Vector2(674, 490)
	add_child(p2)
	paneles.append(p2)
	var c2 := VBoxContainer.new()
	c2.add_theme_constant_override("separation", 10)
	p2.add_child(c2)
	lbl_titulo_jugadores = Label.new()
	lbl_titulo_jugadores.text = "JUGADORES"
	lbl_titulo_jugadores.add_theme_font_size_override("font_size", 22)
	c2.add_child(lbl_titulo_jugadores)
	var sc2 := ScrollContainer.new()
	sc2.custom_minimum_size = Vector2(0, 416)
	sc2.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	c2.add_child(sc2)
	grid_jugadores = GridContainer.new()
	grid_jugadores.columns = 5
	grid_jugadores.add_theme_constant_override("h_separation", 8)
	grid_jugadores.add_theme_constant_override("v_separation", 8)
	sc2.add_child(grid_jugadores)

func _crear_aviso():
	lbl_aviso = Label.new()
	lbl_aviso.position = Vector2(560, 22)
	lbl_aviso.size = Vector2(330, 24)
	lbl_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_aviso.clip_text = true
	lbl_aviso.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl_aviso.z_index = 300
	lbl_aviso.modulate.a = 0.0
	lbl_aviso.add_theme_font_size_override("font_size", 15)
	add_child(lbl_aviso)

func _cambiar_tab(i: int):
	tab_actual = i
	fichas_mostradas = Partida.fichas_de(str(TABS[i]["moneda"]))
	_poner_fichas(float(fichas_mostradas))
	_aplicar_tema()
	_actualizar_tiempos()
	_construir_tab()

func _aplicar_tema():
	var color := _color_tab()
	var borde := color.darkened(0.25)

	for i in botones_tab.size():
		var c := Color(str(TABS[i]["color"]))
		if i == tab_actual:
			_estilo_boton(botones_tab[i], c.darkened(0.5), c, 12)
		else:
			_estilo_boton(botones_tab[i], C_TARJETA, C_BORDE, 12)

	var fondo := _buscar_textura(CARPETAS_FONDOS, str(TABS[tab_actual]["fondo"]))
	if fondo != null:
		fondo_img.texture = fondo
		fondo_img.visible = true
	else:
		fondo_img.visible = false
	for k in trazos.size():
		trazos[k].visible = not fondo_img.visible
		trazos[k].color = Color(color.r, color.g, color.b, 0.14 + 0.05 * k)

	for p in paneles:
		p.add_theme_stylebox_override("panel", _estilo(C_PANEL, borde, 18, 16))
	for ch in chips:
		ch.add_theme_stylebox_override("panel", _estilo(C_PANEL, borde, 14, 10))
	cont_fichas.add_theme_stylebox_override("panel", _estilo(C_PANEL, borde, 20, 8))
	icono_ficha.texture = _token_tab()
	lbl_titulo_cofres.add_theme_color_override("font_color", color)
	lbl_titulo_jugadores.add_theme_color_override("font_color", color)

func _construir_tab():
	var tab: Dictionary = TABS[tab_actual]
	for n in grid_cofres.get_children():
		grid_cofres.remove_child(n)
		n.queue_free()
	for n in grid_jugadores.get_children():
		grid_jugadores.remove_child(n)
		n.queue_free()
	for c in tab["cofres"]:
		grid_cofres.add_child(_tarjeta_cofre(c))
	for item in _jugadores_de_tab(tab):
		grid_jugadores.add_child(_tarjeta_jugador(item))

func _imagen_cofre(c: Dictionary) -> Control:
	var tex := _buscar_textura(CARPETAS_SOBRES, str(c["img"]))
	if tex != null:
		var img := TextureRect.new()
		img.texture = tex
		img.custom_minimum_size = Vector2(0, 104)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return img
	var color := _color_tab()
	var p := Panel.new()
	p.custom_minimum_size = Vector2(0, 104)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", _estilo(color.darkened(0.6), color, 12, 0))
	return p

func _chip_precio(precio: int, puede: bool) -> Control:
	var color := _color_tab()
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var chip := PanelContainer.new()
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_theme_stylebox_override("panel", _estilo(Color("#0B1330"), color if puede else Color("#FF5C5C"), 10, 5))
	fila.add_child(chip)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(h)

	var icono := TextureRect.new()
	icono.texture = _token_tab()
	icono.custom_minimum_size = Vector2(10, 18)
	icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(icono)

	var l := Label.new()
	l.text = str(precio)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", Color.WHITE if puede else Color("#FF5C5C"))
	h.add_child(l)
	return fila

func _boton_sobre_celda(celda: Control, accion: Callable):
	var color := _color_tab()
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", _estilo(Color(color.r, color.g, color.b, 0.10), color, 14, 0))
	b.add_theme_stylebox_override("pressed", _estilo(Color(color.r, color.g, color.b, 0.20), color, 14, 0))
	b.pressed.connect(accion)
	celda.add_child(b)
	b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _tarjeta_cofre(c: Dictionary) -> Control:
	var moneda := str(TABS[tab_actual]["moneda"])
	var precio: int = c["precio"]
	var puede := Partida.fichas_de(moneda) >= precio

	var celda := Control.new()
	celda.custom_minimum_size = Vector2(190, 200)

	var fondo := Panel.new()
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fondo.add_theme_stylebox_override("panel", _estilo(C_TARJETA, C_BORDE, 14, 0))
	celda.add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 4)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	celda.add_child(caja)
	caja.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)

	caja.add_child(_imagen_cofre(c))

	var nombre := Label.new()
	nombre.text = str(c["nombre"])
	nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nombre.clip_text = true
	nombre.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nombre.add_theme_font_size_override("font_size", 15)
	nombre.add_theme_color_override("font_color", Color.WHITE)
	caja.add_child(nombre)

	var texto_detalle := "%d %s  %d+" % [int(c["cartas"]), "carta" if int(c["cartas"]) == 1 else "cartas", int(c["min"])]
	if int(c.get("tab_asegurada", 0)) > 0:
		texto_detalle = "%d cartas  |  1 de %d+" % [int(c["cartas"]), int(c.get("tab_media", int(c["min"])))]
	var detalle := _etiqueta(texto_detalle)
	detalle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detalle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(detalle)

	caja.add_child(_chip_precio(precio, puede))
	_boton_sobre_celda(celda, _abrir_detalle.bind(c))
	return celda

func _carta_del_club(base: String) -> String:
	for c in Partida.todas():
		if str(c["archivo"]).get_basename() == base:
			return str(c["archivo"])
	return ""

func _jugadores_de_tab(tab: Dictionary) -> Array:
	var lista: Array = []
	var carpeta: String = str(tab["carpeta"])
	var en_venta: Array = tab.get("en_venta", [])
	for archivo in ResourceLoader.list_directory(carpeta):
		if archivo.get_extension().to_lower() not in EXTENSIONES:
			continue
		var base := archivo.get_basename()
		if not en_venta.is_empty() and not en_venta.has(base):
			continue
		var info := Partida.parsear(archivo)
		lista.append({
			"nombre": str(info["nombre"]).capitalize(),
			"tex": load(carpeta + archivo) as Texture2D,
			"precio": Partida.precio_tienda(archivo),
			"carta": _carta_del_club(base),
			"base": base,
		})
	lista.sort_custom(func(a, b): return a["precio"] < b["precio"])
	return lista

func _tarjeta_jugador(item: Dictionary) -> Control:
	var moneda := str(TABS[tab_actual]["moneda"])
	var precio: int = item["precio"]
	var carta := str(item["carta"])
	var comprada := carta != "" and Partida.tiene(carta)
	var puede := Partida.fichas_de(moneda) >= precio

	var celda := Control.new()
	celda.custom_minimum_size = Vector2(118, 200)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 4)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	celda.add_child(caja)
	caja.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var img := TextureRect.new()
	img.texture = item["tex"]
	img.custom_minimum_size = Vector2(0, 148)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if comprada or carta == "":
		img.modulate = Color(1, 1, 1, 0.45)
	caja.add_child(img)
	_poner_iconos(img, str(item["base"]))

	var nombre := Label.new()
	nombre.text = str(item["nombre"])
	nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nombre.clip_text = true
	nombre.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nombre.add_theme_font_size_override("font_size", 12)
	nombre.add_theme_color_override("font_color", Color.WHITE)
	caja.add_child(nombre)

	if comprada or carta == "":
		var estado := Label.new()
		estado.text = "EN TU CLUB" if comprada else "NO DISPONIBLE"
		estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		estado.clip_text = true
		estado.mouse_filter = Control.MOUSE_FILTER_IGNORE
		estado.add_theme_font_size_override("font_size", 12)
		estado.add_theme_color_override("font_color", Color("#4ADE80") if comprada else Color("#FFB84D"))
		caja.add_child(estado)
	else:
		caja.add_child(_chip_precio(precio, puede))

	_boton_sobre_celda(celda, _comprar_jugador.bind(item))
	return celda

func _comprar_jugador(item: Dictionary):
	if panel_resultado.visible or panel_detalle.visible or video_activo:
		return
	var carta := str(item["carta"])
	if carta == "":
		_aviso("Falta la carta en " + CARPETA_CARTAS, true)
		return
	if Partida.tiene(carta):
		_aviso("Ya tienes esta carta", true)
		return
	var moneda := str(TABS[tab_actual]["moneda"])
	if not Partida.gastar_fichas(moneda, int(item["precio"])):
		_aviso("No tienes suficientes fichas", true)
		return
	Partida.agregar_carta(carta)
	_aviso("¡Carta añadida a tu club!", false)
	_animar_fichas()
	_construir_tab()

func _comprar_cofre(c: Dictionary):
	if panel_resultado.visible or video_activo:
		return
	var moneda := str(TABS[tab_actual]["moneda"])
	var total_precio: int = int(c["precio"]) + _costo_tokens()
	if not Partida.gastar_fichas(moneda, total_precio):
		_aviso("No tienes suficientes fichas", true)
		return
	var resultado: Array = _abrir_cofre_ponderado(c)
	if resultado.is_empty():
		Partida.ganar_fichas(moneda, total_precio)
		tokens_elegidos = {}
		_aviso("No hay cartas en " + CARPETA_CARTAS, true)
		return
	_aplicar_tokens(resultado)
	for tk in TOKENS:
		var tid := str(tk["id"])
		var usados := mini(int(tokens_elegidos.get(tid, 0)), Partida.objeto("token_" + tid))
		if usados > 0:
			Partida.gastar_objeto("token_" + tid, usados)
	tokens_elegidos = {}
	var mejor := 0
	for r in resultado:
		mejor = maxi(mejor, int(r["val"]))
	if mejor >= MEDIA_VIDEO:
		await _reproducir_video(_info_video(resultado.back()))
	Misiones.registrar("cofre")
	_mostrar_resultado(resultado)

func _peso_media(m: int) -> float:
	return float(PESOS_MEDIA.get(m, PESO_MEDIA_NO_LISTADA))

func _media_de(archivo: String) -> int:
	var info: Dictionary = Partida.parsear(archivo)
	return int(info["val"])

func _bases_de_tab() -> Dictionary:
	var bases := {}
	var carpeta: String = str(TABS[tab_actual]["carpeta"])
	for archivo in ResourceLoader.list_directory(carpeta):
		if archivo.get_extension().to_lower() in EXTENSIONES:
			bases[archivo.get_basename()] = true
	return bases

func _pool_cofre(minimo: int, solo_tab: bool = false) -> Dictionary:
	var bases := _bases_de_tab() if solo_tab else {}
	var por_media := {}
	for c in Partida.todas():
		var archivo := str(c["archivo"])
		if solo_tab and not bases.has(archivo.get_basename()):
			continue
		var info: Dictionary = Partida.parsear(archivo)
		var m: int = int(info["val"])
		if m < minimo:
			continue
		if not por_media.has(m):
			por_media[m] = []
		por_media[m].append(c)
	return por_media

func _sacar_de_pool(pool: Dictionary, minimo: int) -> String:
	var medias: Array = []
	var total: float = 0.0
	for k in pool.keys():
		var m: int = int(k)
		if m >= minimo:
			medias.append(m)
			total += _peso_media(m)
	if medias.is_empty():
		return ""
	var r: float = randf() * total
	var elegida: int = int(medias[medias.size() - 1])
	for med in medias:
		r -= _peso_media(int(med))
		if r <= 0.0:
			elegida = int(med)
			break
	var lista: Array = pool[elegida]
	var carta: Dictionary = lista.pick_random()
	return str(carta["archivo"])

func _indice_menor(archivos: Array) -> int:
	var idx := 0
	var menor := 9999
	for i in archivos.size():
		var m := _media_de(str(archivos[i]))
		if m < menor:
			menor = m
			idx = i
	return idx

func _comparar_resultado(a: Dictionary, b: Dictionary) -> bool:
	if int(a["val"]) != int(b["val"]):
		return int(a["val"]) < int(b["val"])
	var ca: Dictionary = a["carta"]
	var cb: Dictionary = b["carta"]
	return str(ca["archivo"]) < str(cb["archivo"])

func _abrir_cofre_ponderado(c: Dictionary) -> Array:
	var minimo: int = int(c["min"])
	var pool: Dictionary = _pool_cofre(minimo, bool(c.get("solo_tab", false)))
	if pool.is_empty():
		return []

	var elegidas: Array = []
	for _i in int(c["cartas"]):
		elegidas.append(_sacar_de_pool(pool, minimo))

	var n_tab: int = int(c.get("tab_asegurada", 0))
	if n_tab > 0:
		var media_tab: int = int(c.get("tab_media", minimo))
		var pool_tab: Dictionary = _pool_cofre(media_tab, true)
		for i in mini(n_tab, elegidas.size()):
			var especial := _sacar_de_pool(pool_tab, media_tab)
			if especial != "":
				elegidas[i] = especial

	var cada: int = int(c.get("gar_cada", 0))
	if cada > 0:
		var media_gar: int = int(c.get("gar_media", minimo))
		var clave := _clave_contador(c)
		var contador := _leer_contador(clave)
		var hay_alta := false
		for a in elegidas:
			if _media_de(str(a)) >= media_gar:
				hay_alta = true
		if not hay_alta and contador + 1 >= cada:
			var forzada := _sacar_de_pool(pool, maxi(media_gar, minimo))
			if forzada != "":
				elegidas[_indice_menor(elegidas)] = forzada
				hay_alta = true
		_guardar_contador(clave, 0 if hay_alta else contador + 1)

	var resultado: Array = []
	for a in elegidas:
		var archivo := str(a)
		var info: Dictionary = Partida.parsear(archivo)
		var val: int = int(info["val"])
		var repetida: bool = Partida.tiene(archivo)
		if repetida:
			Partida.agregar_copia(archivo)
		else:
			Partida.agregar_carta(archivo)
		resultado.append({
			"carta": {"archivo": archivo, "nombre": str(info["nombre"])},
			"repetida": repetida,
			"reembolso": 0,
			"val": val,
			"herr": [],
		})

	resultado.sort_custom(_comparar_resultado)
	return resultado

func _clave_contador(c: Dictionary) -> String:
	return str(TABS[tab_actual]["clave"]) + "_" + str(c["id"])

func _leer_contador(clave: String) -> int:
	var cfg := ConfigFile.new()
	if cfg.load(ARCHIVO_GARANTIAS) != OK:
		return 0
	return int(cfg.get_value("contadores", clave, 0))

func _guardar_contador(clave: String, valor: int):
	var cfg := ConfigFile.new()
	cfg.load(ARCHIVO_GARANTIAS)
	cfg.set_value("contadores", clave, valor)
	cfg.save(ARCHIVO_GARANTIAS)

func _fmt_pct(p: float) -> String:
	var v: float = p * 100.0
	if v >= 10.0:
		return "%.0f%%" % v
	if v >= 1.0:
		return "%.1f%%" % v
	if v >= 0.1:
		return "%.2f%%" % v
	if v >= 0.01:
		return "%.3f%%" % v
	return "<0.01%"

func _color_prob(p: float) -> Color:
	if p < 0.01:
		return Color("#C77DFF")
	if p < 0.05:
		return Color("#F2B705")
	return Color("#E6ECFF")

func _crear_detalle():
	panel_detalle = PanelContainer.new()
	panel_detalle.z_index = 120
	panel_detalle.visible = false
	panel_detalle.custom_minimum_size = Vector2(1040, 560)
	panel_detalle.add_theme_stylebox_override("panel", _estilo(Color("#070F26"), C_BORDE, 20, 18))
	add_child(panel_detalle)

	var raiz := VBoxContainer.new()
	raiz.add_theme_constant_override("separation", 10)
	panel_detalle.add_child(raiz)

	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 12)
	raiz.add_child(cab)
	det_titulo = _texto("", 24, Color.WHITE)
	det_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(det_titulo)
	det_info = _texto("", 14, C_TEXTO_SUAVE)
	cab.add_child(det_info)

	var cuerpo := HBoxContainer.new()
	cuerpo.add_theme_constant_override("separation", 16)
	raiz.add_child(cuerpo)

	var sc_t := ScrollContainer.new()
	sc_t.custom_minimum_size = Vector2(250, 370)
	sc_t.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cuerpo.add_child(sc_t)
	var col_t := VBoxContainer.new()
	col_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_t.add_theme_constant_override("separation", 8)
	sc_t.add_child(col_t)
	col_t.add_child(_etiqueta("PROBABILIDAD POR CARTA"))
	det_tabla = GridContainer.new()
	det_tabla.columns = 3
	det_tabla.add_theme_constant_override("h_separation", 18)
	det_tabla.add_theme_constant_override("v_separation", 6)
	col_t.add_child(det_tabla)
	var nota := _etiqueta("Cada carta del sobre se sortea por separado. Si te sale una repetida, se guarda como copia y puedes venderla desde Mi plantilla.")
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nota.custom_minimum_size = Vector2(220, 0)
	col_t.add_child(nota)
	det_garantia = _texto("", 13, Color("#4ADE80"))
	det_garantia.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	det_garantia.custom_minimum_size = Vector2(220, 0)
	col_t.add_child(det_garantia)

	var sc_j := ScrollContainer.new()
	sc_j.custom_minimum_size = Vector2(740, 370)
	sc_j.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc_j.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cuerpo.add_child(sc_j)
	det_grid = GridContainer.new()
	det_grid.columns = 6
	det_grid.add_theme_constant_override("h_separation", 8)
	det_grid.add_theme_constant_override("v_separation", 10)
	sc_j.add_child(det_grid)

	var fila_tk := HBoxContainer.new()
	fila_tk.add_theme_constant_override("separation", 10)
	raiz.add_child(fila_tk)
	var t_tk := _texto("TOKENS (opcional)", 13, C_TEXTO_SUAVE)
	t_tk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila_tk.add_child(t_tk)
	for tk in TOKENS:
		fila_tk.add_child(_selector_token(tk))
	lbl_tk_total = _texto("0/%d" % MAX_TOKENS, 14, Color.WHITE)
	lbl_tk_total.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila_tk.add_child(lbl_tk_total)

	var pie := HBoxContainer.new()
	pie.alignment = BoxContainer.ALIGNMENT_END
	pie.add_theme_constant_override("separation", 12)
	raiz.add_child(pie)

	var btn_cerrar := Button.new()
	btn_cerrar.text = "CERRAR"
	btn_cerrar.custom_minimum_size = Vector2(140, 44)
	btn_cerrar.focus_mode = Control.FOCUS_NONE
	_estilo_boton(btn_cerrar, C_TARJETA, C_BORDE, 12)
	btn_cerrar.pressed.connect(_cerrar_detalle)
	pie.add_child(btn_cerrar)

	det_btn_abrir = Button.new()
	det_btn_abrir.custom_minimum_size = Vector2(260, 44)
	det_btn_abrir.focus_mode = Control.FOCUS_NONE
	det_btn_abrir.pressed.connect(_confirmar_apertura)
	pie.add_child(det_btn_abrir)

func _selector_token(tk: Dictionary) -> Control:
	var col := Color(str(tk["color"]))
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _estilo(Color("#0B1330"), col, 10, 6))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	var texto := "%s  %d%%" % [str(tk["nombre"]), roundi(float(tk["prob"]) * 100.0)]
	var l := _texto(texto, 13, col)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	h.add_child(_boton_token("-", _cambiar_token.bind(str(tk["id"]), -1)))
	var cant := _texto("0", 15, Color.WHITE)
	cant.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lbl_tk_cant[str(tk["id"])] = cant
	h.add_child(cant)
	h.add_child(_boton_token("+", _cambiar_token.bind(str(tk["id"]), 1)))
	var inv := _texto("", 11, Color(1, 1, 1, 0.6))
	inv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lbl_tk_inv[str(tk["id"])] = inv
	h.add_child(inv)
	return p

func _boton_token(txt: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(30, 28)
	b.focus_mode = Control.FOCUS_NONE
	_estilo_boton(b, C_TARJETA, C_BORDE, 8)
	b.pressed.connect(accion)
	return b

func _cambiar_token(id: String, delta: int):
	var nuevo := int(tokens_elegidos.get(id, 0)) + delta
	if nuevo < 0:
		return
	if delta > 0 and _total_tokens() >= MAX_TOKENS:
		_aviso("Máximo %d tokens por cofre" % MAX_TOKENS, true)
		return
	if delta > 0 and not Partida.FICHAS_INFINITAS and nuevo > Partida.objeto("token_" + id):
		_aviso("No te quedan tokens de ese color. Consíguelos en la Ruleta flashback", true)
		return
	tokens_elegidos[id] = nuevo
	_refrescar_tokens()

func _refrescar_tokens():
	for tk in TOKENS:
		var id := str(tk["id"])
		var lbl: Label = lbl_tk_cant[id]
		lbl.text = str(int(tokens_elegidos.get(id, 0)))
		if lbl_tk_inv.has(id):
			var inv: Label = lbl_tk_inv[id]
			inv.text = "tienes %d" % Partida.objeto("token_" + id)
	lbl_tk_total.text = "%d/%d  |  %d%%" % [_total_tokens(), MAX_TOKENS, roundi(_prob_tokens() * 100.0)]
	det_btn_abrir.text = "ABRIR COFRE  (%d)" % (int(det_cofre["precio"]) + _costo_tokens())

func _abrir_detalle(c: Dictionary):
	if panel_resultado.visible or panel_detalle.visible or video_activo:
		return
	det_cofre = c
	var color := _color_tab()

	det_titulo.text = str(c["nombre"])
	det_titulo.add_theme_color_override("font_color", color)
	det_info.text = "%d %s por sobre   |   media %d+   |   precio %d" % [int(c["cartas"]), "carta" if int(c["cartas"]) == 1 else "cartas", int(c["min"]), int(c["precio"])]
	if int(c.get("tab_asegurada", 0)) > 0:
		det_info.text = "%d cartas por sobre   |   1 carta %d+ asegurada, el resto %d+   |   precio %d" % [int(c["cartas"]), int(c.get("tab_media", int(c["min"]))), int(c["min"]), int(c["precio"])]
	tokens_elegidos = {}
	_refrescar_tokens()
	_estilo_boton(det_btn_abrir, color.darkened(0.5), color, 12)

	var cada: int = int(c.get("gar_cada", 0))
	if cada > 0:
		var media_gar: int = int(c.get("gar_media", int(c["min"])))
		var faltan: int = cada - _leer_contador(_clave_contador(c))
		if faltan <= 1:
			det_garantia.text = "GARANTÍA: ¡este sobre trae una carta %d+ asegurada!" % media_gar
		else:
			det_garantia.text = "GARANTÍA: si no sacas una carta %d+, la tendrás asegurada en %d sobres." % [media_gar, faltan]
	else:
		det_garantia.text = ""

	if bool(c.get("solo_tab", false)):
		var solo := "Solo salen jugadores de %s." % str(TABS[tab_actual]["nombre"])
		det_garantia.text = (det_garantia.text + "\n" + solo).strip_edges()

	var n_tab: int = int(c.get("tab_asegurada", 0))
	if n_tab > 0:
		var extra := "Incluye %d carta %s %d+ asegurada." % [n_tab, str(TABS[tab_actual]["nombre"]), int(c.get("tab_media", int(c["min"])))]
		det_garantia.text = (det_garantia.text + "\n" + extra).strip_edges()

	_vaciar(det_tabla)
	_vaciar(det_grid)

	var por_media: Dictionary = _pool_cofre(int(c["min"]), bool(c.get("solo_tab", false)))
	if por_media.is_empty():
		det_grid.add_child(_texto("No hay cartas de esta media en " + CARPETA_CARTAS, 14, Color("#FFB84D")))
	else:
		var medias: Array = por_media.keys()
		medias.sort()
		medias.reverse()

		var total: float = 0.0
		for m in medias:
			total += _peso_media(int(m))

		for titulo_col in ["MEDIA", "PROB.", "JUGADORES"]:
			det_tabla.add_child(_etiqueta(titulo_col))

		for m in medias:
			var lista: Array = por_media[m]
			var p_media: float = _peso_media(int(m)) / total
			var p_carta: float = p_media / float(lista.size())
			det_tabla.add_child(_texto(str(m), 18, Color.WHITE))
			det_tabla.add_child(_texto(_fmt_pct(p_media), 18, _color_prob(p_carta)))
			det_tabla.add_child(_texto(str(lista.size()), 16, C_TEXTO_SUAVE))

			lista.sort_custom(func(a, b): return str(a["archivo"]) < str(b["archivo"]))
			for carta in lista:
				det_grid.add_child(_celda_posible(carta, p_carta))

	velo.visible = true
	panel_detalle.visible = true
	var tam: Vector2 = panel_detalle.get_combined_minimum_size()
	panel_detalle.size = tam
	panel_detalle.position = (get_viewport_rect().size - tam) / 2.0

func _celda_posible(c: Dictionary, prob: float) -> Control:
	var archivo := str(c["archivo"])
	var info: Dictionary = Partida.parsear(archivo)
	var tengo: bool = Partida.tiene(archivo)

	var caja := VBoxContainer.new()
	caja.custom_minimum_size = Vector2(100, 0)
	caja.add_theme_constant_override("separation", 2)

	var img := TextureRect.new()
	img.custom_minimum_size = Vector2(100, 130)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var ruta: String = CARPETA_CARTAS + archivo
	if ResourceLoader.exists(ruta):
		img.texture = load(ruta) as Texture2D
	if tengo:
		img.modulate = Color(1, 1, 1, 0.45)
	caja.add_child(img)
	_poner_iconos(img, archivo.get_basename())

	var nombre := _texto(str(info["nombre"]).capitalize(), 11, Color("#4ADE80") if tengo else Color.WHITE)
	nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nombre.clip_text = true
	nombre.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	caja.add_child(nombre)

	var pct := _texto(_fmt_pct(prob), 13, _color_prob(prob))
	pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caja.add_child(pct)
	return caja

func _cerrar_detalle():
	panel_detalle.visible = false
	velo.visible = false

func _confirmar_apertura():
	var c: Dictionary = det_cofre
	var moneda := str(TABS[tab_actual]["moneda"])
	if Partida.fichas_de(moneda) < int(c["precio"]) + _costo_tokens():
		_aviso("No tienes suficientes fichas", true)
		return
	_cerrar_detalle()
	_comprar_cofre(c)

func _crear_resultado():
	velo = ColorRect.new()
	velo.color = Color(0, 0, 0, 0.72)
	velo.visible = false
	velo.z_index = 100
	add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	panel_resultado = PanelContainer.new()
	panel_resultado.z_index = 101
	panel_resultado.visible = false
	panel_resultado.add_theme_stylebox_override("panel", _estilo(Color("#070F26"), Color("#3CC8FF"), 20, 22))
	add_child(panel_resultado)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 16)
	panel_resultado.add_child(caja)

	var titulo := Label.new()
	titulo.text = "TU COFRE"
	titulo.add_theme_font_size_override("font_size", 20)
	titulo.add_theme_color_override("font_color", Color("#3CC8FF"))
	caja.add_child(titulo)

	fila_resultado = HBoxContainer.new()
	fila_resultado.add_theme_constant_override("separation", 14)
	fila_resultado.alignment = BoxContainer.ALIGNMENT_CENTER
	caja.add_child(fila_resultado)

	btn_continuar = Button.new()
	btn_continuar.text = "CONTINUAR"
	btn_continuar.custom_minimum_size = Vector2(0, 44)
	btn_continuar.focus_mode = Control.FOCUS_NONE
	_estilo_boton(btn_continuar, Color("#1B3A7A"), Color("#3CC8FF"), 12)
	btn_continuar.pressed.connect(_cerrar_resultado)
	caja.add_child(btn_continuar)

func _crear_celda_carta(r: Dictionary) -> Control:
	var c: Dictionary = r["carta"]
	var celda := VBoxContainer.new()
	celda.custom_minimum_size = Vector2(130, 0)
	celda.add_theme_constant_override("separation", 6)

	var img := TextureRect.new()
	img.custom_minimum_size = Vector2(130, 182)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var ruta: String = CARPETA_CARTAS + str(c["archivo"])
	if ResourceLoader.exists(ruta):
		img.texture = load(ruta)
	celda.add_child(img)
	_poner_iconos(img, str(c["archivo"]).get_basename())

	var nombre := Label.new()
	nombre.text = str(c["nombre"]).capitalize()
	nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nombre.clip_text = true
	nombre.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nombre.add_theme_font_size_override("font_size", 14)
	nombre.add_theme_color_override("font_color", Color.WHITE)
	celda.add_child(nombre)

	var estado := Label.new()
	estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	estado.add_theme_font_size_override("font_size", 13)
	if r["repetida"]:
		estado.text = "COPIA GUARDADA"
		estado.add_theme_color_override("font_color", Color("#FFB84D"))
	else:
		estado.text = "NUEVA"
		estado.add_theme_color_override("font_color", Color("#4ADE80"))
	celda.add_child(estado)
	for id in r.get("herr", []):
		var h := _herramienta(str(id))
		if h.is_empty():
			continue
		var lh := _texto("¡%s!" % str(h["nombre"]), 13, Color("#F2B705"))
		lh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		celda.add_child(lh)
	return celda

func _mostrar_resultado(resultado: Array):
	for c in fila_resultado.get_children():
		fila_resultado.remove_child(c)
		c.queue_free()
	panel_resultado.visible = true
	velo.visible = true
	btn_continuar.disabled = true

	var celdas: Array = []
	for r in resultado:
		var celda := _crear_celda_carta(r)
		celda.modulate.a = 0.0
		fila_resultado.add_child(celda)
		celdas.append(celda)

	await get_tree().process_frame
	await get_tree().process_frame
	panel_resultado.position = (get_viewport_rect().size - panel_resultado.size) / 2.0

	const T_CARTA := 0.3
	const PASO_CARTA := 0.2
	for i in celdas.size():
		var celda: Control = celdas[i]
		celda.pivot_offset = celda.size / 2.0
		celda.scale = Vector2(0.4, 0.4)
		var tc := celda.create_tween()
		tc.tween_interval(i * PASO_CARTA)
		tc.tween_property(celda, "modulate:a", 1.0, T_CARTA * 0.6)
		tc.parallel().tween_property(celda, "scale", Vector2.ONE, T_CARTA).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var total := (celdas.size() - 1) * PASO_CARTA + T_CARTA + 0.1
	get_tree().create_timer(total).timeout.connect(_habilitar_continuar)

func _habilitar_continuar():
	btn_continuar.disabled = false

func _cerrar_resultado():
	velo.visible = false
	panel_resultado.visible = false
	_animar_fichas()
	_construir_tab()

func _animar_fichas():
	if tween_fichas:
		tween_fichas.kill()
	var destino := Partida.fichas_de(str(TABS[tab_actual]["moneda"]))
	tween_fichas = create_tween()
	tween_fichas.tween_method(_poner_fichas, float(fichas_mostradas), float(destino), 0.5)

func _poner_fichas(v: float):
	fichas_mostradas = roundi(v)
	lbl_fichas.text = "∞" if Partida.FICHAS_INFINITAS else str(fichas_mostradas)

func _formato_tiempo(seg: float) -> String:
	var s := int(seg)
	var dias := floori(s / 86400.0)
	var horas := floori((s % 86400) / 3600.0)
	var minutos := floori((s % 3600) / 60.0)
	if dias > 0:
		return "%dD Y %d HORAS" % [dias, horas]
	return "%dH Y %d MIN" % [horas, minutos]

func _actualizar_tiempos():
	var clave := str(TABS[tab_actual]["clave"])
	lbl_tiempo_1.text = _formato_tiempo(Partida.tiempo_restante("tienda_actual_" + clave, 30.0 * 86400.0))
	lbl_tiempo_2.text = _formato_tiempo(Partida.tiempo_restante("tienda_nueva_" + clave, 14.0 * 86400.0))

func _aviso(texto: String, error: bool):
	lbl_aviso.text = texto
	lbl_aviso.add_theme_color_override("font_color", Color("#FFB84D") if error else Color("#4ADE80"))
	lbl_aviso.modulate.a = 1.0
	if tween_aviso:
		tween_aviso.kill()
	tween_aviso = create_tween()
	tween_aviso.tween_interval(1.8)
	tween_aviso.tween_property(lbl_aviso, "modulate:a", 0.0, 0.4)
