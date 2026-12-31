extends Node3D

const TEAMS = [
    {"name":"RRQ Hoshi","region":"ID","rating":91,"color":Color("#f5c400")},
    {"name":"ONIC Esports","region":"ID","rating":93,"color":Color("#f0df00")},
    {"name":"EVOS Glory","region":"ID","rating":88,"color":Color("#e8edf4")},
    {"name":"Alter Ego","region":"ID","rating":87,"color":Color("#e63b45")},
    {"name":"Bigetron Alpha","region":"ID","rating":86,"color":Color("#d52b35")},
    {"name":"Geek Fam","region":"ID","rating":84,"color":Color("#4aa8df")},
    {"name":"Team Liquid","region":"INT","rating":92,"color":Color("#3d9bd9")},
    {"name":"AP.Bren","region":"PH","rating":94,"color":Color("#f2a23a")},
    {"name":"Blacklist International","region":"PH","rating":90,"color":Color("#242424")},
    {"name":"Falcons","region":"INT","rating":89,"color":Color("#e5e5e5")}
]

var selected_team := 0
var selected_competition := "MPL Indonesia"
var week := 1
var wins := 0
var losses := 0
var points := 0
var log_lines: Array[String] = []
var ui: CanvasLayer
var content: VBoxContainer
var status_label: Label
var arena_spin := 0.0

var roster_database: Dictionary = {}
var roster_records: Array = []
var staff_records: Array = []
var selected_roster_season := 18
var selected_roster_team_name := ""


func _ready() -> void:
    _load_roster_database()
    _build_3d_arena()
    _build_ui()
    _show_dashboard()

func _process(delta: float) -> void:
    arena_spin += delta * 0.12
    var stage := get_node_or_null("Arena/Stage")
    if stage:
        stage.rotation.y = sin(arena_spin) * 0.035

func _build_3d_arena() -> void:
    var arena := Node3D.new()
    arena.name = "Arena"
    add_child(arena)

    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("#8294b5")
    env.ambient_light_energy = 0.65
    world.environment = env
    arena.add_child(world)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 7.5, 13)
    camera.rotation_degrees = Vector3(-24, 0, 0)
    camera.current = true
    arena.add_child(camera)

    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-55, -25, 0)
    light.light_energy = 1.4
    arena.add_child(light)

    var floor := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(24, 18)
    floor.mesh = plane
    floor.position.y = -0.6
    var floor_mat := StandardMaterial3D.new()
    floor_mat.albedo_color = Color("#101b32")
    floor_mat.roughness = 0.9
    floor.material_override = floor_mat
    arena.add_child(floor)

    var stage := Node3D.new()
    stage.name = "Stage"
    arena.add_child(stage)

    _add_box(stage, Vector3(0, -0.25, 0), Vector3(11, 0.5, 5), Color("#182d50"))
    _add_box(stage, Vector3(0, 0.05, -2.45), Vector3(11, 1.1, 0.25), Color("#00b9a7"))
    _add_box(stage, Vector3(-5.35, 0.05, 0), Vector3(0.25, 1.1, 5), Color("#00b9a7"))
    _add_box(stage, Vector3(5.35, 0.05, 0), Vector3(0.25, 1.1, 5), Color("#00b9a7"))
    _add_box(stage, Vector3(0, 0.03, 2.45), Vector3(11, 1.1, 0.25), Color("#00b9a7"))

    for x in [-3.8, -1.9, 0.0, 1.9, 3.8]:
        _add_box(stage, Vector3(x, 0.25, -1.7), Vector3(1.25, 0.12, 0.9), Color("#253e67"))
        _add_box(stage, Vector3(x, 0.25, 1.7), Vector3(1.25, 0.12, 0.9), Color("#253e67"))

    for i in range(8):
        var pillar := MeshInstance3D.new()
        var cylinder := CylinderMesh.new()
        cylinder.top_radius = 0.12
        cylinder.bottom_radius = 0.18
        cylinder.height = 3.2
        pillar.mesh = cylinder
        pillar.position = Vector3(-7.0 + i * 2.0, 1.0, -4.3)
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color("#13c9b5") if i % 2 == 0 else Color("#f4bd45")
        pillar.material_override = mat
        arena.add_child(pillar)

    var title := Label3D.new()
    title.text = "ESPORTS ARENA"
    title.font_size = 72
    title.position = Vector3(0, 3.0, -4.2)
    title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    title.modulate = Color("#ffffff")
    arena.add_child(title)

func _add_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> void:
    var mesh_instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh_instance.mesh = box
    mesh_instance.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = 0.18
    material.roughness = 0.55
    mesh_instance.material_override = material
    parent.add_child(mesh_instance)

func _build_ui() -> void:
    ui = CanvasLayer.new()
    add_child(ui)

    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.add_child(root)

    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.size = Vector2(420, 684)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.035, 0.055, 0.095, 0.94)
    style.border_color = Color("#1dcbb7")
    style.set_border_width_all(2)
    style.set_corner_radius_all(14)
    panel.add_theme_stylebox_override("panel", style)
    root.add_child(panel)

    var outer := VBoxContainer.new()
    outer.add_theme_constant_override("separation", 10)
    panel.add_child(outer)

    var header := HBoxContainer.new()
    outer.add_child(header)
    var logo := Label.new()
    logo.text = "MPL"
    logo.add_theme_font_size_override("font_size", 30)
    logo.add_theme_color_override("font_color", Color("#19d5c0"))
    header.add_child(logo)
    var heading := Label.new()
    heading.text = "  ESPORTS MANAGER"
    heading.add_theme_font_size_override("font_size", 21)
    heading.add_theme_color_override("font_color", Color.WHITE)
    heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(heading)

    status_label = Label.new()
    status_label.text = "SEASON 1  •  WEEK 1"
    status_label.add_theme_color_override("font_color", Color("#f3c85b"))
    outer.add_child(status_label)

    var nav := GridContainer.new()
    nav.columns = 2
    nav.add_theme_constant_override("h_separation", 8)
    nav.add_theme_constant_override("v_separation", 8)
    outer.add_child(nav)
    for item in ["Dashboard", "Arena Match", "Tim Saya", "Pilih Roster", "Pilih Coach & Staff", "Kompetisi", "Jadwal", "Transfer", "Akademi MDL"]:
        var b := Button.new()
        b.text = item
        b.custom_minimum_size = Vector2(185, 42)
        b.pressed.connect(_on_nav.bind(item))
        nav.add_child(b)

    var line := HSeparator.new()
    outer.add_child(line)

    content = VBoxContainer.new()
    content.size_flags_vertical = Control.SIZE_EXPAND_FILL
    content.add_theme_constant_override("separation", 8)
    outer.add_child(content)

    var footer := Label.new()
    footer.text = "PROTOTIPE OFFLINE • DATA SIMULASI"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_font_size_override("font_size", 10)
    footer.add_theme_color_override("font_color", Color("#8292aa"))
    outer.add_child(footer)

func _clear_content() -> void:
    for child in content.get_children():
        child.queue_free()

func _label(text_value: String, size := 16, color := Color.WHITE) -> Label:
    var label := Label.new()
    label.text = text_value
    label.add_theme_font_size_override("font_size", size)
    label.add_theme_color_override("font_color", color)
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    return label

func _button(text_value: String, callback: Callable) -> Button:
    var b := Button.new()
    b.text = text_value
    b.custom_minimum_size = Vector2(0, 42)
    b.pressed.connect(callback)
    return b

func _show_dashboard() -> void:
    _clear_content()
    var team: Dictionary = TEAMS[selected_team]
    content.add_child(_label("MANAJER DASHBOARD", 22, Color("#19d5c0")))
    content.add_child(_label("Klub: " + team.name, 19))
    content.add_child(_label("Rating tim: %d  |  Region: %s" % [team.rating, team.region], 14, Color("#b8c7dc")))
    content.add_child(_label("Rekor musim: %d menang • %d kalah" % [wins, losses], 16))
    content.add_child(_label("Poin liga: %d" % points, 16, Color("#f3c85b")))
    content.add_child(_label("Kompetisi aktif: " + selected_competition, 14, Color("#b8c7dc")))
    content.add_child(_button("SIMULASIKAN PERTANDINGAN", _simulate_match))
    content.add_child(_button("PILIH / GANTI TIM", _show_teams))
    content.add_child(_button("LIHAT KLASMEN", _show_standings))
    content.add_child(_label("Aktivitas terbaru", 17, Color("#19d5c0")))
    for line in log_lines.slice(maxi(0, log_lines.size() - 4), log_lines.size()):
        content.add_child(_label("• " + line, 13, Color("#d2dbea")))
    status_label.text = "SEASON 1  •  WEEK %d" % week

func _on_nav(item: String) -> void:
    match item:
        "Dashboard": _show_dashboard()
        "Arena Match": _show_match_arena()
        "Tim Saya": _show_teams()
        "Pilih Roster": _show_roster_menu()
        "Pilih Coach & Staff": _show_staff_menu()
        "Kompetisi": _show_competitions()
        "Jadwal": _show_schedule()
        "Transfer": _show_transfer()
        "Akademi MDL": _show_mdl()

func _show_teams() -> void:
    _clear_content()
    content.add_child(_label("PILIH TIM", 22, Color("#19d5c0")))
    content.add_child(_label("Pilih klub untuk memulai karier manajer.", 13, Color("#b8c7dc")))
    for i in range(TEAMS.size()):
        var team: Dictionary = TEAMS[i]
        var b := Button.new()
        b.text = "%s   •   OVR %d" % [team.name, team.rating]
        b.custom_minimum_size = Vector2(0, 38)
        b.add_theme_color_override("font_color", team.color)
        b.pressed.connect(func(): selected_team = i; _show_dashboard())
        content.add_child(b)


func _load_roster_database() -> void:
    var file := FileAccess.open("res://data/mpl_id_rosters.json", FileAccess.READ)
    if file:
        var parsed = JSON.parse_string(file.get_as_text())
        if parsed is Dictionary:
            roster_database = parsed
            roster_records = parsed.get("records", [])
            staff_records = parsed.get("staff_records", [])

func _show_roster_menu() -> void:
    _clear_content()
    content.add_child(_label("DATABASE ROSTER MPL ID", 22, Color("#19d5c0")))
    content.add_child(_label("Pilih season untuk melihat roster yang tercatat. Data belum lengkap ditandai; nama asli tidak akan ditebak.", 12, Color("#b8c7dc")))
    for season in range(18, 0, -1):
        var b := Button.new()
        b.text = "MPL ID SEASON %d" % season
        b.custom_minimum_size = Vector2(0, 34)
        b.pressed.connect(func(): selected_roster_season = season; _show_roster_season())
        content.add_child(b)
    content.add_child(_button("KEMBALI", _show_dashboard))

func _show_roster_season() -> void:
    _clear_content()
    content.add_child(_label("MPL ID SEASON %d" % selected_roster_season, 22, Color("#19d5c0")))
    var teams_seen: Array[String] = []
    for record in roster_records:
        if int(record.get("season", -1)) == selected_roster_season:
            var t: String = record.get("team", "")
            if not teams_seen.has(t):
                teams_seen.append(t)
    if teams_seen.is_empty():
        content.add_child(_label("Roster season ini belum dimasukkan ke database terverifikasi.", 13, Color("#f3c85b")))
    else:
        for team_name in teams_seen:
            content.add_child(_button(team_name, func(): selected_roster_team_name = team_name; _show_roster_detail()))
    content.add_child(_button("PILIH SEASON LAIN", _show_roster_menu))

func _show_roster_detail() -> void:
    _clear_content()
    content.add_child(_label("ROSTER SEASON %d" % selected_roster_season, 21, Color("#19d5c0")))
    content.add_child(_label(selected_roster_team_name, 17, Color("#f3c85b")))
    var count := 0
    for record in roster_records:
        if int(record.get("season", -1)) == selected_roster_season and record.get("team", "") == selected_roster_team_name:
            count += 1
            var ign: String = record.get("ign", "Unknown")
            var real_name = record.get("real_name")
            var real_label := "Nama asli: belum terverifikasi" if real_name == null or str(real_name).is_empty() else "Nama asli: " + str(real_name)
            content.add_child(_label("%d. %s  •  %s" % [count, ign, record.get("role", "Role belum tercatat")], 14))
            content.add_child(_label("   %s  |  %s" % [real_label, record.get("roster_status", "")], 11, Color("#b8c7dc")))
    content.add_child(_label("Catatan: data ini adalah roster seed dari sumber season yang dicantumkan. Kolom nama asli/transfer tetap kosong sampai terverifikasi.", 11, Color("#f3c85b")))
    content.add_child(_button("KEMBALI KE SEASON", _show_roster_season))


func _show_staff_menu() -> void:
    _clear_content()
    content.add_child(_label("PILIH COACH & STAFF", 22, Color("#19d5c0")))
    content.add_child(_label("Database staf MPL ID Season 18 yang sudah memiliki rujukan. Season lain akan ditambahkan setelah verifikasi.", 12, Color("#b8c7dc")))
    var teams_seen: Array[String] = []
    for record in staff_records:
        var t: String = record.get("team", "")
        if not teams_seen.has(t):
            teams_seen.append(t)
    for team_name in teams_seen:
        content.add_child(_button(team_name, func(): selected_roster_team_name = team_name; _show_staff_detail()))
    content.add_child(_button("KEMBALI", _show_dashboard))

func _show_staff_detail() -> void:
    _clear_content()
    content.add_child(_label("COACH & STAFF • S18", 21, Color("#19d5c0")))
    content.add_child(_label(selected_roster_team_name, 17, Color("#f3c85b")))
    var count := 0
    for record in staff_records:
        if record.get("team", "") == selected_roster_team_name:
            count += 1
            content.add_child(_label("%d. %s — %s" % [count, record.get("ign_or_name", ""), record.get("role", "")], 14))
            var photo_state := "Foto asli belum diimpor"
            if record.get("portrait_url") != null and not str(record.get("portrait_url")).is_empty():
                photo_state = "Foto tersedia"
            content.add_child(_label("   " + photo_state + " • sumber data tercatat", 11, Color("#b8c7dc")))
    content.add_child(_label("Foto acak tidak digunakan. Foto nyata baru tampil setelah aset foto resmi/berizin ditambahkan.", 11, Color("#f3c85b")))
    content.add_child(_button("KEMBALI KE TIM", _show_staff_menu))

func _show_competitions() -> void:
    _clear_content()
    content.add_child(_label("PUSAT KOMPETISI", 22, Color("#19d5c0")))
    var competitions := ["MPL Indonesia", "MDL Indonesia", "M Series", "MSC", "ESL", "Snapdragon Pro Series", "Custom International Cup"]
    for comp in competitions:
        content.add_child(_button(comp, func(): selected_competition = comp; _show_competition_detail()))
    content.add_child(_label("Kompetisi dipilih akan menjadi fokus kalender dan simulasi.", 12, Color("#b8c7dc")))

func _show_competition_detail() -> void:
    _clear_content()
    content.add_child(_label(selected_competition, 22, Color("#19d5c0")))
    content.add_child(_label("Format liga: regular season → playoff → grand final", 14))
    content.add_child(_label("Mode simulasi: best-of-3 / best-of-5 (hasil berbasis rating tim).", 13, Color("#b8c7dc")))
    content.add_child(_button("JADIKAN KOMPETISI AKTIF", _show_dashboard))
    content.add_child(_button("KEMBALI", _show_competitions))

func _show_schedule() -> void:
    _clear_content()
    content.add_child(_label("JADWAL MUSIM", 22, Color("#19d5c0")))
    for i in range(1, 9):
        var state := "Selesai" if i < week else ("Minggu ini" if i == week else "Akan datang")
        content.add_child(_label("Week %d   •   %s   •   %s" % [i, selected_competition, state], 14))
    content.add_child(_button("MAINKAN MATCH WEEK INI", _simulate_match))

func _show_transfer() -> void:
    _clear_content()
    content.add_child(_label("TRANSFER MARKET", 22, Color("#19d5c0")))
    content.add_child(_label("Fitur prototype: daftar pemain dan negosiasi kontrak akan dikembangkan berikutnya.", 14, Color("#b8c7dc")))
    for player in ["Skylar • Gold Lane • 90 OVR", "Kairi • Jungler • 94 OVR", "Sanford • EXP Lane • 88 OVR", "Kiboy • Roamer • 91 OVR"]:
        content.add_child(_label(player, 15))
    content.add_child(_button("KEMBALI KE DASHBOARD", _show_dashboard))

func _show_mdl() -> void:
    _clear_content()
    content.add_child(_label("AKADEMI MDL", 22, Color("#19d5c0")))
    content.add_child(_label("Bangun roster junior, latih talenta, lalu promosikan ke tim utama.", 14, Color("#b8c7dc")))
    content.add_child(_label("Slot akademi: 5 pemain • Potensi rata-rata: 78", 15))
    content.add_child(_button("SIMULASIKAN MDL WEEK", _simulate_match))
    content.add_child(_button("KEMBALI", _show_dashboard))

func _simulate_match() -> void:
    var my_team: Dictionary = TEAMS[selected_team]
    var opponent_index := randi_range(0, TEAMS.size() - 1)
    while opponent_index == selected_team:
        opponent_index = randi_range(0, TEAMS.size() - 1)
    var opponent: Dictionary = TEAMS[opponent_index]
    var my_score := float(my_team.rating) + randf_range(-12.0, 12.0)
    var opp_score := float(opponent.rating) + randf_range(-12.0, 12.0)
    var won := my_score >= opp_score
    var result := "MENANG" if won else "KALAH"
    if won:
        wins += 1
        points += 3
    else:
        losses += 1
    log_lines.append("%s %s vs %s (%s)" % [result, my_team.name, opponent.name, selected_competition])
    week += 1
    _show_match_result(my_team, opponent, won)

func _show_match_result(my_team: Dictionary, opponent: Dictionary, won: bool) -> void:
    _clear_content()
    content.add_child(_label("HASIL PERTANDINGAN", 22, Color("#19d5c0")))
    content.add_child(_label(my_team.name, 19, my_team.color))
    content.add_child(_label("VS", 16, Color("#f3c85b")))
    content.add_child(_label(opponent.name, 19, opponent.color))
    content.add_child(_label("VICTORY!" if won else "DEFEAT", 28, Color("#5ce0a2") if won else Color("#ff7272")))
    content.add_child(_label("Simulasi skor kekuatan: %d — %d" % [my_team.rating + randi_range(0, 10), opponent.rating + randi_range(0, 10)], 13, Color("#b8c7dc")))
    content.add_child(_label("Poin liga +3" if won else "Belum mendapat poin liga.", 14))
    content.add_child(_button("LANJUTKAN", _show_dashboard))


func _show_match_arena() -> void:
    _clear_content()
    content.add_child(_label("ARENA MATCH • MLBB", 22, Color("#19d5c0")))
    content.add_child(_label("Peta referensi dari gambar yang kamu kirim. Ini masih tampilan dasar arena, belum simulasi MOBA 10 hero yang bergerak.", 12, Color("#b8c7dc")))

    var map_texture := load("res://assets/mlbb_battle_map_reference.jpg") as Texture2D
    if map_texture:
        var map_view := TextureRect.new()
        map_view.texture = map_texture
        map_view.custom_minimum_size = Vector2(0, 190)
        map_view.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
        map_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        content.add_child(map_view)

    content.add_child(_label("LINE-UP & SLOT ITEM", 17, Color("#f3c85b")))
    content.add_child(_label("Slot item akan tampil di samping IGN saat data pembelian pertandingan tersedia.", 11, Color("#b8c7dc")))

    var roles := ["EXP Lane", "Jungler", "Mid Lane", "Gold Lane", "Roamer"]
    for side in ["TIM BIRU", "TIM MERAH"]:
        content.add_child(_label(side, 13, Color("#65b8ff") if side == "TIM BIRU" else Color("#ff8585")))
        for role in roles:
            var row := HBoxContainer.new()
            var player_label := Label.new()
            player_label.text = role + " • pemain belum dipilih"
            player_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            player_label.add_theme_font_size_override("font_size", 11)
            row.add_child(player_label)
            for slot in range(6):
                var item_slot := PanelContainer.new()
                item_slot.custom_minimum_size = Vector2(24, 24)
                var slot_label := Label.new()
                slot_label.text = "—"
                slot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
                slot_label.add_theme_font_size_override("font_size", 10)
                item_slot.add_child(slot_label)
                row.add_child(item_slot)
            content.add_child(row)

    content.add_child(_label("STATUS ASET", 15, Color("#19d5c0")))
    content.add_child(_label("Hero: belum ada paket gambar resmi terverifikasi. Item: ikon/nama resmi belum diimpor. Slot di atas adalah kerangka UI, bukan item asli.", 11, Color("#f3c85b")))
    content.add_child(_button("KEMBALI KE DASHBOARD", _show_dashboard))


func _show_standings() -> void:
    _clear_content()
    content.add_child(_label("KLASEMEN SEMENTARA", 22, Color("#19d5c0")))
    content.add_child(_label("#   TIM                         POIN", 13, Color("#f3c85b")))
    var ranked: Array = TEAMS.duplicate()
    ranked.sort_custom(func(a, b): return a.rating > b.rating)
    for i in range(ranked.size()):
        content.add_child(_label("%d.  %s   %d" % [i + 1, ranked[i].name, maxi(0, (ranked[i].rating - 80) * 3)], 14))
    content.add_child(_button("KEMBALI", _show_dashboard))
