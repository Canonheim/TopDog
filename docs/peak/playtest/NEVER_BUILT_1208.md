# Never built: every area's dress plan (checked 12-08; a6 done in CHANGE_PASS_1205.md, a11 skipped)

## a0 La Estacion, the ride (from `a0_dress.py` lines 34-72, item 8, checked 12-08)

**Moving parts:** the cart, its hop over the torn rail, the landing dust and shake, the buffer slam and the flickering lanterns are built. The four effects the plan names for the tunnel (cold light, mist, drips, door-sill water) were never built: `a0.py` has no `A.effect`, `A.drips` or cold `A.light` at all.

| Spot | Never built |
|---|---|
| 0.3c, the gap (x -124 .. -132) | cold light at the gap; mist at the gap (the cavern card `dsc_cavern_far` only paints mist at the fall's foot, a0_dress.py:317) |
| 0.3 wet wall (0.3c) | drips past the wet wall |
| join, the door (x -211) | water over the door's sill, running from the trough's spout towards the mud pit (a0_dress.py:274-276 says "the water is the area file's effect"; the door's sill itself was taken out, a0.py:~178 comment) |

**Built:**
- the cart's hop over the torn rail: `"hop": {"x": -90.0, "g": 8.9}` (a0.py:~68), engine `_start_hop` (stages/peak/peak_things.gd:3114, trigger 2887);
- the hop's landing dust off the wheels, bang and camera jolt (peak_things.gd:3163-3166);
- the buffer slam: dust off nose and wheels, small camera shake, rider thrown (a0.py `"slam"`, peak_things.gd:2456-2470);
- the cart's ride itself, gravity along the road (a0.py:58-70);
- the lever that starts the cart (a0.py:~84 `A.lever("palanca"...)`);
- the seven lantern lights, flickering (a0.py:276).

**Partly:** none.

Other motion/effect hints in a0 docstring/comments: only the above (the station's bunting, frog_asleep and the donkey are decos by design; no "should move" text found in a0_dress.py or a0_station.py).

Never-built count: 4

**The area pass (12-09, AREA_PASS_1209.md): the verdicts.**

| Row | Verdict |
|---|---|
| 0.3c cold light at the gap | **BUILT** (area pass a0, first commit): `A.light` in the gap's middle (x -128.15), 3 m over the bed, z +1.0, `#9FD0FF`, range 9, energy 1.8 (a0.py, THE TUNNEL'S EFFECTS) |
| 0.3c mist at the gap | **BUILT** (same commit): `A.effect("mist")` over the rubble sill (x -131.6 .. -124.8), at the broken wall's depth (z -1.75), four soft 1.1 m puffs rising slowly, `#CFE2F0` (the town palette has no ice tone) |
| 0.3 drips past the wet wall | **BUILT** (same commit): two `A.effect("drips")` from the roof down the wall's face (z -1.8): the drop's two wet patches (x -104.8 .. -102.0) and the black seep (x -113.4 .. -112.0); about a drip a second each, slow enough to watch |
| join, water over the door's sill | **SKIPPED: the spot is gone.** The door's sill was taken out in the mine pass (F-C10; the mine's door set carries its own), and the trough no longer reaches the door: since the brow's one line it ends at the seam, x -147.85, 63 m east of the door (a0.py, "The trough ends at the line too"). The row also needed engine item E11 (a water ribbon along a path), which has not landed. |

## a1 La Mina Vieja (from `a1_dress.py` lines 1-90, item 9 and item 7, checked 12-08)

**Moving parts:** everything the plan lists as movers is built; no effect is planned in the docstring (the waterfall is a1.py's own effect, a1_dress.py:21).

| Spot | Never built |
|---|---|
| (none) | (none) |

**Built:**
- the water wheel behind La Polea Grande turns with the winding wheel (1.9): `A.follow("water_wheel", ..., "polea_grande", "spin")` (a1.py:663);
- the pulley over the hoistway turns, stops and turns back (1.5): `A.follow("mina_hoist_sheave", ..., "cubo_peso", "roll", r=1.25)` (a1.py:666), so it follows the counterweight both ways;
- its two lines hang and ride with the weights (a1.py:667-670);
- the chock under the cart's west wheel that jumps out when the cart starts (item 7): `"chock": [-1.42, -0.45]` (a1.py:390), engine `_build_chock` / `_kick_chock` (peak_things.gd:308, 2857);
- the 21 lantern lights, flickering (a1.py:671-672);
- the waterfall (a1.py:950, 968) and rest-spot drips (a1.py:649-654), dust (a1.py:506), the falling-rock spawners (a1.py:493-494).

**Partly:** none.

Never-built count: 0

**The area pass (12-09, AREA_PASS_1209.md):** no rows to build (none BUILT, FLAGGED or SKIPPED); a1 had the look-around pass only (`docs/peak/quality/mine/RESUME.md`, "Look-around pass (12-09)").

## a2 La Aguas / the waterworks (from `a2_dress.py` lines 1-158, item 8 and the intro, checked 12-08)

**Moving parts:** both planned movers are built. The water, spray, mist, drips and steam were meant to be "the game's own drawing" and nothing placed (a2_dress.py:17-18); the pipe hall's steam and two mists over La Esclusa were then taken out on purpose.

| Spot | Never built |
|---|---|
| (none) | (none) |

**Built:**
- the second water wheel (`aguas_mill_wheel_grey`) turns with "rueda": `A.follow("aguas_mill_wheel_grey", WHEEL, "rueda", "spin")` (a2.py:583);
- each gate leaf rises and slams with its ram: `A.follow("aguas_gate_leaf", ..., "compuerta%d", "ride")` (a2.py:584-585);
- the waterfalls (a2.py:486-496) and drips (a2.py:499-500);
- the lights, steady by plan (note 17: nothing here pulses) (a2.py:587-589, `flicker=False`).

**Dropped:**
- the pipe hall's steam: out, its balls floated along the pipe at 2.9's top (a2.py:501);
- two mists over La Esclusa (x -292 .. -280 and -250 .. -234): out (a2.py:497);
- mist balls and spatter at the falls' feet: `mist=False` on every fall (a2.py:487-496).

**Partly:** none.

Never-built count: 0

**The area pass (12-09, AREA_PASS_1209.md):** no rows to build (none BUILT, FLAGGED or SKIPPED); a2 had the look-around pass only (`docs/peak/quality/aguas/RESUME.md`, "Look-around pass (12-09)").

## a3 La Gruta de Cristal (from `a3_dress.py` lines 154-164, item 8 Effects, checked 12-08)

**Moving parts:** the docstring has no "things that would move" list. The only follow-up change to a mover is the geode's faster turn (6c), which is built (`a3.py:349`, rpm 3.0). Item 8 is all effects: the drips, dust, mist and spores are built; the cave's breath, the rainbow fan, the nest's water, the chandelier drops and the crack's drip are not.

| Spot | Never built | Verdict (the area pass, 12-09) |
|---|---|---|
| area | the cave's breath: glitter drifting east in slow pushes, three seconds on and three off, out of the door, swinging the pendulum (only a still glitter haze exists) | **BUILT** (6a1027c7): four `jet` zones of glitter, 3 s on and 3 s off, from the start hall's bright cluster, the cluster over the spar, the pendulum's roof crystal and the door; one gust's sigh at the door. **Timing only:** it is on while the pendulum swings east (the pendulum is a kinematic swing and can't be pushed). |
| 3.1 | a drip from the crack onto the floor now and then (WORK_LOG 2267: "its place is not in the list") | **BUILT** (6a1027c7): a fat drip off the crack's rib between the third and fourth shafts' roots (x -425.2) to the floor, one every 8 s. |
| 3.3 | a drop down each chandelier's thread about every ten seconds | **BUILT** (6a1027c7): `A.drips` down each thread, one every 10 s, each chandelier its own moment. The line hangs as the thread hangs at rest, so a swinging chandelier leaves its drop a little behind. A drop bound to a rope would be engine work (E9's kind). |
| 3.4 | the run of water down the nest's west side behind the geode's rim, white on the rind's ribs | **BUILT** (6a1027c7): a thin `waterfall` sheet (0.2 m) in the ring between the rind and the nest's lip, with `quiet` set (the Director's engine add, 12-09: no waterfall roar). |
| 3.6 | the rainbow fan on the wall behind the leaves (red lowest, violet highest, from (-376.4, 220.4) up to the leaves; `a3_dress.py:545` says it is "a3.py's effect" and a3.py has none) | **BUILT** (bf1ab29d). Parker: "Keep the Prism's rainbow". It is painted flush into `gruta_agujas_back_wall`'s plates (the maker's touch, r2 8.5), fanned east from the bright cluster over R5 behind the lower leaves, rose lowest and violet highest, dim. The Prism itself is gone (note 184). Cards were tried first (6a1027c7): they were inked and read as a sticker. |

**Built:**
- the drip from the nest's bottom lip (3.4) (`a3.py:631`);
- motes of glitter in the frog's room (3.0) (`a3.py:630`);
- green spores drifting west across the well (`a3.py:629`);
- mist lit violet on the west side and green on the east (3.10) (`a3.py:627-628`).

**Partly:**
- glitter through the whole hall: a still, even haze exists (`a3.py:623`); the east drift, the on/off pushes and the push on the pendulum are missing (counted as the one "breath" item above);
- drips on the rests: three drips exist at R2, R5 and R6 (`a3.py:624-626`), but they are not at the crack (3.1) or under the chandeliers (3.3).

**Dropped:**
- "sends the raft home": the raft is gone (note 184, `a3.py:405-412`).

Never-built count: 5

## a4 El Jardin de Hongos (from `a4_dress.py` lines 182-198, item 9 Effects, checked 12-08)

**Moving parts:** the docstring has no "things that would move" list. The cap puffs, the pod bed's swelling and puffing, the puffballs' burst and the lift's gold column are built, and the area's drips, mist, spores and the chimney's thread of smoke are in `a4.py`; the leaves, the rushing sound, the snail-foot drips, the giant's sheen, the web's pulsing knots, the pore turning, the lit spores, the croak and the well's lit drips are not. The bridge's gusts are gone with the bridge.

| Spot | Never built |
|---|---|
| 4.0 | the frog's croak now and then (no critter or sound in `a4.py`, `peak_audio.gd`) |
| 4.2 | a few leaves let go by the creeper, turning as they fall |
| 4.3 | small leaves going round and up in the lift's column; a soft rushing sound in the column |
| 4.5 | drips off each snail's foot |
| 4.6 | a wet sheen moving a little on the giant's cap |
| 4.7 | the web's three knots pulsing slowly from the bottom up |
| 4.9 | each puffball's pore turning slowly to face you; a few spores lit as they pass a puffball |
| 4.10 | drips down the well lit as they pass each door |

**Built:**
- a puff of spores from under a cap's rim each time it throws (`stages/peak/peak_zones.gd:1197-1200`, for every bounce with the default "cap" look, so all the caps in `a4.py`);
- the lift's column pale gold, dense and fast below 285, thin and slow above, soft-edged (`a4.py:559-571`, `a4.py:176-177`);
- each of the pod bed's five pods swelling, then puffing, in turn (`a4_dress.py:470` `A.breathe`, `stages/peak/peak_things.gd:1290-1355`, `gold_puff` at `peak_zones.gd:2528`);
- slow drips of slime from the island's belly between the vines (`a4.py:576`);
- drips down the snail wall (`a4.py:577`);
- slime off the giant's rim (`a4.py:578`);
- each puffball's burst, a cloud of pale spores (`peak_zones.gd:1240-1286`, `eye_spores` / `puff_spores`; note 197);
- a thin thread of smoke from the hut's chimney (`a4.py:581`, at (-204.3, 322.8) not the plan's (-203.9, 322.75));
- drifting spores close to the camera (`a4.py:583`).

**Partly:**
- the great cap's puff the biggest (4.10): all caps puff, scaled by throw speed (`peak_zones.gd:1200`), but the great cap's is not distinct (WORK_LOG 2335);
- spores drifting out of the west door over the well and stopping half way (4.10): the drift is built (`a4.py:582`); the stopping half way is not (not counted above).

**Dropped:**
- the bridge's two gusts as bursts from the pod nest, the puff 0.8 s before each, the curtain bellying and the treads lifting (4.8): "The rope bridge and its two gusts are gone" (`a4.py:350`).

Never-built count: 10

**The area pass (12-09, AREA_PASS_1209.md): the verdicts.**

| Row | Verdict |
|---|---|
| 4.0 the frog's croak now and then | **BUILT** (8fec5182): E7 `A.sound("frog_croak", (-205.2, 318.7), "every", per=11.0, db=-13.0, reach=16.0)` |
| 4.2 a few leaves let go by the creeper, turning as they fall | **BUILT** (8fec5182): E3 `leaves` under the creeper mass, a handful at a time, z -4.6, tone #4F6E40 |
| 4.3 small leaves going round and up in the lift's column | **BUILT** (8fec5182): E3 `leaves` with `orbit` 1.5 and vel (0, 1.2), only while the mushroom button is down |
| 4.3 a soft rushing sound in the column | **BUILT** (8fec5182): E7 `steam_loop` low (-17 dB, pitch 0.6), gated on the button like the column's wind |
| 4.5 drips off each snail's foot | **BUILT** (8fec5182): E1 `always` trails of `drops` from each snail's foot's low end, left where they fall |
| 4.6 a wet sheen moving a little on the giant's cap | **BUILT** (e35bd12a): `jardin_giant_sheen` (landed 12-09) at (-232.2, 344.21, 0.965), an E5 `slide` of 0.4 m over 11 s (0.2 either way: the Director's limit) |
| 4.7 the web's three knots pulsing slowly from the bottom up | **BUILT** (8fec5182), as light: the knots are painted on `jardin_slot_back`, not decos, so their three lights breathe (E6 pulse, per 6, 0.45 .. 1.35, each 1.1 s behind the one below) |
| 4.9 each puffball's pore turning slowly to face you | **BUILT** (e35bd12a): the re-made `puffball` with its `puffball_pore` node (E15 turns it; nothing to write in a4) |
| 4.9 a few spores lit as they pass a puffball | **BUILT** (8fec5182): E13 `lit_at` on two drifts over the dark (eight lit places each) |
| 4.10 drips down the well lit as they pass each door | **BUILT** (8fec5182): E13 drips down the well (x -302.5 .. -297, z -1.6) lit at each door |

None is seen in motion yet (the look frames are stills): a watch of the pulse, the slide, the trails and the gated column is owed.

## a5 El Templo del Primer Perro (from `a5_dress.py` lines 205-229, checked 12-08)

**Moving parts:** the drum's mallet is built; the scale's beam, the pan hangers and the gullet's counterweight were dropped with the redesign. Most planned effects are not built: only a handful of dust, drip, spore and ember zones, the lamps, the piston socket puffs and the beam-piece shudder exist.

| Spot | Never built |
|---|---|
| 5.0 | the frog's croak when you are within a screen of it (note 60) |
| 5.2 | a slow drip from the upper teeth into the gullet; the jade eyes dimming and brightening slowly (they follow you, but the light is steady); dust from the jaw's slots before it starts up (dust only at the mouth) |
| 5.3 | dust from a track's stop when its piston hits it |
| 5.4 | a clank and a few sparks each time two bronze faces close at the three meshes; dust onto the bronze jaws |
| 5.5 | two thin bars of gold torchlight through the gallery's slots onto the far wall; grit from the second champion's shoulders |
| 5.6 | the censer's smoke trail hanging so its swing is drawn in the air |
| 5.8 | a grind from the bed as each ram starts; dust from a slot when its ram tops out |
| 5.9 | the drum skin throwing dust on each stroke; a puff from each socket as its block goes in |
| 5.10 | a rush of air as an arm goes by |
| 5.11 | both great censers' smoke trails; red light from below on the east lip (torch gold on the west sill is there) |

**The area pass (12-09, COURSE-a5), each row's verdict:**

| Spot | Row | Verdict |
|---|---|---|
| 5.0 | the frog's croak within a screen of him | BUILT ea6ef74b (E7: `A.sound("frog_croak", ..., "every", per 7, reach 10)`) |
| 5.2 | a slow drip from the upper teeth into the gullet | SKIPPED: the gullet is gone (a5_dress.py), no Parker note names it |
| 5.2 | the jade eyes dimming and brightening slowly | BUILT ea6ef74b (E6: the eye lights' `pulse`, 7 s) |
| 5.2 | dust from the jaw's slots before it starts up | BUILT ea6ef74b (E14: the void pipe's `jaw.slots`) |
| 5.3 | dust from a track's stop when its piston hits it | BUILT ea6ef74b (E1: `out_end` on each piston) |
| 5.4 | a clank and sparks as two bronze faces close at the three meshes | BUILT ea6ef74b (E1: `tooth` every 30 degrees at each mesh, only while the gears turn) |
| 5.4 | dust onto the bronze jaws | BUILT ea6ef74b (E1: the same, dust) |
| 5.5 | two thin bars of gold torchlight through the gallery's slots onto the far wall | SKIPPED: the gallery floor and its slots are gone (11-28, the rolling gear) |
| 5.5 | grit from the second champion's shoulders | BUILT ea6ef74b (a dust effect under El Alto's shoulders, behind the climb) |
| 5.6 | the censer's smoke trail hanging so its swing is drawn | BUILT ea6ef74b (E1: `always` trail on censer2) |
| 5.8 | a grind from the bed as each ram starts | BUILT ea6ef74b (E1: `start` on each vertebra, stone_grind_short) |
| 5.8 | dust from a slot when its ram tops out | BUILT ea6ef74b (E1: `out_end` on each vertebra) |
| 5.9 | the drum skin throwing dust on each stroke | BUILT ea6ef74b (four jets on the bar, the first the biggest) |
| 5.9 | a puff from each socket as its block goes in | BUILT ea6ef74b (`socket` on phantom1..5) |
| 5.10 | a rush of air as an arm goes by | BUILT ea6ef74b (a sound jet, bellows_whoosh, every 2.344 s) |
| 5.11 | both great censers' smoke trails | BUILT ea6ef74b (E1: `always` trails on sacrifice1, sacrifice2) |
| 5.11 | red light from below on the east lip | BUILT ea6ef74b (`A.light` #FF3A20 under a6's lip) |
| also | the rattles shake and sound as the vertebra under them rises (note 256) | BUILT ea6ef74b (E18: `follow ... "rattle"`) |

**Built:**
- the drum's mallet follows the bar (`A.follow(... "mallet" ...)` a5.py:655; engine `_frame_followers` peak_things.gd:1003-1027);
- the garden's spores drifting in at the door (5.1) (a5.py:629);
- a grind and a puff at a socket half a second before its piston goes back (5.3, note 48) (a5.py:229 `socket`; peak_things.gd:3517-3549);
- grit trickling down the throat (5.3) (a5.py:630);
- a drip of grease from the lowest wheel (5.4) (a5.py:631);
- a drip in the chain's shaft (5.6) (a5.py:627);
- a drip off each fang (5.8) (a5.py:633);
- the frog's two lamps flickering (5.0) (a5.py:651-652);
- the altar's bowl puffing when respects are paid (5.10) (peak.gd:1704);
- each beam slab shuddering and shedding grit for its 3.5 s (5.10) (a5.py:497 `crumble` t 3.5; peak_things.gd:4757-4762);
- the jade eyes (a5.py:615-618, 647); slabs' dust puffs where two meet (5.1/5.2) (a5.py:152, 165; peak_things.gd:2964).

**Partly:**
- embers at each end of the censer's swing (5.6): two static ember zones, one over the pan (a5.py:625), not tied to the swing ends;
- embers drifting east (5.11): a static ember zone over the well (a5.py:626), no east drift set;
- dust from a socket/slot before things start (5.2): the jaw puffs dust at the mouth as it opens (peak_zones.gd:881-883), not from slots, not before.

**Dropped (the design changed; not counted):**
- 5.1 a false tier shaking and dropping dust: 5.1 is now La Rueda's slabs, no tiers in a5.py;
- 5.1 a puff of dust on the worn dish when anything lands from the drain: the drain's ramp was removed (a5.py:97-105);
- 5.5 a scrape and a long hiss down the ramp: the same ramp is gone;
- 5.7 the beam groaning and dust from its axle, light up through the slots, the first pan shaking: 5.7 is now the rolling gear; "the scale and its pans went with the counterweight" (a5.py:652-654);
- things that would move: the two pan hangers riding the pans, the scale's beam, the gullet's counterweight (the gullet is gone, a5_dress.py:431).

Never-built count: 17

## a7 Los Riscos del Viento (from `a7_dress.py` lines 193-209, checked 12-08)

**Moving parts:** the wheel's drum is built, and the engine streams every flag and sock that stands in a wind box. The haul cable, the warning sign, the frayed rope ends and the deck sock stay still. Almost all the planned effects are never built; a7.py has only a gully dust zone and the winds.

| Spot | Never built |
|---|---|
| 7.1 | white dust out of the door behind you; the back wall's tufts leaning west in the gust |
| 7.2 | a vulture's shadow across the slab before the bird crosses the ledge; a feather turning in the still air |
| 7.4 | the frayed rope ends swaying, never streaming |
| 7.5 | chalk dust and one dead leaf out and down with each crosswind; the warning sign swinging and creaking in the crosswind (note 67) |
| 7.6 | the pile shaking and a puff before each wave |
| 7.0 | steam from the pot; the brazier's thread of smoke up the crack and out on the top tread between two knobs (7.0, 7.7) |
| 7.7 | a burro flicking an ear and stamping within 3 m; the kick's puff of dust and straw |
| 7.8 | feathers and chalk dust carried west in the tail gust |
| 7.9 | a thin run of water; a drip from each band |
| 7.10 | the scaffold's creaks; the haul cable running |
| 7 to 8 | the station's sock and the pennants pointing east without a break, no wavy lines (the deck sock at a7_dress.py:776 stands in no wind box) |

**Built:**
- the drum turns with the wheel (a7.py:486 `A.follow("riscos_wheel_drum", ... "spin")`);
- flags and socks fill, stream with each gust and hang slack between (engine, peak_zones.gd:2597-2645, for every `streamer_pole` / `wind_sock` deco whose top is in a wind box: boxes at a7.py:128, 247, 366; porch sock a7_dress.py:693);
- a branch's creak as it goes (peak_things.gd:4732, `plank_creak` for a7) and the shudder before (4759), a puff of grey dust as it goes (peak_things.gd:4780; branches are `crumble`, peaklib.py:129);
- the dust zone over the gully (a7.py:307, kept from before);
- the tea cave's two lights flickering (a7.py:483-484).

**Partly:**
- the flags: by my reading of the numbers, the flag at (-209.5, 590) tops out above its wind box (y 592) and the one at (-204.6, 624) is just west of the crosswind box (x -204), so they may hang slack; the others are inside boxes;
- the boulder wave (7.6): a dust-trickle sound and the coming piece warn 1.2 s ahead (peak_things.gd:5171-5173, 5180), but no pile shaking and no puff;
- a branch's dip (7.3): only the shudder exists.

**Dropped:** none found.

Never-built count: 18

**12-09, the a7 remake (note 269) built the rows into the remake** (`tools/peak/areas/a7_dress.py` `never_built()`, on the engine
items in `ENGINE_PASS_1209.md`; record `docs/peak/quality/riscos/REMAKE_1209.md`):

| Row | Verdict |
|---|---|
| 7.1 dust out of the door | BUILT (a dust effect at the door, white, blown back in) |
| 7.1 tufts leaning west in the gust | BUILT (five `riscos_grass_tuft` on the shelf, E4 wind lean) |
| 7.2 vulture's shadow | BUILT (new `riscos_vulture_shadow`, both birds, E8 ride with a show window; it pops on and off at the window's edges: E8 has no fade) |
| 7.2 a feather in the still air | BUILT (E3 `feathers` effect over the colony) |
| 7.4 frayed rope ends swaying | BUILT (new `riscos_rope_tail` x6, E5 sway; deck stubs and posts re-landed without their baked ends) |
| 7.5 chalk dust and a dead leaf with each crosswind | BUILT (two E3 jets on the gust's clock off the brim's nose) |
| 7.5 the warning sign swinging and creaking | BUILT (E4 wind swing; an E7 `rope_creak` every gust) |
| 7.6 the pile shaking and a puff before each wave | BUILT (E5 tremble on the spawners' clock; a dust jet 1.2 s ahead) |
| 7.0 steam from the pot | BUILT |
| 7.0/7.7 the brazier's thread of smoke | BUILT (up the crack, and out on the top tread between two knobs) |
| 7.7 a burro's ear and stamp | **SKIPPED (Parker 12-09: "dont add donkey animations yet since it will get a new model eventually").** Was: MODEL LANDED, NOT WIRED: `burro` re-landed with `burro_ear` and `burro_hoof_f`; the E10 rig follows decos, and the burros are movers (an engine ask: let `rig` drive a mover's look) |
| 7.7 the kick's puff | BUILT (E2: each burro's kick hold takes a `straw` burst) |
| 7.8 feathers and chalk west in the tail gust | BUILT (two E3 jets off the horn on the gust's clock) |
| 7.9 a thin run of water | BUILT (E11 path down the chimney's east wall, quiet) |
| 7.9 a drip from each band | BUILT (five drips) |
| 7.10 the scaffold's creaks | BUILT (two E7 `plank_creak` every-zones) |
| 7.10 the haul cable running | MODEL LANDED, NOT WIRED: `riscos_haul_tag` landed; the cable's own sheave arcs miss `pylon_head_low`'s sheaves (11 of 36 belt points pass through the pylon head), so the belt waits for the cable to be re-cut onto them |
| 7 to 8 the station's sock and pennants pointing east | BUILT (a push-free look="flags" wind over the station; E4 sock and swing followers; the porch sock fills in 7.8's gust too) |

Never-built count after the remake: **2** (both have their models; one waits on an engine ask, one on the haul cable's re-cut).
Note 270's flags: R4's flag moved into the crosswind's box so it flies; 7.2's (R1) and R7's hang slack in still air on purpose.

## a8 El Teleferico (from `a8_dress.py` lines 210-243, checked 12-08)

**Moving parts:** all the planned turning parts are built (every follow in the "things that turn" list). The pennants and socks that should stream are still static models. Of the item 9 effects only the gold dust is built; the rest are never built (a few have a generic engine cousin, noted under Partly).

| Spot | Never built | Verdict (the area pass, 12-09) |
|---|---|---|
| area (8.0 to 8.10) | pennants and wind socks streaming east | **BUILT, the socks and streamers** (a3f694be): a steady `A.wind(..., look="flags")` over 8.0 to 8.10 (no lines, no push), so the three streamer poles (pylon 1's top, the fang's horn, pylon 3's head) fly the game's streamers east; the two socks follow it (`how="wind"`, mode `sock`, about their eyes: the Director's `pivot`, 2db7584a). **The pennant lines: BUILT 12-16** (not tested): `pennant_line` is in parts (`pennant_cord`, `pennant_1` .. `_9`, the same geometry), and every a8 line follows the wind with mode "pennants" (a8_dress `pennants()`); the frozen line stays stiff. |
| 8.0 | the frog blinking and turning its head to each car | **BUILT** (a3f694be): `frog_cheer_tele` re-landed in parts, wired with E10's `rig`: `frog_head` turns (amp 28) to the zip trolley (the one car that passes the fang house) within 30 m, and `frog_lids` blink every 4 s (default blink). |
| 8.0 | the grating humming as a car turns under it | **BUILT** (a3f694be): a `gondola_hum_loop` riding each line 1 car (E7, `ride`), quiet (-17 dB, 18 m), heard loudest as it turns under pylon 1's grating. |
| 8.1 | a car's long shadow sliding over the low roof | **FLAGGED** (the Director's call, 12-09): `tele_car_shadow` did not pass (r3 7: an opaque shadow reads as a mat over the roof's laps; only a Decal would pass), and line 1's cars never pass over the low roof anyway; only the express lines do. |
| 8.1 | a creak from the step as it takes your weight | **BUILT** (a3f694be): E1 `take` on every riding car (lines 1 and 2, the express cars): `plank_creak`, low, as a hand takes the car. (A `stand` on a mover's step does not exist; the hand taking it is the moment the car takes your weight.) |
| 8.1 | a dull boom from the tin underfoot | **BUILT** (a3f694be): E2 `stand` on both station roofs: `tin_boom` (new sfx, not yet listened to) as a foot comes onto the tin. |
| 8.3 | the two frayed ends stirring slowly, stiff | **BUILT** (a3f694be): E5 `sway` on both `tele_cable_snapped`, 2.5 degrees about their tops, 6.0 and 6.8 s, out of step. |
| 8.4 | flakes of red paint off the lower sheave's rim when it is taken | **BUILT** (a3f694be): E1 `take` on `sheave1`: an E3 `flakes` burst in the cableway's rust (#B5532A) at the rim's foot, where the hand takes it from the landing. |
| 8.4 | a dry squeal from the upper sheave once a turn | **BUILT** (a3f694be): E1 `tooth` at 360 degrees on `sheave2`: `pulley_squeak`, once a turn (6.67 s). |
| 8.5 | each seat creaking at the end of its swing | **BUILT** (a3f694be): four E7 `every` sounds, `plank_creak` every 2 s at each chair, on its swing's own clock (the ends at 4 (0.25 - phase)), quiet, within 12 m. |
| 8.6 | chalk dust from a hold as a hand takes it | **BUILT** (a3f694be): the thirteen chalk holds carry `{"type": "touch", "take": {"burst": "chalk", "scale": 0.5}}` (E2 + E3). They grip as before. |
| 8.8 | a soft clunk as a block reaches a level plate | **BUILT** (a3f694be): E1 `out_end` and `in_end` on the four counterweights: `gondola_clunk` low and soft at the plate's side. Not `clack`: that slams (note 243's crush) and would change the play. |
| 8.9 | the dead car groaning | **BUILT** (a3f694be): E9 `turn` on `dead_gondola`: `rope_creak` low (pitch 0.6) while it swings faster than 12 degrees a second, at most every 1.8 s. Tied to its swing, not a timer. |
| 8.9 | its door swinging a beat behind | **BUILT** (a3f694be): `gondola_dead_tele` re-landed with its doorway open, and `gondola_dead_tele_door` placed at its hinge pin (-208.08, 752.33, z -0.6425), wired with E9's `lag` (0.6 s, limit 10 degrees). |
| 8.9 | paint and rust flakes from the carriage | **BUILT** (a3f694be): E9 `turn` on `dead_gondola`: rust flakes at the hinge, the carriage's depth, while it swings faster than 15 degrees a second, every 0.8 s at most. |
| 8.10 | a rising hum on a cable before its car comes into frame | **BUILT** (a3f694be): a `gondola_hum_loop` riding each express car (E7 `ride` + `swell`), up from silence as the car comes east toward the grate. |
| 8.10 | a clack at the middle tower's saddle | **BUILT** (a3f694be): E7 `every` sounds at each saddle, `cart_clack`, timed to the cars' own clock (smoothstep legs, 1.5 s waits, 20.52 s a round) as each goes through, out and home. |
| 8.11 | frost falling from the high bull wheel each time it turns back | **BUILT** (a3f694be): E1 `in_end` and `out_end` on `ex4` (the wheel rolls with it and turns back at each stop): a `frost` burst from the wheel's top. |
| 8.11 | the deck in blue shadow while the towers behind stay gold | **BUILT** (a3f694be): E6 negative light over the deck (#FFB070 taken away, range 6.5, 0.6), so the deck sits in a cool shade and the towers out of its reach keep the low sun. |

**Built:**
- gold dust drifting east between the towers and through the gaps, 8.1 to 8.5 (a8.py:425, tone gold);
- all the things that turn (a8.py:469-485): the two grey bull wheels, the eight line guide wheels, the four express arm wheels and four saddles, the winding drum, the frosted bull wheel, the counterweight top wheel, the wind engines (roll with g1a, spin with sheave1 twice) and the shaft pulley (spin with sheave1); engine side `_frame_followers` peak_things.gd:991 (spin/roll cases);
- the frog's flickering lamp, the item 2 light (a8.py:467).

**Partly:**
- trolley's wheels singing up and down the scale (8.7): the engine plays `zip_whirr` once when the trolley sets off and again going home (peak_things.gd:2880, 3097), fixed pitch, no rising and falling; missing the sweep;
- the buffer's spring giving 0.3 m with a clank (8.7): `gondola_clunk` plays when the trolley arrives (peak_things.gd:2923, id `zip` is not a cart); missing the 0.3 m give of the buffer itself;
- the ice's shiver (8.11): the hand mark on a timed ice hold shivers, harder as the seconds run out (peak_things.gd:2211-2250); the ice's own shiver/frost tell is written but off (`TELL_COLD := false`, peak_things.gd:4933); missing anything on the deck itself.

Never-built count: 19

---

## a9 El Glaciar (from `a9_dress.py` lines 225-240 for effects; movers' looks lines 196-224; checked 12-08)

**Moving parts:** the plan has no "things that would move" follow list. Item 8's movers' looks are all built (serac, falling icicles, snow slabs, kicker, shards, bridges and icicles that go and come back). The plan's item 9 Effects list is mostly never built; the wind and flags are built.

| Spot | Never built |
|---|---|
| 9.0 | steam rising straight from the frog's kettle; a few flakes the whole height of the cave |
| 9.1, 9.3 | snow sifting from the bridges all the time, more from the one you are on (the a9 snow effect at a9.py:492 sits at y 830-888, nowhere near the bridges at y 804) |
| 9.2 | frost dust falling through the lit gap; a new big icicle growing from its collar (the icicle hold only comes back after 9 s, no growth) |
| 9.4 | a cold draught west along the balcony (no `A.wind` at y 812) |
| 9.5 | snow sliding off the serac's cap as it tips; a white crack opening along its foot; the bent layers creeping as the next one grows |
| 9.6 | snow smoking east off the kicker's lip; frost off the rope |
| 9.7 | snow smoking off the brow and the niche's edge the way the wind goes |
| 9.8 | after each burst, snow dust pouring down the roofed chute past you and out of its mouth |
| 9.9 | frost falling from a nub as it lets go (the cold hold tell is written but off); fine snow off the cornice's lip |

**Built:**
- item 8, every mover look: the serac's bare growing tower and stump (a9.py:307 `bare`/`stump`; engine peak_things.gd:3216-3260), the falling icicle look (peak_things.gd:5437), the snow slab look and its dark mouth (peak_things.gd:5456, `glaciar_slab_mouth` placed at a9_dress.py:787), the kicker board `glaciar_kicker_chute` (a9.py:429), every shatter into `glaciar_ice_shard` (peak_things.gd:3342 `CHUNK_BY_AREA`);
- snow bridges and the five big icicles go and come back with their skins (a9.py:241 each piece has a skin; a9.py:216-217 icicles take `ICI_STEM`; icicle hold crumbles and respawns in 9 s, peaklib.py:128);
- the six ice floes on the pool (a9.py:152, the kit's `ice_block`);
- each lantern's flicker and its amber by the climbers, incl. the last climber's cane (a9.py:487-489, `LANTERN_LIGHTS`);
- the draught's wavy lines across the bowl (a9.py:341);
- the canes' flags dropping slack and lifting the new way before each gust (9.7): two opposing gust winds with `warn` 0.8 (a9.py:359-360) over the `streamer_pole` canes at (-280.9, 838.3) and (-280.6, 843.2) (a9_dress.py:736-737); the engine flies a streamer from each (peak_zones.gd:2661-2720; one per wind, so two per cane);
- the last cane's flag streaming west at 9.10 (static deco, a9_dress.py:826, flip=west). The prayer pole's paper is a10's.

**Partly:**
- one slow drip from the fringe onto each patch of ice on the deck (8 to 9): drips over the deck (a9.py:498, x -290..-272, y 786-791) and over the falls (a9.py:495); missing one drip per patch;
- a big icicle creaking and snapping clean at its collar (9.2): the generic crumble gives an ice_tick on take and `ice_shatter` on break for a8 and a9 (peak_things.gd:4743, 4798); missing the new one growing, counted in the table;
- ice dust out of the pit (9.5): the serac's shatter bursts glitter and frost 3 m east and 1 m below (peak_things.gd:3441); not tied to the pit mouth.

Never-built count: 15

**Verdicts (12-16, the look pass; in the draft, not wired, not tested):**

| Spot | Row | Verdict |
|---|---|---|
| 9.0 | steam from the frog's kettle | BUILT: a thin `steam` effect over the kettle |
| 9.0 | a few flakes the height of the cave | BUILT: `snow` at 0.12 |
| 9.1, 9.3 | snow sifting from the bridges, more from the one you are on | BUILT: `snow` under the bridges, and a `take` snow burst on each piece you hold (E2) |
| 9.2 | frost dust down the lit gap | BUILT |
| 9.2 | a new icicle growing from its collar | BUILT: `grow` 2.5 s on all five (E16) |
| 9.4 | the cold draught west along the balcony | BUILT AS DRAWN DRIFT: frost blowing west along the snow. It does not push, so the balcony plays as before |
| 9.5 | snow sliding off the serac's cap as it tips | BUILT: E1 `tip`, a snow burst at its cap |
| 9.5 | a white crack along its foot | BUILT: `glaciar_serac_crack`, keys `crack`, `crack_at` |
| 9.5 | the layers creeping as the next one grows | BUILT: `creep` on the new bare tower `glaciar_serac_rise` (nodes `layer_1` to `layer_4`) |
| 9.6 | snow smoking off the kicker's lip | BUILT |
| 9.6 | frost off the rope | BUILT |
| 9.7 | snow off the brow and the niche's edge, the way the wind goes | BUILT: two snow jets at each, on the two gusts' clocks |
| 9.8 | snow dust down the roofed chute after each burst | BUILT: a snow jet on the slabs' 5.5 s (its phase, 3.2 s, is to be checked in the game) |
| 9.9 | frost from a nub as it lets go | LEFT: E17 is Parker's call |
| 9.9 | fine snow off the cornice's lip | BUILT |

---

## a10 La Tormenta (from `a10_dress.py` lines 209-238, plus item 7 f/g at about 190-205; checked 12-08)

**Moving parts:** the planned followers are built (the dial's hand, the three kite reels, the balloon's cable). Two follow-ups from item 7 are not: the sock's own slack/lift and a cable that stretches to the ring. Nearly all of item 9 is never built; the wind bands, rain, mist and lights are built.

| Spot | Never built | 12-16 (a10's look pass; none of it wired or tested) |
|---|---|---|
| 9 to 10, 10.0 (porch and cabin) | the cabin's smoke streaming east from the cowl in a gust and standing straight between gusts; the kettle's steam; the frog's cup's steam | **BUILT**: a thin steady thread, a smoke `jet` east on W1's gust clock, two small `steam` effects |
| 10.0 | the lamp swinging a little in each gust | **BUILT**: `lantern_hang` follows the wind (`swing`, 9 degrees) |
| 10.0 | the frog's croak when you land | **BUILT**: `A.sound("frog_croak", "enter")` over the cabin's floor |
| 10.1 (El Alero) | rain falling off the brink in a thin broken line, dry under the prow | **BUILT**: a narrow rain at the brink; no rain box reaches under the prow now |
| 9 to 10 / glacier | snow blowing off the glacier's top | **BUILT**: a `snow` effect blowing east |
| area | the rain leaning with each wind band, straight where two winds meet | **BUILT**: one rain a band, and a metre of straight rain at each meeting |
| area | the papers snapping and lifting 0.8 s before a gust | **BUILT**: `ropes=0.35` on W1 to W4 (the prayer lines only, not the kites' tails). It pushes held ropes: test 10.1 and 10.2 |
| 10.7 (La Nube) | rain running round each knob and leaving it dry | **BUILT**, near enough: each lump drips from its underside |
| 10.7 | the far cloud flickering pale now and then | **BUILT**: a pale light behind the horn, 0.2 s every 8.5 s (the painted cloud is gone; it lights the rock) |
| 10.3 (strike) | a wisp of smoke from the tip after each strike; a wisp from the burnt star; the frozen climber's mask lit white | **BUILT**: two smoke `jet`s and a light pulsed on the strike's clock |
| 10.4 (vane) | rain thrown off each cup as it comes over the top | **BUILT**: an emitter on `veleta`, every third of a turn |
| 10.5 (kites) | the kites' paper rattling | **BUILT**: a flutter loop riding kites 1 and 3 |
| 10.5 to 10.6 (socks, item 7f; note 302) | the sock itself hanging slack between gusts and lifting before one | **BUILT**: the sock re-made, and all eight follow the wind about their eyes |
| 10.8 | the balloon's skin steaming in the sun | **BUILT**: a thin `steam` over the envelope |
| 10.8 | the drum's pawl clicking as the cable goes tight and slack | **BUILT**: two sound-only jets at the bob's two ends |
| 10.8 | the cable stretching to the ring (item 7g) | **BUILT**: `tormenta_balloon_cable`, made along its own y, follows with `reach` |
| 10.9 (above 953 m) | water running down the face in thin bright lines | **BUILT**: three quiet ribbons on the headwall, west of the climb |

Also from "Partly" below: the two bad rungs now shed rust flakes as a hand takes them (`take`).

**Built:**
- item 8 FOLLOWS (a10_dress.py:300-304, run at a10.py:360): the dial's hand spins with `veleta` (a10.py:168), each kite's reel rolls with `papalote1..3` (r 1.0), the cable rides the balloon `globo` at half its bob;
- the wind bands W1 to W9 with gusts and warns (a10.py:63-72) and their wavy lines (peak_zones.gd:2630);
- socks fly a game streamer: `tormenta_wind_sock` is in `STREAMER_POLES` (peak_zones.gd:2661; item 6f), streaming the wind's way while it blows and slack between gusts (`_frame_streamers`, peak_zones.gd:2687);
- rain over the ridge, none above 953 m (a10.py:329, rect top y 952); gold light from above (a10.py:328);
- wisps of mist over La Nube (a10.py:333);
- the cabin's lights flicker (a10.py:325), the mast's white flash light flickers (a10.py:326).

**Partly:**
- the whole picture pale for an instant with hard black shadows after each strike (10.3): `flash` lifts sun, ambient and sky (peak_zones.gd:1415, peak.gd:1644-1646) and the metal is lit; missing the hard black shadows;
- rust flakes off the two bad rungs, flying east (10.9): the rusty hold breaks with dust and sparks, and a puff of dust when the rung is knocked back (peak_things.gd:4798 region); missing flakes flying east;
- rain generally: one leaning rain effect over the whole ridge (a10.py:329); missing per-band lean and the brink line (counted in the table).

Never-built count: 21
