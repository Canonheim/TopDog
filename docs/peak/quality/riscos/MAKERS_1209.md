# The a7 remake's models (12-09): what each maker builds, and where it goes

Read `Top Dog Kit\docs\CHANGE_PASS_1205_MAKERS.md` (its laws, review loop and report) and `REMAKE_RULES.md` (this folder)
first. Your note is **269** (Los Riscos del Viento remade). Paths below are in
`C:\Users\Parke\OneDrive\Desktop\Clod Things\TopYourPals\` unless they start with `Top Dog Kit`.

## The placement contract (every rock model)

- **Origin:** the world point `(ox, oy, 0)` in the table (course metres; x east, y up, z toward the camera). Build the model in
  its own metres about it: a course point `(x, y)` is model point `(x - ox, y - oy)`.
- **The near skin:** every solid in `stages\peak\course\a7.json` whose `"skin"` is your stem, filling the play space,
  z -1.2 .. 1.2. Its outline where held (any solid of a grip kind: `rock`, the tops, the crack lips, the pocket floors and
  steps, the nose) within 3 cm; elsewhere it may stand up to 0.8 m off the collision outline (simpler, bigger planes).
- **The body:** your stem's entries in `tools\peak\areas\a7_dress.py` `BODY_CTRL` (build from the designed `pts`; their z range is
  given there, from z -1.25 back). It joins the near skin as ONE piece: no gap and no flicker where they meet.
- **The game places it** as one skin deco at `(ox, oy, 0)` with `size` = the model's own extents (the table's box and z range):
  tell me in your report the model's measured x, y, z extents about its origin if they differ from the table.
- **Seams with neighbours:** `riscos_stack_low` / `_mid` / `_top` meet on the stack body's two tilted seams (`BODY_CTRL`
  `"seams"`): build to the seam exactly so the pieces meet with z-fight 0. The faces' near rock meets along the jagged bed-break
  at y 646 .. 649 (the low face's top, the high face's foot). The shelf's walk meets the stack's foot at x -210.

## The table

| Stem | Origin (ox, oy) | Extents x0, y0, x1, y1 | z back to | What it is (the sheet's note) |
|---|---|---|---|---|
| `riscos_shelf` | (-219.53, 569.4) | -235.55, 569.4, -203.5, 596.18 | -5.0 | El Balcon: the shelf, its worn walk in beds, its lip sagging east into a hung block and a fang; its back wall, two leaning slabs, carried west behind the a6 door |
| `riscos_face_low` | (-247.18, 568.2) | -265.87, 568.2, -228.49, 647.9 | -3.2 | the door's lintel; the slick slab (66 deg step-off, an overhung bed-step); R2; the back leaning in under a roof; one big buttress overhung at the springing; the colony's cliff, one big shoulder; the foot stepping down a6's roof |
| `riscos_face_high` | (-262.32, 565.73) | -292.36, 565.73, -232.28, 694.6 | -3.4 | R6; the boulders' roof (an overhung block, two blocks hung under it, its road in two pitches); three leaning buttresses (one big); the plug; the face's body to the west (far side seen only at the look-around: big quiet planes there) |
| `riscos_stack_low` | (-204.52, 539.75) | -218.32, 539.75, -190.71, 626.89 | -3.6 | La Torre to 624: the crack (its lips proud), R1's alcove, the column's east face in blocks, the waist; the stack's low block out of the throat |
| `riscos_stack_mid` | (-205.64, 623.89) | -216.31, 623.89, -194.98, 654.11 | -3.6 | 624 .. 656: the window (a slab roof), the stair tunnel (a rising cleft, three tilted treads), R7 and the corbel; the stack's middle block, the scar behind La Cornisa |
| `riscos_stack_top` | (-206.36, 644.08) | -217.54, 644.08, -195.18, 683.72 | -3.6 | the fins, the chimney (its walls only widen between bands), the porch, the crown (a tilted block and a slab); the stack's top block and crown |
| `riscos_keyfin` | (-222.1, 615.55) | -225.43, 615.55, -218.78, 629.87 | -3.0 | the keyhole fin, a leaning blade snapped on a tilted fracture; R3; its body the keyhole's two jambs into the vault |
| `riscos_brim` | (-198.87, 625.22) | -204.0, 625.22, -193.74, 641.96 | -3.0 | La Cornisa: the brim, its lopsided flint nose (the nose knob is held), the knob line under it exact; its body a root boss, a fallen flake, one pendant; `SKIN_HINTS`: two hanging lumps and a crown bulge in the skin's back half (z under -0.4, behind the hand) |
| `riscos_arch_west` | (-236.08, 625.17) | -244.81, 625.17, -227.34, 651.71 | -3.1 | the gully's three treads (each its own pitch), the two nooks (an overhung lip; a slab step), El Ojo's west lip turned up, the pocket steps, the tea cave's dug floor; the far wall (two unequal blocks, a leaning flake) |
| `riscos_arch_east` | (-217.27, 627.55) | -224.54, 627.55, -210.0, 643.36 | -3.1 | the counter-slope (four facets, two downhill-facing breaks), the vault raised over the bridge with a hung block, El Ojo's east tooth; its far wall, one big leaning block and a slumped flake |
| `riscos_needles` | (-228.46, 633.14) | -237.52, 633.14, -219.39, 653.42 | -3.3 | needle a, a hoodoo (cap wider than its neck); needle b, a blade leaning west (its cap a tilted slab); both tops held (the burros stand on them) |
| `riscos_spire` | (-177.8, 544.73) | -187.49, 544.73, -168.11, 654.14 | -3.0 | El Cuerno: drums curving out of the throat (foot 12.6 m, set back or overhung by turns), a flake, its head hooked east; its top held (the snag stands on it) |

## The never-built models (rows of NEVER_BUILT_SORTED_1209, a7)

| Stem | Size | What | Engine item |
|---|---|---|---|
| `riscos_vulture_shadow` | 1.6 x 0.02 x 0.6 | a flat soft dark ellipse with wing notches, laid on the slab under vulture1 | E8 (a follower `show` window): not landed |
| `riscos_haul_tag` | 0.3 x 0.4 x 0.08 | a cloth tag or a small bucket, six on the haul cable's loop | E5 (`belt`): not landed |
| `riscos_rope_tail` | 0.1 x 0.6 x 0.1, origin its top | a frayed rope end that sways; `riscos_deck_stub` and `riscos_bridge_post` re-landed without their baked ends | E5 (`sway`): not landed |
| `burro` (re-made) | as now (1.8 m long) | the burro with nodes `burro_ear` and `burro_hoof_f` | E10 (`rig`): not landed |
