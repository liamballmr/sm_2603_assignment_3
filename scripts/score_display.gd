extends Control

# A compact 5x7 bitmap alphabet, rendered as crisp white pixel blocks.
const GLYPHS := {
    "A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
    "T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
    "Q": ["01110", "10001", "10001", "10001", "10101", "10010", "01101"],
    "U": ["10001", "10001", "10001", "10001", "10001", "10001", "01110"],
    "I": ["01110", "00100", "00100", "00100", "00100", "00100", "01110"],
    "S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
    "C": ["01111", "10000", "10000", "10000", "10000", "10000", "01111"],
    "O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
    "R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
    "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
    "0": ["01110", "10001", "10011", "10101", "11001", "10001", "01110"],
    "1": ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
    "2": ["01110", "10001", "00001", "00010", "00100", "01000", "11111"],
    "3": ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
    "4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
    "5": ["11111", "10000", "10000", "11110", "00001", "00001", "11110"],
    "6": ["01110", "10000", "10000", "11110", "10001", "10001", "01110"],
    "7": ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
    "8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
    "9": ["01110", "10001", "10001", "01111", "00001", "00001", "01110"]
}
const PIXEL := 5
@export var live_score := true
@export var centered := false
var displayed_score := -1
var text := ""

func _ready() -> void:
    _refresh()
    resized.connect(queue_redraw)

func _process(_delta: float) -> void:
    if live_score and displayed_score != Global.point:
        _refresh()

func _refresh() -> void:
    displayed_score = Global.point if live_score else Global.final_score
    text = "SCORE %03d" % maxi(displayed_score, 0)
    queue_redraw()

func _draw() -> void:
    var text_width := (text.length() * 6 - 1) * PIXEL
    var x := (size.x - text_width) / 2.0 if centered else size.x - text_width
    for character in text:
        if GLYPHS.has(character):
            var rows: Array = GLYPHS[character]
            for y in range(7):
                for column in range(5):
                    if rows[y][column] == "1":
                        draw_rect(Rect2(x + column * PIXEL, 6 + y * PIXEL, PIXEL, PIXEL), Color.WHITE)
        x += 6 * PIXEL
