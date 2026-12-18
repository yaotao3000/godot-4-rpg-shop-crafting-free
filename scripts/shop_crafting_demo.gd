extends Control

## Standalone RPG Shop, Economy & Crafting Table Starter (Godot 4.6, MIT)

var gold := 240
var inventory := {
	"iron_ore": 4,
	"oak_timber": 3,
	"herb_bundle": 5,
	"glass_vial": 2,
	"health_potion": 1,
	"iron_dagger": 0
}

var item_catalog := {
	"iron_ore": {"name": "Iron Ore", "buy": 25, "sell": 12, "tag": "Material"},
	"oak_timber": {"name": "Oak Timber", "buy": 18, "sell": 9, "tag": "Material"},
	"herb_bundle": {"name": "Sunleaf Herb", "buy": 15, "sell": 7, "tag": "Material"},
	"glass_vial": {"name": "Glass Vial", "buy": 20, "sell": 10, "tag": "Material"},
	"health_potion": {"name": "Crimson Potion", "buy": 65, "sell": 38, "tag": "Consumable"},
	"iron_dagger": {"name": "Forged Iron Dagger", "buy": 140, "sell": 85, "tag": "Weapon"}
}

var recipes: Array[Dictionary] = [
	{"out": "health_potion", "qty": 1, "needs": {"herb_bundle": 2, "glass_vial": 1}, "label": "Brew Crimson Potion"},
	{"out": "iron_dagger", "qty": 1, "needs": {"iron_ore": 2, "oak_timber": 1}, "label": "Forge Iron Dagger"}
]

var gold_lbl: Label
var status_lbl: Label
var shop_box: VBoxContainer
var craft_box: VBoxContainer
var bag_box: VBoxContainer
var _capture_frames := 0
var _capture_path := ""

func _ready() -> void:
	_build_ui()
	_refresh_all()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			_capture_path = arg.substr(10)
			_capture_frames = 4

func _panel_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	return sb

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#181c24")
	add_child(bg)

	var top := PanelContainer.new()
	top.position = Vector2(28, 22)
	top.custom_minimum_size = Vector2(1224, 58)
	top.add_theme_stylebox_override("panel", _panel_style(Color("#222836"), Color("#d6a656")))
	add_child(top)
	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 24)
	top.add_child(th)
	var t_lbl := Label.new()
	t_lbl.text = "RPG SHOP & CRAFTING TABLE STARTER  •  Godot 4.6 MIT"
	t_lbl.add_theme_font_size_override("font_size", 18)
	t_lbl.add_theme_color_override("font_color", Color("#f6e7c8"))
	t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(t_lbl)
	gold_lbl = Label.new()
	gold_lbl.add_theme_font_size_override("font_size", 20)
	gold_lbl.add_theme_color_override("font_color", Color("#f5c85c"))
	th.add_child(gold_lbl)

	var cols := HBoxContainer.new()
	cols.position = Vector2(28, 100)
	cols.custom_minimum_size = Vector2(1224, 520)
	cols.add_theme_constant_override("separation", 20)
	add_child(cols)

	shop_box = _make_column(cols, "MERCHANT COUNTER (BUY / SELL)", Color("#d6a656"))
	craft_box = _make_column(cols, "WORKBENCH RECIPES", Color("#6cb4e6"))
	bag_box = _make_column(cols, "PLAYER SATCHEL", Color("#76c893"))

	var foot := PanelContainer.new()
	foot.position = Vector2(28, 638)
	foot.custom_minimum_size = Vector2(1224, 56)
	foot.add_theme_stylebox_override("panel", _panel_style(Color("#1f2530"), Color("#4a586e")))
	add_child(foot)
	status_lbl = Label.new()
	status_lbl.text = "Ready: Buy materials, sell finished gear, or craft recipes in real time."
	status_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
	foot.add_child(status_lbl)

func _make_column(parent: Control, heading: String, accent: Color) -> VBoxContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", _panel_style(Color("#1e2430"), accent))
	parent.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	var h := Label.new()
	h.text = heading
	h.add_theme_font_size_override("font_size", 16)
	h.add_theme_color_override("font_color", accent)
	v.add_child(h)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 10)
	v.add_child(inner)
	return inner

func _can_craft(r: Dictionary) -> bool:
	for k in r["needs"]:
		if int(inventory.get(k, 0)) < int(r["needs"][k]):
			return false
	return true

func _refresh_all() -> void:
	gold_lbl.text = "GOLD: %d G" % gold
	for box in [shop_box, craft_box, bag_box]:
		for c in box.get_children():
			c.queue_free()

	for id in item_catalog:
		var item: Dictionary = item_catalog[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var lbl := Label.new()
		lbl.text = "%s
Buy %dG / Sell %dG" % [item["name"], item["buy"], item["sell"]]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		var b_buy := Button.new()
		b_buy.text = "Buy"
		b_buy.disabled = gold < int(item["buy"])
		b_buy.pressed.connect(func() -> void:
			gold -= int(item["buy"])
			inventory[id] = int(inventory.get(id, 0)) + 1
			status_lbl.text = "Purchased 1x %s for %dG." % [item["name"], item["buy"]]
			_refresh_all()
		)
		row.add_child(b_buy)
		var b_sell := Button.new()
		b_sell.text = "Sell"
		b_sell.disabled = int(inventory.get(id, 0)) <= 0
		b_sell.pressed.connect(func() -> void:
			inventory[id] = int(inventory[id]) - 1
			gold += int(item["sell"])
			status_lbl.text = "Sold 1x %s for +%dG." % [item["name"], item["sell"]]
			_refresh_all()
		)
		row.add_child(b_sell)
		shop_box.add_child(row)

	for r in recipes:
		var parts: Array[String] = []
		for k in r["needs"]:
			parts.append("%dx %s (%d)" % [r["needs"][k], item_catalog[k]["name"], int(inventory.get(k, 0))])
		var row := VBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s
Requires: %s" % [r["label"], ", ".join(parts)]
		row.add_child(lbl)
		var btn := Button.new()
		btn.text = "Craft (+%d %s)" % [r["qty"], item_catalog[r["out"]]["name"]]
		btn.disabled = not _can_craft(r)
		btn.pressed.connect(func() -> void:
			for k in r["needs"]:
				inventory[k] -= int(r["needs"][k])
			inventory[r["out"]] = int(inventory.get(r["out"], 0)) + int(r["qty"])
			status_lbl.text = "Crafted %s!" % item_catalog[r["out"]]["name"]
			_refresh_all()
		)
		row.add_child(btn)
		craft_box.add_child(row)

	for id in item_catalog:
		var qty := int(inventory.get(id, 0))
		var lbl := Label.new()
		lbl.text = "[%s]  %s   x%d" % [item_catalog[id]["tag"], item_catalog[id]["name"], qty]
		lbl.add_theme_color_override("font_color", Color("#edf2f7") if qty > 0 else Color("#64748b"))
		bag_box.add_child(lbl)

func _process(_delta: float) -> void:
	if _capture_frames > 0:
		_capture_frames -= 1
		if _capture_frames == 0 and _capture_path != "":
			get_viewport().get_texture().get_image().save_png(_capture_path)
			get_tree().quit()
