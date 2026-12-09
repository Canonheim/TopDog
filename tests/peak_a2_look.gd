extends "res://tests/peak_a1_look.gd"
## THE LOOK-AROUND FRAMES for a2, Las Aguas Negras (the area pass, 12-09, note 245): the same six frames a set as
## peak_a1_look.gd, for a2's challenges and its camera zones no challenge starts in.
##   gdl.sh 900 --path . --audio-driver Dummy res://tests/peak_a2_look.tscn -- --no-steam --out=DIR [--only=2.1,z3]


func _init() -> void:
	area = "a2"
