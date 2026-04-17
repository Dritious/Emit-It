extends GameElement

signal activated
signal deactivated

var is_active: bool = false
var is_colliding: bool = false

# Время, через которое приемник деактивируется после потери луча
@export var deactivation_delay: float = 0.5
@export var activation_delay: float = 0.5
@export var activation_amplitude: int 

# Таймер для отсроченной деактивации
var deactivation_timer: float = 0.0
var activation_timer: float = activation_delay

@onready var label1 := $Label1
@onready var label2 := $Label2

func _ready():
	call_deferred("_register_with_level")
	label1.text = "0"
	label2.text = str(int(activation_amplitude))

func _register_with_level():
	var level = get_tree().current_scene
	if level and level.has_method("register_receiver"):
		level.register_receiver(self)

func _process(delta):
	if is_colliding:
		activation_timer -= delta
		deactivation_timer = deactivation_delay  # держим активным
		if activation_timer <= 0.0 and !is_active:
			activated.emit()
			is_active = true
	else:
		deactivation_timer -= delta
		if deactivation_timer <= 0.0 and is_active:
			deactivated.emit()
			is_active = false
			activation_timer = activation_delay
	is_colliding=false

func hit(wave_source) -> void:
	if wave_source.amplitude>=activation_amplitude:
		# При попадании луча активируем и сбрасываем таймер
		is_colliding = true
	label1.text = str(int(wave_source.amplitude))
	
	
