extends Control
 
const SAVE_DIR := "user://saves/"
const ROOM_SIZE := Vector2(960.0, 540.0)
const PLAYER_SPEED := 220.0
const ENEMY_SPEED := 58.0
const SHOT_SPEED := 460.0
const ROOM_COUNT := 9
const DIRECTIONS: Array[Vector2i] = [
	Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT
]
 
var rooms: Array[Vector2i] = []
var boss_room := Vector2i.ZERO
var enemy_shots: Array[Dictionary] = []
var screen := "intro"
var slot := 0
var profile: Dictionary = {}
var selected_option := 0
var option_rects: Array[Rect2] = []
var player_pos := Vector2(480, 270)
var current_room := Vector2i.ZERO
var room_states: Dictionary = {}
var enemies: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var hp := 5
var damage := 1
var chip_taken := false
var hit_cooldown := 0.0
var fire_cooldown := 0.0
var pause := false
var run_finished := false
 
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))
	queue_redraw()
 
func _room_key(room: Vector2i) -> String:
	return "%d,%d" % [room.x, room.y]
 
func _has_room(room: Vector2i) -> bool:
	return rooms.has(room)
 
func _load_slot(n: int) -> void:
	slot = n
	var path := SAVE_DIR + "slot_%d.json" % slot
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file != null:
			var parsed = JSON.parse_string(file.get_as_text())
			profile = parsed if parsed is Dictionary else {}
		else:
			profile = {}
	else:
		profile = {}
	profile["unlocked_synergies"] = profile.get("unlocked_synergies", [])
	profile["runs"] = int(profile.get("runs", 0))
	profile["rooms_cleared"] = int(profile.get("rooms_cleared", 0))
	screen = "slot_menu"
	selected_option = 0
	queue_redraw()
 
func _save() -> void:
	if slot <= 0:
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))
	var file := FileAccess.open(SAVE_DIR + "slot_%d.json" % slot, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(profile, "\t"))
 
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key: Key = event.keycode
		if screen == "intro":
			if key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				screen = "slots"
				selected_option = 0
		elif screen == "slots":
			if key in [KEY_UP, KEY_DOWN]:
				selected_option = posmod(selected_option + (1 if key == KEY_DOWN else -1), 3)
			elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				_load_slot(selected_option + 1)
			elif key in [KEY_1, KEY_2, KEY_3]:
				_load_slot(key - KEY_1 + 1)
		elif screen == "slot_menu":
			if key in [KEY_UP, KEY_DOWN]:
				selected_option = posmod(selected_option + (1 if key == KEY_DOWN else -1), 3)
			elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				_activate_slot_option(selected_option)
			elif key == KEY_C:
				screen = "codex"
				selected_option = 0
			elif key == KEY_ESCAPE:
				screen = "slots"
				selected_option = slot - 1
		elif screen == "codex":
			if key == KEY_ESCAPE:
				screen = "slot_menu"
				selected_option = 1
		elif screen == "game":
			if key == KEY_ESCAPE:
				pause = not pause
			elif pause and key in [KEY_ENTER, KEY_KP_ENTER]:
				screen = "slot_menu"
				selected_option = 0
		elif screen == "dead":
			if key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				_start_run()
			elif key == KEY_ESCAPE:
				screen = "slot_menu"
				selected_option = 0
		elif screen == "floor_clear":
			if key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				screen = "slot_menu"
				selected_option = 0
		queue_redraw()
 
	elif event is InputEventMouseMotion:
		_update_mouse_selection(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_update_mouse_selection(event.position)
		_activate_mouse_option(event.position)
 
func _activate_slot_option(index: int) -> void:
	match index:
		0:
			_start_run()
		1:
			screen = "codex"
		2:
			screen = "slots"
			selected_option = slot - 1
	queue_redraw()
 
func _update_mouse_selection(pos: Vector2) -> void:
	if screen not in ["slots", "slot_menu"]:
		return
	for i in range(option_rects.size()):
		if option_rects[i].has_point(pos):
			selected_option = i
			queue_redraw()
			return
 
func _activate_mouse_option(pos: Vector2) -> void:
	for i in range(option_rects.size()):
		if option_rects[i].has_point(pos):
			if screen == "intro":
				screen = "slots"
				selected_option = 0
				queue_redraw()
			elif screen == "slots":
				_load_slot(i + 1)
			elif screen == "slot_menu":
				_activate_slot_option(i)
			elif screen == "codex":
				screen = "slot_menu"
				queue_redraw()
			return
 
func _start_run() -> void:
	screen = "game"
	pause = false
	run_finished = false
	hp = 5
	damage = 1
	chip_taken = false
	hit_cooldown = 0.0
	fire_cooldown = 0.0
	player_pos = Vector2(480, 270)
	current_room = Vector2i.ZERO
	_generate_map()
	room_states.clear()
	enemies.clear()
	shots.clear()
	for room in rooms:
		room_states[_room_key(room)] = {"visited": false, "cleared": room == Vector2i.ZERO}
	profile["runs"] = int(profile.get("runs", 0)) + 1
	_enter_room(current_room, Vector2i.ZERO)
	_save()
	queue_redraw()
 
func _generate_map() -> void:
	rooms = [Vector2i.ZERO]
	while rooms.size() < ROOM_COUNT:
		var next: Vector2i = rooms.pick_random() + DIRECTIONS.pick_random()
		var neighbours := 0
		for d in DIRECTIONS:
			if rooms.has(next + d):
				neighbours += 1
		# Un seul voisin : la carte fait des branches et des culs-de-sac.
		if not rooms.has(next) and neighbours == 1:
			rooms.append(next)
	boss_room = rooms[1]
	for room in rooms:
		if _distance(room) > _distance(boss_room):
			boss_room = room
 
func _distance(room: Vector2i) -> int:
	return absi(room.x) + absi(room.y)
 
func _enter_room(room: Vector2i, entry_direction: Vector2i) -> void:
	current_room = room
	shots.clear()
	enemy_shots.clear()
	hit_cooldown = 0.8
	var state: Dictionary = room_states.get(_room_key(room), {"visited": false, "cleared": false})
	state["visited"] = true
	room_states[_room_key(room)] = state
	enemies.clear()
	if not bool(state.get("cleared", false)):
		_spawn_room_enemies(room)
	if entry_direction == Vector2i.LEFT:
		player_pos = Vector2(830, 270)
	elif entry_direction == Vector2i.RIGHT:
		player_pos = Vector2(130, 270)
	elif entry_direction == Vector2i.UP:
		player_pos = Vector2(480, 420)
	elif entry_direction == Vector2i.DOWN:
		player_pos = Vector2(480, 120)
	else:
		player_pos = Vector2(480, 270)
	queue_redraw()
 
func _spawn_room_enemies(room: Vector2i) -> void:
	enemies.clear()
	if room == boss_room:
		enemies.append({"pos": Vector2(480, 270), "hp": 25, "boss": true, "cd": 2.0})
		return
	var count := 2 + posmod(room.x + room.y * 2, 3)
	var spots := [
		Vector2(270, 180), Vector2(690, 180), Vector2(270, 360),
		Vector2(690, 360), Vector2(480, 160)
	]
	for i in range(count):
		var p: Vector2 = spots[posmod(i + room.x * 2 + room.y, spots.size())]
		# 0 poursuiveur, 1 tireur, 2 rapide
		var kind := posmod(i + _distance(room), 3)
		var life := 1 if kind == 2 else 2 + int(_distance(room) / 2.0)
		enemies.append({"pos": p, "hp": life, "kind": kind, "cd": 1.5 + i * 0.3})
 
func _shoot(direction: Vector2) -> void:
	if fire_cooldown > 0.0:
		return
	shots.append({"pos": player_pos + direction * 24.0, "vel": direction * SHOT_SPEED})
	fire_cooldown = 0.3
 
func _process(delta: float) -> void:
	if screen != "game" or pause or run_finished:
		return
 
	hit_cooldown = maxf(0.0, hit_cooldown - delta)
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
 
	var movement := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W): movement.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S): movement.y += 1.0
	if Input.is_physical_key_pressed(KEY_A): movement.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D): movement.x += 1.0
	if movement.length_squared() > 0.0:
		_move_player(movement.normalized() * PLAYER_SPEED * delta)
 
	# Tir continu tant qu'une flèche est maintenue.
	if Input.is_key_pressed(KEY_UP): _shoot(Vector2.UP)
	elif Input.is_key_pressed(KEY_DOWN): _shoot(Vector2.DOWN)
	elif Input.is_key_pressed(KEY_LEFT): _shoot(Vector2.LEFT)
	elif Input.is_key_pressed(KEY_RIGHT): _shoot(Vector2.RIGHT)
 
	_update_shots(delta)
	_update_enemies(delta)
	_update_enemy_shots(delta)
	if screen != "game":
		queue_redraw()
		return
	_check_pickups()
	if enemies.is_empty():
		_clear_current_room()
	queue_redraw()
 
func _move_player(amount: Vector2) -> void:
	var target := player_pos + amount
	var crossed := Vector2i.ZERO
	if target.x < 88.0: crossed = Vector2i.LEFT
	elif target.x > 872.0: crossed = Vector2i.RIGHT
	elif target.y < 78.0: crossed = Vector2i.UP
	elif target.y > 462.0: crossed = Vector2i.DOWN
 
	if crossed != Vector2i.ZERO:
		var in_doorway := false
		if crossed == Vector2i.LEFT or crossed == Vector2i.RIGHT:
			in_doorway = target.y >= 230.0 and target.y <= 310.0
		else:
			in_doorway = target.x >= 440.0 and target.x <= 520.0
		var destination := current_room + crossed
		if in_doorway and _has_room(destination) and _room_is_cleared(current_room):
			_enter_room(destination, crossed)
			return
		target.x = clampf(target.x, 88.0, 872.0)
		target.y = clampf(target.y, 78.0, 462.0)
 
	player_pos = target
 
func _room_is_cleared(room: Vector2i) -> bool:
	var state: Dictionary = room_states.get(_room_key(room), {})
	return bool(state.get("cleared", false))
 
func _update_shots(delta: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		var shot: Dictionary = shots[i]
		shot["pos"] = shot["pos"] + shot["vel"] * delta
		shots[i] = shot
		if not Rect2(70, 60, 820, 420).has_point(shot["pos"]):
			shots.remove_at(i)
			continue
		for j in range(enemies.size() - 1, -1, -1):
			var enemy: Dictionary = enemies[j]
			if shot["pos"].distance_to(enemy["pos"]) <= (40.0 if enemy.has("boss") else 23.0):
				enemy["hp"] = int(enemy["hp"]) - damage
				if int(enemy["hp"]) <= 0:
					enemies.remove_at(j)
				else:
					enemies[j] = enemy
				shots.remove_at(i)
				break
 
func _update_enemies(delta: float) -> void:
	for i in range(enemies.size()):
		var enemy: Dictionary = enemies[i]
		var pos: Vector2 = enemy["pos"]
		var speed := ENEMY_SPEED * (0.6 if enemy.has("boss") else 1.0)
		var kind: int = enemy.get("kind", 0)
		var heading := pos.direction_to(player_pos)
		if kind == 2:
			speed *= 1.9
		elif kind == 1:
			# Le tireur garde ses distances et vise le joueur.
			if pos.distance_to(player_pos) < 200.0:
				heading = -heading
			elif pos.distance_to(player_pos) < 280.0:
				heading = Vector2.ZERO
			enemy["cd"] -= delta
			if enemy["cd"] <= 0.0:
				enemy["cd"] = 2.2
				enemy_shots.append({"pos": pos, "vel": pos.direction_to(player_pos) * 190.0})
		pos += heading * speed * delta
		# Les ennemis se repoussent pour ne pas se superposer.
		for other in enemies:
			var other_pos: Vector2 = other["pos"]
			var gap: float = pos.distance_to(other_pos)
			if gap > 0.0 and gap < 32.0:
				pos += other_pos.direction_to(pos) * (32.0 - gap) * 0.5
		enemy["pos"] = pos.clamp(Vector2(104, 94), Vector2(856, 446))
		if enemy.has("boss"):
			enemy["cd"] -= delta
			if enemy["cd"] <= 0.0:
				enemy["cd"] = 2.0
				for k in range(8):
					enemy_shots.append({"pos": enemy["pos"], "vel": Vector2.RIGHT.rotated(k * TAU / 8.0) * 170.0})
		if pos.distance_to(player_pos) < (45.0 if enemy.has("boss") else 25.0):
			_hurt()
 
func _update_enemy_shots(delta: float) -> void:
	for i in range(enemy_shots.size() - 1, -1, -1):
		var shot: Dictionary = enemy_shots[i]
		shot["pos"] += shot["vel"] * delta
		if shot["pos"].distance_to(player_pos) < 16.0:
			_hurt()
			enemy_shots.remove_at(i)
		elif not Rect2(88, 78, 784, 384).has_point(shot["pos"]):
			enemy_shots.remove_at(i)
 
func _hurt() -> void:
	if hit_cooldown > 0.0 or hp <= 0:
		return
	hp -= 1
	hit_cooldown = 0.9
	if hp <= 0:
		_die()
 
func _check_pickups() -> void:
	if not chip_taken and player_pos.distance_to(Vector2(480, 175)) < 28.0:
		chip_taken = true
		damage += 1
		var known: Array = profile.get("unlocked_synergies", [])
		if not known.has("memory_chip"):
			known.append("memory_chip")
		profile["unlocked_synergies"] = known
		_save()
 
func _clear_current_room() -> void:
	var key := _room_key(current_room)
	var state: Dictionary = room_states.get(key, {})
	if bool(state.get("cleared", false)):
		return
	state["cleared"] = true
	room_states[key] = state
	profile["rooms_cleared"] = int(profile.get("rooms_cleared", 0)) + 1
	_save()
	if current_room == boss_room:
		run_finished = true
		screen = "floor_clear"
		profile["floors_cleared"] = int(profile.get("floors_cleared", 0)) + 1
		_save()
 
func _die() -> void:
	run_finished = true
	screen = "dead"
	profile["deaths"] = int(profile.get("deaths", 0)) + 1
	_save()
 
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.025, 0.04, 0.055))
	if screen in ["game", "dead", "floor_clear"]:
		_draw_room()
		if screen == "dead":
			_draw_overlay("UNITÉ HORS SERVICE", "Entrée / Espace : recommencer     Échap : menu")
		elif screen == "floor_clear":
			_draw_overlay("SECTEUR TERMINÉ", "Entrée / Espace : retour au menu")
		elif pause:
			_draw_overlay("PAUSE", "Échap : reprendre     Entrée : menu")
	else:
		_draw_menu()
 
func _draw_room() -> void:
	draw_rect(Rect2(72, 62, 816, 416), Color(0.09, 0.13, 0.16))
	draw_rect(Rect2(88, 78, 784, 384), Color(0.15, 0.20, 0.22))
	for x in range(100, 870, 48):
		draw_line(Vector2(x, 82), Vector2(x, 458), Color(0.20, 0.27, 0.29, 0.5), 1.0)
	for y in range(90, 460, 48):
		draw_line(Vector2(90, y), Vector2(870, y), Color(0.20, 0.27, 0.29, 0.5), 1.0)
 
	_draw_walls_and_doors()
	for k in range(4):
		draw_rect(Rect2(130 + k * 190, 100, 72, 32), Color(0.10, 0.32, 0.37))
		draw_rect(Rect2(136 + k * 190, 106, 60, 20), Color(0.18, 0.57, 0.62))
 
	if not chip_taken and current_room == Vector2i.ZERO:
		draw_circle(Vector2(480, 175), 14, Color(0.12, 0.85, 0.92))
		draw_circle(Vector2(480, 175), 6, Color.WHITE)
 
	for enemy in enemies:
		var p: Vector2 = enemy["pos"]
		var big: bool = enemy.has("boss")
		var body := Color(0.73, 0.25, 0.34)
		if big and enemy["cd"] < 0.5:
			body = Color(1.0, 0.6, 0.2) # annonce l'attaque du boss
		var radius := 34.0 if big else 16.0
		if not big and enemy["kind"] == 1:
			body = Color(1.0, 0.6, 0.2) if enemy["cd"] < 0.4 else Color(0.55, 0.35, 0.80)
		elif not big and enemy["kind"] == 2:
			body = Color(0.45, 0.75, 0.30)
			radius = 11.0
		draw_circle(p, radius, body)
		draw_circle(p + Vector2(-4, -4), 4, Color(1.0, 0.72, 0.68))
	for shot in enemy_shots:
		draw_circle(shot["pos"], 7, Color(1.0, 0.35, 0.7))
	for shot in shots:
		draw_circle(shot["pos"], 5, Color(1.0, 0.84, 0.42))
 
	draw_circle(player_pos + Vector2(0, 8), 12, Color(0.02, 0.03, 0.04, 0.55))
	draw_rect(Rect2(player_pos.x - 9, player_pos.y - 15, 18, 24), Color(0.28, 0.70, 0.82))
	draw_circle(player_pos + Vector2(0, -18), 8, Color(0.65, 0.88, 0.91))
 
	_draw_text(Vector2(24, 28), "PROJET ZÉRO  |  SALLE %02d" % (rooms.find(current_room) + 1) + ("  —  BOSS" if current_room == boss_room else ""), 18, Color.WHITE)
	for i in range(5):
		var heart_color := Color(0.9, 0.22, 0.3) if i < hp else Color(0.25, 0.28, 0.3)
		_draw_heart(Vector2(28 + i * 28, 510), heart_color)
	var door_text := "Portes déverrouillées" if _room_is_cleared(current_room) else "Élimine les ennemis pour ouvrir les portes"
	_draw_text(Vector2(205, 516), "ZQSD : bouger    Flèches : tirer    |    " + door_text, 13, Color(0.78, 0.85, 0.86))
 
func _draw_walls_and_doors() -> void:
	var open := _room_is_cleared(current_room)
	var wall := Color(0.52, 0.67, 0.68)
	var door_color := Color(0.12, 0.20, 0.22) if open else Color(0.65, 0.27, 0.32)
	# Solid room perimeter; only connected sides get a real doorway.
	draw_line(Vector2(88, 78), Vector2(872, 78), wall, 8.0)
	draw_line(Vector2(88, 462), Vector2(872, 462), wall, 8.0)
	draw_line(Vector2(88, 78), Vector2(88, 462), wall, 8.0)
	draw_line(Vector2(872, 78), Vector2(872, 462), wall, 8.0)
	for direction in DIRECTIONS:
		if not _has_room(current_room + direction):
			continue
		if direction == Vector2i.UP:
			draw_line(Vector2(88, 78), Vector2(440, 78), wall, 8.0)
			draw_line(Vector2(520, 78), Vector2(872, 78), wall, 8.0)
			draw_rect(Rect2(440, 68, 80, 18), door_color)
		elif direction == Vector2i.DOWN:
			draw_line(Vector2(88, 462), Vector2(440, 462), wall, 8.0)
			draw_line(Vector2(520, 462), Vector2(872, 462), wall, 8.0)
			draw_rect(Rect2(440, 454, 80, 18), door_color)
		elif direction == Vector2i.LEFT:
			draw_line(Vector2(88, 78), Vector2(88, 230), wall, 8.0)
			draw_line(Vector2(88, 310), Vector2(88, 462), wall, 8.0)
			draw_rect(Rect2(78, 230, 18, 80), door_color)
		elif direction == Vector2i.RIGHT:
			draw_line(Vector2(872, 78), Vector2(872, 230), wall, 8.0)
			draw_line(Vector2(872, 310), Vector2(872, 462), wall, 8.0)
			draw_rect(Rect2(864, 230, 18, 80), door_color)
 
func _draw_heart(p: Vector2, color: Color) -> void:
	draw_circle(p + Vector2(-5, 0), 6, color)
	draw_circle(p + Vector2(5, 0), 6, color)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-11, 1), p + Vector2(11, 1), p + Vector2(0, 13)]), color)
 
func _draw_menu() -> void:
	option_rects.clear()
	_draw_text(Vector2(90, 110), "PROJET ZÉRO", 42, Color(0.55, 0.85, 0.88))
	if screen == "intro":
		_draw_text(Vector2(90, 180), "UNITÉ 001 — INITIALISATION", 18, Color.WHITE)
		_draw_menu_option(Rect2(90, 215, 390, 54), "COMMENCER", 0)
		_draw_text(Vector2(90, 300), "ENTRÉE / ESPACE ou clic souris", 15, Color(0.72, 0.86, 0.88))
	elif screen == "slots":
		_draw_text(Vector2(90, 165), "CHOISIR UNE SAUVEGARDE", 22, Color.WHITE)
		for n in range(3):
			_draw_menu_option(Rect2(110, 195 + n * 68, 390, 52), "SAUVEGARDE %d" % (n + 1), n)
	elif screen == "slot_menu":
		_draw_text(Vector2(90, 165), "SAUVEGARDE %d" % slot, 22, Color.WHITE)
		_draw_menu_option(Rect2(110, 205, 470, 52), "COMMENCER UNE PARTIE", 0)
		_draw_menu_option(Rect2(110, 270, 470, 52), "CODEX DES SYNERGIES", 1)
		_draw_menu_option(Rect2(110, 335, 470, 52), "RETOUR", 2)
	elif screen == "codex":
		_draw_text(Vector2(90, 165), "CODEX DES SYNERGIES", 24, Color.WHITE)
		var known: Array = profile.get("unlocked_synergies", [])
		var color := Color(0.3, 0.9, 0.85) if known.has("memory_chip") else Color(0.4, 0.42, 0.45)
		_draw_text(Vector2(120, 230), "MEMORY CHIP — +1 dégât" if known.has("memory_chip") else "???????? — VERROUILLÉ", 18, color)
		_draw_text(Vector2(120, 300), "ÉCHAP : RETOUR", 16, Color.GRAY)
		_draw_menu_option(Rect2(110, 335, 300, 52), "RETOUR", 0)
 
func _draw_menu_option(rect: Rect2, label: String, index: int) -> void:
	option_rects.append(rect)
	var selected := selected_option == index
	draw_rect(rect, Color(0.12, 0.29, 0.33) if selected else Color(0.08, 0.13, 0.16))
	draw_rect(rect, Color(0.35, 0.83, 0.84) if selected else Color(0.25, 0.38, 0.41), false, 2.0)
	_draw_text(rect.position + Vector2(18, 33), (">  " if selected else "   ") + label, 18, Color.WHITE if selected else Color(0.68, 0.79, 0.81))
 
func _draw_overlay(title: String, subtitle: String) -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.01, 0.02, 0.03, 0.78))
	_draw_text(Vector2(280, 235), title, 30, Color.WHITE)
	_draw_text(Vector2(210, 285), subtitle, 16, Color(0.72, 0.84, 0.86))
 
func _draw_text(pos: Vector2, value: String, font_size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
 extends Control

const SAVE_DIR := "user://saves/"
const ROOM_SIZE := Vector2(960.0, 540.0)
const PLAYER_SPEED := 220.0
const ENEMY_SPEED := 58.0
const SHOT_SPEED := 460.0
const ROOM_COUNT := 9
const DIRECTIONS: Array[Vector2i] = [
	Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT
]

var rooms: Array[Vector2i] = []
var boss_room := Vector2i.ZERO
var enemy_shots: Array[Dictionary] = []
var screen := "intro"
var slot := 0
var profile: Dictionary = {}
var selected_option := 0
var option_rects: Array[Rect2] = []
var player_pos := Vector2(480, 270)
var current_room := Vector2i.ZERO
var room_states: Dictionary = {}
var enemies: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var hp := 5
var damage := 1
var chip_taken := false
var hit_cooldown := 0.0
var fire_cooldown := 0.0
var pause := false
var run_finished := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))
	queue_redraw()

func _room_key(room: Vector2i) -> String:
	return "%d,%d" % [room.x, room.y]

func _has_room(room: Vector2i) -> bool:
	return rooms.has(room)

func _load_slot(n: int) -> void:
	slot = n
	var path := SAVE_DIR + "slot_%d.json" % slot
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file != null:
			var parsed = JSON.parse_string(file.get_as_text())
			profile = parsed if parsed is Dictionary else {}
		else:
			profile = {}
	else:
		profile = {}
	profile["unlocked_synergies"] = profile.get("unlocked_synergies", [])
	profile["runs"] = int(profile.get("runs", 0))
	profile["rooms_cleared"] = int(profile.get("rooms_cleared", 0))
	screen = "slot_menu"
	selected_option = 0
	queue_redraw()

func _save() -> void:
	if slot <= 0:
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))
	var file := FileAccess.open(SAVE_DIR + "slot_%d.json" % slot, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(profile, "\t"))

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key: Key = event.keycode
		if screen == "intro":
			if key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				screen = "slots"
				selected_option = 0
		elif screen == "slots":
			if key in [KEY_UP, KEY_DOWN]:
				selected_option = posmod(selected_option + (1 if key == KEY_DOWN else -1), 3)
			elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				_load_slot(selected_option + 1)
			elif key in [KEY_1, KEY_2, KEY_3]:
				_load_slot(key - KEY_1 + 1)
		elif screen == "slot_menu":
			if key in [KEY_UP, KEY_DOWN]:
				selected_option = posmod(selected_option + (1 if key == KEY_DOWN else -1), 3)
			elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				_activate_slot_option(selected_option)
			elif key == KEY_C:
				screen = "codex"
				selected_option = 0
			elif key == KEY_ESCAPE:
				screen = "slots"
				selected_option = slot - 1
		elif screen == "codex":
			if key == KEY_ESCAPE:
				screen = "slot_menu"
				selected_option = 1
		elif screen == "game":
			if key == KEY_ESCAPE:
				pause = not pause
			elif pause and key in [KEY_ENTER, KEY_KP_ENTER]:
				screen = "slot_menu"
				selected_option = 0
		elif screen == "dead":
			if key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				_start_run()
			elif key == KEY_ESCAPE:
				screen = "slot_menu"
				selected_option = 0
		elif screen == "floor_clear":
			if key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				screen = "slot_menu"
				selected_option = 0
		queue_redraw()

	elif event is InputEventMouseMotion:
		_update_mouse_selection(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_update_mouse_selection(event.position)
		_activate_mouse_option(event.position)

func _activate_slot_option(index: int) -> void:
	match index:
		0:
			_start_run()
		1:
			screen = "codex"
		2:
			screen = "slots"
			selected_option = slot - 1
	queue_redraw()

func _update_mouse_selection(pos: Vector2) -> void:
	if screen not in ["slots", "slot_menu"]:
		return
	for i in range(option_rects.size()):
		if option_rects[i].has_point(pos):
			selected_option = i
			queue_redraw()
			return

func _activate_mouse_option(pos: Vector2) -> void:
	for i in range(option_rects.size()):
		if option_rects[i].has_point(pos):
			if screen == "intro":
				screen = "slots"
				selected_option = 0
				queue_redraw()
			elif screen == "slots":
				_load_slot(i + 1)
			elif screen == "slot_menu":
				_activate_slot_option(i)
			elif screen == "codex":
				screen = "slot_menu"
				queue_redraw()
			return

func _start_run() -> void:
	screen = "game"
	pause = false
	run_finished = false
	hp = 5
	damage = 1
	chip_taken = false
	hit_cooldown = 0.0
	fire_cooldown = 0.0
	player_pos = Vector2(480, 270)
	current_room = Vector2i.ZERO
	_generate_map()
	room_states.clear()
	enemies.clear()
	shots.clear()
	for room in rooms:
		room_states[_room_key(room)] = {"visited": false, "cleared": room == Vector2i.ZERO}
	profile["runs"] = int(profile.get("runs", 0)) + 1
	_enter_room(current_room, Vector2i.ZERO)
	_save()
	queue_redraw()

func _generate_map() -> void:
	rooms = [Vector2i.ZERO]
	while rooms.size() < ROOM_COUNT:
		var next: Vector2i = rooms.pick_random() + DIRECTIONS.pick_random()
		var neighbours := 0
		for d in DIRECTIONS:
			if rooms.has(next + d):
				neighbours += 1
		# Un seul voisin : la carte fait des branches et des culs-de-sac.
		if not rooms.has(next) and neighbours == 1:
			rooms.append(next)
	boss_room = rooms[1]
	for room in rooms:
		if _distance(room) > _distance(boss_room):
			boss_room = room

func _distance(room: Vector2i) -> int:
	return absi(room.x) + absi(room.y)

func _enter_room(room: Vector2i, entry_direction: Vector2i) -> void:
	current_room = room
	shots.clear()
	enemy_shots.clear()
	hit_cooldown = 0.8
	var state: Dictionary = room_states.get(_room_key(room), {"visited": false, "cleared": false})
	state["visited"] = true
	room_states[_room_key(room)] = state
	enemies.clear()
	if not bool(state.get("cleared", false)):
		_spawn_room_enemies(room)
	if entry_direction == Vector2i.LEFT:
		player_pos = Vector2(830, 270)
	elif entry_direction == Vector2i.RIGHT:
		player_pos = Vector2(130, 270)
	elif entry_direction == Vector2i.UP:
		player_pos = Vector2(480, 420)
	elif entry_direction == Vector2i.DOWN:
		player_pos = Vector2(480, 120)
	else:
		player_pos = Vector2(480, 270)
	queue_redraw()

func _spawn_room_enemies(room: Vector2i) -> void:
	enemies.clear()
	if room == boss_room:
		enemies.append({"pos": Vector2(480, 270), "hp": 25, "boss": true, "cd": 2.0})
		return
	var count := 2 + posmod(room.x + room.y * 2, 3)
	var spots := [
		Vector2(270, 180), Vector2(690, 180), Vector2(270, 360),
		Vector2(690, 360), Vector2(480, 160)
	]
	for i in range(count):
		var p: Vector2 = spots[posmod(i + room.x * 2 + room.y, spots.size())]
		enemies.append({"pos": p, "hp": 2 + int(_distance(room) / 2.0)})

func _shoot(direction: Vector2) -> void:
	if fire_cooldown > 0.0:
		return
	shots.append({"pos": player_pos + direction * 24.0, "vel": direction * SHOT_SPEED})
	fire_cooldown = 0.3

func _process(delta: float) -> void:
	if screen != "game" or pause or run_finished:
		return

	hit_cooldown = maxf(0.0, hit_cooldown - delta)
	fire_cooldown = maxf(0.0, fire_cooldown - delta)

	var movement := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W): movement.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S): movement.y += 1.0
	if Input.is_physical_key_pressed(KEY_A): movement.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D): movement.x += 1.0
	if movement.length_squared() > 0.0:
		_move_player(movement.normalized() * PLAYER_SPEED * delta)

	# Tir continu tant qu'une flèche est maintenue.
	if Input.is_key_pressed(KEY_UP): _shoot(Vector2.UP)
	elif Input.is_key_pressed(KEY_DOWN): _shoot(Vector2.DOWN)
	elif Input.is_key_pressed(KEY_LEFT): _shoot(Vector2.LEFT)
	elif Input.is_key_pressed(KEY_RIGHT): _shoot(Vector2.RIGHT)

	_update_shots(delta)
	_update_enemies(delta)
	_update_enemy_shots(delta)
	if screen != "game":
		queue_redraw()
		return
	_check_pickups()
	if enemies.is_empty():
		_clear_current_room()
	queue_redraw()

func _move_player(amount: Vector2) -> void:
	var target := player_pos + amount
	var crossed := Vector2i.ZERO
	if target.x < 88.0: crossed = Vector2i.LEFT
	elif target.x > 872.0: crossed = Vector2i.RIGHT
	elif target.y < 78.0: crossed = Vector2i.UP
	elif target.y > 462.0: crossed = Vector2i.DOWN

	if crossed != Vector2i.ZERO:
		var in_doorway := false
		if crossed == Vector2i.LEFT or crossed == Vector2i.RIGHT:
			in_doorway = target.y >= 230.0 and target.y <= 310.0
		else:
			in_doorway = target.x >= 440.0 and target.x <= 520.0
		var destination := current_room + crossed
		if in_doorway and _has_room(destination) and _room_is_cleared(current_room):
			_enter_room(destination, crossed)
			return
		target.x = clampf(target.x, 88.0, 872.0)
		target.y = clampf(target.y, 78.0, 462.0)

	player_pos = target

func _room_is_cleared(room: Vector2i) -> bool:
	var state: Dictionary = room_states.get(_room_key(room), {})
	return bool(state.get("cleared", false))

func _update_shots(delta: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		var shot: Dictionary = shots[i]
		shot["pos"] = shot["pos"] + shot["vel"] * delta
		shots[i] = shot
		if not Rect2(70, 60, 820, 420).has_point(shot["pos"]):
			shots.remove_at(i)
			continue
		for j in range(enemies.size() - 1, -1, -1):
			var enemy: Dictionary = enemies[j]
			if shot["pos"].distance_to(enemy["pos"]) <= (40.0 if enemy.has("boss") else 23.0):
				enemy["hp"] = int(enemy["hp"]) - damage
				if int(enemy["hp"]) <= 0:
					enemies.remove_at(j)
				else:
					enemies[j] = enemy
				shots.remove_at(i)
				break

func _update_enemies(delta: float) -> void:
	for i in range(enemies.size()):
		var enemy: Dictionary = enemies[i]
		var pos: Vector2 = enemy["pos"]
		var speed := ENEMY_SPEED * (0.6 if enemy.has("boss") else 1.0)
		pos += pos.direction_to(player_pos) * speed * delta
		# Les ennemis se repoussent pour ne pas se superposer.
		for other in enemies:
			var gap: float = pos.distance_to(other["pos"])
			if gap > 0.0 and gap < 32.0:
				pos += (other["pos"] as Vector2).direction_to(pos) * (32.0 - gap) * 0.5
		enemy["pos"] = pos.clamp(Vector2(104, 94), Vector2(856, 446))
		if enemy.has("boss"):
			enemy["cd"] -= delta
			if enemy["cd"] <= 0.0:
				enemy["cd"] = 2.0
				for k in range(8):
					enemy_shots.append({"pos": enemy["pos"], "vel": Vector2.RIGHT.rotated(k * TAU / 8.0) * 170.0})
		if pos.distance_to(player_pos) < (45.0 if enemy.has("boss") else 25.0):
			_hurt()

func _update_enemy_shots(delta: float) -> void:
	for i in range(enemy_shots.size() - 1, -1, -1):
		var shot: Dictionary = enemy_shots[i]
		shot["pos"] += shot["vel"] * delta
		if shot["pos"].distance_to(player_pos) < 16.0:
			_hurt()
			enemy_shots.remove_at(i)
		elif not Rect2(88, 78, 784, 384).has_point(shot["pos"]):
			enemy_shots.remove_at(i)

func _hurt() -> void:
	if hit_cooldown > 0.0 or hp <= 0:
		return
	hp -= 1
	hit_cooldown = 0.9
	if hp <= 0:
		_die()

func _check_pickups() -> void:
	if not chip_taken and player_pos.distance_to(Vector2(480, 175)) < 28.0:
		chip_taken = true
		damage += 1
		var known: Array = profile.get("unlocked_synergies", [])
		if not known.has("memory_chip"):
			known.append("memory_chip")
		profile["unlocked_synergies"] = known
		_save()

func _clear_current_room() -> void:
	var key := _room_key(current_room)
	var state: Dictionary = room_states.get(key, {})
	if bool(state.get("cleared", false)):
		return
	state["cleared"] = true
	room_states[key] = state
	profile["rooms_cleared"] = int(profile.get("rooms_cleared", 0)) + 1
	_save()
	if current_room == boss_room:
		run_finished = true
		screen = "floor_clear"
		profile["floors_cleared"] = int(profile.get("floors_cleared", 0)) + 1
		_save()

func _die() -> void:
	run_finished = true
	screen = "dead"
	profile["deaths"] = int(profile.get("deaths", 0)) + 1
	_save()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.025, 0.04, 0.055))
	if screen in ["game", "dead", "floor_clear"]:
		_draw_room()
		if screen == "dead":
			_draw_overlay("UNITÉ HORS SERVICE", "Entrée / Espace : recommencer     Échap : menu")
		elif screen == "floor_clear":
			_draw_overlay("SECTEUR TERMINÉ", "Entrée / Espace : retour au menu")
		elif pause:
			_draw_overlay("PAUSE", "Échap : reprendre     Entrée : menu")
	else:
		_draw_menu()

func _draw_room() -> void:
	draw_rect(Rect2(72, 62, 816, 416), Color(0.09, 0.13, 0.16))
	draw_rect(Rect2(88, 78, 784, 384), Color(0.15, 0.20, 0.22))
	for x in range(100, 870, 48):
		draw_line(Vector2(x, 82), Vector2(x, 458), Color(0.20, 0.27, 0.29, 0.5), 1.0)
	for y in range(90, 460, 48):
		draw_line(Vector2(90, y), Vector2(870, y), Color(0.20, 0.27, 0.29, 0.5), 1.0)

	_draw_walls_and_doors()
	for k in range(4):
		draw_rect(Rect2(130 + k * 190, 100, 72, 32), Color(0.10, 0.32, 0.37))
		draw_rect(Rect2(136 + k * 190, 106, 60, 20), Color(0.18, 0.57, 0.62))

	if not chip_taken and current_room == Vector2i.ZERO:
		draw_circle(Vector2(480, 175), 14, Color(0.12, 0.85, 0.92))
		draw_circle(Vector2(480, 175), 6, Color.WHITE)

	for enemy in enemies:
		var p: Vector2 = enemy["pos"]
		var big: bool = enemy.has("boss")
		var body := Color(0.73, 0.25, 0.34)
		if big and enemy["cd"] < 0.5:
			body = Color(1.0, 0.6, 0.2) # annonce l'attaque du boss
		draw_circle(p, 34 if big else 16, body)
		draw_circle(p + Vector2(-4, -4), 4, Color(1.0, 0.72, 0.68))
	for shot in enemy_shots:
		draw_circle(shot["pos"], 7, Color(1.0, 0.35, 0.7))
	for shot in shots:
		draw_circle(shot["pos"], 5, Color(1.0, 0.84, 0.42))

	draw_circle(player_pos + Vector2(0, 8), 12, Color(0.02, 0.03, 0.04, 0.55))
	draw_rect(Rect2(player_pos.x - 9, player_pos.y - 15, 18, 24), Color(0.28, 0.70, 0.82))
	draw_circle(player_pos + Vector2(0, -18), 8, Color(0.65, 0.88, 0.91))

	_draw_text(Vector2(24, 28), "PROJET ZÉRO  |  SALLE %02d" % (rooms.find(current_room) + 1) + ("  —  BOSS" if current_room == boss_room else ""), 18, Color.WHITE)
	for i in range(5):
		var heart_color := Color(0.9, 0.22, 0.3) if i < hp else Color(0.25, 0.28, 0.3)
		_draw_heart(Vector2(28 + i * 28, 510), heart_color)
	var door_text := "Portes déverrouillées" if _room_is_cleared(current_room) else "Élimine les ennemis pour ouvrir les portes"
	_draw_text(Vector2(205, 516), "ZQSD : bouger    Flèches : tirer    |    " + door_text, 13, Color(0.78, 0.85, 0.86))

func _draw_walls_and_doors() -> void:
	var open := _room_is_cleared(current_room)
	var wall := Color(0.52, 0.67, 0.68)
	var door_color := Color(0.12, 0.20, 0.22) if open else Color(0.65, 0.27, 0.32)
	# Solid room perimeter; only connected sides get a real doorway.
	draw_line(Vector2(88, 78), Vector2(872, 78), wall, 8.0)
	draw_line(Vector2(88, 462), Vector2(872, 462), wall, 8.0)
	draw_line(Vector2(88, 78), Vector2(88, 462), wall, 8.0)
	draw_line(Vector2(872, 78), Vector2(872, 462), wall, 8.0)
	for direction in DIRECTIONS:
		if not _has_room(current_room + direction):
			continue
		if direction == Vector2i.UP:
			draw_line(Vector2(88, 78), Vector2(440, 78), wall, 8.0)
			draw_line(Vector2(520, 78), Vector2(872, 78), wall, 8.0)
			draw_rect(Rect2(440, 68, 80, 18), door_color)
		elif direction == Vector2i.DOWN:
			draw_line(Vector2(88, 462), Vector2(440, 462), wall, 8.0)
			draw_line(Vector2(520, 462), Vector2(872, 462), wall, 8.0)
			draw_rect(Rect2(440, 454, 80, 18), door_color)
		elif direction == Vector2i.LEFT:
			draw_line(Vector2(88, 78), Vector2(88, 230), wall, 8.0)
			draw_line(Vector2(88, 310), Vector2(88, 462), wall, 8.0)
			draw_rect(Rect2(78, 230, 18, 80), door_color)
		elif direction == Vector2i.RIGHT:
			draw_line(Vector2(872, 78), Vector2(872, 230), wall, 8.0)
			draw_line(Vector2(872, 310), Vector2(872, 462), wall, 8.0)
			draw_rect(Rect2(864, 230, 18, 80), door_color)

func _draw_heart(p: Vector2, color: Color) -> void:
	draw_circle(p + Vector2(-5, 0), 6, color)
	draw_circle(p + Vector2(5, 0), 6, color)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-11, 1), p + Vector2(11, 1), p + Vector2(0, 13)]), color)

func _draw_menu() -> void:
	option_rects.clear()
	_draw_text(Vector2(90, 110), "PROJET ZÉRO", 42, Color(0.55, 0.85, 0.88))
	if screen == "intro":
		_draw_text(Vector2(90, 180), "UNITÉ 001 — INITIALISATION", 18, Color.WHITE)
		_draw_menu_option(Rect2(90, 215, 390, 54), "COMMENCER", 0)
		_draw_text(Vector2(90, 300), "ENTRÉE / ESPACE ou clic souris", 15, Color(0.72, 0.86, 0.88))
	elif screen == "slots":
		_draw_text(Vector2(90, 165), "CHOISIR UNE SAUVEGARDE", 22, Color.WHITE)
		for n in range(3):
			_draw_menu_option(Rect2(110, 195 + n * 68, 390, 52), "SAUVEGARDE %d" % (n + 1), n)
	elif screen == "slot_menu":
		_draw_text(Vector2(90, 165), "SAUVEGARDE %d" % slot, 22, Color.WHITE)
		_draw_menu_option(Rect2(110, 205, 470, 52), "COMMENCER UNE PARTIE", 0)
		_draw_menu_option(Rect2(110, 270, 470, 52), "CODEX DES SYNERGIES", 1)
		_draw_menu_option(Rect2(110, 335, 470, 52), "RETOUR", 2)
	elif screen == "codex":
		_draw_text(Vector2(90, 165), "CODEX DES SYNERGIES", 24, Color.WHITE)
		var known: Array = profile.get("unlocked_synergies", [])
		var color := Color(0.3, 0.9, 0.85) if known.has("memory_chip") else Color(0.4, 0.42, 0.45)
		_draw_text(Vector2(120, 230), "MEMORY CHIP — +1 dégât" if known.has("memory_chip") else "???????? — VERROUILLÉ", 18, color)
		_draw_text(Vector2(120, 300), "ÉCHAP : RETOUR", 16, Color.GRAY)
		_draw_menu_option(Rect2(110, 335, 300, 52), "RETOUR", 0)

func _draw_menu_option(rect: Rect2, label: String, index: int) -> void:
	option_rects.append(rect)
	var selected := selected_option == index
	draw_rect(rect, Color(0.12, 0.29, 0.33) if selected else Color(0.08, 0.13, 0.16))
	draw_rect(rect, Color(0.35, 0.83, 0.84) if selected else Color(0.25, 0.38, 0.41), false, 2.0)
	_draw_text(rect.position + Vector2(18, 33), (">  " if selected else "   ") + label, 18, Color.WHITE if selected else Color(0.68, 0.79, 0.81))

func _draw_overlay(title: String, subtitle: String) -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.01, 0.02, 0.03, 0.78))
	_draw_text(Vector2(280, 235), title, 30, Color.WHITE)
	_draw_text(Vector2(210, 285), subtitle, 16, Color(0.72, 0.84, 0.86))

func _draw_text(pos: Vector2, value: String, font_size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
