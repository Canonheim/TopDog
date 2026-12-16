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
