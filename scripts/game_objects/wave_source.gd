extends GameElement
class_name WaveSource

## Амплитуда колебаний (максимальное отклонение)
@export var amplitude: float = 20.0

## Частота колебаний (в герцах)
@export var frequency: float = 1.5

## Скорость распространения волны (пикселей в секунду)
@export var wave_speed: float = 200.0

## Длина видимой волны (в пикселях)
var wave_length: float = 1000.0

@onready var line := $RayCast2D/Line2D
@onready var ray := $RayCast2D
var time: float = 0.0
var ray_draw_delay: float = 0.1
var curr_ray_draw_delay: float = 0.0

var active: bool = false

func _ready() -> void:
	line.z_index = -100
	ray.enabled = true
	ray.collide_with_areas = true
	
func _physics_process(delta: float) -> void:
	if active:
		curr_ray_draw_delay-=delta
		_ray_check()
		time+=delta
		if curr_ray_draw_delay<=0:
			wave_length = 1000
		_draw_wave()
	else:
		line.points = []

func activate():
	active = true

func _on_toogle():
	active = not active
	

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
	var origin = ray.global_position
	var start_local = line.to_local(origin)
	for i in range(num_points):
		var x := float(i) * 2.0
		# Формула бегущей волны: y = A * sin(2π*f*t - 2π*x/λ)
		var phase := 2.0 * PI * frequency * time - 2.0 * PI * x / wave_length
		var y := amplitude * sin(phase)
		var global_point = origin + Vector2(x, y).rotated(ray.global_rotation)
		points.append(line.to_local(global_point))


	if line:
		line.points = points
	
