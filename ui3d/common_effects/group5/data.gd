extends RefCounted
## Written by tools/make_area_bursts.py. effect -> one row a piece: [how many (threes: each third of the screen gets
## its share), its size, does it tumble (false: it keeps its feet and only sways)].
const EFFECTS := {
	"all_aboard": [[9, 0.30, true], [9, 0.30, true], [9, 0.32, true], [6, 0.36, false], [6, 0.30, false], [9, 0.30, true]],
	"mother_lode": [[9, 0.46, true], [12, 0.20, true], [9, 0.24, true], [6, 0.24, true], [6, 0.32, false], [3, 0.46, false]],
	"pipe_burst": [[9, 0.32, true], [6, 0.40, true], [18, 0.17, false], [9, 0.34, false], [3, 0.38, false]],
	"geode_burst": [[9, 0.40, true], [3, 0.44, true], [12, 0.22, true], [9, 0.19, true], [6, 0.32, false], [3, 0.40, true]],
	"spore_storm": [[9, 0.34, false], [6, 0.30, false], [15, 0.16, true], [3, 0.46, false], [6, 0.28, false], [9, 0.24, true]],
	"temple_relics": [[6, 0.42, false], [9, 0.28, true], [15, 0.22, true], [9, 0.32, true], [6, 0.28, true]],
	"hot_forge": [[9, 0.42, true], [9, 0.30, true], [18, 0.30, false], [3, 0.46, false], [9, 0.14, true]],
	"cliffhanger": [[3, 0.62, false], [12, 0.34, true], [9, 0.32, true], [9, 0.22, true], [3, 0.40, false], [3, 0.52, false]],
	"cable_car": [[3, 0.56, false], [18, 0.24, true], [9, 0.28, true], [9, 0.17, true], [6, 0.30, false]],
	"cold_snap": [[18, 0.28, true], [9, 0.34, true], [6, 0.42, true], [6, 0.28, true], [9, 0.20, true]],
	"storm_chaser": [[9, 0.42, false], [15, 0.34, true], [12, 0.14, false], [6, 0.42, false], [3, 0.44, false]],
	"champions_shower": [[6, 0.36, false], [9, 0.30, true], [3, 0.54, false], [15, 0.20, true], [6, 0.26, true]],
	"frog_burst": [[9, 0.30, false], [6, 0.42, false], [6, 0.30, false], [3, 0.42, false], [12, 0.28, true], [9, 0.13, false]],
}
