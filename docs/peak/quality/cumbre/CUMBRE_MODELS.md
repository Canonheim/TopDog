# La Cumbre: the model list, in sets (12-16)

Every stem, what it is, its zero and its size. `python docs/peak/quality/cumbre/contract.py <stem>` (from TopYourPals) prints where it
stands and the solids it must match, in its own metres. Everything is placed already in the draft: land or `--draft` a stem and it
appears in its place. x east, y up, z toward the camera. "Back" z is measured from the deco's own z (given as "at z").

**For a skin:** the drawn top and side edges follow the HELD solid within 3 cm and slick solids within 10 cm (relief may stand
proud of a slick face by up to 15 cm, never cut a notch a body could rest in).

## Set 1. The mountain (3 skins, 1 behind). One rock, one hand
| Stem | What |
|---|---|
| `cumbre_rock_face` | x -372..-330, y 962..1008.5 (zero: x -351, y 962.05). The east face over the station; the station hall, the machine room's door and the service hallway are holes cut through it. Slick. Leaning planes 2 to 6 m, a few deep cracks, the top edge the given zigzag slope with snow lying thin and broken on its gentler treads, blue ice glaze patches; icicles under the prow (x -339..-330, y 968.2) and over the two openings |
| `cumbre_rock_saddle` | x -418..-372 (zero x -395). The big middle: the machine room is a hole in its foot, the saddle its top. The calmest piece: the largest planes, two or three long leaning fractures |
| `cumbre_rock_west` | x -464..-418 (zero x -441, y 957). The west crown with a snow cap, the frogs' cave, its roof hole, its crack and the slide's tunnel cut through it; the long flank |
| `cumbre_rock_foot` | behind (at z -1.3, z 0 .. -1.2): x -470..-358, y 925..962.6, zero x -414, y 925: the mountain going on down, one value darker and hazier; a bay left out of it at x -407..-367.5 above y 941 (the void shows there). Its foot may be ragged: cloud covers it |
| `cumbre_cloud_seam` | behind (at z -9): a low bank of cloud east of the station, 56 x 9 m, zero the middle of its foot (x -312, y 956.5). Calm round heads, BOTH ends rounded off and a ragged, rounded underside (the storm ridge below sees it from underneath: no straight edge anywhere, nothing under y 956.5); a few small loose puffs beside it. Cream white `#E6E6E2`, blue-grey `#A9B6C8` under |
Laps: each skin runs 8 cm or more past the joint at x -372 and x -418 with a slanted, broken edge, one 6 cm proud of the other.

## Set 2. The stadium (11.6), THE HERO
| Stem | What |
|---|---|
| `cumbre_arena_floor` | zero (x -357.75, y 1032). The arena floor with the hatch gap at x +10.55..+12.15; held top 0.15, slick belly to -0.6; runs back to z -6 so the ring and stands stand on it. Pale worn boards/flagstones, trodden sawdust, a big faded painted star or pug round the ring, snow drifts in the far corners |
| `cumbre_arena_ring` | same zero. THE RING: apron x ±5.6, y 0..0.5 (red and gold skirt, a pug crest, torn bunting), canvas x ±5.0 top at y 0.9 (cream, patched, stained), posts at x ±5 to y 2.1 (held, pale padded turnbuckles), 2 back posts and the three back ropes at z about -4, the canvas going back to them. NO front ropes (they would hide the climber) |
| `cumbre_ring_side_ropes` | the three ropes that run front to back inside each post, as one springy piece (it squashes when hit). Its x axis lies UP the post in the game: three ropes at x -0.3, 0, +0.3, running z -3.9..+0.9, red/cream/jade, pad ends. Zero: the middle |
| `cumbre_stands_east` / `_west` | zero at the wall's inner face (x -344.5 / -371, y 1032). Held bleacher rows (three steps, pale worn seats) cut away at the front to show their timber frame; under them the tunnel: east the fighters' tunnel (`TÚNEL`, a masked pug over its mouth), west the gate out to the bridge (the wall has a 1.9 m doorway at its foot). The outer wall 1.2 thick to y 4.9 with a ragged red banner. z +1.2 back to -3 |
| `cumbre_stands_back` | at z -6 (z 0 .. -4): 30 m wide, up to 11 m tall: the great back stand. Curved bleachers climbing away, rows broken by missing seats, snow on them, two stairs, and in the middle the champions' arch: a giant masked pug over a faded `TOP DOG` board, flanked by banners. It is the picture of the place: design its silhouette against the sky |
| `cumbre_floodlight` | at z -0.9, stands on the wall's top, 7.2 m: a lattice mast with a bank of six dead lamps, one hanging by its wire. Dull glass, no glow |

## Set 3. The winners' stand, the announcer's box, the bridge (11.9, 11.10, 11.7), THE HERO
| Stem | What |
|---|---|
| `cumbre_winners_deck` | zero (x -406.6, y 1066.3). The tower's roof: held planks x -5.8..+5.8, 0.5 thick, framed, with carved beam ends; behind the podium (z -1.4 and back) the FINISH's backdrop: a great gold sunburst/star with laurels and two pug heads, 5 to 6 m tall on real posts, snow on its points; low iron rails at both ends (gap at the ladder, x +6.4). The kit's `podium` and `champion_belt` stand on it at x +0.6: leave that stage clear and make everything point at it |
| `cumbre_palco` | zero (x -406, y 1061.6). The announcer's box under the deck: held floor west (x -5.6..-4.0) and east (-2.4..+5.6), the hatch between over the shaft, the balcony x 5.6..9.2 with rail and a red gold-fringed skirt, its brace back to the tower; the slick west wall; a back wall at z -1.3..-2.2 (a window to the sky, score boards, a red curtain), a big old microphone on a stand, a brass horn loudspeaker pointing east over the stadium; four posts and beams carrying the deck above (y 4.2); the iron bracket of the bell at x -0.5, y 3.6..4.2 (the bell is the kit's `cumbre_bell`, pin at y 3.6) |
| `cumbre_bridge_stub` | zero (x -372.2, y 1032). The snapped rope bridge's stub: held planks from (0,0) sagging to (-8.0,-1.0), 0.25 thick, the last ones splintered; hand ropes both sides on stanchions, frayed ends hanging; the gate's post behind |
| `cumbre_bridge_hang` | zero x -400.45, y 1021.8 (the lowest plank's top). The other half hanging straight down the tower's foot: nine held planks 0.9 wide every 1.05 m between two ropes, tied off to the door's post at the top (y 9.2..11.4), two or three planks askew only a little |

## Set 4. The trophy tower (11.8)
| Stem | What |
|---|---|
| `cumbre_tower_base` | zero (x -406, y 1021): the masonry foot on the saddle, sunk 2 m into it, and the hall's floor on top at y 10 (held, pale stone) out to the doorsill at x +5 |
| `cumbre_tower_wall_w` / `_e` | the shaft's two walls seen in section, 1 m thick, 30.6 / 26.8 m tall, zero at the OUTER face's foot. Slick: dark polished panelling inside, rough stone and snow outside; the east one's foot is the main door's lintel (a gold pug over it). Broken into storeys of unequal height |
| `cumbre_tower_back_lo` / `_hi` | at z -1.25: the back wall, 8.6 x 15.1 each (they lap 10 cm): the champions' trophy cases, floor to ceiling: cabinets of different sizes, masks, cups, belts, portraits of champion pugs, broken glass, gaps where things fell; one big portrait or mask each |
| `cumbre_tower_niche` | a display alcove to stand in: held floor 1.3 x 0.4 (top at y 0), held roof at y 2.0..2.3, an open cabinet frame between, its back at z -1.2; zero at the wall side of the floor's top; mirrored for the east |
| `cumbre_tower_shelf` | the top one, no roof |
| `cumbre_case_top` | a held case top 0.6 x 0.18, on a bracket going back to the cases at z -1.25 |
| `cumbre_tower_top_cases` | the broken top cases at y 1059.6, tipping their trophies; held piece at x -3.5..-2.5 |
| `cumbre_trophy_heap` | behind the floor: the heap of fallen cups, medals and belts |
| `cumbre_trophy_cup`, `_medal`, `_belt` | the things that fall, 0.6 m across, zero in their middle, seen from every side |

## Set 5. The station (11.1) and the service hallway's end (11.3's landing)
| Stem | What |
|---|---|
| `cumbre_station_hall` | zero (x -349.75, y 964), at z -1.25 (z 0 .. -2.6): the passengers' hall, a room box 20.9 x 7.1: cream and jade tiled walls, a ticket window, the departures board, a stopped clock, a bench, champion posters, a big faded `LA CUMBRE` with a pug; at the east end (x +4.7..+9.9) the lift's shaft with its car sunk crooked; the haul cable runs in from the east (0.13 above the gate's lintel) up to the west wall at y 6.25 on real hangers |
| `cumbre_station_platform` | zero x -353.75: the held platform x ±13.75, 1 m thick, pale worn stone with a chipped yellow edge line; a lip of it goes on into the machine room |
| `cumbre_station_gate` | zero (x -338, y 964), at z -0.95: the gate: jamb, lintel and sign over the way in, snow on it |
| `cumbre_door_leaf` | one leaf of the swinging double door (note 274): 1.2 x 3.2 x 0.06, zero the foot's middle; a window 0.6 x 0.9 high up CUT RIGHT THROUGH (you see yourself), dark rubber frame, scuffed kick plate, the same from both sides |
| `cumbre_service_back` / `_floor` | the maintenance hallway: back wall with pipes, valve wheels, lockers, a fuse box; the floor (the first 3 m wet and slick, then held stone) |
| `cumbre_lift_landing` | zero (x -343.6, y 980.3): the held plank deck x -4..+4 out over the face, rail, brackets to the rock, the passengers' door frame round its west end |
| `cumbre_lift_shaft` | behind (z -1.6): the dead lift's iron lattice, 5.6 x 31.4 m, rust, cables hanging |

## Set 6. The machine room (11.2)
| Stem | What |
|---|---|
| `cumbre_machine_back` | zero (x -385.5, y 962), at z -1.25: a room box 43.6 x 20.6: dark masonry and riveted iron, black ragged cracks with pairs of painted yellow EYES in them, pipes, four lamps under the roof, the trolley's rail at y 19.95 right across, the gallery's brackets |
| `cumbre_void` | zero (x -387.2, y 940): what is under it: black, rock teeth, thin black arms reaching up, two great slit eyes deep down |
| `cumbre_bull_wheel` | a SOLID disc r 4.16 (spokes as relief on a plate): champion red, worn pale rim, a pug on the hub; turns, both faces seen |
| `cumbre_bull_pier`, `cumbre_gear_hanger` | what holds the wheel (down into the void) and the gears (up into the roof), behind them, zero the hub |
| `cumbre_gear_1/_2/_3` | solid discs r 2.35 / 1.95 / 2.55, teeth 0.17 beyond, meshing with each other; worn pale iron (held) |
| `cumbre_counterweight` | 2.4 x 3.0 held cast-iron weights block, two chain eyes on top at x ±0.7 |
| `cumbre_trolley` | the service trolley: wheels, body 1.3 x 0.5, stem, the held handle bar at y -1.15 |
| `cumbre_exit_door` | 0.4 x 2.1 iron slab seen edge-on |

## Set 7. The fallen sign, the turnstiles, the ticket booth (11.3, 11.4)
| Stem | What |
|---|---|
| `cumbre_letter_e/_s/_t/_a/_d` | the stadium sign's letters (ESTADIO), red enamel boxes 1.7 x 1.5 with a thick cream letter and dead bulbs; held |
| `cumbre_sign_beam` | zero (x -350, y 990): the sign's broken beam and its raking legs planted on the face, chain plates over each letter |
| `cumbre_turnstile` | r 1.6, four arms, hub 0.36: worn pale iron, held, turns |
| `cumbre_ramp_slab` | a piece of the entrance ramp: held deck 4.6 x 0.36 at y -2.3, the turnstile's post up to the hub behind, broken rail, chain rings at its ends (x ±2.1) |
| `cumbre_ticket_booth` | 3.0 x 2.7 held, `TAQUILLA`, a striped-free awning roof, the window open with a ledge at y 1.05 (the kit's `frog_ticket` sits in it) |
| `cumbre_old_stairs` | behind (z -2.2): the spectators' stairs zigzagging up from the landing to the stands, broken |

## Set 8. The champions' gym (11.5)
| Stem | What |
|---|---|
| `cumbre_gym_back_lo` / `_hi` | the hall's back wall as room boxes 26.8 x 10.9 and 26.8 x 10: mirrors, champion posters, hand painted boards, windows with sky, snapped floor ends (floors 2 and 4 broke away), ladders' stubs |
| `cumbre_gym_wall_w` / `_e` | slick outer walls 1.2 thick, seen in section |
| `cumbre_gym_floor3` | floor 3's two halves: held top, slick belly |
| `cumbre_gym_stilts` | behind: four great timber stilts and braces from the face up to the hall |
| `cumbre_weight_stack`, `cumbre_gym_rack`, `cumbre_practice_ring`, `cumbre_gym_argolla`, `cumbre_heavy_bag` | iron plates stacked (held 1.2 x 0.9); the dumbbell rack, barbell and bench behind; the practice ring (6.6 x 0.5, springy canvas, low back ropes); the fixed iron ring r 0.3 on its rigid bracket up to the roof; the bag 0.9 x 1.9 (zero its hanging point, a pug stencil) |

## Set 9. The cable and the frogs' baths (11.11)
| Stem | What |
|---|---|
| `cumbre_bath_grotto` | zero (x -427, y 1006), at z -1.25: the cave's back, warm pale rock, candle niches, tiled fountain with a frog, the daylight crack |
| `cumbre_bath_pool` | the two held banks and the pool's floor and back edge, worn tile and stone |
| `cumbre_cable_post`, `cumbre_spring_cable`, `cumbre_cable_trolley` | the anchor post, the cable, the handle you ride |

**From the kit as it is:** `podium` (x1.6), `champion_belt`, `cumbre_bell`, `gondola_broken`, `gondola_dead`, `cumbre_cloud_bank_*`,
`hanger_chain`, `papel_string`, the frogs, `cumbre_towels`, `flag_top_dog`, the lever.

**Added after the r5 review:** `cumbre_ladder_booth`, `cumbre_ladder_floor3`, `cumbre_ladder_hatch`, `cumbre_ladder_stand` (the four held ladders, each hung
from or standing on something; a ladder's own contract: zero at its lowest rung's top), `cumbre_chain_beam` (what the west ramp's chains hang from),
`cumbre_rope_beam` (what the climbing rope hangs from).
**No model on purpose:** `cumbre_room_veil`, the black over the machine room: the game draws it.
