extends SceneTree
## Generator aset pixel art KOIN RIMBA.
## Jalankan: godot --headless --path . --script res://tools/generate_sprites.gd

const OUT := "res://assets/sprites/"

const PAL := {
	"k": Color("1a1c2c"),
	"w": Color("f4f4f4"),
	"y": Color("f6d04d"),
	"o": Color("e07b30"),
	"r": Color("e43b44"),
	"R": Color("8f2d3a"),
	"b": Color("8a4b2a"),
	"5": Color("c98a4e"),
	"c": Color("efe4c8"),
	"m": Color("2e222f"),
	"g": Color("3e8948"),
	"G": Color("2e6b3a"),
}


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_sheet("basket", [_basket()], 24, 14)
	_sheet("coin", [_coin()], 10, 10)
	_sheet("tusk", [_tusk()], 12, 8)
	_sheet("bomb", [_bomb()], 12, 12)
	_sheet("heart", [_heart()], 10, 9)
	_sheet("hourglass", [_hourglass()], 10, 10)
	_sheet("magnet", [_magnet()], 10, 10)
	_icon()
	print("Selesai: aset KOIN RIMBA dibuat.")
	quit()


func _sheet(name: String, frames: Array, fw: int, fh: int) -> void:
	var img := Image.create(fw * frames.size(), fh, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for f in frames.size():
		var rows: Array = frames[f]
		for y in mini(fh, rows.size()):
			var line: String = rows[y]
			if line.length() != fw:
				print("  ! ", name, " frame ", f, " baris ", y, " lebar ", line.length(), " != ", fw)
			for x in mini(fw, line.length()):
				var ch := line.substr(x, 1)
				if PAL.has(ch):
					img.set_pixel(f * fw + x, y, PAL[ch])
	img.save_png(OUT + name + ".png")


func _basket() -> Array:
	return [
		"........................",
		"........................",
		"..k..................k..",
		"..kk................kk..",
		"...kk..............kk...",
		"....kkkkkkkkkkkkkkkk....",
		"...kbbbbbbbbbbbbbbbbk...",
		"..kbbbbbbbbbbbbbbbbbbk..",
		"..kb5bb5bb5bb5bb5bbbk...",
		"..kbbbbbbbbbbbbbbbbbbk..",
		"...kbbbbbbbbbbbbbbbbk...",
		"....kkbbbbbbbbbbbbkk....",
		"......kkkkkkkkkkkk......",
		"........................",
	]


func _coin() -> Array:
	return [
		"..........",
		"...kkkk...",
		"..kyyyyk..",
		".kyyyyyyk.",
		".kyywyyyk.",
		".kyywyyyk.",
		".kyyyyyyk.",
		"..kyyyyk..",
		"...kkkk...",
		"..........",
	]


func _tusk() -> Array:
	return [
		"............",
		"........kk..",
		".......kcck.",
		"......kcck..",
		".....kcck...",
		"....kcck....",
		"...kck......",
		"...kk.......",
	]


func _bomb() -> Array:
	return [
		"............",
		"......yy....",
		".....y......",
		"....kkkk....",
		"...kmmmmk...",
		"..kmmwwmmk..",
		"..kmmwwmmk..",
		"..kmmmmmmk..",
		"...kmmmmk...",
		"....kkkk....",
		"............",
		"............",
	]


func _heart() -> Array:
	return [
		"..........",
		"..rr..rr..",
		".rrrrrrrr.",
		".rrrrrrrr.",
		".rrrrrrrr.",
		"..rrrrrr..",
		"...rrrr...",
		"....rr....",
		"..........",
	]


func _hourglass() -> Array:
	return [
		"..........",
		"..kkkkkk..",
		"..kyyyyk..",
		"...kyyk...",
		"....kk....",
		"....kk....",
		"...kyyk...",
		"..kyyyyk..",
		"..kkkkkk..",
		"..........",
	]


func _magnet() -> Array:
	return [
		"..........",
		"..ww..ww..",
		"..rr..rr..",
		"..rr..rr..",
		"..rr..rr..",
		"..rrrrrr..",
		"...rrrr...",
		"..........",
		"..........",
		"..........",
	]


func _icon() -> void:
	var art := [
		"................",
		"................",
		"....kkkkkkkk....",
		"...kyyyyyyyyk...",
		"..kyyyyyyyyyyk..",
		"..kyyyywwyyyyk..",
		"..kyyyywwyyyyk..",
		"..kyyyyyyyyyyk..",
		"..kyyyyyyyyyyk..",
		"...kyyyyyyyyk...",
		"....kkkkkkkk....",
		"................",
		"................",
		"................",
		"................",
		"................",
	]
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 16:
		var line: String = art[y]
		for x in 16:
			var ch := line.substr(x, 1)
			if PAL.has(ch):
				img.set_pixel(x, y, PAL[ch])
	img.resize(64, 64, Image.INTERPOLATE_NEAREST)
	img.save_png("res://icon.png")
