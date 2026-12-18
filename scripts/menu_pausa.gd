extends CanvasLayer

const CENA_MENU = "res://cenas/menu.tscn"

@onready var resume_button = $Control/VBoxContainer/Button_resume
@onready var restart_button = $Control/VBoxContainer/Button_restart
@onready var menu_button = $Control/VBoxContainer/Button_menu

func _ready() -> void:
	# continua funcionando com o jogo pausado (senao nao daria para despausar)
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	resume_button.pressed.connect(_on_button_resume_pressed)
	restart_button.pressed.connect(_on_button_restart_pressed)
	menu_button.pressed.connect(_on_button_menu_pressed)

func _input(event):
	if event.is_action_pressed("pause"):
		# nao pausa no menu principal
		var cena = get_tree().current_scene
		if cena == null or cena.scene_file_path == CENA_MENU:
			return
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause():
	var is_paused = not get_tree().paused
	get_tree().paused = is_paused
	visible = is_paused
	if is_paused:
		resume_button.grab_focus()

func _on_button_resume_pressed() -> void:
	toggle_pause()

func _on_button_restart_pressed() -> void:
	get_tree().paused = false
	visible = false
	get_tree().reload_current_scene()

func _on_button_menu_pressed() -> void:
	get_tree().paused = false
	visible = false
	get_tree().change_scene_to_file(CENA_MENU)
