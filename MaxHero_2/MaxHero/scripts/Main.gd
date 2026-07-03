extends Control

# --- Dati di gioco (invariati rispetto alla versione precedente) ---

var mob_types = [
	{"name": "Slime", "hp": 12, "dmg": 2, "xp": 6, "gold": 2},
	{"name": "Ratto gigante", "hp": 18, "dmg": 3, "xp": 9, "gold": 3},
	{"name": "Scheletro", "hp": 26, "dmg": 4, "xp": 13, "gold": 5},
	{"name": "Goblin", "hp": 34, "dmg": 5, "xp": 17, "gold": 7},
]

var boss_types = [
	{"name": "Slime Reale", "hp": 60, "dmg": 6, "xp": 40, "gold": 25},
	{"name": "Signore Scheletrico", "hp": 90, "dmg": 9, "xp": 60, "gold": 40},
	{"name": "Capo Goblin", "hp": 130, "dmg": 12, "xp": 85, "gold": 60},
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
var slot_stat_labels = {"weapon": "ATK", "armor": "HP max", "amulet": "Oro +%", "boots": "Velocità"}
var slot_base_value = {"weapon": 2, "armor": 6, "amulet": 5, "boots": 4}

const KILLS_PER_BOSS = 8
const BOSS_MIN_RARITY_IDX = 2

# --- Combattimento manuale ---

const MOVE_SPEED = 160.0            # pixel al secondo
const ATTACK_RANGE = 90.0           # distanza massima per colpire
const MOB_ATTACK_RANGE = 70.0       # distanza entro cui il mob ti colpisce
const MOB_ATTACK_INTERVAL = 1.3     # secondi tra un colpo del mob e l'altro
const CORRIDOR_LENGTH = 900.0       # distanza da percorrere prima di entrare nella stanza

var in_corridor = true

# tre skill: nome, moltiplicatore di danno rispetto all'ATK, cooldown in secondi, effetto extra
var skills = [
	{"name": "Rapido", "mult": 0.6, "cooldown": 0.4, "self_heal": 0},
	{"name": "Pesante", "mult": 1.6, "cooldown": 1.6, "self_heal": 0},
	{"name": "Speciale", "mult": 1.1, "cooldown": 3.0, "self_heal": 6},
]
var skill_cooldown_remaining = [0.0, 0.0, 0.0]

var move_up = false
var move_down = false
var move_left = false
var move_right = false

var player_pos = Vector2.ZERO
var mob_pos = Vector2.ZERO
var mob_wander_dir = Vector2.ZERO
var mob_attack_timer = 0.0
var mob_wander_timer = 0.0

var hero_size = Vector2(70, 100)
var mob_size = Vector2(70, 70)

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

# --- Riferimenti nodi UI ---

@onready var arena = $Root/ArenaPanel/Arena
@onready var background = $Root/ArenaPanel/Arena/BackgroundView
@onready var hero_view = $Root/ArenaPanel/Arena/HeroView
@onready var mob_view = $Root/ArenaPanel/Arena/MobView

@onready var lvl_label = $Root/TopBar/LvlLabel
@onready var gold_label = $Root/TopBar/GoldLabel
@onready var hp_bar = $Root/HPBar
@onready var xp_bar = $Root/XPBar
@onready var kill_info = $Root/KillInfo

@onready var weapon_label = $Root/EquipRow/WeaponLabel
@onready var armor_label = $Root/EquipRow/ArmorLabel
@onready var amulet_label = $Root/EquipRow/AmuletLabel
@onready var boots_label = $Root/EquipRow/BootsLabel

@onready var log_text = $Root/LogPanel/LogText

@onready var up_btn = $Root/ControlsBar/MoveBox/UpBtn
@onready var down_btn = $Root/ControlsBar/MoveBox/DownBtn
@onready var left_btn = $Root/ControlsBar/MoveBox/LeftBtn
@onready var right_btn = $Root/ControlsBar/MoveBox/RightBtn

@onready var skill_btns = []


func _ready():
	rng.randomize()

	skill_btns = [
		$Root/ControlsBar/SkillsBox/Skill1Btn,
		$Root/ControlsBar/SkillsBox/Skill2Btn,
		$Root/ControlsBar/SkillsBox/Skill3Btn,
	]

	up_btn.button_down.connect(func(): move_up = true)
	up_btn.button_up.connect(func(): move_up = false)
	down_btn.button_down.connect(func(): move_down = true)
	down_btn.button_up.connect(func(): move_down = false)
	left_btn.button_down.connect(func(): move_left = true)
	left_btn.button_up.connect(func(): move_left = false)
	right_btn.button_down.connect(func(): move_right = true)
	right_btn.button_up.connect(func(): move_right = false)

	for i in range(skill_btns.size()):
		skill_btns[i].pressed.connect(use_skill.bind(i))

	call_deferred("setup_positions")


func setup_positions():
	await get_tree().process_frame
	in_corridor = true
	player_pos = Vector2(10, arena.size.y * 0.6)
	background.set_mode("corridor")
	background.set_scroll(0.0)
	mob_view.visible = false
	current_mob = null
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
		return equip["boots"]["value"] * 4.0
	return 0.0


# --- Generazione oggetti e drop (invariato) ---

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


# --- Selezione nemico ---

func pick_mob():
	var scale = 1.0 + (level - 1) * 0.15
	var due_for_boss = kills > 0 and kills % KILLS_PER_BOSS == 0

	if due_for_boss:
		var idx = min(boss_types.size() - 1, int((level - 1) / 3))
		var base = boss_types[idx]
		current_mob = base
		is_boss = true
		mob_max_hp = round(base["hp"] * scale)
		mob_hp = mob_max_hp
		mob_view.set_mob(base["name"], true)
		log_msg("Un boss appare: %s!" % base["name"], "#854F0B")
	else:
		var max_idx = min(mob_types.size() - 1, int((level - 1) / 2))
		var idx2 = rng.randi_range(0, max_idx)
		var base2 = mob_types[idx2]
		current_mob = base2
		is_boss = false
		mob_max_hp = round(base2["hp"] * scale)
		mob_hp = mob_max_hp
		mob_view.set_mob(base2["name"], false)

	# il mob compare in un punto casuale dell'arena, lontano dal giocatore
	if arena.size.x > 0:
		mob_pos = Vector2(arena.size.x * 0.75, rng.randf_range(arena.size.y * 0.2, arena.size.y * 0.8))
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

	hero_view.update_visual(equip)

func render_equip_label(label: Label, slot_key: String):
	var item = equip[slot_key]
	if item == null:
		label.text = "%s: -" % slot_labels[slot_key]
	else:
		label.text = "%s: %s (+%d)" % [slot_labels[slot_key], item["rarity"]["label"], item["value"]]

func render_mob_hp():
	mob_view.queue_redraw()


# --- Ciclo principale: movimento, posizionamento, attacchi del mob ---

func _process(delta):
	if arena.size.x <= 0:
		return

	var dir = Vector2.ZERO
	if move_up:
		dir.y -= 1
	if move_down:
		dir.y += 1
	if move_left:
		dir.x -= 1
	if move_right:
		dir.x += 1

	if dir.length() > 0:
		dir = dir.normalized()
		var speed = MOVE_SPEED + move_speed_bonus()
		player_pos += dir * speed * delta

	if in_corridor:
		process_corridor()
	else:
		process_arena(delta)

	hero_view.position = player_pos


func process_corridor():
	player_pos.x = clamp(player_pos.x, 0, CORRIDOR_LENGTH + 40)
	player_pos.y = clamp(player_pos.y, arena.size.y * 0.25, arena.size.y * 0.85)
	background.set_scroll(player_pos.x)

	if player_pos.x >= CORRIDOR_LENGTH:
		enter_room()


func enter_room():
	in_corridor = false
	background.set_mode("arena")
	mob_view.visible = true
	player_pos = Vector2(arena.size.x * 0.25, arena.size.y * 0.5)
	log_msg("Entri nella stanza. Un nemico ti aspetta!")
	pick_mob()


func process_arena(delta):
	player_pos.x = clamp(player_pos.x, 0, max(0, arena.size.x - hero_size.x))
	player_pos.y = clamp(player_pos.y, 0, max(0, arena.size.y - hero_size.y))

	update_mob_wander(delta)
	mob_view.position = mob_pos

	update_cooldowns(delta)
	update_mob_attack(delta)


func update_mob_wander(delta):
	mob_wander_timer -= delta
	if mob_wander_timer <= 0:
		mob_wander_timer = rng.randf_range(1.0, 2.5)
		mob_wander_dir = Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1))
		if mob_wander_dir.length() > 0:
			mob_wander_dir = mob_wander_dir.normalized()

	var mob_speed = 40.0
	mob_pos += mob_wander_dir * mob_speed * delta
	mob_pos.x = clamp(mob_pos.x, 0, max(0, arena.size.x - mob_size.x))
	mob_pos.y = clamp(mob_pos.y, 0, max(0, arena.size.y - mob_size.y))


func distance_to_mob() -> float:
	var hero_center = player_pos + hero_size / 2.0
	var mob_center = mob_pos + mob_size / 2.0
	return hero_center.distance_to(mob_center)


func update_cooldowns(delta):
	for i in range(skill_btns.size()):
		if skill_cooldown_remaining[i] > 0:
			skill_cooldown_remaining[i] = max(0.0, skill_cooldown_remaining[i] - delta)
			skill_btns[i].text = "%s (%.1fs)" % [skills[i]["name"], skill_cooldown_remaining[i]]
			skill_btns[i].disabled = true
		else:
			skill_btns[i].text = skills[i]["name"]
			skill_btns[i].disabled = false


func update_mob_attack(delta):
	mob_attack_timer -= delta
	if mob_attack_timer > 0:
		return
	mob_attack_timer = MOB_ATTACK_INTERVAL

	if distance_to_mob() <= MOB_ATTACK_RANGE:
		var scale = 1.0 + (level - 1) * 0.15
		var mob_dmg = round(current_mob["dmg"] * scale)
		hp -= mob_dmg
		log_msg("%s ti colpisce per %d danni." % [current_mob["name"], mob_dmg])
		if hp <= 0:
			hp = total_max_hp()
			player_pos = Vector2(arena.size.x * 0.3, arena.size.y * 0.5)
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

	var atk = total_atk()
	var dmg = round(atk * skill["mult"])
	mob_hp -= dmg
	log_msg("Usi %s: %d danni a %s." % [skill["name"], dmg, current_mob["name"]])

	if skill["self_heal"] > 0:
		hp = min(total_max_hp(), hp + skill["self_heal"])

	if mob_hp <= 0:
		handle_mob_death()
	else:
		render_mob_hp()
		render_all()


func handle_mob_death():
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
