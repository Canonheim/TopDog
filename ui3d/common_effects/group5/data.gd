extends RefCounted
## Written by tools/make_area_bursts.py. effect -> one row a piece: [how many (threes: each third of the screen gets
## its share), its size, does it tumble (false: it keeps its feet and only sways)].
const EFFECTS := {
	"frog_burst": [[9, 0.30, false], [6, 0.42, false], [6, 0.30, false], [3, 0.42, false], [12, 0.28, true], [9, 0.13, false]],
}
