# Playtest notes, 12-11 (Parker, notes mode, build 0.3.170)

Notes only. Each note has Parker's words, his picture, what's going on (read from the code), and a plan. No fixes until he
says. The numbers carry on from NOTES_1205.md (last: 291).

## 292. The garden's mushroom button (4.3): a red cap

![292](shots/292.webp)

> "make the top of the button mushroom red"

**What's going on:**
- **The button:** this is note 227's mushroom button on L2, the launch platform of 4.3 (`tools/peak/areas/a4.py` lines
  321-338, `BUTTON = (-242.4, 277.5)`). Stand on it or grab it and it sinks 0.15 m. The column's wind and spores then run for
  10 s.
- **The model:** it has no model of its own. It borrows the frog's cream toadstool stool, `jardin_toadstool_stool`, at 0.8
  (`model="jardin_toadstool_stool", model_scale=BUTTON_S`). The a4.py comment already says "until a button of its own is made".
- **Why the cap can't just be recoloured:** that glb is one node and one mesh, painted from the shared atlas. Movers take no
  tint, and a tint would turn the stem red too. The frog's stool in `a4_dress.py:557` uses the same stem, so changing that
  model would turn the frog's stool red as well.

**Plan:**
1. A maker makes the button its own model, `jardin_button_toadstool` (a new stem). It has the stool's exact outline and size
   (the solid is the traced outline, so what is drawn stays what is touched) and its foot as the origin. The cap is a
   saturated red, matte, with a few pale spots so it reads as a mushroom and a thing to press. The stem stays cream.
   Reviewer gate 8.5, seen at the close frame and the zoom-out.
2. Wire it in `a4.py`'s `spore_button` mover (`model="jardin_button_toadstool"`). The frog keeps the cream stool.
3. Check: a4's sweeps (ZFIGHT 0, FLOAT 0), and a frame of the button up and pressed.

**State:** NOTED, not started.

## 293. The temple serpent's neck (5.3, 459 m): remove the lump

![293](shots/293.webp)

> "remove this lump."

**What's going on (read from the code; a frame will confirm it when the fix starts):**
- **The piece:** at 459 m, by the head's ledge, the tall cream segmented column is the serpent's last vertebra, vertebra 9,
  "the neck" (`tools/peak/areas/a5.py` lines 512-528). It rides its own ram: since note 256 it rises only 1.2 m, and a slick
  block 1.8 m deep sits under it (`_shapes.append((box_pts(0, -1.5, 1.9, 1.8), "wet"))`). That block keeps a body lying on
  the ledge from being crushed under it.
- **The model:** `serpent_segment_jade_neck`, landed 12-09 in a5's area pass (one mesh, 1.9 x 3.0 x 2.9, y -2.4 .. 0.6
  about its origin). Its lower part draws that ram. The tan, sack-shaped lump with the small carved face, bulging out beside
  the cream segments, is most likely the ram drawn as a separate mass, the "neck-post" a5's r4 re-made (shot, never
  reviewed).

**Plan:**
1. A maker re-makes `serpent_segment_jade_neck` with no lump. The ram under the neck is drawn as the column's own plain
   stone, flush with the segments' faces, so the vertebra reads as one clean stack down to its slot. The ram block's solid
   stays as it is (what is drawn must match what is touched, and the crush guard of note 256 needs it). Gate 8.5, seen at
   the close frame, the zoom-out and the stick's reach.
2. Sync it, `--import`, and shoot 5.3's frames with the neck up and down.
3. Check: a5's sweeps, and `tests/peak_a5_probe --part=serpent` (nothing in the probe changes, but it stays green).

**State:** NOTED, not started.

## 294. The serpent's rattles (5.8, 461 m): remove them

![294](shots/294.webp)

> "just remove these rattlers on the ceiling, they dont need to be there"

**What's going on:**
- **The rattles:** three dark ringed rattles hang from the roof over vertebrae 2, 5 and 8 (`tools/peak/areas/a5.py` lines
  530-538: `RATTLE`, `FANGS = [SERP[1], SERP[4], SERP[7]]`). Each is a `wet` solid in the play plane, skinned
  `templo_fang` (`a5_dress.py` lines 729-731). Under each there is room only while the vertebra below is in its trough. That
  is 5.8's squeeze ("under one there is room only when the vertebra below is in its trough", a5.py line 488).
- **Their warning:** E18's shake (a5.py lines 818-820, note 256): each rattle shakes as the vertebra under it rises.
- **It also settles a call:** the open call **256, the rattles' crush** (riders who slip back off the phantom stair are
  crushed under rattle 3) goes away with them.
- **Play changes:** with the rattles gone, the serpent's back has open headroom all the way. 5.8 becomes riding the wave
  without ducking. Its difficulty (D3) and the 5.8 camera stay as they are unless Parker says otherwise.

**Plan:**
1. In `a5.py`: drop the three rattle solids, `RATTLE` and `FANGS`, and E18's three `rattle` followers. Rewrite 5.8's header
   comment (no rattles; note 294).
2. In `a5_dress.py`: drop the three `templo_fang` skins. Check that nothing else hangs from the roof where they were (the
   roof keeps its own carving; no bare sockets left in it).
3. Check: a5's sweeps (ZFIGHT 0, FLOAT 0), lint, `--peak --peakrules`, `tests/peak_a5_probe --part=serpent`, and 5.8's route
   check. Then a frame of 5.8 at the close frame and the zoom-out.
4. Mark call 256 settled in `CHANGE_PASS_1205.md`.

**State:** NOTED, not started.
