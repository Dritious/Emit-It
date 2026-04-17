# level_complete_menu.gd
extends Control

@onready var panel := $Panel
@onready var next_button := $Panel/NextButton
@onready var menu_button := $Panel/MenuButton

func _ready():
	z_index = 100
	hide()
	next_button.pressed.connect(_on_next_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)

func show_menu(level: int):
	panel.position = (get_viewport().get_visible_rect().size - panel.size) / 2
	if GameManager.total_levels == level:
		$Panel/LevelLabel.text = "Поздравляем!\nВы прошли демо-версию 'Излучай!'"
	else:
		$Panel/LevelLabel.text = "Level %d Complete!" % level
	next_button.visible = (level < GameManager.total_levels)
	show()
	#фиксируем состояние сцены пройденого уровня
	get_tree().call_group("fixable", "set_fixed")
	get_tree().call_group("wave_sources", "activate")

func _on_next_button_pressed():
	GameManager.go_to_level(GameManager.current_level)
	hide()

func _on_menu_button_pressed():
	GameManager.go_to_level_select()
	hide()
