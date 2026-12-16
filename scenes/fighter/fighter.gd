class_name Fighter
extends Node2D
## Un luchador en el ring. Guarda el estado que cambia durante la pelea.

signal health_changed(current: int, maximum: int)   # NEW
signal stamina_changed(current: int, maximum: int)  # NEW
signal momentum_changed(current: int, maximum: int)

const MAX_MOMENTUM := 100

var momentum: int = 0

var data: FighterData
var current_health: int = 0
var current_stamina: int = 0


func setup(fighter_data: FighterData) -> void:
	if fighter_data == null:
		push_error("Fighter.setup: fighter_data is null.")
		return
	data = fighter_data
	current_health = data.max_health
	current_stamina = data.max_stamina


func take_damage(amount: int) -> void:
	if amount < 0:
		push_warning("Fighter.take_damage: negative amount ignored.")
		return
	current_health = clampi(current_health - amount, 0, data.max_health)
	health_changed.emit(current_health, data.max_health)  # NEW


func can_use(move: MoveData) -> bool:
	return current_stamina >= move.stamina_cost


func spend_stamina(amount: int) -> void:
	_set_stamina(current_stamina - amount)


func recover_stamina(amount: int) -> void:
	if amount < 0:
		push_warning("Fighter.recover_stamina: negative amount ignored.")
		return
	_set_stamina(current_stamina + amount)


func _set_stamina(value: int) -> void:
	current_stamina = clampi(value, 0, data.max_stamina)
	stamina_changed.emit(current_stamina, data.max_stamina)


func get_status() -> String:
	return "%s | HP %d/%d | STA %d/%d" % [
		data.fighter_name, current_health, data.max_health,
		current_stamina, data.max_stamina
	]
	
func gain_momentum(amount: int) -> void:
	if amount < 0:
		push_warning("gain_momentum recibió un valor negativo")
		return
	momentum = clampi(momentum + amount, 0, MAX_MOMENTUM)
	momentum_changed.emit(momentum, MAX_MOMENTUM)


func reset_momentum() -> void:
	momentum = 0
	momentum_changed.emit(momentum, MAX_MOMENTUM)


func has_full_momentum() -> bool:
	return momentum >= MAX_MOMENTUM	
