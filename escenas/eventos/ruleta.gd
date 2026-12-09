extends Control

const COSTE_EXTRA := 5
const PREMIOS := [
	{"tipo": "token_amarillo", "cantidad": 3, "peso": 150},
	{"tipo": "sobre80", "cantidad": 1, "peso": 150},
	{"tipo": "token_rojo", "cantidad": 1, "peso": 150},
	{"tipo": "gemas", "cantidad": 25, "peso": 100},
	{"tipo": "token_azul", "cantidad": 2, "peso": 150},
	{"tipo": "jugador", "cantidad": 1, "peso": 45},
	{"tipo": "flashback", "cantidad": 10, "peso": 150},
	{"tipo": "xp", "cantidad": 150, "peso": 100},
	{"tipo": "premium", "cantidad": 1, "peso": 5},
]
const ORDEN_TABLA := ["token_amarillo", "token_rojo", "token_azul", "flashback", "gemas", "xp", "sobre80", "jugador", "premium"]
const RAROS := ["jugador", "premium"]
const C_SEG := [Color("#3A1680"), Color("#191A5C")]

var _rueda: Control
var _btn: Button
var _lbl_info: Label
var _lbl_gemas: Label
var _girando := false
var _ultimo_seg := -1
var _ganador := -1
var _t := 0.0
var _confeti: CPUParticles2D

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	EstiloEventos.fondo(self)
	var v := EstiloEventos.raiz(self, "RULETA FLASHBACK", "UN GIRO GRATIS CADA DÍA  ·  PREMIO MÁXIMO: PASE PREMIUM DEL EVENTO", _volver)
	_lbl_gemas = EstiloEventos.monedero(v)
	var fila := HBoxContainer.new()
	fila.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fila.add_theme_constant_override("separation", 26)
	v.add_child(fila)
	var zona := Control.new()
	zona.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	zona.size_flags_stretch_ratio = 1.25
	zona.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(zona)
	_rueda = Control.new()
	_rueda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rueda.draw.connect(_dibujar_rueda)
	zona.add_child(_rueda)
	var puntero := Control.new()
	puntero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	puntero.draw.connect(func():
		var c := Vector2(puntero.size.x / 2.0, 0)
		var pts := PackedVector2Array([c + Vector2(-20, -6), c + Vector2(20, -6), c + Vector2(0, 30)])
		puntero.draw_colored_polygon(pts, EstiloEventos.C_ORO)
		pts.append(pts[0])
		puntero.draw_polyline(pts, Color.WHITE, 2.0, true))
	zona.add_child(puntero)
	zona.resized.connect(func():
		var lado := minf(zona.size.x, zona.size.y) - 20.0
		_rueda.size = Vector2(lado, lado)
		_rueda.position = (zona.size - _rueda.size) / 2.0
		_rueda.pivot_offset = _rueda.size / 2.0
		puntero.size = Vector2(60, 40)
		puntero.position = Vector2(zona.size.x / 2.0 - 30, _rueda.position.y - 4))
	var der := VBoxContainer.new()
	der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	der.alignment = BoxContainer.ALIGNMENT_CENTER
	der.add_theme_constant_override("separation", 10)
	fila.add_child(der)
	der.add_child(_tabla())
	_lbl_info = EstiloEventos.label("", 13, EstiloEventos.C_LILA, false, HORIZONTAL_ALIGNMENT_CENTER)
	_lbl_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_info.custom_minimum_size = Vector2(0, 36)
	der.add_child(_lbl_info)
	_btn = EstiloEventos.boton("", EstiloEventos.C_MORADO, _girar, 21)
	_btn.custom_minimum_size = Vector2(0, 58)
	_btn.set_meta("sin_sonido", true)
	der.add_child(_btn)
	_confeti = CPUParticles2D.new()
	_confeti.emitting = false
	_confeti.one_shot = true
	_confeti.amount = 90 if Config.efectos_medios() else 30
	_confeti.lifetime = 1.6
	_confeti.explosiveness = 0.9
	_confeti.direction = Vector2(0, -1)
	_confeti.spread = 70.0
	_confeti.initial_velocity_min = 260.0
	_confeti.initial_velocity_max = 520.0
	_confeti.gravity = Vector2(0, 600)
	_confeti.scale_amount_min = 4.0
	_confeti.scale_amount_max = 8.0
	var g := Gradient.new()
	g.colors = PackedColorArray([Color("#F2B705"), Color("#C9A8FF"), Color("#3FD8E2"), Color("#FF5A9E")])
	_confeti.color_initial_ramp = g
	add_child(_confeti)
	_actualizar_boton()
	await get_tree().process_frame
	EstiloEventos.entrada([zona, der])

static func porcentaje(peso: int) -> String:
	var p := peso / 10.0
	if is_equal_approx(p, roundf(p)):
		return "%d %%" % int(p)
	return ("%.1f %%" % p).replace(".", ",")

func _peso(tipo: String) -> int:
	for p in PREMIOS:
		if p["tipo"] == tipo:
			return int(p["peso"])
	return 0

func _cantidad(tipo: String) -> int:
	for p in PREMIOS:
		if p["tipo"] == tipo:
			return int(p["cantidad"])
	return 1

func _tabla() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", EstiloEventos.estilo(Color(0.05, 0.03, 0.14, 0.92), Color(EstiloEventos.C_MORADO, 0.6), 20, 2, 14))
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 3)
	p.add_child(pv)
	var cab := HBoxContainer.new()
	cab.add_child(EstiloEventos.label("PREMIOS", 17, Color.WHITE, true))
	var hueco := Control.new()
	hueco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(hueco)
	cab.add_child(EstiloEventos.label("PROBABILIDAD", 11, EstiloEventos.C_LILA))
	pv.add_child(cab)
	for tipo in ORDEN_TABLA:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var raro: bool = tipo in RAROS
		h.add_child(EstiloEventos.imagen(str(Premios.TIPOS[tipo]["img"]), Vector2(30, 30)))
		var n := EstiloEventos.label(Premios.nombre(tipo, _cantidad(tipo)), 14, Premios.color(tipo).lightened(0.35) if raro else Color.WHITE, raro)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(n)
		h.add_child(EstiloEventos.label(porcentaje(_peso(tipo)), 14, EstiloEventos.C_ORO if raro else EstiloEventos.C_LILA, true, HORIZONTAL_ALIGNMENT_RIGHT))
		pv.add_child(h)
	return p

func _process(delta: float):
	_t += delta
	_rueda.queue_redraw()
	if _girando:
		var n := PREMIOS.size()
		var paso := TAU / n
		var ang := fposmod(-_rueda.rotation + paso / 2.0, TAU)
		var seg := int(ang / paso) % n
		if seg != _ultimo_seg:
			_ultimo_seg = seg
			Sonidos.tocar("click", false, -8.0, 1.3)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if not _girando:
			_volver()

func _volver():
	Transicion.ir("res://escenas/eventos/eventos.tscn")

func _actualizar_boton():
	var gratis := EventosDatos.ruleta_gratis()
	_btn.text = "GIRAR GRATIS" if gratis else "GIRAR  ·  %d TOKENS FLASHBACK" % COSTE_EXTRA
	_lbl_info.text = ("Tienes un giro gratis disponible hoy. Cada giro suma %d XP al pase." % PaseEvento.XP_GIRO) if gratis else "Ya usaste el giro gratis de hoy. Vuelve mañana o gira con tokens flashback."
	_btn.disabled = _girando
	_lbl_gemas.text = str(Partida.objeto("gemas"))

func _dibujar_rueda():
	var s := _rueda.size
	var c := s / 2.0
	var r := minf(s.x, s.y) / 2.0
	if r < 20.0:
		return
	var n := PREMIOS.size()
	var paso := TAU / n
	_rueda.draw_circle(c, r, EstiloEventos.C_ORO)
	_rueda.draw_circle(c, r - 6, Color("#120A30"))
	var f := _rueda.get_theme_default_font()
	for i in n:
		var a0 := -PI / 2.0 + i * paso - paso / 2.0
		var a1 := a0 + paso
		var pts := PackedVector2Array([c])
		for k in 17:
			var a := lerpf(a0, a1, k / 16.0)
			pts.append(c + Vector2(cos(a), sin(a)) * (r - 14))
		var pr: Dictionary = PREMIOS[i]
		var tipo := str(pr["tipo"])
		var raro: bool = tipo in RAROS
		var col: Color = C_SEG[i % 2].lerp(Premios.color(tipo), 0.45 if raro else 0.16)
		if i == _ganador:
			col = col.lerp(Color.WHITE, 0.18 + 0.12 * sin(_t * 8.0))
		_rueda.draw_colored_polygon(pts, col)
		_rueda.draw_line(c, c + Vector2(cos(a0), sin(a0)) * (r - 14), Color(EstiloEventos.C_ORO, 0.85), 3.0, true)
		var am := (a0 + a1) / 2.0
		_rueda.draw_set_transform(c + Vector2(cos(am), sin(am)) * (r * 0.6), am + PI / 2.0, Vector2.ONE)
		var tex := Premios.textura(tipo)
		var t := r * 0.25
		if tex:
			var asp := tex.get_size()
			var tam := Vector2(t, t * asp.y / asp.x) if asp.x >= asp.y else Vector2(t * asp.x / asp.y, t)
			_rueda.draw_texture_rect(tex, Rect2(-tam / 2.0 - Vector2(0, t * 0.08), tam), false)
		var txt := Premios.corto(tipo, int(pr["cantidad"]))
		var fs := int(r * (0.065 if txt.length() > 5 else 0.085))
		var ancho := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var base := Vector2(-ancho / 2.0, t * 0.5 + fs + 2)
		_rueda.draw_string_outline(f, base, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.6))
		_rueda.draw_string(f, base, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, EstiloEventos.C_ORO if raro else Color.WHITE)
		_rueda.draw_set_transform_matrix(Transform2D.IDENTITY)
	for k in 27:
		var a := k * TAU / 27.0
		var encendida := (int(_t * 6.0) + k) % 2 == 0 if Config.animaciones else true
		_rueda.draw_circle(c + Vector2(cos(a), sin(a)) * (r - 7), 4.0, Color.WHITE if encendida else Color(1, 1, 1, 0.3))
	_rueda.draw_circle(c, r * 0.17, EstiloEventos.C_ORO)
	_rueda.draw_circle(c, r * 0.15, Color("#1A0B40"))
	var logo := EstiloPMS.logo()
	if logo:
		var w := r * 0.26
		_rueda.draw_texture_rect(logo, Rect2(c - Vector2(w, w * 0.25) / 2.0, Vector2(w, w * 0.25)), false)

static func elegir(azar: int) -> int:
	var total := 0
	for p in PREMIOS:
		total += int(p["peso"])
	var x := posmod(azar, total)
	for i in PREMIOS.size():
		x -= int(PREMIOS[i]["peso"])
		if x < 0:
			return i
	return 0

func _girar():
	if _girando:
		return
	if EventosDatos.ruleta_gratis():
		EventosDatos.gastar_giro_gratis()
	elif not Partida.gastar_fichas("violeta", COSTE_EXTRA):
		Sonidos.tocar("error")
		_lbl_info.text = "No tienes tokens flashback suficientes."
		return
	_girando = true
	_ganador = -1
	_actualizar_boton()
	Musica.bajar()
	var n := PREMIOS.size()
	var gana := elegir(randi())
	var paso := TAU / n
	var destino := -(gana * paso) + randf_range(-paso * 0.38, paso * 0.38)
	var actual := _rueda.rotation
	var base := actual - fposmod(actual, TAU)
	var final := base - TAU * 6.0 + destino
	var tw := create_tween()
	tw.tween_property(_rueda, "rotation", final, 5.2 if Config.animaciones else 0.6).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	await tw.finished
	_rueda.rotation = fposmod(_rueda.rotation, TAU)
	_girando = false
	_ganador = gana
	Musica.restaurar()
	Misiones.registrar("ruleta")
	PaseEvento.ganar_xp(PaseEvento.XP_GIRO)
	await _premio(PREMIOS[gana])
	_actualizar_boton()

func _premio(pr: Dictionary):
	var tipo := str(pr["tipo"])
	var r := Premios.dar(tipo, int(pr["cantidad"]))
	var raro: bool = tipo in RAROS or bool(r["carta"])
	Sonidos.tocar("victoria")
	Config.vibrar(120 if raro else 60)
	_confeti.position = Vector2(size.x / 2.0, size.y * 0.6)
	_confeti.amount = (160 if raro else 90) if Config.efectos_medios() else 30
	_confeti.restart()
	await EstiloEventos.modal_premio(self, r, Premios.color(tipo), "PROBABILIDAD  %s" % porcentaje(int(pr["peso"])), raro)
