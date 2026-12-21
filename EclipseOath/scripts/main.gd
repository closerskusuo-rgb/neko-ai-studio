extends Control

const WORLD_SIZE := Vector2(1800, 1000)
var hero := Vector2(260, 390)
var move_touch := Vector2.ZERO
var moving_touch := false
var class_id := 0
var class_names := ["Vanguard", "Ranger", "Arcanist"]
var level := 1
var xp := 0
var gold := 35
var hp := 120
var mp := 60
var potions := 3
var weapon_level := 0
var armor_level := 0
var quest := 0
var wolves := 0
var shards := 0
var side_quest := 0
var bandits := 0
var boss_dead := false
var enemies: Array[Dictionary] = []
var toast := "Find Elder Rowan in Lanternfall."
var toast_timer := 5.0
var dialogue_title := ""
var dialogue_text := ""
var dialogue_timer := 0.0
var defeated := false
var respawn_timer := 0.0
var attack_flash := 0.0
var save_path := "user://eclipse_oath_save.cfg"
var npcs := [
	{"name":"Elder Rowan", "kind":"elder", "pos":Vector2(290, 330)},
	{"name":"Mira the Trader", "kind":"trader", "pos":Vector2(170, 470)},
	{"name":"Bram the Smith", "kind":"smith", "pos":Vector2(405, 465)},
	{"name":"Scout Elio", "kind":"scout", "pos":Vector2(500, 350)}
]

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_load_game()
	_spawn_quest_enemies()
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	var move := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if moving_touch:
		move = move_touch
	if move.length() > 1.0:
		move = move.normalized()
	hero += move * (190.0 + level * 2.0) * delta
	hero.x = clampf(hero.x, 40, WORLD_SIZE.x - 40)
	hero.y = clampf(hero.y, 80, WORLD_SIZE.y - 40)
	for i in range(enemies.size() - 1, -1, -1):
		var e: Dictionary = enemies[i]
		var p: Vector2 = e.pos
		var diff := hero - p
		if diff.length() < 300 and diff.length() > 28:
			p += diff.normalized() * float(e.speed) * delta
		e.pos = p
		e.cooldown = maxf(0.0, float(e.cooldown) - delta)
		if diff.length() < 34 and float(e.cooldown) <= 0.0:
			hp = maxi(1, hp - int(e.damage))
			e.cooldown = 1.1
			notify("You are hit! Drink a potion if needed.")
		enemies[i] = e
	if toast_timer > 0:
		toast_timer -= delta
	if dialogue_timer > 0.0:
		dialogue_timer -= delta
	if attack_flash > 0:
		attack_flash -= delta
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_handle_touch(event.position)
		else:
			moving_touch = false
			move_touch = Vector2.ZERO
	elif event is InputEventScreenDrag and moving_touch:
		move_touch = (event.position - Vector2(160, 420)).limit_length(1.0)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE, KEY_J: _attack()
			KEY_E, KEY_K: _skill()
			KEY_Q, KEY_L: _dodge()
			KEY_F, KEY_ENTER: _interact()
			KEY_R, KEY_H: _potion()

func _handle_touch(p: Vector2) -> void:
	if p.x < 430 and p.y > 285:
		moving_touch = true
		move_touch = (p - Vector2(160, 420)).limit_length(1.0)
		return
	if Rect2(820, 12, 128, 55).has_point(p):
		_cycle_class()
	elif Rect2(675, 12, 128, 55).has_point(p):
		_save_game()
	elif Rect2(650, 365, 95, 95).has_point(p):
		_attack()
	elif Rect2(755, 365, 95, 95).has_point(p):
		_skill()
	elif Rect2(860, 365, 95, 95).has_point(p):
		_dodge()
	elif Rect2(650, 465, 150, 65).has_point(p):
		_interact()
	elif Rect2(810, 465, 140, 65).has_point(p):
		_potion()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#172b27"))
	var cam := Vector2(480, 270) - hero
	draw_set_transform(cam)
	_draw_world()
	for n in npcs:
		_draw_actor(n.pos, Color("#e9c36a"), n.name, true)
	for e in enemies:
		_draw_enemy(e)
	_draw_actor(hero, Color("#6bc8e8"), class_names[class_id], false)
	draw_set_transform(Vector2.ZERO)
	_draw_hud()

func _draw_world() -> void:
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#244b3c"))
	for x in range(0, 1800, 80):
		for y in range(0, 1000, 80):
			draw_circle(Vector2(x + 22, y + 18), 2, Color("#315a45"))
	draw_rect(Rect2(0, 260, 590, 320), Color("#987c55"))
	draw_rect(Rect2(540, 0, 720, 1000), Color("#284e38"))
	draw_rect(Rect2(1260, 0, 540, 1000), Color("#343c50"))
	draw_rect(Rect2(0, 390, 1800, 62), Color("#b69a6b"))
	draw_rect(Rect2(520, 0, 70, 1000), Color("#b69a6b"))
	draw_rect(Rect2(1260, 0, 70, 1000), Color("#b69a6b"))
	for i in range(28):
		var tx := 40 + fposmod(float(i * 173), 1710.0)
		var ty := 45 + fposmod(float(i * 97), 900.0)
		if tx > 550 and tx < 1260:
			draw_circle(Vector2(tx, ty), 20, Color("#193a2e"))
			draw_circle(Vector2(tx - 4, ty - 6), 13, Color("#376b45"))
	draw_rect(Rect2(1380, 300, 220, 350), Color("#55536b"))
	draw_rect(Rect2(1420, 340, 140, 270), Color("#24283c"))
	draw_string(ThemeDB.fallback_font, Vector2(100, 300), "LANTERNFALL", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f4d99c"))
	draw_string(ThemeDB.fallback_font, Vector2(710, 100), "SHARDWOOD", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#b5e5ad"))
	draw_string(ThemeDB.fallback_font, Vector2(1390, 280), "ECLIPSE SHRINE", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#e6b5db"))

func _draw_actor(p: Vector2, tint: Color, label: String, npc: bool) -> void:
	draw_circle(p + Vector2(0, 10), 13, Color(0, 0, 0, 0.28))
	draw_circle(p, 13 if npc else 15, tint.darkened(0.25))
	draw_circle(p + Vector2(-3, -5), 8 if npc else 9, tint)
	draw_string(ThemeDB.fallback_font, p + Vector2(-45, -23), label, HORIZONTAL_ALIGNMENT_CENTER, 90, 11, Color.WHITE)

func _draw_enemy(e: Dictionary) -> void:
	var p: Vector2 = e.pos
	var boss: bool = e.kind == "guardian"
	var tint := Color("#a94d5d") if e.kind == "wolf" else Color("#8e73c8")
	if e.kind == "bandit": tint = Color("#c58b55")
	if boss: tint = Color("#d64d9c")
	draw_circle(p, 15 if not boss else 30, tint.darkened(0.3))
	draw_circle(p + Vector2(-3, -4), 9 if not boss else 19, tint)
	draw_rect(Rect2(p + Vector2(-18, -25 if not boss else -43), Vector2(36 if not boss else 60, 5)), Color("#321f2a"))
	draw_rect(Rect2(p + Vector2(-18, -25 if not boss else -43), Vector2(36.0 * float(e.hp) / float(e.max_hp), 5)), Color("#e65e66"))
	draw_string(ThemeDB.fallback_font, p + Vector2(-40, -31 if not boss else -49), e.title, HORIZONTAL_ALIGNMENT_CENTER, 80, 10, Color.WHITE)

func _draw_hud() -> void:
	draw_rect(Rect2(10, 10, 440, 84), Color(0.04, 0.07, 0.09, 0.88))
	draw_string(ThemeDB.fallback_font, Vector2(24, 34), "%s  Lv.%d   Gold %d" % [class_names[class_id], level, gold], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#f5e6bc"))
	draw_rect(Rect2(24, 45, 230, 12), Color("#452c39"))
	draw_rect(Rect2(24, 45, 230.0 * hp / float(_max_hp()), 12), Color("#d95465"))
	draw_rect(Rect2(24, 64, 230, 9), Color("#283e62"))
	draw_rect(Rect2(24, 64, 230.0 * mp / float(_max_mp()), 9), Color("#54a8e0"))
	draw_string(ThemeDB.fallback_font, Vector2(270, 57), "HP %d   MP %d   Potions %d" % [hp, mp, potions], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
	var zone := "Lanternfall" if hero.x < 590 else ("The Shardwood" if hero.x < 1330 else "Eclipse Shrine")
	draw_string(ThemeDB.fallback_font, Vector2(470, 30), zone, HORIZONTAL_ALIGNMENT_CENTER, 220, 17, Color("#f4d99c"))
	draw_rect(Rect2(10, 105, 530, 48), Color(0.03, 0.05, 0.07, 0.78))
	draw_string(ThemeDB.fallback_font, Vector2(22, 125), "QUEST: " + _quest_text(), HORIZONTAL_ALIGNMENT_LEFT, 510, 13, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(22, 143), "EXP %d / %d" % [xp, level * 100], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#a9d8f0"))
	_button(Vector2(675, 12), "SAVE")
	_button(Vector2(820, 12), "CLASS")
	_button(Vector2(650, 365), "ATTACK")
	_button(Vector2(755, 365), "SKILL")
	_button(Vector2(860, 365), "DODGE")
	_button(Vector2(650, 465), "TALK")
	_button(Vector2(810, 465), "POTION")
	draw_circle(Vector2(160, 420), 62, Color(0.8, 0.9, 1, 0.13))
	draw_circle(Vector2(160, 420) + move_touch * 35.0 if moving_touch else Vector2(160, 420), 24, Color(0.8, 0.9, 1, 0.4))
	if dialogue_timer > 0.0:
		draw_rect(Rect2(205, 330, 430, 125), Color(0.025, 0.035, 0.05, 0.96))
		draw_rect(Rect2(205, 330, 430, 125), Color("#d7b979"), false, 2)
		draw_string(ThemeDB.fallback_font, Vector2(225, 355), dialogue_title, HORIZONTAL_ALIGNMENT_LEFT, 390, 17, Color("#f3d58e"))
		draw_string(ThemeDB.fallback_font, Vector2(225, 385), dialogue_text, HORIZONTAL_ALIGNMENT_LEFT, 390, 13, Color("#f1f1e9"))
		draw_string(ThemeDB.fallback_font, Vector2(225, 440), "TAP TALK TO CONTINUE", HORIZONTAL_ALIGNMENT_LEFT, 390, 10, Color("#9fb4bd"))
	elif toast_timer > 0:
		draw_rect(Rect2(230, 475, 400, 42), Color(0.02, 0.03, 0.05, 0.88))
		draw_string(ThemeDB.fallback_font, Vector2(245, 502), toast, HORIZONTAL_ALIGNMENT_CENTER, 370, 14, Color("#ffe7b0"))

func _button(p: Vector2, label: String) -> void:
	draw_rect(Rect2(p, Vector2(92, 58)), Color(0.07, 0.1, 0.15, 0.88))
	draw_rect(Rect2(p, Vector2(92, 58)), Color("#8ba6a8"), false, 2)
	draw_string(ThemeDB.fallback_font, p + Vector2(46, 35), label, HORIZONTAL_ALIGNMENT_CENTER, 92, 14, Color.WHITE)

func _max_hp() -> int: return 120 + (level - 1) * 14 + armor_level * 8
func _max_mp() -> int: return 60 + (level - 1) * 8

func _quest_text() -> String:
	match quest:
		0: return "Speak with Elder Rowan."
		1: return "Defeat Gloom Wolves %d/4" % wolves
		2: return "Collect Dusk Shards %d/3" % shards
		3: return "Defeat the Eclipse Guardian!"
		4: return "Return to Elder Rowan."
		5: return "The Oath is restored. Asterra is safe."
	return "Explore Asterra."

func _spawn_quest_enemies() -> void:
	enemies.clear()
	if quest == 1:
		var spots := [Vector2(680, 330), Vector2(790, 570), Vector2(950, 350), Vector2(1080, 600)]
		for i in range(4 - wolves):
			_add_enemy("wolf", spots[i], "Gloom Wolf", 35 + level * 4, 7, 65, 24)
	if quest == 2:
		var spots := [Vector2(800, 270), Vector2(990, 690), Vector2(1150, 400)]
		for i in range(3 - shards):
			_add_enemy("wraith", spots[i], "Dusk Wraith", 55 + level * 5, 10, 58, 38)
	if quest == 3 and not boss_dead:
		_add_enemy("guardian", Vector2(1510, 470), "Eclipse Guardian", 700, 18, 42, 180)
	if side_quest == 1:
		var spots := [Vector2(1120, 230), Vector2(1190, 740), Vector2(1280, 540)]
		for i in range(3 - bandits):
			_add_enemy("bandit", spots[i], "Bandit", 65, 9, 62, 32)

func _add_enemy(kind: String, p: Vector2, title: String, health: int, dmg: int, speed: int, reward: int) -> void:
	enemies.append({"kind":kind, "pos":p, "title":title, "hp":health, "max_hp":health, "damage":dmg, "speed":speed, "reward":reward, "cooldown":0.5})

func _attack() -> void:
	var range_attack := 95.0 if class_id == 1 else 66.0
	var damage := 24 + level * 4 + weapon_level * 8
	if class_id == 2: damage = 20 + level * 5 + weapon_level * 7
	for i in range(enemies.size() - 1, -1, -1):
		var e: Dictionary = enemies[i]
		if hero.distance_to(e.pos) <= range_attack:
			_damage_enemy(i, damage)
			attack_flash = 0.15
			return
	notify("No enemy in range.")

func _skill() -> void:
	if mp < 18:
		notify("Not enough MP!")
		return
	mp -= 18
	var damage := 55 + level * 8 + weapon_level * 10
	if class_id == 0: damage += 18
	var hit := 0
	for i in range(enemies.size() - 1, -1, -1):
		var e: Dictionary = enemies[i]
		if hero.distance_to(e.pos) < 155:
			_damage_enemy(i, damage)
			hit += 1
			if i >= enemies.size(): continue
	notify(["Crushing Arc!", "Piercing Volley!", "Astral Nova!"][class_id] + "  Hit " + str(hit) + " foes.")

func _damage_enemy(index: int, amount: int) -> void:
	if index < 0 or index >= enemies.size(): return
	var e: Dictionary = enemies[index]
	e.hp = int(e.hp) - amount
	if int(e.hp) <= 0:
		var kind: String = e.kind
		gold += 80 if kind == "guardian" else 4
		xp += int(e.reward)
		if kind == "wolf": wolves += 1
		elif kind == "wraith": shards += 1
		elif kind == "bandit":
			bandits += 1
			if side_quest == 1 and bandits >= 3:
				side_quest = 2
				gold += 80
				xp += 100
				notify("Bandit Camp cleared! +80 gold.")
		elif kind == "guardian":
			boss_dead = true
			quest = 4
			notify("The Eclipse Guardian has fallen!")
		enemies.remove_at(index)
		_gain_levels()
		_update_quest()
	else:
		enemies[index] = e

func _gain_levels() -> void:
	while xp >= level * 100:
		xp -= level * 100
		level += 1
		hp = _max_hp()
		mp = _max_mp()
		notify("LEVEL UP! You are now level %d." % level)

func _update_quest() -> void:
	if quest == 1 and wolves >= 4:
		quest = 2
		notify("Return to Rowan. The Dusk Shards await.")
	elif quest == 2 and shards >= 3:
		quest = 3
		notify("The shrine has awakened. Face its guardian.")
	_spawn_quest_enemies()
	_save_game()

func _interact() -> void:
	if dialogue_timer > 0.0:
		dialogue_timer = 0.0
		return
	var nearest: Dictionary = {}
	var best := 90.0
	for n in npcs:
		var d: float = hero.distance_to(n.pos)
		if d < best:
			best = d
			nearest = n
	if nearest.is_empty():
		notify("Move closer to an NPC.")
		return
	match nearest.kind:
		"elder":
			if quest == 0:
				quest = 1
				_say("Elder Rowan", "The Eclipse has swallowed the eastern watchfires. Gloom Wolves now hunt our roads. Find four in the Shardwood and bring peace back to Lanternfall.")
				_spawn_quest_enemies()
			elif quest == 1:
				_say("Elder Rowan", "The wolves are still out there. You have defeated %d of four. Keep your guard up, young one." % wolves)
			elif quest == 2:
				_say("Elder Rowan", "Three Dusk Shards are lodged in the old ruins. Their light will open the Eclipse Shrine.")
			elif quest == 3:
				_say("Elder Rowan", "The Guardian was once sworn to protect Asterra. The Eclipse twisted its oath. End its corruption.")
			elif quest == 4:
				quest = 5
				gold += 150
				xp += 250
				_gain_levels()
				_say("Elder Rowan", "You did it. The shrine shines again, and the night retreats from Asterra. The Oath is restored. Our home will tell your story for generations.")
			else:
				notify("Rowan: Asterra will remember your courage.")
		"trader":
			if gold >= 12:
				gold -= 12
				potions += 1
				_say("Mira the Trader", "A fresh healing draught. Keep it close; the Shardwood is no place to travel wounded. That will be 12 gold.")
			else: notify("Mira: Potions cost 12 gold.")
		"smith":
			if gold >= 30:
				gold -= 30
				weapon_level += 1
				_say("Bram the Smith", "A sharper edge and a truer balance. Your weapon is stronger now. Make every strike count.")
			elif gold >= 20:
				gold -= 20
				armor_level += 1
				hp = mini(hp + 8, _max_hp())
				_say("Bram the Smith", "Layered steel and reinforced leather. It will not stop the Eclipse, but it may give you another chance.")
			else: notify("Bram: Bring me 20 gold for armor or 30 for a weapon.")
		"scout":
			if side_quest == 0:
				side_quest = 1
				bandits = 0
				_say("Scout Elio", "Bandits have blocked the eastern road and are stealing village supplies. Clear out three of them and I will reward you.")
				_spawn_quest_enemies()
			elif side_quest == 1: notify("Elio: Bandits defeated %d/3." % bandits)
			else: notify("Elio: The road is safer thanks to you.")

func _cycle_class() -> void:
	class_id = (class_id + 1) % 3
	hp = _max_hp()
	mp = _max_mp()
	notify("Class changed: " + class_names[class_id])

func _dodge() -> void:
	var direction := move_touch if moving_touch else Vector2.RIGHT
	hero += direction.normalized() * 90
	hero = hero.clamp(Vector2(40, 80), WORLD_SIZE - Vector2(40, 40))
	notify("Dodge!")

func _potion() -> void:
	if potions <= 0:
		notify("No potions left.")
		return
	if hp >= _max_hp() and mp >= _max_mp():
		notify("You are already fully restored.")
		return
	potions -= 1
	hp = _max_hp()
	mp = _max_mp()
	notify("Potion used. HP and MP restored.")

func _save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("hero", "pos", hero)
	cfg.set_value("hero", "class_id", class_id)
	cfg.set_value("hero", "level", level)
	cfg.set_value("hero", "xp", xp)
	cfg.set_value("hero", "gold", gold)
	cfg.set_value("hero", "hp", hp)
	cfg.set_value("hero", "mp", mp)
	cfg.set_value("hero", "potions", potions)
	cfg.set_value("hero", "weapon", weapon_level)
	cfg.set_value("hero", "armor", armor_level)
	cfg.set_value("quest", "main", quest)
	cfg.set_value("quest", "wolves", wolves)
	cfg.set_value("quest", "shards", shards)
	cfg.set_value("quest", "side", side_quest)
	cfg.set_value("quest", "bandits", bandits)
	cfg.set_value("quest", "boss_dead", boss_dead)
	cfg.save(save_path)
	notify("Game saved.")

func _load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK: return
	hero = cfg.get_value("hero", "pos", hero)
	class_id = int(cfg.get_value("hero", "class_id", 0))
	level = int(cfg.get_value("hero", "level", 1))
	xp = int(cfg.get_value("hero", "xp", 0))
	gold = int(cfg.get_value("hero", "gold", 35))
	hp = int(cfg.get_value("hero", "hp", 120))
	mp = int(cfg.get_value("hero", "mp", 60))
	potions = int(cfg.get_value("hero", "potions", 3))
	weapon_level = int(cfg.get_value("hero", "weapon", 0))
	armor_level = int(cfg.get_value("hero", "armor", 0))
	quest = int(cfg.get_value("quest", "main", 0))
	wolves = int(cfg.get_value("quest", "wolves", 0))
	shards = int(cfg.get_value("quest", "shards", 0))
	side_quest = int(cfg.get_value("quest", "side", 0))
	bandits = int(cfg.get_value("quest", "bandits", 0))
	boss_dead = bool(cfg.get_value("quest", "boss_dead", false))

func _say(who: String, words: String) -> void:
	dialogue_title = who
	dialogue_text = words
	dialogue_timer = 7.0
	toast_timer = 0.0

func notify(text: String) -> void:
	toast = text
	toast_timer = 3.5
