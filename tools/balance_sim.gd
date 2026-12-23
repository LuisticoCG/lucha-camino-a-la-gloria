extends SceneTree
## Simulador de balance: juega la carrera completa con IA en ambos lados
## y reporta qué tan seguido gana el jugador cada lucha.
## Uso: godot --headless --script res://tools/balance_sim.gd

const RUNS := 300
const FIGHTER_SCENE := preload("res://scenes/fighter/fighter.tscn")

# Cómo reparte puntos el jugador simulado según su estilo.
const TRAINING_FOCUS := {
	"aereo": ["agility", "technique", "endurance", "charisma"],
	"tecnico": ["technique", "endurance", "agility", "durability"],
	"brawler": ["strength", "durability", "endurance", "technique"],
}


func _initialize() -> void:
	for style in Roster.STYLES:
		print("\n=== Estilo: %s ===" % style)
		var attributes: Dictionary = Roster.STYLES[style]["attributes"].duplicate()
		var focus: Array = TRAINING_FOCUS[style]
		# Puntos iniciales repartidos en los dos atributos principales.
		attributes[focus[0]] += Roster.STARTING_POINTS / 2
		attributes[focus[1]] += Roster.STARTING_POINTS / 2
		var max_health := 100
		var max_stamina := 100
		for i in Career.fight_count():
			var fight: Dictionary = Career.FIGHTS[i]
			var wins := 0
			var turns := 0
			for run in RUNS:
				var player_data := _player(style, attributes, max_health, max_stamina)
				var rival_data := Roster.build_rival(fight["rival"])
				var result := _simulate(player_data, rival_data)
				if result[0]:
					wins += 1
				turns += result[1]
			print("%2d. %-24s gana %3d%%  (%.1f turnos)" % [i + 1, Roster.RIVALS[fight["rival"]]["name"], roundi(100.0 * wins / RUNS), float(turns) / RUNS])
			for p in Career.POINTS_PER_WIN:
				attributes[focus[p % focus.size()]] += 1
			max_health += Career.HEALTH_PER_WIN
			max_stamina += Career.STAMINA_PER_WIN
	quit()


func _player(style: String, attributes: Dictionary, hp: int, sta: int) -> FighterData:
	var data := FighterData.new()
	data.fighter_name = "Sim"
	data.max_health = hp
	data.max_stamina = sta
	for key in attributes:
		data.set(key, attributes[key])
	data.moves = MoveLibrary.build_list(Roster.STYLES[style]["moves"])
	data.finisher = Roster.build_player_finisher(style)
	Roster.apply_alignment(data, "tecnico")
	return data


func _simulate(player_data: FighterData, rival_data: FighterData) -> Array:
	var player: Fighter = FIGHTER_SCENE.instantiate()
	var rival: Fighter = FIGHTER_SCENE.instantiate()
	var combat := CombatManager.new()
	root.add_child(player)
	root.add_child(rival)
	root.add_child(combat)
	player.setup(player_data)
	rival.setup(rival_data)
	var ai := RivalAI.new()
	var winner: Array = [null]
	combat.combat_ended.connect(func(w: Fighter) -> void: winner[0] = w)
	combat.start_combat(player, rival)
	var turns := 0
	while not combat.is_over and turns < 300:
		var me: Fighter = player if combat.current_turn == CombatManager.Turn.PLAYER else rival
		var other: Fighter = rival if me == player else player
		turns += 1
		if me.has_full_momentum() and me.can_use(me.data.finisher):
			combat.perform_finisher()
		elif ai.should_pin(other):
			combat.perform_pin()
		else:
			var move := ai.choose_move(me, other)
			if move == null:
				combat.perform_rest()
			else:
				combat.perform_move(move)
	var won: bool = winner[0] == player
	player.free()
	rival.free()
	combat.free()
	return [won, turns]
