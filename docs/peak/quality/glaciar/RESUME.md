# El Glaciar (a9): the art pass record

Brief: `docs/peak/playtest/AREA_PASS_1209.md`, "12-16: the look first". Rules: `GLACIAR_RULES.md` (this folder).
**Nothing here is wired into the game or tested.** The layout is a draft (`Top Dog Viewer\drafts\a9.json`).

## How it is made

- **Outlines:** `a9_dress.py` `OUT` (one list a mass). `a9.py` makes its solids from them, the kit's models are cut to them.
- **Models:** `Top Dog Kit\source\glaciar_lib.py` (the ice, snow, icicles) and `glaciar_pieces.py` (one function a piece). They write
  `<stem>.sculta`. All at once: `python glaciar_build.py all` (about 15 s; a layout Sculta refuses is laid again with another
  seed). Then `bash land.sh <stem> 60000`. Change a piece in `glaciar_pieces.py`, never in its `.sculta`.
- **Look:** write the draft, then `view.py --area a9 --set all --tag _rN --draft <the stems>`.

## State

- r0 (the old set): boxes in ruled bands. Replaced whole: about 50 new stems, all `glaciar_*`, none of the old names reused, so
  the game keeps the old set until the wiring.
- See "Rounds" below.
