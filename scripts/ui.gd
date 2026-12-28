extends Control

const SAVE_DIR := "user://saves/"
var screen := "intro"
var slot := 0
var profile: Dictionary = {}
var player_pos := Vector2(480, 270)
var room_index := 0
var hp := 5
var damage := 1
var chip_taken := false
var enemies: Array[Vector2] = [Vector2(300, 220), Vector2(650, 310)]
var shots: Array[Dictionary] = []
var doors: Array[Rect2] = []
var pause := false

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))
    _show_intro()

func _show_intro() -> void:
    screen = "intro"
    queue_redraw()

func _load_slot(n: int) -> void:
    slot = n
    var path := SAVE_DIR + "slot_%d.json" % slot
    if FileAccess.file_exists(path):
        var f := FileAccess.open(path, FileAccess.READ)
        var parsed = JSON.parse_string(f.get_as_text())
        profile = parsed if parsed is Dictionary else {}
    else:
        profile = {"bosses": [], "unlocked_synergies": [], "deaths": [], "runs": 0}
    screen = "slot_menu"
    queue_redraw()

func _save() -> void:
    var f := FileAccess.open(SAVE_DIR + "slot_%d.json" % slot, FileAccess.WRITE)
    f.store_string(JSON.stringify(profile, "\t"))

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if screen == "intro":
            screen = "slots"
        elif screen == "slots":
            if event.keycode in [KEY_1, KEY_2, KEY_3]: _load_slot(event.keycode - KEY_1 + 1)
        elif screen == "slot_menu":
            if event.keycode in [KEY_ENTER, KEY_KP_ENTER]: _start_run()
            elif event.keycode == KEY_C: screen = "codex"
            elif event.keycode == KEY_ESCAPE: screen = "slots"
        elif screen == "codex" and event.keycode == KEY_ESCAPE: screen = "slot_menu"
        elif screen == "clear" and event.keycode in [KEY_ENTER, KEY_KP_ENTER]: _use_door(); screen = "game"
        elif screen == "game":
            if event.keycode == KEY_ESCAPE: pause = not pause
            if event.keycode == KEY_E: _use_door()
            if event.keycode == KEY_UP: _shoot(Vector2.UP)
            if event.keycode == KEY_DOWN: _shoot(Vector2.DOWN)
            if event.keycode == KEY_LEFT: _shoot(Vector2.LEFT)
            if event.keycode == KEY_RIGHT: _shoot(Vector2.RIGHT)
        queue_redraw()

func _process(delta: float) -> void:
    if screen != "game" or pause: return
    var dir := Vector2.ZERO
    if Input.is_physical_key_pressed(KEY_W): dir.y -= 1
    if Input.is_physical_key_pressed(KEY_S): dir.y += 1
    if Input.is_physical_key_pressed(KEY_A): dir.x -= 1
    if Input.is_physical_key_pressed(KEY_D): dir.x += 1
    if dir.length() > 0: player_pos += dir.normalized() * 210.0 * delta
    player_pos.x = clampf(player_pos.x, 100, 860)
    player_pos.y = clampf(player_pos.y, 100, 440)
    for i in range(shots.size()-1, -1, -1):
        shots[i].p += shots[i].v * delta
        if not Rect2(70,70,820,400).has_point(shots[i].p): shots.remove_at(i)
    for i in range(enemies.size()-1, -1, -1):
        var e: Vector2 = enemies[i]
        if e.distance_to(player_pos) > 24: enemies[i] = e + (player_pos-e).normalized()*55.0*delta
        for j in range(shots.size()-1, -1, -1):
            if shots[j].p.distance_to(enemies[i]) < 22:
                enemies.remove_at(i); shots.remove_at(j); break
    if not chip_taken and player_pos.distance_to(Vector2(480, 175)) < 28:
        chip_taken = true; damage += 1
        var known: Array = profile.get("unlocked_synergies", [])
        if not known.has("memory_chip"): known.append("memory_chip")
        profile["unlocked_synergies"] = known; _save()
    if enemies.is_empty():
        profile["bosses"] = profile.get("bosses", [])
        profile["rooms_cleared"] = int(profile.get("rooms_cleared", 0)) + 1
        _save(); screen = "clear"
    queue_redraw()

func _start_run() -> void:
    screen = "game"; pause = false; hp = 5; damage = 1; chip_taken = false
    player_pos = Vector2(480, 270)
    enemies = [Vector2(300, 220), Vector2(650, 310), Vector2(650, 180)]
    shots.clear(); profile["runs"] = int(profile.get("runs", 0)) + 1; _save()

func _shoot(v: Vector2) -> void:
    shots.append({"p": player_pos + v*24, "v": v*430.0})

func _use_door() -> void:
    room_index += 1
    enemies = [Vector2(250, 200), Vector2(700, 330)]
    chip_taken = true
    player_pos = Vector2(480, 270)

func _draw() -> void:
    var c := Color(0.035,0.055,0.075)
    draw_rect(Rect2(Vector2.ZERO, size), c)
    if screen in ["game","clear"]:
        _draw_room()
    else:
        _draw_menu()

func _draw_room() -> void:
    draw_rect(Rect2(72,62,816,416), Color(0.10,0.14,0.17))
    draw_rect(Rect2(88,78,784,384), Color(0.16,0.20,0.21))
    for x in range(100,870,48):
        draw_line(Vector2(x,82),Vector2(x,458),Color(0.20,0.25,0.25,0.55),1)
    for y in range(90,460,48):
        draw_line(Vector2(90,y),Vector2(870,y),Color(0.20,0.25,0.25,0.55),1)
    for k in range(4):
        draw_rect(Rect2(130+k*190,100,72,32),Color(0.10,0.35,0.39))
        draw_rect(Rect2(136+k*190,106,60,20),Color(0.18,0.65,0.67))
    draw_rect(Rect2(450,62,60,16),Color(0.65,0.75,0.68))
    draw_rect(Rect2(450,462,60,16),Color(0.65,0.75,0.68))
    if not chip_taken:
        draw_circle(Vector2(480,175),13,Color(0.2,0.9,0.95)); draw_circle(Vector2(480,175),6,Color.WHITE)
    for e in enemies: draw_circle(e,15,Color(0.75,0.28,0.35))
    for s in shots: draw_circle(s.p,5,Color(0.95,0.85,0.5))
    draw_circle(player_pos+Vector2(0,8),12,Color(0.02,0.03,0.04,0.5))
    draw_rect(Rect2(player_pos.x-9,player_pos.y-15,18,24),Color(0.3,0.72,0.82))
    draw_circle(player_pos+Vector2(0,-18),8,Color(0.65,0.85,0.88))
    _draw_text(Vector2(24,28),"PROJET ZERO  |  SALLE %02d" % (room_index+1),18,Color.WHITE)
    for i in range(5):
        var col := Color(0.9,0.22,0.3) if i < hp else Color(0.25,0.28,0.3)
        _draw_heart(Vector2(28+i*28,510),col)
    _draw_text(Vector2(200,516),"ZQSD : bouger    Flèches : tirer    E : porte",14,Color(0.75,0.82,0.83))
    if pause: _draw_text(Vector2(440,270),"PAUSE  —  ÉCHAP",24,Color.WHITE)

func _draw_heart(p: Vector2, col: Color) -> void:
    draw_circle(p+Vector2(-5,0),6,col); draw_circle(p+Vector2(5,0),6,col)
    draw_colored_polygon(PackedVector2Array([p+Vector2(-11,1),p+Vector2(11,1),p+Vector2(0,13)]),col)

func _draw_menu() -> void:
    _draw_text(Vector2(90,110),"PROJET ZÉRO",42,Color(0.55,0.85,0.88))
    if screen == "intro": _draw_text(Vector2(90,180),"UNITÉ 001 — INITIALISATION    [ENTRÉE]",18,Color.WHITE)
    elif screen == "slots":
        _draw_text(Vector2(90,165),"CHOISIR UNE SAUVEGARDE",22,Color.WHITE)
        for n in range(1,4): _draw_text(Vector2(120,220+n*55),"[%d]  SAUVEGARDE %d" % [n,n],20,Color(0.6,0.85,0.85))
    elif screen == "slot_menu":
        _draw_text(Vector2(90,165),"SAUVEGARDE %d" % slot,22,Color.WHITE)
        _draw_text(Vector2(120,235),"[ENTRÉE] COMMENCER / REPRENDRE",18,Color.WHITE)
        _draw_text(Vector2(120,285),"[C] CODEX DES SYNERGIES",18,Color(0.4,0.85,0.9))
        _draw_text(Vector2(120,335),"[ÉCHAP] RETOUR",16,Color.GRAY)
    elif screen == "codex":
        _draw_text(Vector2(90,165),"CODEX DES SYNERGIES",24,Color.WHITE)
        var known: Array = profile.get("unlocked_synergies", [])
        var col := Color(0.3,0.9,0.85) if known.has("memory_chip") else Color(0.35,0.37,0.4)
        _draw_text(Vector2(120,230),"MEMORY CHIP — +1 dégâts" if known.has("memory_chip") else "???????? — VERROUILLÉ",18,col)
        _draw_text(Vector2(120,290),"[ÉCHAP] RETOUR",16,Color.GRAY)
    elif screen == "clear": _draw_text(Vector2(90,200),"SALLE NETTOYÉE  [ENTRÉE POUR CONTINUER]",20,Color.WHITE)


func _draw_text(pos: Vector2, text: String, font_size: int, color: Color) -> void:
    draw_string(ThemeDB.fallback_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
