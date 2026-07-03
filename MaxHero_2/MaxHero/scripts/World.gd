extends Node3D

# --- Dati di gioco (stessa economia delle versioni precedenti) ---

var mob_defs = [
	{"name": "Predone", "hp": 12, "dmg": 2, "xp": 6, "gold": 2},
	{"name": "Razziatore", "hp": 18, "dmg": 3, "xp": 9, "gold": 3},
	{"name": "Mercenario", "hp": 26, "dmg": 4, "xp": 13, "gold": 5},
	{"name": "Cavaliere Nero", "hp": 34, "dmg": 5, "xp": 17, "gold": 7},
]

var boss_defs = [
	{"name": "Capitano dei Predoni", "hp": 60, "dmg": 6, "xp": 40, "gold": 25},
	{"name": "Signore Mercenario", "hp": 90, "dmg": 9, "xp": 60, "gold": 40},
	{"name": "Cavaliere Nero Supremo", "hp": 130, "dmg": 12, "xp": 85, "gold": 60},
]

var rarities = [
	{"key": "comune", "label": "Comune", "color": "#5F5E5A", "mult": 1.0, "weight": 50.0},
	{"key": "non_comune", "label": "Non comune", "color": "#3B6D11", "mult": 1.4, "weight": 28.0},
	{"key": "rara", "label": "Rara", "color": "#185FA5", "mult": 1.9, "weight": 14.0},
	{"key": "epica", "label": "Epica", "color": "#534AB7", "mult": 2.6, "weight": 6.5},
	{"key": "leggendaria", "label": "Leggendaria", "color": "#854F0B", "mult": 3.6, "weight": 1.5},
]

var slot_keys = ["weapon", "armor", "amulet", "boots"]
var slot_labels = {"weapon": "Arma", "armor": "Armatura", "amulet": "Amuleto", "boots": "Stivali"}
var slot_base_value = {"weapon": 2, "armor": 6, "amulet": 5, "boots": 4}

const KILLS_PER_BOSS = 8
const BOSS_MIN_RARITY_IDX = 2

# --- Movimento e combattimento in 3D ---

const MOVE_SPEED = 3.2
const ATTACK_RANGE = 2.6
const MOB_ATTACK_RANGE = 2.0
const MOB_ATTACK_INTERVAL = 1.3
const CORRIDOR_LENGTH = 26.0
const CORRIDOR_WIDTH = 3.0
const ARENA_SIZE = 12.0

const ROTATION_SPEED = 8.0
# Se il personaggio cammina "all'indietro" o guarda dalla parte sbagliata,
# cambia questo valore a PI (3.14159) — dipende da come il modello è stato
# esportato e importato.
const FACING_OFFSET = 0.0

var in_corridor = true
var player_pos = Vector3.ZERO
var mob_pos = Vector3.ZERO
var mob_wander_dir = Vector3.ZERO
var mob_wander_timer = 0.0
var mob_attack_timer = 0.0

var move_input = Vector2.ZERO

var skills = [
	{"name": "Attacco", "short": "ATK", "mult": 0.5, "cooldown": 0.3, "self_heal": 0},
	{"name": "Rapido", "short": "Rapido", "mult": 0.6, "cooldown": 0.4, "self_heal": 0},
	{"name": "Pesante", "short": "Pesante", "mult": 1.6, "cooldown": 1.6, "self_heal": 0},
	{"name": "Speciale", "short": "Speciale", "mult": 1.1, "cooldown": 3.0, "self_heal": 6},
]
var skill_cooldown_remaining = [0.0, 0.0, 0.0, 0.0]

# --- Stato del personaggio ---

var level = 1
var hp = 30
var base_max_hp = 30
var xp = 0
var xp_to_next = 20
var base_atk = 5
var gold = 0
var kills = 0
var is_boss = false

var current_mob = null
var mob_hp = 0
var mob_max_hp = 0

var equip = {"weapon": null, "armor": null, "amulet": null, "boots": null}

var rng = RandomNumberGenerator.new()

# --- Riferimenti nodi ---

@onready var player = $Player
@onready var mob = $Mob
@onready var camera_rig = $CameraRig
@onready var camera = $CameraRig/Camera3D
@onready var level_geometry = $LevelGeometry

@onready var lvl_label = $UI/Root/TopBar/LvlLabel
@onready var gold_label = $UI/Root/TopBar/GoldLabel
@onready var hp_bar = $UI/Root/HPBar
@onready var xp_bar = $UI/Root/XPBar
@onready var kill_info = $UI/Root/KillInfo

@onready var weapon_label = $UI/Root/EquipRow/WeaponLabel
@onready var armor_label = $UI/Root/EquipRow/ArmorLabel
@onready var amulet_label = $UI/Root/EquipRow/AmuletLabel
@onready var boots_label = $UI/Root/EquipRow/BootsLabel

@onready var log_text = $UI/Root/LogPanel/LogText

@onready var joystick = $UI/Root/ControlsBar/JoystickArea

@onready var skill_btns = []


func _ready():
	rng.randomize()

	skill_btns = [
		$UI/Root/ControlsBar/SkillPad/AttackBtn,
		$UI/Root/ControlsBar/SkillPad/SkillBtn1,
		$UI/Root/ControlsBar/SkillPad/SkillBtn2,
		$UI/Root/ControlsBar/SkillPad/SkillBtn3,
	]

	joystick.direction_changed.connect(func(d): move_input = d)

	for i in range(skill_btns.size()):
		skill_btns[i].pressed.connect(use_skill.bind(i))

	build_corridor()
	player_pos = Vector3(0, 0, 2)
	mob.visible = false
	log_msg("Attraversa il corridoio per raggiungere la stanza.")
	render_all()


# --- Log ---

func log_msg(msg: String, color: String = ""):
	if color != "":
		log_text.append_text("[color=%s]%s[/color]\n" % [color, msg])
	else:
		log_text.append_text(msg + "\n")


# --- Statistiche derivate dall'equipaggiamento ---

func total_atk() -> int:
	var atk = base_atk
	if equip["weapon"] != null:
		atk += equip["weapon"]["value"]
	return atk

func total_max_hp() -> int:
	var m = base_max_hp
	if equip["armor"] != null:
		m += equip["armor"]["value"]
	return m

func gold_bonus_pct() -> int:
	if equip["amulet"] != null:
		return equip["amulet"]["value"]
	return 0

func move_speed_bonus() -> float:
	if equip["boots"] != null:
		return equip["boots"]["value"] * 0.05
	return 0.0


# --- Generazione oggetti e drop ---

func roll_rarity(min_idx: int = 0) -> Dictionary:
	var pool = rarities.slice(min_idx, rarities.size())
	var total_weight = 0.0
	for r in pool:
		total_weight += r["weight"]
	var roll = rng.randf() * total_weight
	for r in pool:
		if roll < r["weight"]:
			return r
		roll -= r["weight"]
	return pool[0]

func generate_item(slot_key: String, char_level: int, min_rarity_idx: int = 0) -> Dictionary:
	var rarity = roll_rarity(min_rarity_idx)
	var base = slot_base_value[slot_key]
	var level_bonus = 1.0 + (char_level - 1) * 0.12
	var value = round(base * rarity["mult"] * level_bonus)
	return {
		"slot": slot_key,
		"rarity": rarity,
		"value": value,
		"name": rarity["label"] + " " + slot_labels[slot_key],
	}

func item_power(item) -> float:
	if item == null:
		return 0.0
	return item["value"]

func equip_or_discard(item: Dictionary):
	var current = equip[item["slot"]]
	if item_power(item) > item_power(current):
		equip[item["slot"]] = item
		log_msg("Trovato: %s (equipaggiato)" % item["name"], item["rarity"]["color"])
	else:
		log_msg("Trovato: %s (scartato, avevi di meglio in %s)" % [item["name"], slot_labels[item["slot"]]], item["rarity"]["color"])

func maybe_drop_item():
	if rng.randf() > 0.35:
		return
	var slot_key = slot_keys[rng.randi_range(0, slot_keys.size() - 1)]
	var item = generate_item(slot_key, level, 0)
	equip_or_discard(item)

func drop_boss_loot():
	var slot_key = slot_keys[rng.randi_range(0, slot_keys.size() - 1)]
	var item = generate_item(slot_key, level, BOSS_MIN_RARITY_IDX)
	log_msg("Bottino garantito del boss!", "#854F0B")
	equip_or_discard(item)


# --- Costruzione del livello (geometria semplice, in attesa di asset ambientali dedicati) ---

func clear_level_geometry():
	for child in level_geometry.get_children():
		child.queue_free()

func add_box(pos: Vector3, size: Vector3, color: Color):
	var mesh_inst = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = size
	mesh_inst.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mesh_inst.set_surface_override_material(0, mat)
	mesh_inst.position = pos
	level_geometry.add_child(mesh_inst)

func build_corridor():
	clear_level_geometry()
	add_box(Vector3(0, -0.25, -CORRIDOR_LENGTH / 2.0 + 2), Vector3(CORRIDOR_WIDTH + 2, 0.5, CORRIDOR_LENGTH + 6), Color(0.36, 0.30, 0.24))

	var spacing = 4.0
	var z = 2.0
	while z > -CORRIDOR_LENGTH:
		add_box(Vector3(-CORRIDOR_WIDTH / 2.0 - 0.5, 1.2, z), Vector3(1.0, 2.6, 1.0), Color(0.42, 0.42, 0.44))
		add_box(Vector3(CORRIDOR_WIDTH / 2.0 + 0.5, 1.2, z), Vector3(1.0, 2.6, 1.0), Color(0.42, 0.42, 0.44))
		z -= spacing

func build_arena():
	clear_level_geometry()
	add_box(Vector3(0, -0.25, 0), Vector3(ARENA_SIZE, 0.5, ARENA_SIZE), Color(0.42, 0.40, 0.37))
	add_box(Vector3(-ARENA_SIZE / 2.0, 1.5, 0), Vector3(0.5, 3.0, ARENA_SIZE), Color(0.35, 0.33, 0.30))
	add_box(Vector3(ARENA_SIZE / 2.0, 1.5, 0), Vector3(0.5, 3.0, ARENA_SIZE), Color(0.35, 0.33, 0.30))
	add_box(Vector3(0, 1.5, -ARENA_SIZE / 2.0), Vector3(ARENA_SIZE, 3.0, 0.5), Color(0.35, 0.33, 0.30))
	add_box(Vector3(0, 1.5, ARENA_SIZE / 2.0), Vector3(ARENA_SIZE, 3.0, 0.5), Color(0.35, 0.33, 0.30))
	# casse decorative
	add_box(Vector3(-ARENA_SIZE / 2.0 + 1.2, 0.4, -ARENA_SIZE / 2.0 + 1.2), Vector3(0.8, 0.8, 0.8), Color(0.45, 0.32, 0.18))
	add_box(Vector3(ARENA_SIZE / 2.0 - 1.2, 0.4, ARENA_SIZE / 2.0 - 1.2), Vector3(0.8, 0.8, 0.8), Color(0.45, 0.32, 0.18))


# --- Selezione nemico ---

func pick_mob():
	var scale = 1.0 + (level - 1) * 0.15
	var due_for_boss = kills > 0 and kills % KILLS_PER_BOSS == 0

	if due_for_boss:
		var idx = min(boss_defs.size() - 1, int((level - 1) / 3))
		var base = boss_defs[idx]
		current_mob = base
		is_boss = true
		mob_max_hp = round(base["hp"] * scale)
		mob_hp = mob_max_hp
		log_msg("Un boss appare: %s!" % base["name"], "#854F0B")
	else:
		var max_idx = min(mob_defs.size() - 1, int((level - 1) / 2))
		var idx2 = rng.randi_range(0, max_idx)
		var base2 = mob_defs[idx2]
		current_mob = base2
		is_boss = false
		mob_max_hp = round(base2["hp"] * scale)
		mob_hp = mob_max_hp

	mob.spawn_random()
	mob.visible = true
	mob_pos = Vector3(rng.randf_range(-3.0, 3.0), 0, rng.randf_range(-3.0, 3.0))
	mob_attack_timer = 0.0
	render_all()


# --- Rendering UI ---

func render_all():
	lvl_label.text = "Eroe — Lv %d" % level
	gold_label.text = "Oro: %d" % gold

	hp_bar.max_value = total_max_hp()
	hp_bar.value = max(0, hp)

	xp_bar.max_value = xp_to_next
	xp_bar.value = min(xp, xp_to_next)

	var remaining = KILLS_PER_BOSS - (kills % KILLS_PER_BOSS)
	if kills % KILLS_PER_BOSS == 0 and kills > 0:
		remaining = KILLS_PER_BOSS
	kill_info.text = "Uccisioni: %d — Prossimo boss tra %d" % [kills, remaining]

	render_equip_label(weapon_label, "weapon")
	render_equip_label(armor_label, "armor")
	render_equip_label(amulet_label, "amulet")
	render_equip_label(boots_label, "boots")

func render_equip_label(label: Label, slot_key: String):
	var item = equip[slot_key]
	if item == null:
		label.text = "%s: -" % slot_labels[slot_key]
	else:
		label.text = "%s: %s (+%d)" % [slot_labels[slot_key], item["rarity"]["label"], item["value"]]


# --- Ciclo principale ---

func _process(delta):
	var dir = Vector3(move_input.x, 0, move_input.y)

	var moving = dir.length() > 0.08
	if moving:
		var speed = MOVE_SPEED + move_speed_bonus()
		player_pos += dir * speed * delta
		face_direction(player, dir, delta)

	player.set_moving(moving)

	if in_corridor:
		process_corridor()
	else:
		process_arena(delta)

	player.position = player_pos
	update_camera()


func face_direction(node: Node3D, dir: Vector3, delta: float):
	if dir.length() < 0.001:
		return
	var target_angle = atan2(dir.x, -dir.z) + FACING_OFFSET
	node.rotation.y = lerp_angle(node.rotation.y, target_angle, delta * ROTATION_SPEED)

func face_direction_instant(node: Node3D, dir: Vector3):
	if dir.length() < 0.001:
		return
	node.rotation.y = atan2(dir.x, -dir.z) + FACING_OFFSET


func update_camera():
	var target = player_pos
	camera_rig.position = target
	camera.position = Vector3(0, 4.2, 5.5)
	camera.look_at(target + Vector3(0, 1.2, 0), Vector3.UP)


func process_corridor():
	player_pos.x = clamp(player_pos.x, -CORRIDOR_WIDTH / 2.0 + 0.4, CORRIDOR_WIDTH / 2.0 - 0.4)
	player_pos.z = clamp(player_pos.z, -CORRIDOR_LENGTH, 2.0)

	if player_pos.z <= -CORRIDOR_LENGTH + 1.0:
		enter_room()


func enter_room():
	in_corridor = false
	build_arena()
	player_pos = Vector3(0, 0, ARENA_SIZE / 2.0 - 1.5)
	log_msg("Entri nella stanza. Un nemico ti aspetta!")
	pick_mob()


func process_arena(delta):
	var half = ARENA_SIZE / 2.0 - 0.6
	player_pos.x = clamp(player_pos.x, -half, half)
	player_pos.z = clamp(player_pos.z, -half, half)

	update_mob_wander(delta)
	mob.position = mob_pos

	update_cooldowns(delta)
	update_mob_attack(delta)


func update_mob_wander(delta):
	mob_wander_timer -= delta
	if mob_wander_timer <= 0:
		mob_wander_timer = rng.randf_range(1.0, 2.5)
		mob_wander_dir = Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1))
		if mob_wander_dir.length() > 0:
			mob_wander_dir = mob_wander_dir.normalized()

	var mob_speed = 1.0
	mob_pos += mob_wander_dir * mob_speed * delta
	var half = ARENA_SIZE / 2.0 - 0.6
	mob_pos.x = clamp(mob_pos.x, -half, half)
	mob_pos.z = clamp(mob_pos.z, -half, half)
	mob.play_walk()
	face_direction(mob, mob_wander_dir, delta)


func distance_to_mob() -> float:
	return player_pos.distance_to(mob_pos)


func update_cooldowns(delta):
	for i in range(skill_btns.size()):
		if skill_cooldown_remaining[i] > 0:
			skill_cooldown_remaining[i] = max(0.0, skill_cooldown_remaining[i] - delta)
			skill_btns[i].text = "%.1f" % skill_cooldown_remaining[i]
			skill_btns[i].disabled = true
		else:
			skill_btns[i].text = skills[i]["short"]
			skill_btns[i].disabled = false


func update_mob_attack(delta):
	mob_attack_timer -= delta
	if mob_attack_timer > 0:
		return
	mob_attack_timer = MOB_ATTACK_INTERVAL

	if distance_to_mob() <= MOB_ATTACK_RANGE:
		face_direction_instant(mob, player_pos - mob_pos)
		var scale = 1.0 + (level - 1) * 0.15
		var mob_dmg = round(current_mob["dmg"] * scale)
		hp -= mob_dmg
		log_msg("%s ti colpisce per %d danni." % [current_mob["name"], mob_dmg])
		if hp <= 0:
			hp = total_max_hp()
			player_pos = Vector3(0, 0, ARENA_SIZE / 2.0 - 1.5)
			log_msg("Sei stato sconfitto e torni alla base con HP ripristinati.")
		render_all()


# --- Uso delle skill ---

func use_skill(index: int):
	if in_corridor:
		log_msg("Nessun nemico nei paraggi, avanza nel corridoio.")
		return
	if skill_cooldown_remaining[index] > 0:
		return
	if current_mob == null:
		return

	if distance_to_mob() > ATTACK_RANGE:
		log_msg("Troppo lontano! Avvicinati al mob.")
		return

	var skill = skills[index]
	skill_cooldown_remaining[index] = skill["cooldown"]

	face_direction_instant(player, mob_pos - player_pos)
	player.play_attack()

	var atk = total_atk()
	var dmg = round(atk * skill["mult"])
	mob_hp -= dmg
	mob.play_hit()
	log_msg("Usi %s: %d danni a %s." % [skill["name"], dmg, current_mob["name"]])

	if skill["self_heal"] > 0:
		hp = min(total_max_hp(), hp + skill["self_heal"])

	if mob_hp <= 0:
		handle_mob_death()
	else:
		render_all()


func handle_mob_death():
	mob.play_death()
	var scale = 1.0 + (level - 1) * 0.15
	var gold_mult = 1.0 + gold_bonus_pct() / 100.0
	var xp_gain = round(current_mob["xp"] * scale)
	var gold_gain = round(current_mob["gold"] * scale * gold_mult)
	xp += xp_gain
	gold += gold_gain
	log_msg("%s sconfitto! +%d XP, +%d oro." % [current_mob["name"], xp_gain, gold_gain])
	kills += 1

	if is_boss:
		drop_boss_loot()
	else:
		maybe_drop_item()

	while xp >= xp_to_next:
		level_up()

	await get_tree().create_timer(0.5).timeout
	pick_mob()
	render_all()


func level_up():
	level += 1
	xp -= xp_to_next
	xp_to_next = round(xp_to_next * 1.35)
	base_max_hp += 8
	hp = total_max_hp()
	base_atk += 2
	log_msg("Livello %d raggiunto! HP max e attacco aumentati." % level)
