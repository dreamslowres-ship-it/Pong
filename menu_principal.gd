extends Control

# Referencias a los botones de control táctil de los costados y el enter
@export var boton_izquierdo: Button
@export var boton_derecho: Button
@export var boton_enter: Button

# Escenas de destino
const ESCENA_PARTIDA = "res://main.tscn"
const ESCENA_AJUSTES = "res://settings.tscn"

var indice_opcion: int = 0

# Referencias a los nodos de texto de la interfaz
@onready var texto_modo: Label = $VBoxContainer/TextoModo
@onready var texto_descripcion: Label = $VBoxContainer/PanelDescripcion/TextoDescripcion

func _ready() -> void:
	if texto_descripcion:
		texto_descripcion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texto_descripcion.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	Configuracion.idioma_cambiado.connect(actualizar_interfaz_menu)
	Configuracion.reproducir_musica_menu()
	actualizar_interfaz_menu()
	
	if boton_izquierdo and not boton_izquierdo.pressed.is_connected(_on_izquierdo_pressed):
		boton_izquierdo.pressed.connect(_on_izquierdo_pressed)
		
	if boton_derecho and not boton_derecho.pressed.is_connected(_on_derecho_pressed):
		boton_derecho.pressed.connect(_on_derecho_pressed)
		
	if boton_enter and not boton_enter.pressed.is_connected(_on_enter_pressed):
		boton_enter.pressed.connect(_on_enter_pressed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left") or (event is InputEventKey and event.keycode == KEY_LEFT):
		cambiar_opcion(-1)
	elif event.is_action_pressed("ui_right") or (event is InputEventKey and event.keycode == KEY_RIGHT):
		cambiar_opcion(1)
	elif event.is_action_pressed("ui_accept") or (event is InputEventKey and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER)):
		ejecutar_opcion_actual()

func cambiar_opcion(direccion: int) -> void:
	var total_opciones = 3 # 🔥 Restaurado a 3 opciones: Jugar (IA), Ajustes y Salir
	indice_opcion += direccion
	if indice_opcion < 0:
		indice_opcion = total_opciones - 1
	elif indice_opcion >= total_opciones:
		indice_opcion = 0
	actualizar_interfaz_menu()

func _on_izquierdo_pressed() -> void:
	cambiar_opcion(-1)

func _on_derecho_pressed() -> void:
	cambiar_opcion(1)

func _on_enter_pressed() -> void:
	ejecutar_opcion_actual()

func actualizar_interfaz_menu() -> void:
	var idioma_actual = Configuracion.idioma
	
	if texto_modo and texto_descripcion:
		match indice_opcion:
			0:
				texto_modo.text = Idiomas.t("MENU_IA", idioma_actual)
				texto_descripcion.text = Idiomas.t("DESC_IA", idioma_actual)
			1:
				texto_modo.text = Idiomas.t("MENU_SETTINGS", idioma_actual)
				texto_descripcion.text = Idiomas.t("DESC_SETTINGS", idioma_actual)
			2:
				texto_modo.text = Idiomas.t("MENU_SALIR", idioma_actual)
				texto_descripcion.text = Idiomas.t("DESC_SALIR", idioma_actual)

func ejecutar_opcion_actual() -> void:
	match indice_opcion:
		0:
			Configuracion.detener_musica_menu()
			get_tree().change_scene_to_file(ESCENA_PARTIDA)
		1:
			get_tree().change_scene_to_file(ESCENA_AJUSTES)
		2:
			Configuracion.detener_musica_menu()
			get_tree().quit()
