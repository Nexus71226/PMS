extends Control

const VIDEO := "res://recursos/video/intro_zero_studios.ogv"
const SIGUIENTE := "res://escenas/intro/pantalla_carga.tscn"
const C_FONDO := Color(0.937, 0.937, 0.937)
const DURACION_MAX := 9.0

var _video: VideoStreamPlayer
var _velo: ColorRect
var _saliendo := false
var _puede_saltar := false
var _tiempo := 0.0

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var fondo := ColorRect.new()
	fondo.color = C_FONDO
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_velo = ColorRect.new()
	_velo.color = Color(0, 0, 0, 0)
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ResourceLoader.load_threaded_request(SIGUIENTE)
	_puede_saltar = Ajustes.leer("intro", "vista", false)
	var stream: VideoStream = load(VIDEO) if ResourceLoader.exists(VIDEO) else null
	if stream == null:
		add_child(_velo)
		_velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_salir.call_deferred()
		return
	_video = VideoStreamPlayer.new()
	_video.stream = stream
	_video.expand = true
	_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_video.bus = "Master"
	add_child(_video)
	add_child(_velo)
	_velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_video.finished.connect(_al_terminar)
	resized.connect(_encajar)
	_encajar()
	_video.play()

func _encajar():
	if _video == null:
		return
	var tex := _video.get_video_texture()
	var aspecto := 16.0 / 9.0
	if tex and tex.get_height() > 0:
		aspecto = float(tex.get_width()) / float(tex.get_height())
	var ancho := size.x
	var alto := ancho / aspecto
	if alto < size.y:
		alto = size.y
		ancho = alto * aspecto
	_video.size = Vector2(ancho, alto)
	_video.position = (size - _video.size) / 2.0

func _process(delta: float):
	_tiempo += delta
	if _tiempo < 0.25:
		_encajar()
	if not _saliendo and _tiempo > DURACION_MAX:
		_salir()

func _gui_input(event: InputEvent):
	var toque: bool = (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed)
	if toque and _puede_saltar and _tiempo > 0.6:
		_salir()

func _al_terminar():
	Ajustes.guardar("intro", "vista", true)
	_salir()

func _salir():
	if _saliendo:
		return
	_saliendo = true
	var tw := create_tween()
	tw.tween_property(_velo, "color:a", 1.0, 0.35)
	if _video and _video.is_playing():
		tw.parallel().tween_property(_video, "volume_db", -40.0, 0.35)
	await tw.finished
	if _video:
		_video.stop()
	var escena: PackedScene = null
	if ResourceLoader.load_threaded_get_status(SIGUIENTE) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		escena = ResourceLoader.load_threaded_get(SIGUIENTE) as PackedScene
	if escena == null:
		escena = load(SIGUIENTE)
	get_tree().change_scene_to_packed(escena)
