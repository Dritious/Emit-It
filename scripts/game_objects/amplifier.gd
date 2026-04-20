extends GameElement

## Частота колебаний (в герцах)
@export var frequency: float = 1.5

## Скорость распространения волны (пикселей в секунду)
@export var wave_speed: float = 50
@export var amplitude: float = 40
var wave_length: float = 1000

@onready var line := $Line2D
@onready var ray := $RayCast2D
var time: float = 0.0

var has_input_signal := false
@export var input_delay := 0.1
var curr_delay := 0.0

var ray_draw_delay: float = 0.1
var curr_ray_draw_delay: float = 0.0

@onready var label := $Label

func hit(wave_source) -> void:
	time=wave_source.time
	has_input_signal = true
	#is_fixed = true
	curr_delay = input_delay

func _ready() -> void:
	z_index=10
	label.text = str(int(amplitude))
	line.z_index = -100
	ray.enabled = true
	ray.collide_with_areas = true
	
func _physics_process(delta):
	if has_input_signal and curr_delay>0:
		curr_ray_draw_delay-=delta
		curr_delay-=delta
		if curr_ray_draw_delay<=0:
			wave_length = 1000
		_draw_wave()
		_ray_check()
	else:
		#is_fixed=false
		line.points = []

func _ray_check():
	if ray.is_colliding():
		var obj: Node2D = ray.get_collider()
		var point
		if obj.is_in_group("filter_zone"):
			if amplitude <= obj.threshold:
				ray.add_exception(obj)
				ray.force_raycast_update()
		if obj.has_method("hit"):
			obj.hit(self)
			point = obj.global_position
		else:
			point = ray.get_collision_point()
		curr_ray_draw_delay = ray_draw_delay
		wave_length = ray.global_position.distance_to(point)
			
func _draw_wave() -> void:
	var points: PackedVector2Array = []
	var num_points := int(wave_length / 2.0)

	for i in range(num_points):
		var x := float(i) * 2.0
		# Формула бегущей волны: y = A * sin(2π*f*t - 2π*x/λ)
		var phase := 2.0 * PI * frequency * time - 2.0 * PI * x / wave_length
		var y := amplitude * sin(phase)
		points.append(Vector2(x, y))

	if line:
		line.points = points
