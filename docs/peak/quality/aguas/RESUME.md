# Las Aguas Negras (a2): where the art passes stand

Every scene passed at 9 at the FIXED camera on 11-21 (`AGUAS_AT_9.jpg`, REVIEW_LOG 8288273a). Rules:
`Top Dog Kit\docs\AGUAS_MASONRY_RULES.md`.

## Look-around pass (12-09)

The area pass of `docs/peak/playtest/AREA_PASS_1209.md` (note 245): a2 has no never-built rows, so this is the look-around
only. Reviewer brief: `Top Dog Kit\docs\CHANGE_PASS_1205_REVIEWER.md` plus the pass's law (judge close, zoom and the four
looks: no card edges against the void, no backs of walls, no gaps between areas, no stand-ins, no empty slabs, nothing
floating) and the house law (no stripes, no strata, no ruled rows).

**The frames:** `tests/peak_a2_look.tscn` (on `tests/peak_a1_look.gd`): each challenge at its anchor and each camera zone
no anchor lies in (z4 the climb between 2.5 and 2.6, z10 the reach before La Presa): close, zoom, left, right, up, down.
`bash gdl.sh 900 --path . --audio-driver Dummy res://tests/peak_a2_look.tscn -- --no-steam --out=DIR`, APPDATA pointed
at a scratch folder.

### Round 1 (scene review, 12-09): no set at 9

| Set | r1 | Holders (owner) |
|---|---|---|
| 2.1 | 8 | the east dark card's flat field and the body's tan past it (course); aguas_borde_bed's flat slab and level ledge |
| 2.2 | 7.5 | aguas_race_bed's black end box; aguas_borde_bed; the first cascade a thin pale line (course); aguas_charco_bed strata |
| 2.3 | 8 | aguas_race_bed; aguas_borde_bed |
| 2.4 | 8 | aguas_works_roof's hole onto a flat field; the east card (course) |
| 2.5 | 8.5 | aguas_works_roof's hole |
| 2.6 | 7.5 | aguas_works_roof's hole; aguas_desague_mass strata |
| 2.7 | 7 | strata (aguas_desague_mass, aguas_charco_roof, aguas_charco_bed); aguas_well_back's flat slabs and see-through foot |
| 2.8 | 6.5 | strata (aguas_flume_roof, aguas_tail_bed); aguas_well_back |
| 2.9 | 6.5 | strata (aguas_flume_roof, aguas_tail_bed, aguas_weir_pool_mass); the pipe hall's spill a thin line (course) |
| 2.10 | 6.5 | strata (aguas_reach_bed, aguas_weir_pool_mass); the thin spill (course); aguas_tuberia_roof a ruled box |
| 2.11 | 7 | the dam's leak with no source (course); aguas_presa_dam's flat face; aguas_reach_bed strata; aguas_presa_roof's violet band |
| z4 | 7.5 | aguas_works_roof's hole; aguas_desague_mass strata |
| z10 | 7.5 | aguas_reach_bed strata; aguas_reach_roof a ruled box |

### Done

- **Course (a2.py):** the east dark card (z -8.8) carried east to x -178 (the body's tan strip at 2.1's and 2.4's right);
  the first cascade keeps 0.9 m of body and the pipe hall's spill 0.7 m (thin pale lines in the looks); the dam's leak
  falls from the roof's soffit (170), not from mid-air (166).

### Next

- Makers (two at a time, `CHANGE_PASS_1205_MAKERS.md`, note 245, "seen at the zoom-out and the stick's reach too"): the
  strata masses (`aguas_flume_roof`, `aguas_tail_bed`, `aguas_desague_mass`, `aguas_charco_bed`, `aguas_charco_roof`,
  `aguas_weir_pool_mass`, `aguas_reach_bed`), `aguas_works_roof` (the hole), `aguas_borde_bed`, `aguas_race_bed`,
  `aguas_well_back`, `aguas_tuberia_roof` / `aguas_reach_roof`, `aguas_presa_dam`, `aguas_presa_roof`.
- Round 2 frames and review after the course fixes and whatever lands.
