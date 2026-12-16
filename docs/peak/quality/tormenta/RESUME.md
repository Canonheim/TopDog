# La Cresta de la Tormenta (a10): the art pass record

Brief: `docs/peak/playtest/AREA_PASS_1209.md`, "12-16: the look first". Rules: `TORMENTA_RULES.md` (this folder).
**Nothing here is wired into the game or tested.** The layout is a draft (`Top Dog Viewer\drafts\a10.json`).

## How it is made

- **Outlines:** `a10_dress.py` `OUT` (one list a mass). `a10.py` makes its solids from them, the kit's models are cut to them.
- **Models:** `Top Dog Kit\source\tormenta_lib.py` (a copy of a9's `glaciar_lib.py`, in slate) and `tormenta_pieces.py` (one function a
  piece). They write `<stem>.sculta`. All at once: `python tormenta_build.py all`. Then `bash land.sh <stem> 60000`.
- **Look:** write the draft, then `view.py --area a10 --set all --tag _rN --draft <the stems>`.

## State

- r0 (the old set, `previews\view\a10\*_r0.jpg`): plumb boxes ruled with stripes, flat clouds cut square, towers hanging in air.
- r1 (the new slate, the crest, the socks): 7.5 to 8 everywhere. Holders: bits that hung apart (mast joints, flags, braces, a reel,
  the sock arm, the vane's shoe), blank flanks on the pale bands, wet tops on La Torre, the crest inside the cabin, alike knobs.
- r2: those answered; seven places pass. r3: La Aguja, the foothold, the holds' roots. r4: the porch, La Aguja again.
- **r4: ALL NINE PLACES PASS AT 8.5, no holders** (`LOOK_1216_SHEET.jpg`; 10.3 and 10.4 as shot after a last touch). Sweeps: ZFIGHT 0,
  DEPTH 0, FLOAT 0; `near a10`: no blinking edge, BUTT 0; `cover_check.py a10`: nothing in front of open air. The SKIN rows are the
  holds' roots and the two big masses, which reach past their solids on purpose.

| Place | r1 | r2 | r3 | r4 |
|---|---|---|---|---|
| 10.1 El Filo | 7.5 | 8.5 | 8 | **8.5** |
| 10.2 Banderas | 7.5 | 8 | 8 | **8.5** |
| 10.3 El Rayo | 8 | 8.5 | 8.5 | **8.5** |
| 10.4 Veleta | 8 | 8.5 | 8.5 | **8.5** |
| 10.5 El Papalote | 7.5 | 8.5 | 8.5 | **8.5** |
| 10.6 Gendarmes | 8 | 8.5 | 8.5 | **8.5** |
| 10.7 La Nube | 7.5 | 8 | 8.5 | **8.5** |
| 10.8 El Globo | 8 | 8.5 | 8.5 | **8.5** |
| 10.9 Escalera al Cielo | 8 | 8.5 | 8.5 | **8.5** |

**Touches left** (none a holder): the dark shafts under the station's deck and the two lone towers still close to a point (La Aguja's
treatment would suit them); the storm cone is a plain black wedge; the foothold from the east is a smooth panel; the step's east face
is one board; a pale crumb at the porch's west end; the needle's top has a plain grey strip at its west end.

## What was made

| Stem | What | New or re-made |
|---|---|---|
| `tormenta_ridge_mass` | the face and the mountain up to 923, El Alero, the old tunnel's ragged mouth | re-made (wears the face's low half, El Alero, the mass, st's old tunnel slabs) |
| `tormenta_ridge_high` | the headwall 921 to 962, the buttress, its landing band, its foothold, the step | new (takes the place of `_face_high`, `_buttress`) |
| `tormenta_crest_west`, `_east`, `_nube` | the blades behind the climb, La Nube's rib | new (in place of the bodies, flanks, collars, banks, far towers, nook wall, rib) |
| `tormenta_filo`, `_aguja`, `_station_tower`, `_torre`, `_lone_tower_east`, `_lone_tower_west` | the towers, cut to `OUT` | re-made |
| `tormenta_porch`, `tormenta_exit_slab` | the first and the last ledge | re-made |
| `tormenta_quartz_knob`, `_b`, `_c` | the holds, three lumps dealt out by `knob_kind` | re-made, two new |
| `tormenta_wind_sock` | torn canvas, drawn as it streams in full wind (the follower droops it) | re-made |
| `tormenta_winch`, `tormenta_rung_plate`, `tormenta_head_beam`, `tormenta_mast_core`, `tormenta_hut_tarp`, `tormenta_balloon_cable` | small iron, timber and canvas | winch re-made, the rest new |

**Not placed any more** (leave them in the kit): `tormenta_face_low`, `_face_high`, `_alero`, `_buttress`, `_gap_wall`, `_nook_wall`,
`_snow_lip`, `_slide_tunnel_back`, `_far_towers`, the `_bank_*`, `_body_*`, `_flank_*`, `_cloud_collar_*`, `_nube_bank`, `_nube_top`,
`_nube_rib`. The wiring may drop them from `kit/models`.

## Play changes to test

1. The towers' slick shafts have broken outlines (`OUT`), up to 0.4 m off the old plumb ones. La Aguja's foot is up to 1.1 m further east
   (a leaning shard; about 3.8 m clear of El Alero's cap). No hold, band, top or reach moved. Check a climber on line 1 (10.2) doesn't snag on it.
2. The old tunnel is solid behind the ice plug: only its last 3 m (the mouth) stays open.
3. Two small wooden blocks (0.3 m) fill the gaps in the mast where it went through crossarms 1 and 2. Check that the climb up the
   mast (10.3) still clears the strike.
4. The prayer lines (10.1, 10.2) lift in the wind: `ropes=0.35` on W1 to W4. If it spoils a reach, take the number down or out.
5. The pale bands and the holds are drawn a hand's width rougher than their solids.
6. The balloon's cable and the socks move; neither is solid.

## To check in the game after the wiring

- Every sock shows one moving flag, streaming the way it stands, drooping between gusts (note 302).
- The rain: none under El Alero, the bands' leans, no hard edge between two bands. How much it costs (15 rain boxes for the old one).
- The cabin's smoke, the steams, the strike's two wisps, the light on the sitting one, the vane's drops, the water on the headwall
  (drawn at z 1.42, in front of the wall, west of the climb).
- The far lightning's pale light on La Nube's horn (it should read as a flash, not a lamp).
- The two pawl clicks are the first sound-only jets (`kind="none"`) here: they must not print an error.
- The storm's sky behind the crest, with the painted clouds gone.
- The frame time: 23 pieces, about 65,000 triangles for the whole ridge.

## To resume

The look is done. Next is the wiring (the Director): the layout, the 23 stems above (glb only), `--import`, then the lists above.
If a piece is rebuilt with `tormenta_build.py`, look at it again: a refused layout is laid with another seed.
