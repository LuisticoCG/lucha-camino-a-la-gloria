class_name FighterHUD
extends VBoxContainer
## Muestra el nombre, la salud y la stamina de un luchador.

@onready var name_label: Label = $NameLabel
@onready var health_bar: ProgressBar = $HealthBar
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var momentum_bar: ProgressBar = $MomentumBar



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
	health_bar.value = current


func _on_stamina_changed(current: int, maximum: int) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = current
func _on_momentum_changed(current: int, maximum: int) -> void:
	momentum_bar.max_value = maximum
	momentum_bar.value = current
