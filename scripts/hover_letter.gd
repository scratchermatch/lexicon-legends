extends PanelContainer

@export var float_speed := 2.0
@export var float_amount := 10.0

var base_y := 0.0
var phase_offset := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	base_y = position.y
	phase_offset = randf_range(0.0, TAU)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	position.y = base_y + sin(
		Time.get_ticks_msec() * 0.001 * float_speed + phase_offset
	) * float_amount
