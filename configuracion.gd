extends Node

signal idioma_cambiado 

const RUTA_ARCHIVO = "user://config.save"

var musica_val: int = 80
var sfx_val: int = 80
var idioma: String = "es"

var reproductor_musica: AudioStreamPlayer
var stream_menu = preload("res://Music.mp3") 

func _ready() -> void:
	reproductor_musica = AudioStreamPlayer.new()
	reproductor_musica.stream = stream_menu
	reproductor_musica.bus = "Music"
	add_child(reproductor_musica)
	
	cargar_configuracion()
	aplicar_volumenes()

func cambiar_idioma(nuevo_idioma: String) -> void:
	if idioma != nuevo_idioma:
		idioma = nuevo_idioma
		guardar_configuracion()
		idioma_cambiado.emit() 

func guardar_configuracion() -> void:
	var archivo = FileAccess.open(RUTA_ARCHIVO, FileAccess.WRITE)
	if archivo:
		var datos = {
			"musica": musica_val,
			"sfx": sfx_val,
			"idioma": idioma
		}
		archivo.store_var(datos)
		archivo.close()

func cargar_configuracion() -> void:
	if FileAccess.file_exists(RUTA_ARCHIVO):
		var archivo = FileAccess.open(RUTA_ARCHIVO, FileAccess.READ)
		if archivo:
			var datos = archivo.get_var()
			if datos is Dictionary:
				musica_val = datos.get("musica", 80)
				sfx_val = datos.get("sfx", 80)
				idioma = datos.get("idioma", "es")
			else:
				musica_val = datos if datos != null else 80
				if not archivo.eof_reached():
					sfx_val = archivo.get_var()
			archivo.close()
	aplicar_volumenes()

func aplicar_volumenes() -> void:
	var idx_music = AudioServer.get_bus_index("Music")
	if idx_music != -1:
		AudioServer.set_bus_mute(idx_music, musica_val == 0)
		if musica_val > 0:
			AudioServer.set_bus_volume_db(idx_music, linear_to_db(musica_val / 100.0))
			
	var idx_sfx = AudioServer.get_bus_index("SFX")
	if idx_sfx != -1:
		AudioServer.set_bus_mute(idx_sfx, sfx_val == 0)
		if sfx_val > 0:
			AudioServer.set_bus_volume_db(idx_sfx, linear_to_db(sfx_val / 100.0))

func reproducir_musica_menu() -> void:
	if not reproductor_musica.playing:
		reproductor_musica.volume_db = -80.0
		reproductor_musica.play()
	
	var target_db = linear_to_db(musica_val / 100.0) if musica_val > 0 else -80.0
	var tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(reproductor_musica, "volume_db", target_db, 1.5)

func detener_musica_menu() -> void:
	if reproductor_musica.playing:
		var tween = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
		tween.tween_property(reproductor_musica, "volume_db", -80.0, 1.0)
		tween.tween_callback(reproductor_musica.stop)
