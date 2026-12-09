# The a7 remake's rules for makers (12-09): Los Riscos del Viento drawn new

You are one maker for one model of the a7 remake. Read `Top Dog Kit\docs\CHANGE_PASS_1205_MAKERS.md` first: its laws, its
"where you may write", its review loop (gate 8.5, `land.sh`) and its report hold, with **note 269** as your note (and note 270
for anything that flies a flag). This page adds what is particular to the remake. **The old pass is not your base:**
`RISCOS_RULES.md`, `RISCOS_REVIEWER.md` and the old `riscos_*` models are history. Do not read them for the look; do not copy
their painted beds and lines.

## What you build from

- **The design sheet:** `docs\peak\quality\riscos\REMAKE_SHEET_WHOLE.png`, `REMAKE_SHEET_CAMERAS.png`, `REMAKE_SHEET_VALUES.png`
  (in `C:\Users\Parke\OneDrive\Desktop\Clod Things\TopYourPals\`). The notes on the right of the whole sheet say what each mass is.
- **The course** (`stages\peak\course\a7.json`, generated from `tools\peak\areas\a7.py`): the solids whose `skin` is your stem are
  your model's NEAR SKIN. Its outline where held (grip tops, crack lips, ledges, knobs' seats) must match the solid within 3 cm;
  away from holds and tops the skin may stand up to 0.8 m off the collision outline (bigger, simpler planes are welcome).
- **Your body:** `tools\peak\areas\a7_dress.py` `BODY_CTRL` (the DESIGNED outline, `pts`) for your stem, z range given there. Build
  the body from the designed outline: its blocks, leans, overhangs and setbacks. `a7.py` also writes a broken version
  (`a7_dress.BODIES`) for the sheet and the checks: **its fine 0.8 to 1.1 m crinkle is collision noise and drawing, not the look.**
  Model a few big planes, a few medium breaks, rare chips.
- **The plane map:** `a7_dress.CRACKS`: the big cracks and bed-breaks where your mass's planes meet. Paint and step along them.
- **Your near skin and your body are ONE model** (one stem). The stack's body is split into three stems along tilted seams
  (`BODY_CTRL[...]["seams"]`): make your piece's seam edge a broken fracture that meets the neighbour's exactly (z-fight 0), and
  note the stack_mid joint is L-shaped (its near rock runs to 656, its body only to the seam about 646).

## The look

- **Chalk in great masses** cut into 2 to 4 big leaning planes per mass, each plane ONE tone by its facing: lit (facing up and
  toward the sun: the game's sun is upper RIGHT, east, as `tools\peak_views.py` and the shader have it), body, shade (undersides, overhangs, the scar). Never per-face random. Never a band, bed line,
  stratum or painted stripe (Parker rejected strata; "a quilt is worse than strata").
- **A broken lit lip** 0.2 to 0.34 m along some upper edges toward the light, 40 to 90 % of the edge, never a whole edge.
- **Held is pale, dry, carved:** every grip top, crack lip, the porch, the needles' caps, R1 to R9's floors: dry white chalk,
  matte. **Slick is dark brown, polished, damp:** every slick face (the slab, the tower's faces, the gully's treads, the counter-
  slope, the cornice's back). White only where held.
- **Bodies** behind are grey-tan, cooler and duller than the near rock, a step darker each rank back; where two bodies overlap,
  the nearer gets a lit plane so its form survives.
- **Flint** as a few dark nodules in the chalk, never rows; the cornice's seam of flints only where its knobs are.
- **Plants:** dry straw grass and silver dead wood on a few outcrops; nothing green.
- **Matte, no emissive, no glow.** Low-poly, flat-shaded, one colour per face, the cel shader and ink.
- **Nothing floats:** every block rests on or grows out of rock you can see, high and low.

## The look-around law (Parker 12-09: "keep the bigger camera move in mind")

Your model is judged at the close camera, at the zoom-out (2 x close) and at the stick's four reaches (0.85 of the zoom's half
across and up or down: `docs\peak\playtest\AREA_PASS_1209.md`). Render `tools\peak_views.py` views at all three scales. What the
bigger camera shows must hold up: no card edges against the void, no backs of walls, no open ends, no stand-ins, nothing
floating. A body's far side (west of x -262, the stack below 570, the horn's stalk to 545) is seen from the look-around too.

## Never

- Bands, beds, strata, ruled rows, painted lines along a face; a bed-break within 25 degrees of level painted as a line.
- A straight rock edge over about 1.5 m at the game camera, a right angle, a box hole.
- Anything emissive; text; anything pale on a slick face.
- Changing a held outline. If your art wants a held line moved, say so in your report (the course thread moves the solid).
