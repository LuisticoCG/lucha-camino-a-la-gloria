class_name FighterHUD
extends VBoxContainer
## Muestra el nombre, la salud y la stamina de un luchador.

@onready var name_label: Label = $NameLabel
@onready var health_bar: ProgressBar = $HealthBar
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var momentum_bar: ProgressBar = $MomentumBar

var _momentum_full: bool = false


func _ready() -> void:
	UITheme.bar_color(health_bar, Color("#2fbf4f"))
	UITheme.bar_color(stamina_bar, Color("#2fb7d8"))
	UITheme.bar_color(momentum_bar, UITheme.GOLD)
	health_bar.tooltip_text = "Salud"
	stamina_bar.tooltip_text = "Stamina: cada movimiento la gasta"
	momentum_bar.tooltip_text = "Momentum: llénalo para usar tu REMATE"


func _process(_delta: float) -> void:
	# El momentum lleno parpadea para avisar que ya puedes rematar.
	if _momentum_full:
		momentum_bar.modulate = Color.WHITE.lerp(Color(2, 2, 1.2), 0.5 + 0.5 * sin(Time.get_ticks_msec() / 120.0))
	else:
		momentum_bar.modulate = Color.WHITE



func bind_fighter(fighter: Fighter) -> void:
	if fighter == null or fighter.data == null:
		push_error("FighterHUD.bind_fighter: fighter is not set up.")
		return
	name_label.text = fighter.data.fighter_name
	fighter.health_changed.connect(_on_health_changed)
	fighter.stamina_changed.connect(_on_stamina_changed)
	_on_health_changed(fighter.current_health, fighter.data.max_health)
	_on_stamina_changed(fighter.current_stamina, fighter.data.max_stamina)
	fighter.momentum_changed.connect(_on_momentum_changed)
	_on_momentum_changed(fighter.momentum, Fighter.MAX_MOMENTUM)


func _on_health_changed(current: int, maximum: int) -> void:
	health_bar.max_value = maximum
	var tween := create_tween()
	tween.tween_property(health_bar, "value", float(current), 0.3)
	var ratio := float(current) / maximum
	UITheme.bar_color(health_bar, Color("#2fbf4f") if ratio > 0.5 else (Color("#e8b02a") if ratio > 0.25 else Color("#d8342a")))


func _on_stamina_changed(current: int, maximum: int) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = current
func _on_momentum_changed(current: int, maximum: int) -> void:
	momentum_bar.max_value = maximum
	momentum_bar.value = current
	_momentum_full = current >= maximum
