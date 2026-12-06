extends Control

const BASE = preload("res://scripts/score_display.gd").GLYPHS
const EXTRA := {
	"P": ["11110","10001","10001","11110","10000","10000","10000"],
	"W": ["10001","10001","10001","10101","10101","10101","01010"],
	"r": ["00000","00000","10110","11001","10000","10000","10000"],
	"e": ["00000","00000","01110","10001","11111","10000","01110"],
	"s": ["00000","00000","01111","10000","01110","00001","11110"],
	"p": ["00000","11110","10001","10001","11110","10000","10000"],
	"a": ["00000","00000","01110","00001","01111","10001","01111"],
	"c": ["00000","00000","01111","10000","10000","10000","01111"],
	"t": ["00100","00100","11111","00100","00100","00101","00010"],
	"o": ["00000","00000","01110","10001","10001","10001","01110"],
	"k": ["10000","10000","10010","10100","11000","10100","10010"]
}
const TEXT := "Press SPACE to Wake Up"
const PIXEL := 5
const BOLD_EXTRA := 2

func _draw() -> void:
	var x := (size.x - ((TEXT.length() * 6 - 1) * PIXEL + BOLD_EXTRA)) / 2.0
	var top := (size.y - 7 * PIXEL) / 2.0
	for character in TEXT:
		var rows: Array = EXTRA.get(character, BASE.get(character, []))
		for y in range(rows.size()):
			for column in range(5):
				if rows[y][column] == "1":
					draw_rect(Rect2(x + column * PIXEL, top + y * PIXEL, PIXEL + BOLD_EXTRA, PIXEL), Color.WHITE)
		x += 6 * PIXEL
