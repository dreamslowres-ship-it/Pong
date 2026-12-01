extends Control

var paginas = [
	{ "titulo": "MÚSICA", "bus": "Music" },
	{ "titulo": "SFX", "bus": "SFX" },
	{ "titulo": "SOBRE", "bus": "" },
	{ "titulo": "IDIOMA", "bus": "" }
]

var indice_pagina: int = 0
var musica_val: int = 80
var sfx_val: int = 80

var arrastrando: bool = false
var ultimo_lado_idioma: int = 0

@export var btn_izquierdo: Button
@export var btn_derecho: Button

@onready var texto_seccion: Label = $VBoxContainer/TextoSeccion
@onready var texto_creditos: RichTextLabel = $VBoxContainer/TextoCreditos
@onready var boton_volver = $BotonVolver

@onready var area_tactil_barra: Control = $CAPA/AreaTactilB 
@onready var area21: Control = $CAPA/area2

@onready var contenedor_visual: Control = $ContenedorVisual
@onready var sprite_barra: AnimatedSprite2D = $ContenedorVisual/AnimatedSprite2D
@onready var texto_porcentaje: Label = $Porcentajes

const RUTA_FUENTE_EMOJI = "res://DotGothic16-Regular.ttf"
const RUTA_fuente_tipografia ="res://Grows.ttf"

func _ready() -> void:
	musica_val = Configuracion.musica_val
	sfx_val = Configuracion.sfx_val
	
	if texto_creditos:
		texto_creditos.bbcode_enabled = true
		texto_creditos.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		texto_creditos.autowrap_mode = TextServer.AUTOWRAP_OFF
		var tema_juego = load("res://tema_minimalista.tres")
		if tema_juego and tema_juego.default_font:
			texto_creditos.add_theme_font_override("normal_font", tema_juego.default_font)
		actualizar_texto_creditos()
		texto_creditos.visible = false
	
	actualizar_interfaz()
	aplicar_volumenes_globales()
	
	if boton_volver and boton_volver.has_signal("pressed"):
		boton_volver.pressed.connect(_on_boton_volver_pressed)
	if btn_izquierdo:
		btn_izquierdo.pressed.connect(func(): cambiar_pagina(-1))
	if btn_derecho:
		btn_derecho.pressed.connect(func(): cambiar_pagina(1))
	
	if area_tactil_barra:
		area_tactil_barra.gui_input.connect(_on_area_tactil_barra_gui_input)
	if area21:
		area21.gui_input.connect(_on_area21_gui_input)

func actualizar_texto_creditos() -> void:
	var plantilla = Idiomas.t("CREDITOS", Configuracion.idioma)
	if typeof(plantilla) == TYPE_STRING and plantilla != "":
		texto_creditos.text = plantilla.format([RUTA_FUENTE_EMOJI, RUTA_fuente_tipografia])
	else:
		texto_creditos.text = "Error de traducción."

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left") or (event is InputEventKey and event.pressed and event.keycode == KEY_LEFT):
		cambiar_pagina(-1)
	elif event.is_action_pressed("ui_right") or (event is InputEventKey and event.pressed and event.keycode == KEY_RIGHT):
		cambiar_pagina(1)
	
	if arrastrando and (indice_pagina == 0 or indice_pagina == 1):
		if event is InputEventMouseMotion:
			var local_x = event.global_position.x - area_tactil_barra.global_position.x
			calcular_volumen_por_posicion(local_x)
		elif event is InputEventScreenDrag:
			var local_x = event.position.x - area_tactil_barra.global_position.x
			calcular_volumen_por_posicion(local_x)
	
	if (event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
	or (event is InputEventScreenTouch and not event.pressed):
		if arrastrando:
			Configuracion.guardar_configuracion()
		arrastrando = false

func cambiar_pagina(direccion: int) -> void:
	indice_pagina += direccion
	if indice_pagina < 0:
		indice_pagina = paginas.size() - 1
	elif indice_pagina >= paginas.size():
		indice_pagina = 0
	actualizar_interfaz()

func _on_area_tactil_barra_gui_input(event: InputEvent) -> void:
	if indice_pagina != 0 and indice_pagina != 1:
		return
	
	if (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed) \
	or (event is InputEventScreenTouch and event.pressed):
		arrastrando = true
		calcular_volumen_por_posicion(event.position.x)

func _on_area21_gui_input(event: InputEvent) -> void:
	if indice_pagina != 3:
		return
	
	# 🔥 FIX 1: Evitar que el mouse emulado anule el toque táctil real
	if event is InputEventMouseButton and DisplayServer.is_touchscreen_available():
		return
		
	var es_presion = (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed) \
				  or (event is InputEventScreenTouch and event.pressed)
	var es_soltar = (event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
				  or (event is InputEventScreenTouch and not event.pressed)
	
	if es_presion:
		var ancho = area21.size.x
		if ancho <= 0:
			ancho = 460.0
		var mitad = ancho * 0.5
		var pos_x = event.position.x
		
		if sprite_barra:
			sprite_barra.animation = "Trans"
			sprite_barra.stop()
		
		# 🔥 FIX 2: Pasar el nuevo idioma a cambiar_idioma() en lugar de asignar directo
		if pos_x < mitad:
			var nuevo = Idiomas.cambiar_idioma_ciclo(Configuracion.idioma, -1)
			Configuracion.cambiar_idioma(nuevo) # Emite la señal correctamente
			ultimo_lado_idioma = 2
			if sprite_barra: sprite_barra.frame = 3
		else:
			var nuevo = Idiomas.cambiar_idioma_ciclo(Configuracion.idioma, 1)
			Configuracion.cambiar_idioma(nuevo) # Emite la señal correctamente
			ultimo_lado_idioma = 0
			if sprite_barra: sprite_barra.frame = 1
		
		if texto_porcentaje:
			texto_porcentaje.text = texto_idioma_corto()
		actualizar_texto_creditos()
		
		# Actualiza el título en tiempo real
		texto_seccion.text = Idiomas.t(paginas[indice_pagina]["titulo"], Configuracion.idioma)
	
	elif es_soltar:
		if sprite_barra:
			sprite_barra.animation = "Trans"
			sprite_barra.stop()
			sprite_barra.frame = ultimo_lado_idioma

func calcular_volumen_por_posicion(pos_x: float) -> void:
	var nuevo_valor: int = 0
	if pos_x <= 30: nuevo_valor = 0
	elif pos_x <= 73: nuevo_valor = 10
	elif pos_x <= 116: nuevo_valor = 20
	elif pos_x <= 159: nuevo_valor = 30
	elif pos_x <= 202: nuevo_valor = 40
	elif pos_x <= 245: nuevo_valor = 50
	elif pos_x <= 288: nuevo_valor = 60
	elif pos_x <= 331: nuevo_valor = 70
	elif pos_x <= 374: nuevo_valor = 80
	elif pos_x <= 417: nuevo_valor = 90
	else: nuevo_valor = 100
	
	if indice_pagina == 0:
		if nuevo_valor == musica_val: return
		musica_val = nuevo_valor
		Configuracion.musica_val = nuevo_valor
		Configuracion.reproducir_musica_menu()
		if texto_porcentaje: texto_porcentaje.text = str(musica_val) + "%"
	elif indice_pagina == 1:
		if nuevo_valor == sfx_val: return
		sfx_val = nuevo_valor
		Configuracion.sfx_val = nuevo_valor
		if texto_porcentaje: texto_porcentaje.text = str(sfx_val) + "%"
	
	aplicar_volumenes_globales()
	
	if sprite_barra:
		if indice_pagina == 0: sprite_barra.frame = int(musica_val / 10.0)
		elif indice_pagina == 1: sprite_barra.frame = int(sfx_val / 10.0)

func actualizar_interfaz() -> void:
	var pagina = paginas[indice_pagina]
	texto_seccion.text = Idiomas.t(pagina["titulo"], Configuracion.idioma)
	
	var es_volumen = (indice_pagina == 0 or indice_pagina == 1)
	var es_idioma  = (indice_pagina == 3)
	
	if area_tactil_barra: area_tactil_barra.visible = es_volumen
	if area21:            area21.visible = es_idioma
	if contenedor_visual: contenedor_visual.visible = es_volumen or es_idioma
	if texto_porcentaje:  texto_porcentaje.visible = es_volumen or es_idioma
	if texto_creditos:    texto_creditos.visible = (!es_volumen and not es_idioma)
	
	if indice_pagina == 0:
		if sprite_barra:
			sprite_barra.animation = "BarraVolumen"
			sprite_barra.stop()
			sprite_barra.frame = int(musica_val / 10.0)
		if texto_porcentaje: texto_porcentaje.text = str(musica_val) + "%"
	elif indice_pagina == 1:
		if sprite_barra:
			sprite_barra.animation = "BarraVolumen"
			sprite_barra.stop()
			sprite_barra.frame = int(sfx_val / 10.0)
		if texto_porcentaje: texto_porcentaje.text = str(sfx_val) + "%"
	elif indice_pagina == 3:
		ultimo_lado_idioma = 0
		if sprite_barra:
			sprite_barra.animation = "Trans"
			sprite_barra.stop()
			sprite_barra.frame = 0
		if texto_porcentaje: texto_porcentaje.text = texto_idioma_corto()

func aplicar_volumenes_globales() -> void:
	var bus_music_idx = AudioServer.get_bus_index("Music")
	if bus_music_idx != -1:
		if musica_val == 0:
			AudioServer.set_bus_mute(bus_music_idx, true)
		else:
			AudioServer.set_bus_mute(bus_music_idx, false)
			AudioServer.set_bus_volume_db(bus_music_idx, linear_to_db(musica_val / 100.0))
	
	var bus_sfx_idx = AudioServer.get_bus_index("SFX")
	if bus_sfx_idx != -1:
		if sfx_val == 0:
			AudioServer.set_bus_mute(bus_sfx_idx, true)
		else:
			AudioServer.set_bus_mute(bus_sfx_idx, false)
			AudioServer.set_bus_volume_db(bus_sfx_idx, linear_to_db(sfx_val / 100.0))
	
	Configuracion.musica_val = musica_val
	Configuracion.sfx_val = sfx_val
	Configuracion.aplicar_volumenes()

func _on_boton_volver_pressed() -> void:
	get_tree().change_scene_to_file("res://menu_principal.tscn")

func texto_idioma_corto() -> String:
	match Configuracion.idioma:
		"es": return "Español"
		"en": return "English"
		_: return str(Configuracion.idioma)
