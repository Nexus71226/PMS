extends CanvasLayer

signal escena_cambiada

const T_ENTRADA := 0.34
const T_MEDIO := 0.12
const T_SALIDA := 0.4
const CAPAS := [Color("#3FD8E2"), Color("#0B3A44"), Color("#04151C")]

var _cortina: Control
var _logo: TextureRect
var _destello: ColorRect
var _ocupado := false
var _modo := 0
var _p := 0.0

func _ready():
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_cortina = Control.new()
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cortina.visible = false
	_cortina.draw.connect(_dibujar)
	add_child(_cortina)
	_cortina.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_logo = TextureRect.new()
	_logo.texture = EstiloPMS.logo()
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_logo.modulate.a = 0.0
	_cortina.add_child(_logo)
	_logo.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_logo.offset_left = -120
	_logo.offset_right = 120
	_logo.offset_top = -30
	_logo.offset_bottom = 30
	_logo.pivot_offset = Vector2(120, 30)
	_destello = ColorRect.new()
	_destello.color = Color(1, 1, 1, 0)
	_destello.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cortina.add_child(_destello)
	_destello.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_tree().node_added.connect(_nuevo_nodo)

func ocupado() -> bool:
	return _ocupado

func _suave(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0)

func _dibujar():
	var w := _cortina.size.x
	var h := _cortina.size.y
	if not Config.animaciones:
		_cortina.draw_rect(Rect2(0, 0, w, h), Color(CAPAS[2], _p if _modo == 0 else 1.0 - _p))
		return
	var inc := h * 0.38
	for i in CAPAS.size():
		var retraso := (0.0 if _modo == 0 else 0.16) + i * 0.08 * (1.0 if _modo == 0 else -1.0)
		var t := _suave((_p - maxf(retraso, 0.0)) / (1.0 - 0.16))
		var izq: float
		var der: float
		if _modo == 0:
			izq = -inc - 60.0
			der = lerpf(-inc - 60.0, w + inc + 60.0, t)
		else:
			izq = lerpf(-inc - 60.0, w + inc + 60.0, t)
			der = w + inc + 60.0
		if der <= izq:
			continue
		_cortina.draw_colored_polygon(PackedVector2Array([Vector2(izq + inc, 0), Vector2(der + inc, 0), Vector2(der, h), Vector2(izq, h)]), CAPAS[i])
	var frente_t := _suave(_p)
	var fx := lerpf(-inc, w + inc, frente_t)
	if _p > 0.02 and _p < 0.98:
		_cortina.draw_colored_polygon(PackedVector2Array([Vector2(fx + inc - 2, 0), Vector2(fx + inc + 3, 0), Vector2(fx + 3, h), Vector2(fx - 2, h)]), Color(1, 1, 1, 0.5))

func _animar(modo: int, dur: float):
	_modo = modo
	var tw := create_tween()
	tw.tween_method(func(v: float):
		_p = v
		_cortina.queue_redraw(), 0.0, 1.0, dur)
	await tw.finished

func _nuevo_nodo(n: Node):
	if n is BaseButton and n.get_parent() != self and not n.has_meta("sin_efecto") and not n.has_meta("_con_efecto"):
		n.set_meta("_con_efecto", true)
		n.button_down.connect(_pulsar.bind(n, true))
		n.button_up.connect(_pulsar.bind(n, false))

func _pulsar(b: BaseButton, abajo: bool):
	if not Config.animaciones or not is_instance_valid(b) or not b.is_inside_tree() or b.has_meta("sin_efecto"):
		return
	if b.has_meta("_tw_pulsar"):
		var viejo = b.get_meta("_tw_pulsar")
		if viejo is Tween and viejo.is_valid():
			viejo.kill()
	b.pivot_offset = b.size / 2.0
	var tw := b.create_tween()
	b.set_meta("_tw_pulsar", tw)
	if abajo:
		var lado := maxf(minf(b.size.x, b.size.y), 1.0)
		var f := 1.0 - clampf(10.0 / lado, 0.03, 0.08)
		tw.tween_property(b, "scale", Vector2(f, f), 0.07).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_property(b, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func ir(ruta: String):
	if _ocupado:
		return
	if not ResourceLoader.exists(ruta):
		push_error("Transicion: no existe la escena " + ruta)
		return
	ResourceLoader.load_threaded_request(ruta)
	await _cambiar(func():
		var p := [0.0]
		while ResourceLoader.load_threaded_get_status(ruta, p) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await get_tree().process_frame
		var escena := ResourceLoader.load_threaded_get(ruta) as PackedScene
		if escena:
			get_tree().change_scene_to_packed(escena)
		else:
			get_tree().change_scene_to_file(ruta))

func ir_escena(escena: PackedScene):
	if _ocupado or escena == null:
		return
	await _cambiar(func(): get_tree().change_scene_to_packed(escena))

func _escena_control() -> Control:
	return get_tree().current_scene as Control

func _cambiar(accion: Callable):
	_ocupado = true
	var anim := Config.animaciones
	Sonidos.tocar("transicion", false, -5.0)
	_cortina.visible = true
	_cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	_p = 0.0
	var vieja := _escena_control()
	if anim and vieja:
		vieja.pivot_offset = vieja.size / 2.0
		var tz := vieja.create_tween().set_parallel(true)
		tz.tween_property(vieja, "scale", Vector2(1.04, 1.04), T_ENTRADA).set_trans(Tween.TRANS_SINE)
		tz.tween_property(vieja, "modulate", Color(0.55, 0.6, 0.62), T_ENTRADA)
	_logo.scale = Vector2(0.7, 0.7)
	if anim:
		var tl := create_tween().set_parallel(true)
		tl.tween_property(_logo, "modulate:a", 1.0, 0.16).set_delay(T_ENTRADA * 0.6)
		tl.tween_property(_logo, "scale", Vector2.ONE, 0.38).set_delay(T_ENTRADA * 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tl.tween_property(_destello, "color:a", 0.12, 0.06).set_delay(T_ENTRADA * 0.95)
		tl.chain().tween_property(_destello, "color:a", 0.0, 0.2)
	await _animar(0, T_ENTRADA if anim else 0.12)
	await accion.call()
	await get_tree().process_frame
	var nueva := _escena_control()
	if anim and nueva:
		nueva.pivot_offset = nueva.size / 2.0
		nueva.scale = Vector2(0.97, 0.97)
	await get_tree().create_timer(T_MEDIO if anim else 0.02).timeout
	escena_cambiada.emit()
	if anim:
		create_tween().tween_property(_logo, "modulate:a", 0.0, 0.12)
		if nueva and is_instance_valid(nueva):
			nueva.create_tween().tween_property(nueva, "scale", Vector2.ONE, T_SALIDA + 0.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await _animar(1, T_SALIDA if anim else 0.15)
	_cortina.visible = false
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_logo.modulate.a = 0.0
	_ocupado = false
