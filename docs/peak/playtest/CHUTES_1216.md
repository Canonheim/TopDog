# The frogs' oasis and the chutes (12-16)

Parker: "ok design the frog oasis now and do the art pass on it. It should be a good looking place, not just a box. Then after that, we need
to do art passes on all the Chutes in the game. There are a few long stretches of nothing that look bad. The chutes should indicate what
biome you are falling through." And: "at the end of the game, there is a giant cliff that helps funnel you to the final drop chute on the far
left of the mountain, make that an invisible wall instead of modeled geometry."

The process is `AREA_PASS_1209.md`, "12-16: THE LOOK FIRST": drafts and the Top Dog Viewer, 8.5 for every stretch, then ONE wiring and ONE
round of tests by the Director. Sculta by default (`Top Dog Kit\docs\SCULTA.md`). The house laws stand: matte, no stripes, no strata, no ruled
rows, nothing floats, no sawn ends, no reference-game names.

## What is there today (the Director's frames, 12-16)
Every chute is plain faceted rock: dark navy, brown or grey blocks, the same for 100 to 300 m. The colour shifts a little with height, and
that is the only clue to where you are. The frames: `scratchpad\ch\S_*.png` (see "Frames" below).

## The design

**You fall at 10 to 20 m/s, and the frame is about 14 m tall by 25 m wide.** So each biome must read in ONE second, from its shapes, its
colour and its light, not from small detail:

1. **The walls themselves are the biome.** Not brown rock with props on it: at the glacier the walls are ICE, at the forge they are hot brick.
   The biome's own material, in its own palette (look at how that area's walls are built, and reuse its kit pieces).
2. **A landmark every 20 to 30 m.** One big thing you can name as you pass: a frozen luchador, a wedged gondola, a glowing furnace mouth, a dog
   idol, a giant mushroom. No two alike in one chute, alternating sides, uneven spacing. Never a ruled column of the same prop.
3. **Windows.** Where a real room lies behind or beside the wall, break the wall open there and let the biome show through (or build a shallow
   little scene in a hollow): light spilling out, something going on inside. This is what makes a fall feel like a trip through the mountain.
4. **The change from one biome to the next is an event.** A ragged seam about 6 to 10 m long where the one breaks into the other (ice cracking
   onto steel; brick giving way to roots), at the height the areas really change.
5. **Light.** One warm or cold pool at most landmarks, in the biome's colour (`A.light`). The dark between them makes them read.
6. **Life.** A few moving things where the engine has them already: steam, embers, snow, drips, spores, a swinging chain, a blinking eye.

**Never in the way.** The ride is limp and fast. No solid moves, no new solid inside the air, nothing that grips. Nothing is drawn in front of
z -0.45 over the air of the chute (the cut faces of the walls, beside it, may be worked up to z 1.2). Pieces on a wall's edge stay within
0.15 m of its line (0.4 on open slopes), or sit behind z -1.2.

### 1. The frogs' oasis (a11's 11.11)
A hidden warm garden inside the freezing summit: the reward at the end of the game. Not a swimming bath in a cave. From the cave's crack a shaft
of daylight falls on green water. **What it must have:**
- **A natural pool, not a rectangle:** an uneven, rocky rim, stepped ledges and warm terraces running over into each other, with steam.
- **Plants that shouldn't be up here:** palms leaning under the light, big leaves, ferns, reeds, flowers, hanging vines, moss. The one lush green
  place above the snow line.
- **The frogs' life:** it is THEIR resort. Frogs lounging on lily pads and flat stones, one in a tiny hammock, one with a towel on its head, one
  diving, one with a drink in a half coconut, little lanterns, a small stack of champion's souvenirs. The great frog spout stays (it's good): grown
  over with green, its water feeding the terraces.
- **The way out:** the green tiled slide with its star arrow, starting as a proper waterslide (a little arch of lanterns over it, a frog waving you
  off), so you want to go down it.
- The cave's outline may grow (higher, wider, ragged), so long as the cable's hole, the crack, the two banks, the pool's water and the slide
  stay where they are for play. Snow and icicles at the crack's lip, green just under it: cold outside, warm inside.

### 2. The falls' shaft, 780 down to 494 m (`st_falls.py`)
- **780 .. 735, the glacier's root:** blue ice, frozen right through: a luchador frozen mid-leap, a fish skeleton, a boot; icicles; the light blue
  and cold.
- **735 .. 684, the cableway:** red girders and a broken pylon driven through the rock, a dead gondola wedged and lit from inside, a great wheel
  behind a break, snapped cables, a string of dead bulbs with two still lit.
- **684 .. 584, the cliffs:** pale chalk stone, dark caves, dead roots, vulture nests with eggs and eyes, wind holes broken through to the real sky
  (a hole in the mountain: sky card behind, light coming in), a burro's faded painted sign.
- **584 .. 494, the forge:** hot brick, red cracks, furnace mouths, pipes that steam, hanging chains, a great iron dog face with fire in its jaws,
  embers rising past you. It ends at the throat over the well.

### 3. The well, 494 down to the Sump (`st_well.py`)
Its walls are already each area's own, but plain. **Own only what no area owns; ask the Director before re-cutting an area's wall.**
- **494 .. 382, the temple:** carved stone: a tall dog idol in a niche each side, jade bands that break off, torches, a frieze of champions, a
  collapsed stretch with the great hall's light behind it.
- **382 .. 262, the garden:** moss, roots through the stone, glowing caps growing out of the walls, big eyes that open as you pass, vines.
- **262 .. 176, the crystal cave:** crystal clusters bursting from both walls, a geode broken open, violet light.
- **176 .. 86, the black waters:** today flat navy boxes from 176 to 140 and blank boulders round 93: masonry, broken pipes pouring, a sluice gate,
  a green lamp, barred arches with eyes behind.
- **86 .. the Sump, the mine:** the area's own rock; only fill what is blank.

### 4. The frogs' slide, 1003 down to 757 m (`st_frog.py`)
It is a WATERSLIDE: a run of water down its floor, the frogs' own.
- **The way in (1003 .. 946):** no catch wall any more (it is an invisible wall: Parker). The cliff piece comes out of `st_frog_slide`; only sky stands
  west of the flank. The slide's mouth is a natural cleft in the summit's west foot, with the frogs' tiles, a lantern and an arrow.
- **946 .. 890, under the summit:** the champions' cellar: broken trophies, posters, a lost mask, old stadium lamps half buried in the rock.
- **890 .. 876 and behind the storm ridge:** dark wet rock with glowing veins where the lightning went in, a wind tunnel's torn flags.
- **876 .. 784, behind the glacier:** ice, with the frozen world behind it: a mammoth's tusks, a frozen frog on a tiny sled.
- **784 .. 757, under the glacier's pool:** blue water light from above through ice, then the frogs' last sign ("SPLASH", an arrow) before the falls.
- The frogs' touch all the way: a few tiles, a tiny sign, a frog on a ledge cheering, so it is one ride.

### 5. La Garganta and El Tobogan, 574 down to 174 m (`st_garganta.py`)
- **574 .. 400, the throat, in the open air:** the cliffs' biome: pale sea-stack chalk, caves, nests, dead trees, a wrecked cable basket hung on a snag,
  torn pennants caught on the rock, the valley behind. The fang opposite has carved claw marks and an old painted warning.
- **400 .. 380, La Boca:** the mouth: a great stone dog's jaw you fall into.
- **380 .. 262, the garden:** roots and moss close over, caps that glow, spores, a long root you pass under.
- **262 .. 200, the crystal cave:** violet crystal through the rock, a hollow full of light.
- **200 .. 174, the black waters:** worked masonry, a pipe's mouth, the river's glint below.

### 6. The outer slope, 322 down to 5 m (`st_slope.py`)
Outside, in daylight (the sky there is fixed: it went black beside the caves). The mountain's own face, and each biome shows OUT of it:
- **322 .. 262:** green moss and roots hanging out of cracks, a glowing cap in a hollow.
- **262 .. 176:** crystals breaking out of the rock, a violet cave mouth.
- **176 .. 86:** the waterworks' outlet: a broken masonry arch and pipes pouring down the face in a thin fall, stained rock.
- **86 .. 30:** old mine adits with their timber frames, a tipped ore cart, a spill of rails, a lamp.
- **30 .. 5:** cactus, agave and warm desert stone, down to the trailhead (the bottom 30 m has this already: match it).

## Who owns what
| Thread | Files | Also |
|---|---|---|
| OASIS | a11's 11.11 part of `a11.py` and `a11_dress.py`, the `cumbre_bath_*` stems | the slide down to y 998 |
| FALLS | `st_falls.py`, stems `chute_falls_*` | replaces `st_shaft` |
| WELL | `st_well.py`, stems `chute_well_*` | `st_well_wall_*`, `st_well_back`, the a2 boxes round the well at 86 .. 176 |
| FROG | `st_frog.py`, stems `chute_frog_*` | replaces `st_frog_slide` |
| GARGANTA + SLOPE | `st_garganta.py`, `st_slope.py`, stems `chute_garg_*`, `chute_slope_*` | replaces `st_garganta_scree`, `st_colmillo_low`, `st_tobogan_low`, `st_outer_slope`; `tobogan_wall` |
| The Director | `st.py`, the engine, the wiring, the tests | |

**How the modules work:** `st.py` loads each one. `SKINS` rows are `(stem, origin, stand-in size, [(x0, y0, x1, y1), ...])`: a slick solid that lies
WHOLLY inside a box wears the stem. A skin only HIDES the game's own panels on that solid, so a 250 m wall needs ONE stem named on it (any of yours),
and the drawing can be many pieces: place each biome's piece with `A.deco(stem, x, y, z=0.0, size=..., tone="slick", skin=True)`. **Never ask for a
wall's solid to be split: a limp rider sliding over the join would catch on it.** `DROP` names the st stems you replace. `dress(A)` places the rest: `A.deco`, `A.light`, `A.effect`, `A.card`, `A.sound`, as in
any area's dress file. Run `PEAK_DRAFT="../Top Dog Viewer/drafts" python tools/peak/areas/st.py`; if another thread's module fails it is left
out of that draft and says so. Only st.py's run writes `drafts/st.json`, and all four of you run it: re-run it before you shoot.

## Frames
- The viewer: `python "../Top Dog Viewer/view.py" --area st --at x,y --half 7 --name n` (it draws no water: the falls' 6 m column covers the middle of the
  shaft and the well, x -303 .. -297, so the art must read in the 10 m either side of it).
- The Director's game frames of today, the "before": `scratchpad\ch\` (`S_shaft_*`, `S_well_*`, `S_frog_*`, `S_garg_*`, `S_slope_*`, `S_bath`), made by
  `peak_watch --watch=chute:...`. The Director shoots the same again after the wiring, and films each ride at speed.
- **A review sheet for a chute** is the whole stretch in order, one frame every 14 m. The reviewer answers two questions for each frame:
  "which biome is this, in one second?" and "does it look good?". 8.5 for every frame, and no two neighbours that look the same.

## Budget
A new chute model: 25,000 triangles at most; a landmark 12,000. Reuse the kit: it has 120 to 170 pieces for every one of these biomes.
