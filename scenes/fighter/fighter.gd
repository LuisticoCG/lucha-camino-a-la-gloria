class_name Fighter
extends Node2D
## Un luchador en el ring. Guarda el estado que cambia durante la pelea.

signal health_changed(current: int, maximum: int)   # NEW
signal stamina_changed(current: int, maximum: int)  # NEW
signal momentum_changed(current: int, maximum: int)

const MAX_MOMENTUM := 100
const SPRITE_SCALE := 1.35

var momentum: int = 0

var data: FighterData
var current_health: int = 0
var current_stamina: int = 0

## Hacia dónde mira: 1 = derecha, -1 = izquierda.
var facing: int = 1
var _home: Vector2
var _time: float = 0.0
var _busy: bool = false

@onready var sprite: WrestlerSprite = $Sprite


func _ready() -> void:
	_home = position


func _process(delta: float) -> void:
	# Respiración: un pixel arriba y abajo mientras espera.
	_time += delta
	if not _busy:
		sprite.position.y = roundf(sin(_time * 3.0 + position.x) * 1.0)


func setup(fighter_data: FighterData) -> void:
	if fighter_data == null:
		push_error("Fighter.setup: fighter_data is null.")
		return
	data = fighter_data
	current_health = data.max_health
	current_stamina = data.max_stamina
	momentum = 0


func set_look(look: Dictionary, face_right: bool) -> void:
	sprite.look = look
	facing = 1 if face_right else -1
	sprite.scale = Vector2(facing * SPRITE_SCALE, SPRITE_SCALE)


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


# --- Animaciones (solo visuales, no cambian el combate) ----------------------

func play_attack(target: Fighter, move: MoveData) -> void:
	_busy = true
	sprite.pose = "attack"
	var reach := target.position.x - facing * 44.0
	var tween := create_tween()
	if move.move_type == MoveData.MoveType.AERIAL:
		tween.tween_property(self, "position", Vector2(lerpf(position.x, reach, 0.5), _home.y - 70.0), 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tween.tween_property(self, "position", Vector2(reach, _home.y), 0.18).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	else:
		tween.tween_property(self, "position:x", reach, 0.18).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.12)
	tween.tween_property(self, "position", _home, 0.25)
	tween.tween_callback(_end_action)


func play_hit() -> void:
	sprite.modulate = Color(3, 3, 3)
	var tween := create_tween()
	tween.tween_interval(0.25)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.15)
	var shake := create_tween()
	for i in 4:
		shake.tween_property(sprite, "position:x", (2.0 if i % 2 == 0 else -2.0), 0.04)
	shake.tween_property(sprite, "position:x", 0.0, 0.04)


func play_crash() -> void:
	_busy = true
	var tween := create_tween()
	tween.tween_property(sprite, "rotation", -facing * PI / 2.0, 0.2)
	tween.tween_interval(0.35)
	tween.tween_property(sprite, "rotation", 0.0, 0.2)
	tween.tween_callback(_end_action)


func play_rest() -> void:
	var tween := create_tween()
	tween.tween_property(sprite, "scale:y", SPRITE_SCALE * 0.92, 0.3)
	tween.tween_property(sprite, "scale:y", SPRITE_SCALE, 0.3)


func play_down() -> void:
	_busy = true
	sprite.pose = "hurt"
	var tween := create_tween()
	tween.tween_property(sprite, "rotation", -facing * PI / 2.0, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func play_victory() -> void:
	_busy = true
	sprite.pose = "victory"
	var tween := create_tween().set_loops(3)
	tween.tween_property(sprite, "position:y", -8.0, 0.18)
	tween.tween_property(sprite, "position:y", 0.0, 0.18)


func show_popup(text: String, color: Color) -> void:
	var label := UITheme.label(text, UITheme.FONT_NORMAL, color, HORIZONTAL_ALIGNMENT_CENTER)
	label.position = Vector2(-40, -140)
	label.size = Vector2(80, 16)
	label.z_index = 10
	add_child(label)
	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", -170.0, 0.9)
	tween.tween_property(label, "modulate:a", 0.0, 0.9).set_delay(0.4)
	tween.chain().tween_callback(label.queue_free)


func _end_action() -> void:
	sprite.pose = "idle"
	_busy = false
