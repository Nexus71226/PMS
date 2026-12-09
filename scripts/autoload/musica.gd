extends Node

signal cancion_cambiada(titulo: String)

const CARPETA := "res://recursos/audio/musica/"
const EXTENSIONES := ["mp3", "ogg", "wav"]
const BUS := "Musica"
const VOLUMEN_DB := -2.5
const PERFILES := {
	"menu": 0.0, "pantalla_carga": -1.5, "carrera": -2.5, "online": -2.5, "eventos": -3.0, "desafios": -3.0,
	"tienda": -5.0, "carrera_jugador": -5.0, "carrera_dt": -6.0, "plantilla": -6.5, "carrera_hub": -7.0, "partido_rapido": -8.0,
}
const CORTE_ABIERTO := 20500.0
const CORTE_AMORTIGUADO := 1100.0
const VOLUMEN_BAJO_DB := -22.0
const SILENCIO_DB := -60.0
const T_FUNDIDO_ENTRADA := 1.5
const MOSTRAR_TITULO := true

var _player: AudioStreamPlayer
var _canciones: PackedStringArray = []
var _orden: Array[int] = []
var _pos := -1
var _iniciada := false
var _bajada := false
var _tw: Tween
var _volumen := 1.0
var _pedida := ""
var _perfil := 0.0
var _escena: Node
var _filtro: AudioEffectLowPassFilter
var _tw_filtro: Tween
var _amortiguado := 0
var _sin_avisos := false
var _repetir := false
var _cambiando := false

var _aviso: PanelContainer
var _lbl_aviso: Label
var _tw_aviso: Tween

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	_asegurar_bus()
	_player = AudioStreamPlayer.new()
	_player.bus = BUS
	_player.volume_db = SILENCIO_DB
	_player.finished.connect(_al_terminar)
	add_child(_player)
	_volumen = clampf(float(Ajustes.leer("audio", "musica", 1.0)), 0.0, 1.0)
	_repetir = bool(Ajustes.leer("audio", "repetir", false))
	var bus := AudioServer.get_bus_index(BUS)
	_filtro = AudioEffectLowPassFilter.new()
	_filtro.cutoff_hz = CORTE_ABIERTO
	AudioServer.add_bus_effect(bus, _filtro, 0)
	_listar_canciones()
	_crear_aviso()

func lista() -> PackedStringArray:
	var t := PackedStringArray()
	for r in _canciones:
		t.append(_titulo(r))
	return t

func indice_actual() -> int:
	if _pos < 0 or _pos >= _orden.size():
		return -1
	return _orden[_pos]

func sonando() -> bool:
	return _player.playing and not _player.stream_paused

func progreso() -> Vector2:
	if _player.stream == null:
		return Vector2.ZERO
	return Vector2(_player.get_playback_position(), _player.stream.get_length())

func get_repetir() -> bool:
	return _repetir

func set_repetir(v: bool):
	_repetir = v
	Ajustes.guardar("audio", "repetir", v)

func alternar_pausa():
	if not _iniciada:
		iniciar()
		return
	_player.stream_paused = not _player.stream_paused

func reproducir_indice(i: int):
	if i < 0 or i >= _canciones.size():
		return
	if not _iniciada:
		_iniciada = true
	if _orden.is_empty():
		_barajar()
	var j := _orden.find(i)
	if _pos < 0:
		_pos = 0
	if j != -1 and j != _pos:
		_orden[j] = _orden[_pos]
	_orden[_pos] = i
	_cambiar_suave()

func anterior():
	if _canciones.is_empty():
		return
	_pos = (_pos - 1 + _orden.size()) % _orden.size()
	_cambiar_suave()

func siguiente_suave():
	if _canciones.is_empty():
		return
	_pos += 1
	if _pos >= _orden.size():
		_barajar()
	_cambiar_suave()

func _cambiar_suave():
	if _cambiando:
		return
	_cambiando = true
	_player.stream_paused = false
	if _player.playing:
		if _tw and _tw.is_valid():
			_tw.kill()
		_tw = create_tween()
		_tw.tween_property(_player, "volume_db", SILENCIO_DB, 0.35)
		await _tw.finished
	_cambiando = false
	_reproducir_actual()

func _al_terminar():
	if _repetir:
		_reproducir_actual()
	else:
		siguiente()

func preparar():
	if _iniciada or _canciones.is_empty() or not _orden.is_empty():
		return
	_barajar()
	_pedir(_canciones[_orden[0]])

func progreso_preparada() -> float:
	if _pedida == "":
		return 1.0
	var p := [0.0]
	var estado := ResourceLoader.load_threaded_get_status(_pedida, p)
	if estado == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return float(p[0])
	return 1.0

func iniciar():
	if _iniciada or _canciones.is_empty():
		return
	_iniciada = true
	if _orden.is_empty():
		_barajar()
	_reproducir_actual()

func siguiente():
	if _canciones.is_empty():
		return
	_pos += 1
	if _pos >= _orden.size():
		_barajar()
	_reproducir_actual()

func _process(_delta: float):
	var e := get_tree().current_scene
	if e == _escena:
		return
	_escena = e
	var nombre := e.scene_file_path.get_file().get_basename() if e else ""
	var nuevo := float(PERFILES.get(nombre, -4.0))
	if not is_equal_approx(nuevo, _perfil):
		_perfil = nuevo
		if _iniciada:
			_fundir_a(_db_objetivo(), 1.2)

func amortiguar(activo: bool):
	_amortiguado = maxi(0, _amortiguado + (1 if activo else -1))
	var objetivo := CORTE_AMORTIGUADO if _amortiguado > 0 else CORTE_ABIERTO
	if _tw_filtro and _tw_filtro.is_valid():
		_tw_filtro.kill()
	_tw_filtro = create_tween()
	_tw_filtro.tween_method(func(v: float): _filtro.cutoff_hz = v, _filtro.cutoff_hz, objetivo, 0.6 if activo else 0.9).set_trans(Tween.TRANS_SINE)

func ocultar_avisos(ocultar: bool):
	_sin_avisos = ocultar
	if ocultar and _aviso:
		_aviso.modulate.a = 0.0

func pausar():
	_player.stream_paused = true

func reanudar():
	_player.stream_paused = false

func bajar():
	_bajada = true
	_fundir_a(_db_objetivo(), 0.4)

func restaurar():
	_bajada = false
	_fundir_a(_db_objetivo(), 0.8)

func set_volumen(v: float):
	_volumen = clampf(v, 0.0, 1.0)
	_fundir_a(_db_objetivo(), 0.1)
	Ajustes.guardar("audio", "musica", _volumen)

func get_volumen() -> float:
	return _volumen

func titulo_actual() -> String:
	if _pos < 0 or _pos >= _orden.size():
		return ""
	return _titulo(_canciones[_orden[_pos]])

func _asegurar_bus():
	if AudioServer.get_bus_index(BUS) != -1:
		return
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, BUS)
	AudioServer.set_bus_send(i, "Master")

func _listar_canciones():
	_canciones.clear()
	for archivo in ResourceLoader.list_directory(CARPETA):
		if str(archivo).get_extension().to_lower() in EXTENSIONES:
			_canciones.append(CARPETA + str(archivo))
	_canciones.sort()

func _barajar():
	var ultima := _orden[_pos] if _pos >= 0 and _pos < _orden.size() else -1
	_orden.clear()
	for i in _canciones.size():
		_orden.append(i)
	_orden.shuffle()
	if _orden.size() > 1 and _orden[0] == ultima:
		_orden.push_back(_orden.pop_front())
	_pos = 0

func _pedir(ruta: String):
	if ResourceLoader.load_threaded_request(ruta) == OK:
		_pedida = ruta

func _reproducir_actual():
	var ruta := _canciones[_orden[_pos]]
	var stream: AudioStream = null
	if ruta == _pedida:
		stream = ResourceLoader.load_threaded_get(ruta) as AudioStream
	_pedida = ""
	if stream == null:
		stream = load(ruta) as AudioStream
	if stream == null:
		push_warning("Musica: no se pudo cargar " + ruta)
		siguiente.call_deferred()
		return
	if "loop" in stream:
		stream.set("loop", false)
	_player.stream = stream
	_player.volume_db = SILENCIO_DB
	_player.play()
	_fundir_a(_db_objetivo(), T_FUNDIDO_ENTRADA)
	var t := _titulo(ruta)
	cancion_cambiada.emit(t)
	_mostrar_titulo(t)
	if _pos + 1 < _orden.size() and _canciones.size() > 1:
		_pedir(_canciones[_orden[_pos + 1]])

func _db_objetivo() -> float:
	if _volumen <= 0.001:
		return SILENCIO_DB
	return (VOLUMEN_BAJO_DB if _bajada else VOLUMEN_DB + _perfil) + linear_to_db(_volumen)

func _fundir_a(db: float, t: float):
	if _tw and _tw.is_valid():
		_tw.kill()
	_tw = create_tween()
	_tw.tween_property(_player, "volume_db", db, t).set_trans(Tween.TRANS_SINE)

const ACENTOS := {"Prorroga": "Prórroga", "Al Limite": "Al Límite", "Ultimo Minuto": "Último Minuto"}

func _titulo(ruta: String) -> String:
	var t := ruta.get_file().get_basename().strip_edges()
	for k in ACENTOS:
		t = t.replace(k, ACENTOS[k])
	return t

func _crear_aviso():
	var capa := CanvasLayer.new()
	capa.layer = 90
	add_child(capa)
	_aviso = PanelContainer.new()
	_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.01, 0.06, 0.08, 0.82)
	st.border_color = Color(0.25, 0.85, 0.89, 0.6)
	st.border_width_left = 3
	st.set_corner_radius_all(10)
	st.content_margin_left = 14
	st.content_margin_right = 16
	st.content_margin_top = 6
	st.content_margin_bottom = 6
	_aviso.add_theme_stylebox_override("panel", st)
	_aviso.modulate.a = 0.0
	capa.add_child(_aviso)
	_lbl_aviso = Label.new()
	_lbl_aviso.add_theme_font_size_override("font_size", 13)
	_lbl_aviso.add_theme_color_override("font_color", Color("#CFF6F8"))
	_aviso.add_child(_lbl_aviso)
	_aviso.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_aviso.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_aviso.position = Vector2(16, 0)

func _mostrar_titulo(t: String):
	if not MOSTRAR_TITULO or _sin_avisos:
		return
	_lbl_aviso.text = "♪   " + t
	_aviso.reset_size()
	var alto := _aviso.get_viewport_rect().size.y
	var y := alto - _aviso.size.y - 14.0
	if _tw_aviso and _tw_aviso.is_valid():
		_tw_aviso.kill()
	_aviso.position = Vector2(-_aviso.size.x, y)
	_tw_aviso = create_tween()
	_tw_aviso.set_parallel(true)
	_tw_aviso.tween_property(_aviso, "modulate:a", 1.0, 0.4)
	_tw_aviso.tween_property(_aviso, "position:x", 16.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tw_aviso.chain().tween_interval(3.5)
	_tw_aviso.chain().tween_property(_aviso, "modulate:a", 0.0, 0.8)

func _notification(what):
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_player.stream_paused = true
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_player.stream_paused = false
