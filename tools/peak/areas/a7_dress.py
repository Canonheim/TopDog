"""
LOS RISCOS DEL VIENTO, DRESSED: the scenery of all of biome 7, the wind cliffs on the mountain's east
face (y 570 to 690), from the twelve area pages (the eleven challenges 7.1 to 7.10 with the tea cave
7.0, and the join "7 to 8", the low cableway station) in docs/peak/playtest/design/data/a7_areas.py
and the biome's sheet a7_biome.py (its `built`, `looks`, `layers` and `kit`, and KIT_MORE). The join
"6 to 7" is the chimney's page 6.9 (a6_dress.py places the crack's back wall, the chalk sill, the
basalt fins and the chalk overhang over the opening): this file starts at the door's face, x -230,
with El Balcon, its back wall and the trail post on the lip beside the door. The join "7 to 8" is
this file's to x -227 on the deck: the deck, what carries it, the house, the sock, the pennants and
the haul cable; biome 8 places the gangway, the cars, the wheel over the dock, the booth, the pug
sign and the wind engine.

Parker, 11-13: THE WALLS RULE WAS INVENTED HERE. The worked example is this biome's own tower top
(7.9 and 7.10), the kit's `ex_riscos_tower_top` ("I like the painted look", "just the painted lines
look lovely", "it does not need these random triangles"), placed here as the real piece. Every
other mass is made the same way: chalk in level beds painted as long wavy lines and bands in three or
four browns on a few big slanted planes; no rain streaks; nothing painted tapers to a point; no dark
slot or recess cut into a face; white where it is held (ledge tops, crack lips, knobs, bands: plain
blocks with square ends standing proud); a few big real breaks; a designed outline (up to 0.8 m off
the course's away from holds and tops); and a few small outcrops, each carrying the cliffs' own flat
painted plants (`riscos_grass_tuft`, `riscos_shrub_flat`: dry grass and a dry shrub with silver
dead-wood stubs, straw and grey-olive, NOTHING GREEN; the shapes of `plants()` in the tower top's
design step). Behind every mass you climb, its body 1.5 to 3 m back: grey-tan, cooler and duller,
its beds as thin darker lines carrying on the wall's, an uneven skyline (the tower top's `body`).
Note 89 and 70: wind is drawn loudly (the course's wind zones draw the wavy lines) and every flag,
sock and rag streams; note 76: what is drawn is what can be touched (the bull wheel drawn 7.6 m
across); note 68: both frogs (the tea cave, the vulture's nest).

Scenery only: decos. Nothing here can be stood on or held. The course (the shelf, the tower and its
floors, the face, the slab, the tree and its stubs and branches, the fin, the bridge's stubs and
ropes, the cornice, its knobs and pegs, the arch's two masses, the rails, the pockets, the burros'
ledges, the horn and the snag, the chimney's bands, the planks, the wheel, the brace, the deck and
the plug) is a7.py's. The model list this file makes is docs/peak/models/a7_models.md.

Depth: the play space is z -1.2 .. 1.2. Everything here stands behind -1.25 or in front of 1.25,
except SKINS (skin=True), each the LOOK of course solids (MODELLING_RUN rule 4), filling them,
z -1.2 .. 1.2 (the tower top's reaches back to -3.6: its body is in the same model). From the back:
the mountain's shoulder, four flat painted cards at z -13, west of its stepped edge only (EAST OF THE
CLIFF NOTHING OF OURS STANDS: the painted valley, the two ranges and the cloud banks are given and
already in the game); the station house -5.6 .. -2.4; El Balcon's back wall -5 .. -4.2 (its floor
carried back from -1.25, a buttress forward to -2.7 where the frozen climber sits); the bodies
-3 .. -1.5 (their floors and shelves carried forward to -1.25 where things stand on them: the
alcove, the windows, the balcony, the burros' ledges, the gully's head); the needles' tops
-3.3 .. -1.3; the tea cave's room -3.4 .. -1.25; the scaffold -2.8 .. -1.25 (its decks carried
back), its backboard -2.8 .. -2.6, the drum -2.3 .. -1.7, the haul cable at -2.0; the flags, the
sock, the sign, the anchors and everything on a ledge's back between -1.25 and -2.4. In front:
three chalk lips with a grass tuft at bottom west corners, each in front of solid rock (1.3 .. 2.2);
the trail post beside the door (the only thing on the cliffs you pass behind, for one step); the two
bridge post stumps (0.3 m tall); the tea cave's cut edge (below the floor); three small outcrops on
the west face's front (over rock); the scaffold's front post (7.10) and the post under the deck
(7 to 8), each in front of air nobody climbs through.

A deco's origin is the middle of its base (x and z) at its foot (y), unless its comment says
otherwise: wall-mounted things (the shelf of tins, the pegs, the saddle, the lantern bracket) the
middle of their foot on the wall; things that turn (the drum) their axle; a strut its iron shoe; a
bough its butt; the wind sock its base (its eye 0.45 east, 1.44 up: it streams west unless
flipped). For the long pieces (walls, bodies, floors carried back): the middle of its x span, the
bottom of its box, the middle of its depth. A deco's size is the size its model is MADE at (the game
rescales a landed model more than a quarter off); where one model is used at several sizes, `scale`
does it and the size is the model's own. `rot` is in degrees, counter-clockwise as the camera sees it
(a positive rot tips a thing's top to the west).

Shared pieces are placed once, in the first section that names them: the tower's body (7.1 to 7.9),
the far nest and its frog (7.2, 7.3), the first flag of La Cornisa (7.4, 7.5), the fin's body (7.3,
7.4), the arch's body (7.6, 7.0, 7.7), the rubble pile (7.6, 7.7), the window's nest and flag and the
porch's sock (7.8, 7.9), the scaffold and its legs (7.7, 7.10), the shoulder (every page).

FOR THE AREA FILE (tools/peak/areas/a7.py; the fix thread's). Line numbers are a7.py's as of
2026-11-14 01:21 (the version with the tail wind to x -172.2 and the wheel at model_scale 1.52).
  1. Call it: `import a7_dress` beside the other imports, and `a7_dress.dress(A)` after the course
     is built, after the pit linings (line 413) and before `if __name__ == "__main__":` (line 416),
     so before A.save().
  2. Lights (a7.py has none: the cliffs are in daylight). Add the tea cave's two (note 68, the only
     warm light on the cliffs): `a7_dress.TEA_LIGHTS[0]` the lantern, "#FFB860", range 4, energy
     0.9, flicker; `TEA_LIGHTS[1]` the brazier, "#FF8A40", range 3, energy 0.8, flicker (their light
     falls out of the door onto the pocket's floor, as page 7.0 asks). The join's gold (page 7 to 8,
     "gold light on the house's west wall"): `a7_dress.STATION_LIGHT`, "#FFD08A", range 12, energy
     0.6, no flicker.
  3. Decos to take out (this file places what the pages keep, out of the play space): the seven
     `streamer_pole` decos at z -0.6 (lines 121, 122, 211, 212 and the loop 328-329: the pages move
     every flag back; the porch's flag becomes the wind sock; the one at (-210.6, 590) stood on
     nothing), the two nests (148, 149), the crown (174), and lines 399-408 (the fence frame, the
     scaffold, the pylon head, the station house, the pennant line, the pug arrow, the lantern, the
     rubble pile, the bone pile: each is placed here, moved back as its page asks). KEEP line 58 (the
     dry shrub on the lip: it is the hold's own look, in the play space by design).
  4. Cards to take out: all seven, lines 392-398 (the tower, the arch, the fin's root, the horn's
     stalk, the two needles, the face at z -2.5): the bodies here replace them. Effects: take out
     the clouds (line 390): the sheet, "Never here: ... any cloud of our own" (the given far layers
     carry the cloud banks). KEEP the gully's dust (line 271).
  5. Skins. Each named solid takes `skin=` its stem; this file places every skin deco.
     - El Balcon, lines 52, 53, 54: "riscos_balcon".
     - The tower, cut() (line 29) and its call (96): cut() wants a skin for each piece it writes,
       by the piece's bottom: below 624 "riscos_tower_low" (solid x -210 .. -204, 578 .. 623.8),
       624 .. 656 "riscos_tower_mid" (626.2 .. 639.4 and 641.6 .. 653.8), above 656
       "ex_riscos_tower_top" (the three pieces from 658). Also: the tooth (97) and the east fin's
       peak (98) "ex_riscos_tower_top"; the floors R1 (100) and R4 (101) "riscos_tower_low"; R5's
       three steps (102-104), R7 and its balcony (105) and the corbel (106) "riscos_tower_mid";
       the porch (108), its corbel (109) and R9 (110) "ex_riscos_tower_top"; the crack's three
       lips (the patches, 119) "riscos_tower_low"; the chimney's five bands (342, 344)
       "ex_riscos_tower_top".
     - The face, A.wall (line 75): wall() wants a `skins` like cave()'s: edges 1 and 3
       "riscos_face_slab", edges 4 to 11 "riscos_west_face". The lintel and slab (76)
       "riscos_face_slab"; the mountain behind the skin (78) "riscos_west_face".
     - The tree's three beams (164-166) "riscos_dead_tree".
     - The fin under the keyhole (182) and R3 (183) "riscos_keyhole_fin"; the two stubs of deck
       (184, 185) "riscos_deck_stub" (placed twice, the east one flipped).
     - The cornice (203) "riscos_cornice"; the nose knob (204) "riscos_flint_nose".
     - The gully's west mass (234), the two pockets' floors and steps (262, 263) and the tea cave's
       new floor and jambs (item 6a) "riscos_gully"; the east mass (235) "riscos_counter_slope";
       R6's roof (238) "riscos_gully_roof".
     - The two needle ledges and their supports (298-299): the first pair "riscos_needle_top_a",
       the second "riscos_needle_top_b".
     - The horn (318) and its top (319) "riscos_horn"; the snag's stub (320), knot (321) and
       bough (323) "riscos_snag".
     - The long brace: its foot length (371) "riscos_brace_foot", its head length (373)
       "riscos_brace_head" (the rotten length is item 8's).
     - The plug at the deck's west end (378) "riscos_chalk_plug".
     - The planks (107, 357, 358, 362, 374-375, 377) keep the plank kind's own look; the pits'
       slick linings (411-413) none.
  6. Course changes on the pages, for the fix thread (not scenery):
     a. 7.0 (note 68, not built): the tea cave. Cut the room as air, x -245.4 .. -240.34,
        y 641.37 .. 643.77 (2.4 m tall), out of the gully's west mass (234), the face's slab
        behind it (edge 7 of FACE), R6's block (edge 8: "the course gives the ledge a block of
        holdable rock 8 m deep ... the room is cut through both") and the mountain behind (78);
        a doorway 2.2 m tall through the upper pocket's back wall (x -240.5 .. -240.34, 641.37 ..
        643.57, its jambs dry white chalk); 5 m of new floor, x -245.4 .. -240.34, top 641.37,
        0.2 thick, "rock" (grip), level with the pocket's floor. Only the floor and the doorway are
        new to touch. The frog croaks when you are within a screen of the door (note 60). This
        file places the room's back, its roof's look, the furniture and the cut edge in front.
     b. 7.4 (note 66): what you hold on each hanging half becomes the whole half, 0.3 m wide as
        the camera sees it, where today it is one rope; that brings the two halves 0.3 m nearer
        each other. The board on each end stays the same 1.2 m board. The swing is judged again
        once ropes swing properly (note 20).
     c. 7.7 (note 76): the kit's burro is 1.8 m long and its solid 1.3 m: make them agree, either
        way. If the head and neck become solid that is 0.5 m more burro on its west side. The
        burros face WEST (mover model_flip=True: the kit's faces +x).
     d. 7.10 (note 76): when the re-made `bull_wheel` (7.6 m across) lands, drop model_scale=1.52
        from the wheel (line 361).
     e. 7.1: the frozen climber sitting (page 7.1, "The one who stopped to look"): the climber's
        own model in the "sit" pose, his back against the back wall's buttress, knees up, facing
        the valley and the town: pelvis about (-223.3, 578.3), z -2.1, facing +x (nothing bespoke
        is modelled for him until the new climber model lands: MODELLING_RUN). A.statue() is solid
        at the play plane; he stands 1.6 m behind the walk, so he wants a scenery statue (a z, not
        solid). Until then leave him out; nothing here stands in for him.
     f. 7.2: the frog in the far nest croaks when you land on the nest ledge (note 60).
  7. Found while dressing, not on a page:
     a. `ex_riscos_tower_top` was made from y 656, but the upper window R7 (line 91: 653.8 .. 658)
        is open to 658: its fin and east wall stand 2 m down into the window's air (x -210.7 ..
        -208.2 and -206 .. -203.3). As the game piece its walls start at the window's roof (658);
        its body behind may stay down to 656. That is its one cut (a7_models.md, section 1).
     b. st.json (the shared structure) places ten white clouds over the cliffs (cloud_a .. cloud_e,
        y 563 to 691, z -29 to -72, e.g. cloud_d at (-223.2, 652.5, -29.2), right behind the
        burros): clouds of our own, which the sheet says never. Whoever owns st.json takes them out,
        or rules that they are the given far view's.
     c. a6.py's back card (line 282, z -6, x -297 .. -228, up to 592) reaches out past the door, so
        from El Balcon it stands in front of the shoulder and the sky west of x -228 (a6_dress.py
        may take it out: check). El Balcon's back wall here starts at the face (x -230) so a6's
        sky cards behind the door (z -5) stay seen.
     d. The kit's `rock_fence_frame` (placed as page 7.6 asks) has nine posts, wire mesh and two
        rails of its own; the page draws four leaning posts and torn rope netting. If its rails read
        as holds beside the course's three, it is re-made (a7_models.md, section 4).
     e. The kit's `scaffold_frame` has crossed iron in most bays and five legs; page 7.10 wants four
        posts and NO brace behind the wheel or the long brace: it is replaced by `riscos_scaffold`.
     f. The pylon head stands on the west fin's body (page 7.10) at z -2.2 .. -1.3: its east end
        meets the tower top's body (about z -2.0 to -2.4 there); the makers fit the two.
     g. The scaffold's four legs (STRUTS) answer the ask on page 7.7 ("May its four legs come down
        behind this challenge ...? Yes, or keep the sky here clear"): if Parker says keep the sky
        clear, take the four `riscos_scaffold_strut` decos out and hang the scaffold off the face.
  8. Movers', ropes' and holds' looks (the area file's; models in a7_models.md section 4, or a kit
     model to be re-made):
     - holds: the cornice's first knob (205) and six roof knobs (207), the two lips' noses (264)
       and the nine tread knobs (266) wear `forja_flint_knob` (the chimney's knob, a6's: a flint in
       its white rind, two fists, 0.4 out); the six pegs (209) wear the kit's `iron_peg` (rust
       orange, a square hammered head; its plate on the cornice's front face, a ring of white chalk
       dust round it); the eight stubs on the scar (168) wear `riscos_tree_stub` (a broken branch's
       root, bleached white, a ring of pale splintered wood at its end); the crack's lips and the
       bands are the skins' (item 5).
     - the two breaking branches (169 rotten, 170 brittle): `riscos_branch_break_a` (2.9 m) and
       `riscos_branch_break_b` (2.3 m): real branches of the tree, bleached, tapering, with twigs,
       split along the grain at the join with a strip of bark hanging (note 65); they go in
       splinters and grow back from the join after 8 s.
     - the long brace's rotten length (372): `riscos_brace_rotten` (2.6 m: the red paint gone, grey
       wood split along the grain, a corner missing).
     - the two hanging halves (ropes 187, 188): `riscos_bridge_half` (5.3 m, two side ropes 0.3 m
       apart edge-on with a ladder of honey boards, three gone) as each rope's look, and
       `riscos_bridge_board` (1.2 m, hanging by one end) as each bob's model.
     - the vultures (lines 139-145, 317, model "vulture"): the kit's is perched; re-made flying,
       legs hanging straight down, pale and bare, exactly the held box (0.28 x 0.5 under its
       origin), body and wings dark (page 7.2, note 76).
     - the burros (296, model "burro"): item 6c.
     - the bull wheel (361): `bull_wheel` re-made at 7.6 m across (item 6d): red rim, six cream
       spokes, the pug on the hub, origin the hub.
     - things that would move: the drum turns with the wheel:
       `A.follow("riscos_wheel_drum", (-220.2, 675.0), "bullwheel", "spin")` after the dress call.
       The haul cable (it should run), the warning sign (it should swing and creak in the
       crosswind, its ring at 1.2 m out: note 67), the flags and the two socks (the streamer and the
       sock should fill and stream with each gust, and hang between; the station's sock stays full,
       east) and the frayed rope ends stand still until the engine has a follow for them.
  9. Effects (the pages'; a7.py's winds, lines 120, 210, 327, draw the lines): white dust out of
     the door behind you, the back wall's tufts leaning west in the gust (7.1); a vulture's shadow
     across the slab before the bird crosses the ledge, a feather turning in the still air (7.2);
     a branch's creak and dip and a puff of grey dust as it goes (7.3); the frayed ends swaying,
     never streaming (7.4); chalk dust and one dead leaf out and down with each crosswind (7.5); the
     pile shaking and a puff before each wave (7.6); steam from the pot, the brazier's thread of
     smoke up the crack and out on the top tread between two knobs (7.0, 7.7); a burro flicking an
     ear and stamping within 3 m, the kick's puff of dust and straw (7.7); feathers and chalk dust
     carried west in the tail gust (7.8); a thin run of water and a drip from each band (7.9); the
     scaffold's creaks (7.10); the sock and the pennants pointing east without a break, no wavy
     lines (7 to 8).
"""
import math

# ================================================================== THE REMAKE'S BODIES (12-09, note 269)
# The big silhouettes. The course's outlines are pinned by the climb; the masses BEHIND the play space are not, so this
# is where the sea stacks lean and taper, the arch springs, the horn curves and the buttresses step. Each is the
# designed outline (x, y) of a body 1.25 to ~3.5 m behind the play plane; a7.py breaks each with the same fracture pass
# as the rock (a7.BODIES_RAGGED) and the design sheet draws them. Each body is part of its mass's model (the model's
# near skin and its body in one piece, as the old tower top was): `stem` names it. Tones are the house's: grey-tan,
# cooler and duller than the near rock, its planes by facing.
BODY_CTRL = [
    dict(name="the shelf's back wall: two leaning slabs, the eastern one's lip overhung", stem="riscos_shelf", z=(-1.25, -5.0),
         tone="#B9AC90", seed=901,
         pts=[(-235.0, 577.9), (-211.6, 577.9), (-212.2, 581.0), (-213.4, 583.0), (-216.6, 583.9), (-219.8, 584.6),
              (-220.6, 584.2), (-220.0, 583.0), (-221.0, 582.6), (-221.6, 586.8), (-223.8, 590.2), (-225.2, 590.6),
              (-227.4, 593.6), (-229.2, 595.8), (-231.6, 596.2), (-233.0, 594.8), (-233.9, 590.0), (-234.6, 585.0),
              (-235.4, 579.4)]),
    dict(name="the colony's cliff: one big shoulder behind the slab, its top overhung, crossing the slab's line", stem="riscos_face_low",
         z=(-1.25, -3.2), tone="#B9AC90", seed=902,
         pts=[(-246.0, 584.6), (-242.0, 585.4), (-239.4, 584.2), (-237.6, 585.8), (-236.0, 585.0), (-234.4, 586.6),
              (-232.0, 587.2), (-229.0, 586.8), (-228.6, 590.2), (-229.0, 594.0), (-229.6, 597.6), (-230.8, 600.2),
              (-229.8, 601.0), (-231.4, 601.8), (-234.0, 602.6), (-236.4, 605.4), (-236.6, 611.0), (-246.0, 611.0)]),
    dict(name="the face's body", stem="riscos_face_high", z=(-1.25, -3.4), tone="#B4A88E", seed=903,
         pts=[(-292.0, 566.0), (-262.0, 566.0), (-262.0, 611.0), (-236.8, 611.0), (-234.6, 613.6), (-232.4, 618.2),
              (-233.2, 621.8), (-235.4, 625.0), (-237.0, 626.0), (-239.4, 636.6), (-241.4, 641.8), (-242.6, 647.0),
              (-244.6, 648.6), (-245.4, 650.8), (-247.9, 652.4), (-247.2, 655.0), (-248.2, 658.6), (-246.4, 663.8),
              (-248.8, 665.2), (-245.8, 671.4), (-248.7, 673.0), (-249.6, 676.2), (-246.6, 679.8), (-248.4, 681.4),
              (-249.6, 684.2), (-250.1, 687.6), (-251.3, 690.4), (-256.0, 692.2), (-262.0, 691.4), (-268.5, 693.8),
              (-276.0, 692.6), (-284.0, 694.6), (-292.0, 693.4)]),
    dict(name="the stack's body: a sea stack rising out of the throat in blocks: on the west a notch, a bulge at 609, "
              "a head standing out at 621-624 overhung, a set-back over it; on the east the low block bulging, then the "
              "scar of a fallen block behind La Cornisa (cut back to x -201 from 611 to 646: a tilted broken floor, an "
              "overhung roof leaning east), so the brim cuts against the throat; a crown of a tilted block and a slab "
              "snapped east", z=(-1.25, -3.6),
         tone="#B9AC90", seed=904, stems=["riscos_stack_low", "riscos_stack_mid", "riscos_stack_top"],
         seams=[[(-220.0, 629.0), (-212.0, 626.8), (-206.4, 625.6), (-206.0, 624.9), (-199.0, 623.4), (-195.0, 622.4),
                 (-194.6, 621.6), (-188.0, 620.6)],
                [(-220.0, 642.8), (-213.0, 644.6), (-208.4, 645.6), (-208.0, 646.3), (-204.2, 647.0), (-203.8, 647.8), (-200.0, 648.2), (-196.6, 649.0),
                 (-196.2, 649.7), (-188.0, 650.8)]],
         pts=[(-211.0, 540.0), (-210.2, 552.0), (-211.6, 562.0), (-213.4, 569.0), (-217.6, 574.5), (-218.2, 578.0),
              (-217.4, 584.0), (-216.0, 588.4), (-216.8, 593.0), (-215.2, 598.0), (-213.8, 600.0), (-215.6, 602.4),
              (-216.4, 606.0), (-217.0, 609.0), (-216.0, 612.4), (-215.8, 616.0), (-216.8, 619.2), (-217.6, 621.4),
              (-217.4, 624.2), (-215.6, 624.8), (-212.6, 625.4), (-212.2, 630.0), (-213.4, 633.6), (-212.0, 637.0),
              (-212.4, 640.4), (-213.8, 642.4), (-216.4, 646.2), (-217.0, 650.6), (-217.4, 654.0), (-213.4, 654.0),
              (-212.6, 656.4), (-211.0, 657.0), (-210.4, 662.0), (-211.0, 664.8), (-210.0, 667.4), (-209.2, 671.6),
              (-210.4, 674.0), (-209.8, 677.6), (-207.2, 678.8), (-206.6, 677.6), (-206.0, 679.8), (-203.2, 682.6),
              (-202.4, 681.2), (-201.6, 683.6), (-195.8, 680.8), (-196.4, 679.8), (-198.2, 680.0), (-197.8, 678.2),
              (-196.4, 676.0), (-197.2, 671.2), (-198.4, 670.6), (-198.2, 665.0), (-199.6, 657.6), (-196.0, 655.0),
              (-195.6, 651.0), (-195.0, 648.8), (-196.6, 647.4), (-199.2, 646.6), (-201.2, 645.8), (-200.6, 640.0),
              (-201.4, 634.2), (-200.8, 628.0), (-201.6, 622.0), (-199.4, 621.4), (-198.8, 618.8), (-200.6, 617.4),
              (-201.0, 616.0), (-200.4, 613.2), (-198.2, 612.0), (-196.0, 611.2), (-193.6, 610.4), (-192.6, 609.0),
              (-191.2, 603.0), (-190.8, 597.6), (-191.8, 592.4), (-193.6, 589.0), (-193.2, 584.0), (-195.0, 580.4),
              (-194.6, 575.0), (-196.4, 571.0), (-196.0, 562.0), (-197.6, 552.0), (-198.4, 540.0)]),  # the low block's foot in the throat
    dict(name="the arch's body (west): the gully's far wall as two unequal blocks and a leaning flake, El Ojo's wall broken",
         stem="riscos_arch_west", z=(-1.34, -3.1), tone="#B4A88E", seed=907,
         pts=[(-244.0, 627.0), (-238.5, 625.6), (-235.6, 625.2), (-233.2, 627.2), (-230.6, 627.0), (-228.6, 628.6),
              (-227.6, 629.6), (-227.9, 631.0), (-227.3, 632.4), (-227.7, 633.8), (-229.2, 634.5), (-231.6, 635.2),
              (-233.6, 636.4), (-234.2, 638.6), (-235.8, 641.4), (-237.4, 644.6), (-238.2, 647.8), (-236.8, 649.6),
              (-237.6, 650.0), (-239.4, 648.8), (-240.8, 649.4), (-242.4, 650.2), (-244.0, 651.6)]),
    dict(name="the arch's body (east): one big block leaning out of the counter-slope's back (to 643) and a slumped flake",
         stem="riscos_arch_east", z=(-1.34, -3.1), tone="#B4A88E", seed=908,
         pts=[(-224.4, 629.8), (-224.0, 631.0), (-224.6, 632.4), (-224.2, 633.6), (-222.6, 633.4), (-220.4, 634.6),
              (-219.6, 637.2), (-218.4, 641.0), (-216.2, 643.4), (-214.6, 642.6), (-213.4, 640.0), (-212.6, 641.2),
              (-211.4, 641.0), (-211.4, 632.2), (-212.0, 631.6), (-214.2, 630.6), (-216.8, 631.4), (-219.0, 630.6),
              (-220.2, 628.4), (-223.2, 628.0)]),
    dict(name="the keyhole fin's body: the blade carried up as the keyhole's two jambs into the vault (no point hangs in air); "
              "the keyhole painted as a dark doorway into rock", stem="riscos_keyfin", z=(-1.5, -3.0), tone="#B9AC90", seed=909,
         pts=[(-222.6, 615.9), (-221.6, 615.9), (-221.0, 616.0), (-220.4, 618.2), (-219.4, 619.6), (-220.2, 621.2),
              (-219.6, 623.4), (-219.2, 624.6), (-219.0, 626.4), (-219.5, 628.2), (-219.2, 629.8), (-221.2, 629.4),
              (-223.4, 629.9), (-224.3, 628.6), (-224.0, 626.8), (-224.6, 624.8), (-224.0, 622.8), (-223.9, 620.4),
              (-223.4, 617.8), (-223.5, 615.9), (-223.0, 615.9)]),
    dict(name="the brim's body: a root boss up to 642 notched at -198, a fallen flake leaning on the back, a pendant under", stem="riscos_brim",
         z=(-1.25, -3.0), tone="#B9AC90", seed=910,
         pts=[(-202.6, 626.8), (-200.6, 627.1), (-199.9, 627.2), (-199.6, 625.2), (-199.0, 625.4), (-198.7, 627.4),
              (-195.6, 627.9), (-194.0, 628.4), (-193.9, 630.4), (-194.8, 631.6), (-195.6, 633.8), (-196.2, 634.2),
              (-196.8, 633.4), (-198.0, 635.0), (-198.2, 636.8), (-199.0, 636.4), (-200.0, 638.6), (-201.0, 642.0),
              (-202.0, 641.6), (-202.6, 640.0)]),
    dict(name="needle a: a hoodoo, its cap wider than a 1.8 m neck, the neck flaring into the gully's wall", stem="riscos_needles",
         z=(-1.3, -3.3), tone="#B9AC90", seed=911,
         pts=[(-237.0, 649.9), (-231.6, 649.9), (-231.3, 649.1), (-232.0, 648.4), (-233.1, 647.9), (-233.2, 646.2),
              (-232.8, 644.6), (-232.0, 642.6), (-231.4, 640.4), (-230.8, 638.6), (-237.4, 638.6), (-236.8, 640.8),
              (-236.0, 642.8), (-235.2, 644.6), (-235.0, 646.2), (-235.3, 647.8), (-236.4, 648.4), (-237.3, 649.0)]),
    dict(name="needle b: a blade leaning west from its foot on the counter-slope's wall, tapering from 2.5 m to 1.2 under "
              "its cap and kinked once, its cap a tilted slab whose snapped east corner stands 1.3 m over the flat", stem="riscos_needles", z=(-1.3, -3.3), tone="#B9AC90", seed=912,
         pts=[(-227.0, 651.9), (-223.0, 652.3), (-221.4, 653.5), (-221.0, 652.6), (-221.6, 651.6), (-222.6, 650.8),
              (-222.9, 649.6), (-222.4, 646.0), (-221.4, 643.6), (-221.3, 640.2), (-219.8, 636.6), (-219.4, 633.4),
              (-221.9, 633.4), (-222.4, 636.4), (-222.9, 639.6), (-222.6, 641.4), (-223.6, 642.8), (-224.0, 646.6), (-224.1, 649.6),
              (-225.4, 650.6), (-227.2, 651.0)]),
    dict(name="El Cuerno's stalk: a horn tapering all the way from its heavy foot (12.6 m) to its 5 m top, in drums stepping "
              "west at tilted joints (the curve: its foot 9 m east of its top), each drum set back or overhung 1.4 to 2.2 m "
              "from the next, by turns west and east, a flake 2 m by 7 m standing off its east, its top hooked east", stem="riscos_spire",
         z=(-1.5, -3.0), tone="#B4A88E", seed=913,
         pts=[(-181.3, 545.0), (-180.8, 548.1), (-181.8, 552.0), (-180.85, 556.1), (-181.4, 559.0), (-183.2, 561.0),
              (-182.35, 565.1), (-183.0, 568.0), (-182.45, 571.4), (-183.4, 575.6), (-184.8, 577.8), (-183.9, 581.5),
              (-183.9, 586.0), (-185.6, 589.4), (-184.8, 592.8), (-186.0, 595.0), (-187.4, 599.4), (-187.0, 605.0),
              (-185.6, 610.8), (-184.2, 612.2), (-183.8, 616.0), (-184.4, 621.0), (-184.0, 626.6), (-186.2, 628.4),
              (-186.5, 633.4), (-185.1, 638.4), (-185.4, 640.8), (-186.9, 641.4), (-187.0, 645.0), (-186.6, 646.6),
              (-186.1, 650.0), (-185.8, 652.6), (-185.6, 653.9), (-181.4, 653.9), (-178.8, 653.4), (-179.2, 652.4), (-180.2, 651.6),
              (-180.5, 649.4), (-179.8, 647.4), (-180.4, 645.2), (-180.6, 643.4), (-178.4, 642.6), (-179.2, 641.2), (-177.6, 639.6),
              (-177.7, 634.2), (-179.4, 629.6), (-177.0, 627.8), (-176.6, 626.4), (-177.4, 621.0), (-176.8, 616.4),
              (-176.0, 614.6), (-174.2, 614.0), (-173.6, 611.0), (-174.0, 607.4), (-175.6, 608.0), (-176.0, 604.0),
              (-175.4, 599.6), (-176.8, 595.6), (-175.4, 593.6), (-174.45, 589.4), (-175.0, 586.0), (-173.95, 582.7),
              (-174.4, 578.2), (-172.8, 576.0), (-171.75, 572.6), (-172.2, 568.0), (-171.6, 561.4), (-169.8, 559.0),
              (-168.75, 555.1), (-169.2, 552.0), (-168.2, 549.1), (-168.7, 545.0)]),
]
# Shapes a skin carries beyond its collision (drawn dashed on the design sheet; the maker builds them in the skin's back half,
# z under -0.4, so the climber's hand passes in front of them): La Cornisa's two hanging lumps and its back's crown bulge.
SKIN_HINTS = [
    ("riscos_brim", "a hanging lump", [(-201.35, 626.25), (-200.95, 625.55), (-200.55, 625.45), (-200.15, 626.0)]),
    ("riscos_brim", "a hanging lump", [(-198.15, 626.75), (-197.75, 625.9), (-197.2, 626.0), (-196.95, 626.85)]),
    ("riscos_brim", "the back's crown bulge", [(-197.6, 632.75), (-197.9, 633.6), (-198.5, 633.85), (-198.9, 633.4)]),
]
BODIES = []  # the broken outlines, filled in by a7.py (for the sheet and the makers)
# The big cracks and tilted bed-breaks the masses are painted and stepped along (each mass's 2 to 4 planes meet on them).
CRACKS = [  # (and where each mass's big planes meet: the plane map)
    ("El Cuerno's drum joints", [(-186.0, 595.0), (-181.4, 594.4), (-176.8, 595.6)]),
    ("", [(-185.6, 610.8), (-181.2, 611.6), (-176.0, 613.6)]),
    ("", [(-184.0, 626.6), (-180.6, 627.6), (-177.0, 627.8)]),
    ("", [(-185.4, 640.8), (-182.8, 641.8), (-180.6, 643.4)]),
    ("the low face's diagonal", [(-256.0, 588.0), (-252.5, 596.0), (-249.4, 603.0), (-246.8, 612.0), (-244.6, 620.5), (-243.2, 626.0)]),
    ("the low face: planes", [(-262.0, 600.5), (-257.0, 602.6), (-252.0, 603.4)]),
    ("", [(-262.0, 624.0), (-255.0, 620.4), (-246.0, 618.4), (-239.4, 622.0)]),
    ("", [(-262.0, 638.0), (-254.0, 640.6), (-247.0, 643.2)]),
    ("the high face's diagonal", [(-259.5, 652.0), (-256.0, 660.0), (-253.6, 669.5), (-251.2, 676.1)]),
    ("the high face: planes", [(-262.0, 664.0), (-257.0, 666.2), (-249.8, 666.4)]),
    ("", [(-262.0, 679.0), (-256.4, 677.0), (-250.6, 676.4)]),
    ("", [(-247.4, 663.4), (-249.6, 660.2), (-251.4, 657.0)]),
    ("the stack's joints", [(-207.6, 594.8), (-207.0, 598.6)]),
    ("", [(-208.4, 600.2), (-207.6, 604.4)]),
    ("", [(-206.8, 607.0), (-207.6, 611.0), (-207.1, 613.2)]),
    ("", [(-208.6, 615.0), (-207.9, 619.5)]),
    ("the stack's tilted bed-breaks", [(-210.9, 602.0), (-208.6, 603.6), (-206.4, 604.6)]),
    ("", [(-211.4, 610.0), (-209.0, 611.6), (-207.2, 612.6)]),
    ("", [(-210.1, 645.6), (-207.4, 646.0), (-205.1, 647.9)]),
    ("", [(-210.6, 662.6), (-208.4, 661.0)]),
    ("the vault's crack", [(-235.6, 625.6), (-236.6, 630.2), (-237.8, 634.0)]),
    ("the brim's crack", [(-199.6, 627.0), (-200.2, 630.6), (-201.4, 634.4)]),
    ("the shelf's front", [(-226.0, 577.2), (-224.6, 574.8), (-224.6, 571.5)]),
    ("the shelf: planes", [(-232.0, 574.4), (-222.0, 575.6), (-212.0, 574.8)]),
]

# ------------------------------------------------------------------ the lines things stand on
BALCON = 578.0          # El Balcon's top (7.1)
R1 = 590.0              # the alcove at the crack's top (7.1, 7.2)
R2 = 600.0              # the nest ledge (7.2, 7.3)
R4 = 624.0              # the keyhole's floor, the window's floor (7.4, 7.5)
R6 = 647.6              # the gully's head, the first burro's ledge (7.6, 7.7)
R7 = 654.0              # the upper window, its balcony, the horn's top (7.7, 7.8)
PORCH = 664.0           # the porch (7.8, 7.9)
CATWALK = 663.0         # the old catwalk (7.10)
DECK = 688.0            # the low station's deck (7 to 8)
CAVE = 641.37           # the tea cave's floor (7.0)

# The faces of the bodies: everything that hangs or stands against a body is set from these.
BODY_FACE = -1.5        # every body's face (the tower, the colony, the arch, the cornice, the horn)
BALCON_WALL = -4.2      # El Balcon's back wall (3 m behind the walk)
CAVE_BACK = -3.36       # the tea cave's back wall (the remade room's dug back, riscos_arch_west: z -3.355)
HOUSE_FRONT = -2.44     # the station house's front wall

ROCK = "rock"           # stand-in tones: white chalk you hold
SLICK = "slick"         # dark brown, polished
BODY = "#B9AC90"        # grey-tan rock a step behind
SHOULDER = "#8E9AA6"    # the shoulder: hazed mid blue-grey
WOOD = "wood"
IRON = "iron"
ACCENT = "accent"
STRAW = "#C8B27A"

# Lights for a7.py (FOR THE AREA FILE item 2): x, y.
TEA_LIGHTS = [(-242.9, 643.45), (-241.55, 641.8)]
STATION_LIGHT = (-247.0, 692.0)

# The mountain's shoulder: its east edge at height y (a7_areas.py _SHOULDER_EDGE); the card is cut
# in steps of 4 m about it (+0.5 / -0.4 by turns).
_SHOULDER_EDGE = [(570.0, -222.0), (585.0, -223.0), (600.0, -226.5), (615.0, -229.0), (630.0, -231.5),
                  (645.0, -235.0), (660.0, -238.5), (675.0, -241.0), (690.0, -243.5), (700.0, -245.5)]
SHOULDER_WEST = -280.0  # far enough west that its end never shows past the near rock
SHOULDER_SECTIONS = [(566.0, 600.0), (600.0, 634.0), (634.0, 668.0), (668.0, 702.0)]

# The tree (a7.py TR, TD): a point s m up the trunk, off m to its upper side.
_TR, _TD = (-243.0, 599.8), (0.6, 0.8)
# 7.5: the cornice's pegs (a7.py PEGS).
_PEGS = [(x, 629.7 + 0.839 * (-195.0 - x)) for x in (-196.3, -197.6, -198.9, -200.2, -201.5, -202.8)]
# 7.7 / 7.10: the scaffold's four legs: (post x at the catwalk, foot x, foot y).
# The haul rope's road (Top Dog Kit source/riscos_haul_cable_path.py prints it): the tags ride it
HAUL = [(-233.264, 688.223), (-233.345, 688.296), (-233.407, 688.385), (-233.446, 688.487), (-233.46, 688.595), (-233.448, 688.703),
        (-233.411, 688.806), (-233.352, 688.897), (-233.272, 688.971), (-233.177, 689.024), (-233.072, 689.054), (-232.964, 689.059),
        (-232.857, 689.037), (-232.758, 688.991), (-211.277, 675.717), (-211.181, 675.641), (-211.105, 675.544), (-211.054, 675.433),
        (-211.029, 675.313), (-211.033, 675.191), (-211.066, 675.073), (-211.125, 674.966), (-211.207, 674.875), (-211.307, 674.806),
        (-211.422, 674.762), (-219.597, 672.656), (-220.165, 672.58), (-220.736, 672.64), (-221.277, 672.833), (-221.757, 673.147),
        (-222.15, 673.566), (-222.432, 674.066), (-222.59, 674.618), (-222.612, 675.191), (-222.5, 675.754), (-222.257, 676.274),
        (-221.899, 676.723), (-221.446, 677.075), (-220.922, 677.31), (-220.358, 677.415), (-219.785, 677.384), (-219.235, 677.219),
        (-218.739, 676.929), (-215.994, 674.851), (-215.892, 674.791), (-215.779, 674.755), (-215.66, 674.745), (-215.542, 674.763),
        (-215.432, 674.806), (-215.334, 674.873), (-215.253, 674.961), (-215.194, 675.064), (-215.161, 675.178), (-215.153, 675.297),
        (-215.173, 675.414), (-215.218, 675.524), (-215.287, 675.621), (-215.376, 675.7)]
STRUTS = [(-237.0, -236.5, 649.2), (-229.2, -226.5, 649.5), (-220.7, -222.2, 650.0), (-213.0, -211.3, 654.0)]


def _sx(y):
    e = _SHOULDER_EDGE
    for (ya, xa), (yb, xb) in zip(e, e[1:]):
        if ya <= y <= yb:
            return xa + (xb - xa) * (y - ya) / (yb - ya)
    return e[0][1] if y < e[0][0] else e[-1][1]


def _tp(s, off=0.0):
    return (_TR[0] + _TD[0] * s - _TD[1] * off, _TR[1] + _TD[1] * s + _TD[0] * off)


def _roof_y(x):
    """The underside of La Cornisa at x (a7.py roof_y)."""
    return 626.2 + 0.1628 * (x + 204.0)


# THE REMAKE'S INTERIM (12-09, until step 4 places the dress new to the sheet): the old pass's rock skins, bodies, outcrops
# and lips were fitted to the 11-13 outlines, so they are not placed (the remake's solids are drawn by the game until their
# own models land); the tea cave's furniture and lights follow the cave to pocket 2 (TEA_DX, TEA_DY, set by a7.py).
OLD_ROCK = {"riscos_balcon", "riscos_tower_low", "riscos_balcon_back", "riscos_tower_body_low", "riscos_tower_body_high",
            "riscos_ledge_block", "riscos_grass_tuft", "riscos_shrub_flat", "riscos_chalk_lip_balcon", "riscos_chalk_lip_nidos",
            "riscos_chalk_lip_gully", "riscos_face_slab", "riscos_colony_cliff", "riscos_fin_body", "riscos_keyhole_fin",
            "riscos_cornice", "riscos_tower_mid", "riscos_flint_nose", "riscos_cornice_body", "riscos_flint_grey",
            "riscos_gully", "riscos_counter_slope", "riscos_west_face", "riscos_gully_roof", "riscos_face_body",
            "riscos_arch_body", "riscos_tea_cave", "riscos_tea_cut_edge", "riscos_needle_top_a", "riscos_needle_top_b",
            "riscos_needle_body_a", "riscos_needle_body_b", "riscos_horn", "riscos_horn_stalk", "ex_riscos_tower_top",
            "riscos_chalk_plug", "iron_peg_stub"}
# Props parked until step 4 places them on the new rock (the sweeps found each floating or clashing in depth with the
# remade outlines: they stood on the old bodies' floors and faces); the tea cave's furniture with them (its room's back is a
# model still to be made).
PARKED = [('plank', -198.9, 633.47), ('plank', -201.5, 635.65),
          ('riscos_hoist_fallen', -215.6, 578.0), ('bone_pile', -239.3, 600.0),
          ('bone_pile', -208.6, 590.0),
          ('bone_pile', -206.2, 654.0),
          ('dead_tree', -241.0, 649.7),
          ('plank', -234.4, 635.4),
          ('plank', -223.3, 616.4),
          ('plank', -216.6, 578.0),
          ('plank', -216.56, 578.12),
          ('plank', -216.52, 578.24),
          ('plank', -216.48, 578.36),
          ('plank', -210.95, 617.4),
          ('plank', -208.0, 624.0),
          ('riscos_bearer_strut', -204.0, 652.53),
          ('riscos_cable_coil', -225.2, 652.2),
         
          ('riscos_hitch_peg', -246.6, 647.6),
          ('riscos_hitch_peg', -232.9, 650.0),
          ('riscos_hitch_peg', -222.9, 652.2),
          ('riscos_hoist_standing', -215.3, 654.0),
          ('riscos_pack_saddle', -206.2, 624.9),
          ('riscos_paint_tins', -248.8, 647.6),
          ('riscos_post_bundle', -234.8, 650.0),
          ('sign_pug_arrow_east', -226.5, 578.0),
          ('sign_warn_bang', -202.6, 622.9),
          ('streamer_pole', -221.0, 578.0),
          ('streamer_pole', -209.5, 590.0),
          ('streamer_pole', -204.6, 624.0),
          ('streamer_pole', -195.6, 630.5),
          ('vulture_nest', -234.65, 596.9),
          ('vulture_nest', -231.55, 593.0),
          ('vulture_nest', -207.3, 590.0),
          ('vulture_nest', -205.0, 654.0)]
REMAKE_SKINS = [
    ("riscos_shelf", -219.53, 569.4, (32.44, 26.88, 6.2)),
    ("riscos_face_low", -247.18, 568.2, (37.29, 79.7, 4.4)),
    ("riscos_face_high", -262.32, 565.73, (59.89, 105.2, 4.6)),  # (12-09 r6: its foot raised out of a6's back rock's view)
    ("riscos_stack_low", -204.52, 539.75, (28.86, 87.18, 4.8)),
    ("riscos_stack_mid", -205.64, 623.89, (21.31, 30.21, 4.8)),
    ("riscos_stack_top", -206.36, 644.08, (22.12, 39.5, 4.8)),
    ("riscos_keyfin", -222.1, 615.55, (6.53, 14.34, 4.48)),
    ("riscos_brim", -198.87, 625.22, (11.37, 16.72, 4.24)),
    ("riscos_arch_west", -236.08, 625.17, (18.6, 26.5, 5.12)),
    ("riscos_arch_east", -217.27, 627.55, (15.1, 16.198, 4.52)),
    ("riscos_needles", -228.46, 633.14, (18.68, 19.61, 4.57)),
    ("riscos_spire", -177.8, 544.73, (19.26, 109.28, 6.2)),
]
# STEP 4 (12-09): each parked prop placed again on the landed rock, its seat found by tests/peak_a7_seat.py (the rock's
# top under its x and z): (model, old x, old y) -> (x, y, z). R6's floor is not carried back behind the play plane, so its
# loads stand on its top at z -0.85; the window's back and the brim's crown took the spare boards, the saddle and two treads
# (they stay parked); the fence frame waits for its refit to the remade counter-slope.
RESEAT = {
    ("riscos_hoist_fallen", -215.6, 578.0): (-215.6, 578.914, -3.0),
    ("bone_pile", -239.3, 600.0): (-239.3, 599.895, -2.4),
    ("bone_pile", -208.6, 590.0): (-208.6, 589.869, -2.15),
    ("bone_pile", -206.2, 654.0): (-206.2, 653.583, -2.15),
    ("dead_tree", -241.0, 649.7): (-241.0, 649.459, -2.4),
    ("plank", -234.4, 635.4): (-234.4, 635.25, -1.7),
    ("plank", -223.3, 616.4): (-223.3, 618.359, -1.55),
    ("plank", -216.6, 578.0): (-216.6, 577.968, -2.1),
    ("plank", -216.56, 578.12): (-216.56, 578.088, -2.1),
    ("plank", -216.52, 578.24): (-216.52, 578.208, -2.1),
    ("plank", -216.48, 578.36): (-216.48, 578.328, -2.1),
    ("plank", -210.95, 617.4): (-210.95, 613.001, -1.55),
    ("riscos_bearer_strut", -204.0, 652.53): (-204.1, 652.535, 0.0),
    ("riscos_cable_coil", -225.2, 652.2): (-224.2, 651.93, -2.2),
    ("riscos_hitch_peg", -246.6, 647.6): (-246.6, 647.583, -0.85),
    ("riscos_hitch_peg", -232.9, 650.0): (-232.9, 649.86, -1.7),
    ("riscos_hitch_peg", -222.9, 652.2): (-222.9, 652.322, -1.7),
    ("riscos_hoist_standing", -215.3, 654.0): (-215.3, 653.827, -2.4),
    ("riscos_paint_tins", -248.8, 647.6): (-248.8, 647.609, -0.85),
    ("riscos_post_bundle", -234.8, 650.0): (-234.8, 649.86, -2.2),
    ("sign_pug_arrow_east", -226.5, 578.0): (-226.5, 577.989, -1.4),
    ("sign_warn_bang", -202.6, 622.9): (-204.25, 622.9, -1.0),
    ("streamer_pole", -221.0, 578.0): (-221.0, 578.175, -1.45),
    ("streamer_pole", -209.5, 590.0): (-209.5, 589.854, -1.45),
    ("streamer_pole", -204.6, 624.0): (-203.7, 623.709, -1.45),  # (note 270: into the crosswind's box, x -204, so it flies)
    ("streamer_pole", -195.6, 630.5): (-195.6, 631.664, -1.45),
    ("streamer_pole", -203.4, 654.0): (-205.2, 653.5, -0.9),
    ("vulture_nest", -234.65, 596.9): (-234.65, 603.225, -1.7),
    ("vulture_nest", -231.55, 593.0): (-231.55, 601.86, -1.7),
    ("vulture_nest", -207.3, 590.0): (-207.3, 589.8, -2.0),
    ("vulture_nest", -205.0, 654.0): (-205.0, 653.5, -2.0),
}
# (the low face sits 1.5 cm back: its foot's front and a6's crack roof's (forja_crack_roof) met in one plane at z 1.16 on the
# a6 seam, the SEAM sweep's one hit; behind the collision's front, it changes nothing seen or held)
SKIN_Z = {"riscos_face_low": -0.015, "riscos_face_high": -0.015}  # (and the high face: its body and a8's tele_face_body_a at z -1.38)
TEA_BOX = (-246.0, 640.5, -240.0, 645.5)
TEA_SHIFT = [0.0, 0.0]


def dress(A):
    _deco = A.deco

    def deco(model, x, y, *a, **k):
        if model in OLD_ROCK:
            return None
        for (m, px, py), (nx, ny, nz) in RESEAT.items():
            if m == model and abs(px - x) < 0.03 and abs(py - y) < 0.03:
                k = dict(k)
                k["z"] = nz
                return _deco(model, nx, ny, *a, **k)
        if any(m == model and abs(px - x) < 0.03 and abs(py - y) < 0.03 for m, px, py in PARKED):
            return None
        if TEA_BOX[0] <= x <= TEA_BOX[2] and TEA_BOX[1] <= y <= TEA_BOX[3]:
            x, y = round(x + TEA_SHIFT[0], 3), round(y + TEA_SHIFT[1], 3)
        return _deco(model, x, y, *a, **k)

    A.deco = deco
    try:
        _dress(A)
    finally:
        A.deco = _deco
    # THE REMAKE'S ROCK (12-09, note 269): each mass one landed model, its near skin and its body in one piece, placed at its
    # origin (docs/peak/quality/riscos/MAKERS_1209.md; the sizes are each model's measured extents)
    for stem, x, y, size in REMAKE_SKINS:
        A.deco(stem, x, y, z=SKIN_Z.get(stem, 0.0), size=size, tone=SLICK, skin=True)
    # (12-16) the seat of a8's pylon foot on the horn's head, and the rock that the gully's last flint grows out of
    A.deco("riscos_horn_saddle", -186.0, 650.0, z=-2.65, size=(2.12, 5.4, 1.3), tone=SLICK, skin=True)
    A.deco("riscos_knob_root", -238.0, 643.5, z=0.0, size=(1.09, 1.18, 0.89), tone=SLICK, skin=True)
    never_built(A)


def never_built(A):
    """a7's 18 never-built rows (NEVER_BUILT_SORTED_1209, a7), built into the remake 12-09 on the engine items that landed
    (ENGINE_PASS_1209): E2 take, E3 bursts and tumblers, E4 wind followers, E5 clock followers, E7 sound zones, E8 show
    windows, E11 water paths. Seats from tests/peak_a7_seat.py. Two rows are held (see REMAKE_1209.md): the burros' ear and
    stamp (the rig follows decos; the burros are movers) and the haul cable's tags (the cable's sheave arcs miss the pylon's)."""
    # 7.1 white dust out of the door behind you, blown back in by the shelf's gust
    A.effect("dust", (-231.4, 578.2, -229.2, 581.5), density=1.2, tone="#FFFFFF", vel=(-1.0, 0.0))
    # 7.1 the shelf's dry tufts leaning west in the gust (its east slab's lip top, the walk's back)
    for x, y, z in ((-220.6, 584.467, -1.6), (-219.9, 584.583, -1.6), (-217.5, 584.059, -1.8), (-215.0, 588.583, -1.4),
                    (-213.0, 588.12, -1.36)):
        A.deco("riscos_grass_tuft", x, y, z=z, size=(0.75, 0.6, 0.27), tone=STRAW, flip=int(-x * 10) % 2 == 0, scale=round(0.8 + (int(-x * 7) % 5) * 0.09, 2))
        A.follow("riscos_grass_tuft", (x, y), None, "wind", within=0.05, mode="lean", amp=14, zone=(-215.0, 584.0))
    # 7.2 the vulture's shadow across the low face's body plane under R2, shown only while the bird is over the slab
    # (vulture2's sits 1.2 m higher on the same plane, its z by the plane's lean, so the two never share a plane at home)
    for mid, dy, z in (("vulture1", 0.0, 0.4648), ("vulture2", 1.2, 0.4608)):
        A.deco("riscos_vulture_shadow", -219.0, 583.2 + dy, z=z, scale=1.8, size=(1.6, 0.6, 0.024), tone="#3A2418")
        A.follow("riscos_vulture_shadow", (-219.0, 583.2 + dy), mid, "ride", within=0.01,
                 show=(-247.1, 592.8 + dy, -242.2, 595.4 + dy))
    # 7.2 a feather turning in the still air over the colony
    A.effect("feathers", (-243.0, 598.0, -229.0, 610.0), density=0.12)
    # 7.4 the frayed rope ends swaying, never streaming (two under each deck stub's lashings, one off each post's rope)
    for i, (x, y, z) in enumerate(((-218.595, 623.734, 0.32), (-218.575, 623.734, -0.32), (-211.405, 623.734, 0.32),
                                   (-211.425, 623.734, -0.32), (-219.685, 625.192, -1.35), (-210.315, 625.192, -1.35))):
        A.deco("riscos_rope_tail", x, y, z=z, size=(0.098, 0.6, 0.092), tone=WOOD)
        A.follow("riscos_rope_tail", (x, y), None, "sway", within=0.01, amp=6.0, period=round(3.2 + 0.35 * i, 2),
                 phase=round(0.9 * i, 2))
    # 7.5 chalk dust and one dead leaf out and down off the brim's nose with each crosswind (its gust: 2.2 on of 4.5 from 0)
    A.jet((-195.2, 627.4), "chalk", per=4.5, on=0.4, ph=0.0, dir=(1.0, -0.4), scale=0.8, sound=None, tone="#FFFFFF", every=0.12)
    A.jet((-196.0, 627.8), "leaf", per=9.0, on=0.1, ph=0.3, dir=(1.0, -0.3), scale=1.0, sound=None, tone="#A0703A", every=0.5)
    # 7.5 the warning sign swinging and creaking in the crosswind (note 67)
    A.follow("sign_warn_bang", (-204.25, 622.9), None, "wind", mode="swing", amp=12, zone=(-200.0, 625.0))
    A.sound("rope_creak", (-204.25, 622.9), "every", per=4.5, ph=0.2, db=-12.0, reach=14.0)
    # 7.6 the rubble pile shaking and a puff before each wave (the spawners' 9 s, warned 1.2 s)
    A.follow("rubble_pile", (-248.65, 657.8), None, "tremble", amp=0.04, period=9.0, phase=0.0, warn=1.2)
    A.jet((-248.4, 659.2), "dust", per=9.0, on=0.4, ph=7.8, dir=(0.4, 1.0), scale=0.8, sound=None, tone="#E8E0D0")
    # 7.0 steam from the pot; 7.0 and 7.7 the brazier's thread of smoke up the crack and out on the top tread between two knobs
    A.effect("steam", (-242.9, 642.2, -242.65, 643.0), density=0.6, speed=0.4)
    A.effect("steam", (-241.05, 642.1, -240.7, 645.2), density=0.5, tone="#A8A296", speed=0.4)
    A.effect("steam", (-241.3, 646.3, -240.5, 648.2), density=0.4, tone="#A8A296", speed=0.4, vel=(0.6, 0.3))
    # 7.7 the kick's puff of straw: a7.py's burro holds take a burst (E2). The ear and stamp: held (see the docstring)
    # 7.8 feathers and chalk dust carried west off the horn in the tail gust (2.5 on of 7 from 0)
    A.jet((-183.6, 655.6), "feather", per=7.0, on=0.5, ph=0.1, dir=(-1.0, 0.15), scale=1.0, sound=None, every=0.35)
    A.jet((-184.2, 654.4), "chalk", per=7.0, on=0.6, ph=0.0, dir=(-1.0, 0.1), scale=0.8, sound=None, tone="#FFFFFF", every=0.12)
    # 7.9 a thin run of water down the chimney's east wall, and a drip from each band
    A.effect("waterfall", (-206.2, 657.0, -205.9, 676.0), path=[(-206.05, 676.0), (-206.0, 671.2), (-206.08, 666.3),
                                                            (-206.02, 657.2)], width=0.2, speed=1.2, through=True, mist=False, quiet=True)
    for x0, x1, y in ((-206.12, -205.88, 665.75), (-206.12, -205.88, 668.2), (-206.12, -205.88, 670.7), (-208.32, -208.08, 666.8),
                      (-208.32, -208.08, 669.4)):
        A.effect("drips", (x0, y - 1.6, x1, y), tone="#CFE6F0")
    # 7.10 the scaffold's creaks (ambient, the wind in the timbers)
    A.sound("plank_creak", (-222.8, 664.0), "every", per=6.5, ph=1.0, db=-14.0, reach=20.0)
    A.sound("plank_creak", (-232.0, 658.0), "every", per=8.3, ph=4.1, db=-16.0, reach=20.0)
    # 7 to 8: the station's sock and the pennants pointing east without a break (a push-free steady wind, no lines)
    A.wind((-256.0, 686.0, -224.0, 697.0), (3.0, 0.0), look="flags")
    A.follow("wind_sock", (-248.75, 689.56), None, "wind", within=0.05, mode="sock", amp=60)
    for x, y in ((-233.072, 692.276), (-227.122, 690.976)):
        A.follow("pennant_line", (x, y), None, "wind", within=0.05, mode="pennants", amp=35)
    # (and the porch's sock filling west in 7.8's tail gust)
    A.follow("wind_sock", (-204.05, 664.96), None, "wind", within=0.05, mode="sock", amp=60, zone=(-200.0, 665.0))


def _dress(A):
    # ------------------------------------------------------------ helpers
    def skin(stem, x0, x1, y0, y1, tone=SLICK, flip=False):
        """The look of course solids, filling them (z -1.2 .. 1.2)."""
        A.deco(stem, round((x0 + x1) / 2, 3), y0, z=0.0, size=(round(x1 - x0, 2), round(y1 - y0, 2), 2.4), tone=tone, skin=True, flip=flip)

    def back(stem, x0, x1, y0, y1, z_near, z_far, tone=BODY):
        """A piece behind the play space, from z_near back to z_far (origin: the middle of its foot)."""
        A.deco(stem, round((x0 + x1) / 2, 3), y0, z=round((z_near + z_far) / 2, 3), size=(round(x1 - x0, 2), round(y1 - y0, 2), round(z_near - z_far, 2)), tone=tone)

    def front(stem, x0, x1, y0, y1, z_near, z_far, tone=BODY):
        """A piece in front of the play space (z_near the side toward the play space)."""
        A.deco(stem, round((x0 + x1) / 2, 3), y0, z=round((z_near + z_far) / 2, 3), size=(round(x1 - x0, 2), round(y1 - y0, 2), round(z_far - z_near, 2)), tone=tone)

    def flag(x, y, h, east, z=-1.45):
        """A flag at the back of a ledge: the kit's streamer_pole (made 4 m, its streamer a second
        object flying +x from the top) at h metres. east=False flips it to stream west."""
        A.deco("streamer_pole", x, y, z=z, scale=round(h / 4.0, 3), size=(0.2, 4.0, 0.2), flip=not east, tone=ACCENT)

    def tuft(x, y, z):
        """The cliffs' own dry grass, one flat painted card (made 0.75 x 0.6, 1 cm thick)."""
        A.deco("riscos_grass_tuft", x, y, z=z, size=(0.75, 0.6, 0.27), tone=STRAW)

    def shrub(x, y, z):
        """The cliffs' own dry shrub, one flat painted card (made 1.0 x 0.7, 1 cm thick)."""
        A.deco("riscos_shrub_flat", x, y, z=z, size=(1.0, 0.7, 0.01), tone=STRAW)

    def outcrop(x, y, face, plant="grass"):
        """A small outcrop of chalk standing proud of a face (made 0.9 x 0.45 x 0.3: a dull white
        top, painted beds on its front), and on it one of the cliffs' plants. A face behind the play
        space (a body's, z -1.5) has it standing forward; the west face's front (z 1.2) has it
        standing out in front, over rock."""
        if face < 0:
            zb, zp = round(face + 0.12, 3), round(face + 0.2, 3)
        else:
            zb, zp = round(face + 0.15, 3), round(face + 0.25, 3)
        A.deco("riscos_ledge_block", x, y, z=zb, size=(0.9, 0.45, 0.3), tone=BODY)
        (tuft if plant == "grass" else shrub)(x, round(y + 0.45, 2), zp)

    def nest(x, y, z, w):
        """The kit's vulture_nest (made 1.6 x 0.6 x 1.2) at w metres across."""
        A.deco("vulture_nest", x, y, z=z, scale=round(w / 1.6, 4), size=(1.6, 0.6, 1.2), tone="root")

    def bones(x, y, z):
        A.deco("bone_pile", x, y, z=z, size=(1.0, 0.4, 0.6), tone="bone")

    def board(x, y, z, length, rot=0.0):
        """The kit's plank (made 2.0 x 0.12 x 0.9) as a board `length` long."""
        A.deco("plank", x, y, z=z, rot=rot, scale=round(length / 2.0, 3), size=(2.0, 0.12, 0.9), tone=WOOD)

    def peg_stub(x, y, z=BODY_FACE):
        """The kit's iron_peg_stub, dull rust, snapped off short (origin where it meets the rock)."""
        A.deco("iron_peg_stub", x, y, z=z, size=(0.16, 0.16, 0.12), tone=IRON)

    def hitch_peg(x, y):
        """An iron hitching peg driven into a ledge's back, a frayed end of halter knotted on (made
        0.15 x 0.7 x 0.15)."""
        A.deco("riscos_hitch_peg", x, y, z=-1.7, size=(0.15, 0.7, 0.15), tone=IRON)

    def strut(xp, xf, yf):
        """A scaffold leg: a raking strut 0.3 m square in yellow ochre from the catwalk's post down to
        an iron shoe in the rock (made 13.8 long; origin the shoe, the strut rising +y)."""
        L = math.hypot(xp - xf, CATWALK - yf)
        rot = math.degrees(math.atan2(-(xp - xf), CATWALK - yf))
        if L > 11.0:
            A.deco("riscos_scaffold_strut", xf, yf, z=-2.0, rot=round(rot, 2), scale=round(L / 13.8, 3), size=(0.3, 13.8, 0.3), tone="#C8962E")
        else:
            A.deco("riscos_scaffold_strut_short", xf, yf, z=-2.0, rot=round(rot, 2), scale=round(L / 9.2, 3), size=(0.3, 9.2, 0.3), tone="#C8962E")

    # ============================================================ the far side: the mountain's shoulder
    # One flat cut-out card of the same cliff, 12 m and more back, hazed to a mid blue-grey, its
    # ledges painted, its east edge cut in steps of 4 m that lean back with the face, one small dead
    # tree cut into that edge on each section. WEST OF ITS EDGE ONLY: east of it there is nothing of
    # ours (sky and the far view that is given). Four sections 34 m tall from the Balcon to the
    # station; each runs west to x -280 so its end never shows past the near rock at any camera.
    # (12-16: re-made in Sculta as one receding cliff, its foot going down behind the sea stack to y 533, its head in front of
    # a8's tele_shoulder_a; the sizes are the models' own.)
    for stem, x, y, size in (("a", -250.815, 566.0, (82.52, 68.67, 7.36)), ("b", -253.5, 600.0, (65.29, 37.65, 6.98)),
                             ("c", -256.65, 634.0, (58.13, 37.18, 6.99)), ("d", -260.165, 668.0, (57.32, 42.09, 7.68))):
        A.deco("riscos_shoulder_" + stem, x, y, z=-13.0, size=size, tone=SHOULDER, skin=True)

    # ============================================================ 7.1 El Balcon
    # The shelf (skin): one hard bed of chalk standing out of the face, dry white on top with the
    # burros' worn way trodden down its middle from under the door to the crack's foot; its front and
    # underside dark brown in wavy beds; slick and dark under the tower (x -210 .. -204).
    skin("riscos_balcon", -232.0, -204.0, 573.0, 578.05, tone=ROCK)
    # The tower's west face (skin), from the shelf to the window's floor: the upright joint opened in
    # three lengths with lips of fresh white chalk, broken and matte, and the two hard beds between
    # shut tight, dark brown and rain-polished; the alcove R1 cut in it (its floor white, the
    # vultures' whitewash on 1.1 m of its lip, x -210 .. -208.9); the east face one clean slick drop.
    skin("riscos_tower_low", -210.15, -204.0, BALCON, R4)
    # The shelf's back (also behind the walk all the way east): the floor carried back 3 m to a back
    # wall of grey-tan cliff, tall by the door and coming down in steps of one bed each to a low kerb
    # (tops 590, 586.3, 583.0, 581.4, 579.3: the same two hard beds that close the crack); a buttress
    # forward to z -2.7 at x -224.6 .. -222.0, where the frozen climber sits (item 6e). It starts at
    # the face (x -230): west of that is the chimney's (item 7c).
    back("riscos_balcon_back", -230.0, -211.6, 573.0, 595.5, -1.25, -5.0)
    # The tower's body (also 7.2 to 7.8): the near tower is the near edge of a bigger tower of
    # grey-tan chalk 1.5 m behind it, a metre proud on both sides. The two hard beds run round it as
    # darker bands that stand out as small ledges (581.4 .. 583, 584.6 .. 586.3), a nest's white
    # streak under the upper one, a long white streak down from the alcove; the alcove R1 carried back
    # to z -2.6 (floor and roof: where the near nest and the larder sit), the window R4 carried back
    # to -2.2 (the spare boards and the saddle against it), the upper window R7 carried back to -2.2
    # and its west balcony carried back to -3 under the standing hoist (7.7). Its top (656) meets the
    # tower top's body exactly.
    back("riscos_tower_body_low", -211.6, -202.6, 573.0, 611.0, -1.25, -3.0)
    back("riscos_tower_body_high", -216.2, -201.9, 611.0, 657.12, -1.25, -3.0)  # (12-03 a7 art pass 7d6aa3cf: its top steps proud of the tower top's body to 657.12)
    outcrop(-210.9, 603.5, BODY_FACE, "grass")
    outcrop(-211.0, 646.6, BODY_FACE, "shrub")
    # The pug arrow, pointing east along the shelf, moved back out of the play space onto its floor.
    A.deco("sign_pug_arrow_east", -226.5, BALCON, z=-1.4, size=(1.24, 1.66, 0.16), tone=WOOD)   # origin: the post's foot
    # The two flags, one at each edge of the gust, both streaming west when it blows: the first at the
    # back of the shelf 9 m along it; the second in the back corner of the alcove (moved 1.1 m east
    # from where it stands today, on nothing).
    flag(-221.0, BALCON, 3.0, east=False)
    flag(-209.5, R1, 2.2, east=False)
    # The fallen hoist at the tower's foot on the shelf's back floor: two poles 5.5 m long still
    # lashed at the head, the pulley block on the lashing, no rope; beside it a stack of split planks
    # that never went up (the kit's plank, four high).
    A.deco("riscos_hoist_fallen", -215.6, BALCON, z=-3.0, size=(5.8, 0.9, 0.8), tone=WOOD)
    for k in range(4):
        board(-216.6 + 0.04 * k, round(BALCON + 0.12 * k, 2), -2.1, 2.0, rot=0.6 * (k % 2) - 0.3)
    # Dry tufts on the back wall's steps (they lean west in the gust: item 9).
    for x, y in ((-227.8, 586.3), (-225.4, 583.0), (-219.8, 579.3), (-213.4, 579.3)):
        tuft(x, y, round(BALCON_WALL + 0.15, 2))
    # Foreground: a chalk lip at the bottom west corner, in front of solid rock and below the walk,
    # its top under the door's sill, with a grass tuft on it; the trail post on the lip beside the
    # door, 3 m, a rag of the town's bunting on it streaming west (you pass behind it for one step).
    front("riscos_chalk_lip_balcon", -235.5, -228.6, 570.5, 579.3, 1.3, 2.2, tone=ROCK)
    tuft(-233.9, 579.1, 1.75)
    A.deco("riscos_trail_post", -233.3, 579.3, z=1.35, size=(1.0, 3.0, 0.2), tone=WOOD)   # origin: the pole's foot; the rag reaches 0.9 west

    # ============================================================ 7.2 Nidos
    # The slick slab and the door's lintel (skin): dark brown, glossy, nothing pale on it from the
    # nest ledge's lip to the bottom; the nest ledge R2's top white, the whitewash on 1.5 m of its lip
    # (x -239.6 .. -238.1).
    skin("riscos_face_slab", -246.0, -230.0, 586.012, R2)
    A.decos[-1]["at"][2] = -0.04  # (1.2 cm up and 4 cm back, 11-29: where it overlaps a6's crack roof (x -238 .. -231, to 590.5) its
    # underside and its front relief were in that skin's planes, SEAM)
    # The colony's cliff: the face's body, grey-tan, 1.5 m proud of the slab all the way down it
    # (outline (-246, 586.5), (-228.6, 586.5), (-228.6, 590.4), (-236.6, 600.4), (-236.6, 605.2),
    # (-237.4, 606.6), (-237, 611), (-246, 611)), carrying the nest ledge on behind you as a deeper
    # shelf (top 600, from z -1.25); three small ledges on its proud strip, each with a white streak
    # painted under it. The slab you touch has none of this.
    back("riscos_colony_cliff", -246.0, -228.6, 586.5, 611.0, -1.25, -3.0)
    nest(-234.65, 596.9, -1.7, 1.1)
    nest(-231.55, 593.0, -1.7, 1.1)
    nest(-236.4, 599.1, -1.7, 1.0)
    bones(-239.3, R2, -2.4)
    tuft(-233.15, 595.0, -1.35)
    # The far nest, 1.6 m, moved to the ledge's back half, and the second of the cliffs' frogs in it
    # among the sticks, looking up as a bird goes over (notes 68, 60). Also 7.3's.
    nest(-241.6, R2, -1.8, 1.6)
    A.deco("frog_sit", -241.5, 600.3, z=-1.8, size=(0.26, 0.26, 0.27), tone=ACCENT)
    # The near nest (1.4 m) and the larder in the alcove's back part, down on its floor (today the
    # nest hangs inside the alcove's roof).
    nest(-207.3, R1, -2.0, 1.4)
    bones(-208.6, R1, -2.15)
    # An outcrop on the slab's front, over rock (foreground, below the ledge).
    outcrop(-243.0, 594.0, 1.2, "grass")
    # Foreground: a chalk lip at the bottom west corner, in front of the rock under the slab.
    front("riscos_chalk_lip_nidos", -246.0, -233.5, 586.5, 590.6, 1.3, 2.2, tone=ROCK)
    tuft(-241.0, 590.3, 1.75)

    # ============================================================ 7.3 Arbol Seco
    # The dead tree (skin, made in place: it leans 37 degrees out from the back of the nest ledge):
    # 24 m of trunk, bleached silver white, smooth, bark gone but for strips; 8 m you can hold, then
    # 11.5 m of black glassy lightning scar with a forked jagged edge at both ends and a split up its
    # middle, then 4.5 m you can hold; three roots gripping the ledge's back on its first metre. The
    # stubs and the two branches are item 8's.
    skin("riscos_dead_tree", -243.28, -228.32, 599.59, 619.21, tone="bone")
    # The crown, a fan of dead boughs, moved back 0.5 m behind the two branches (the kit's).
    tx, ty = _tp(24.0)
    A.deco("dead_tree_crown", round(tx, 2), round(ty, 2), z=-1.45, size=(4.82, 3.94, 0.14), tone="bone")  # (z -1.65 till 11-29:
    # 0.38 m behind the trunk's back, on nothing; note 215)
    # The far boughs: behind each stub, a longer dead bough going off from the far side of the trunk,
    # grey-white and duller than the stubs (made 2.2 m, pointing +y; origin its butt). (Their butts at z -1.55, on the
    # trunk's far side: at -1.8 they stood 0.45 m off it, note 215, 11-29.)
    for i, sc in enumerate((0.8, 1.15, 0.95, 1.3, 0.7, 1.2, 0.9, 1.05)):
        s, o = 8.8 + 1.4 * i, (0.5 if i % 2 == 0 else -0.5)
        bx, by = _tp(s, o * 0.6)
        dx, dy = _TD[0] * 0.9 - 0.8 * o * 2.9, _TD[1] * 0.9 + 0.6 * o * 2.9
        A.deco("riscos_far_bough", round(bx, 2), round(by, 2), z=-1.55, rot=round(math.degrees(math.atan2(-dx, dy)), 1),
               scale=sc, size=(0.3, 2.2, 0.3), tone="bone")
    # The fin's body (also 7.4): the hanging fin is the near edge of a thicker fin of grey-tan chalk
    # 4.2 m wide; it closes the back of the keyhole, so it reads as a doorway into rock; a small ledge
    # on its west side holds a fallen board (7.4).
    back("riscos_fin_body", -223.6, -219.4, 613.0, 630.0, BODY_FACE, -3.0)

    # ============================================================ 7.4 Puente Roto
    # The fin under the keyhole and the keyhole's floor and sill R3 (skin): dark, the floor white.
    skin("riscos_keyhole_fin", -223.8, -220.0, 614.0, R4)
    # The two stubs of deck (skins): three honey boards on their two bearers, the last snapped across
    # with splinters, frayed rope ends hanging 0.3 m under it (made 1.5 x 0.55 x 1.0).
    A.deco("riscos_deck_stub", -219.25, 623.75, z=0.0, size=(1.486, 0.272, 1.0), tone=WOOD, skin=True)  # (12-09: re-landed
    A.deco("riscos_deck_stub", -210.75, 623.75, z=0.0, size=(1.486, 0.272, 1.0), tone=WOOD, skin=True, flip=True)  # without its
    # baked rope ends: riscos_rope_tail hangs from each lashing instead, NEVER_BUILT below)
    # Each anchor's back post (1.6 m, 0.25 thick) with the back hand rope still knotted round it and
    # frayed off after 0.6 m like a tassel; under each stub its back bearer, a pole out of the rock
    # with a strut under it (made 1.5 x 1.42 x 0.2; origin the strut's foot on the rock, the pole
    # running +x: the east one flipped).
    A.deco("riscos_bridge_post", -220.325, R4, z=-1.35, size=(0.8, 1.6, 0.25), tone=WOOD)     # origin: the post's foot; the tassel reaches 0.6 east
    A.deco("riscos_bridge_post", -209.675, R4, z=-1.35, size=(0.8, 1.6, 0.25), tone=WOOD, flip=True)
    A.deco("riscos_bearer_strut", -220.0, 622.2, z=-1.35, size=(1.5, 1.42, 0.2), tone=WOOD)
    A.deco("riscos_bearer_strut", -210.0, 622.2, z=-1.35, size=(1.5, 1.42, 0.2), tone=WOOD, flip=True)
    # Two boards from the middle of the bridge caught on their way down: one in a joint of the tower's
    # body, one on a ledge of the fin's body.
    board(-210.95, 617.4, -1.55, 1.2, rot=-19.0)
    board(-223.3, 616.4, -1.55, 1.2, rot=36.0)
    # In the window's back: a stack of spare deck boards and a pack saddle on a peg (somebody meant
    # to mend the bridge).
    for k in range(3):
        board(-208.0, round(R4 + 0.108 * k, 3), -1.8, 1.8)
    A.deco("riscos_pack_saddle", -206.2, 624.9, z=-2.0, size=(0.6, 0.5, 0.4), tone=WOOD)        # origin: the middle of its foot on the wall (window back, z -2.2)
    # La Cornisa's first flag, at the back of the window's east mouth, streaming east (also 7.5).
    flag(-204.6, R4, 2.0, east=True)
    # Foreground: the two front posts, snapped off 0.3 m above the floor (too low to cover anything).
    for x in (-220.325, -209.675):
        A.deco("riscos_post_stump", x, R4, z=0.95, size=(0.25, 0.3, 0.25), tone=WOOD)  # (12-03, a7 art pass: at 1.375 they stood 0.22 m out past R3's and R4's chalk fronts)

    # ============================================================ 7.5 La Cornisa
    # The cornice (skin): one hard bed jutting 9 m east like a hat's brim: its underside a dark seam
    # of flints (the knobs are item 8's), its sloping back dark brown and polished between the pegs;
    # the nose one great boss of white flint 1.8 m across (skin).
    skin("riscos_cornice", -204.0, -194.7, 626.2, 637.15)
    # The tower from the window's lintel to the upper window (skin; also 7.6, 7.7, 7.8): its east
    # face one clean slick drop, the low lintel over the window's east mouth; the stair tunnel R5 cut
    # through it with three white steps up to the west; R7's floor and its west balcony white on top,
    # the corbel under the balcony dark, straw painted on the balcony's east end where the third
    # kick lands you (x -214.1 .. -212.6).
    skin("riscos_tower_mid", -216.0, -204.0, 626.2, R7)
    skin("riscos_flint_nose", -196.1, -194.3, 627.5, 629.85, tone="bone")
    # The cornice's body: the near edge of a thicker bed; behind you its underside hangs 0.5 m lower
    # than the roof you hold; above the sloping back it stands 2 m higher as a step (outline (-202.6,
    # 625.9), (-195.4, 627.1), (-194.3, 628.2), (-194.2, 630.6), (-197.3, 634.6), (-200.6, 638.2),
    # (-202.6, 640.2)). It meets the tower's body at x -202.6.
    back("riscos_cornice_body", -202.6, -194.2, 625.7, 641.0, BODY_FACE, -3.0)
    # The rest of the seam along the body's underside: grey knobs behind the six white ones, in two clusters (12-03 a7
    # art pass: eight every 0.95 m read as a ruled row of dark dots under the lip, the cornice's reviewer, five rounds).
    for dx, dy, dz in ((0.0, 0.0, -1.6), (0.38, -0.16, -1.66), (0.62, 0.07, -1.58), (3.9, -0.1, -1.62), (4.55, 0.05, -1.6)):
        x = -202.3 + dx
        A.deco("riscos_flint_grey", round(x, 2), round(_roof_y(x) - 0.5 - 0.3 + dy, 2), z=dz, size=(0.3, 0.3, 0.3), tone="back2")
    # The stair's back row: behind each peg its twin in the body, a stub in dull brown rust; two
    # treads still on, broken short, both behind you.
    for x, y in _PEGS:
        peg_stub(x, round(y + 0.4, 2))
    board(-198.9, round(_PEGS[2][1] + 0.5, 2), -1.37, 0.7)
    board(-201.5, round(_PEGS[4][1] + 0.5, 2), -1.37, 0.7)
    # The warning sign (note 67): the yellow diamond with a black "!" on its rust-orange bracket,
    # 1.2 m straight out from the tower's body just under the window's floor (the kit's
    # sign_warn_bang; origin the bracket's wall end on the body's east face, the bracket running +x).
    A.deco("sign_warn_bang", -202.6, 622.9, z=-1.5, size=(1.62, 1.58, 0.14), tone="gold")
    # The second flag, on the body's step above the nose (moved off the nose's own knob).
    flag(-195.6, 630.5, 2.4, east=True)
    tuft(-196.6, 633.3, -2.1)

    # ============================================================ 7.6 Desprendimiento
    # The arch's two masses (skins): west of El Ojo the gully, three slick treads polished by the
    # boulders with dull grey scuffs and nothing white, the two pockets' floors and steps dry white,
    # their roofs and backs dark; east of it the counter-slope, slick, the keyhole's roof under it.
    skin("riscos_gully", -244.0, -228.0, 626.0, R6)
    skin("riscos_counter_slope", -224.0, -210.0, 628.0, 639.6)
    # The west face (skin, the whole face from the nest ledge's back wall to the station): the nest
    # ledge's back wall and roof, the wall under the arch's springing, the gully's head R6 (white),
    # its back wall, and the bare face up to the deck, all slick brown in long wavy beds.
    skin("riscos_west_face", -260.0, -238.5, 599.98, 684.02)
    # R6's roof (skin): the boulders' road off the head of the gully.
    skin("riscos_gully_roof", -253.0, -243.6, 653.0, 658.8)
    # The face's body behind the whole face above the colony (outline x -262 to a metre proud of the
    # face line: (-238, 611), (-237.5, 626), (-243, 647.6), (-248.5, 653), (-249.2, 660), (-250, 684),
    # (-250.5, 690)); R6's ledge carried back to z -2.6 (the paint tins and a peg on it); R6's roof
    # carried back as a level shelf (top 657.8, x -250.2 .. -247.1) where the rubble pile sits. The
    # tea cave's room is cut out of it (7.0).
    back("riscos_face_body", -262.0, -237.5, 611.0, 690.0, -1.25, -3.0)
    # The gully's far wall: the arch's body, higher than the gully's bed all the way along (15 m at El
    # Ojo, 3 m at the head: its top steps up to the west, 645.6 at x -212 to 650.2 at -245), so the
    # gully is a trough and El Ojo a well; its underside the arch's (626 to 629.4); a paler grey band
    # rubbed along it 0.8 m above each tread (the boulders' line, drawn before a boulder comes); the
    # lower pocket carried back to z -1.9 (the driver's bench), the upper one into the tea cave's
    # doorway (7.0: the room is cut out of it). It meets the tower's body at x -211.6.
    back("riscos_arch_body", -244.0, -211.6, 626.0, 650.2, -1.34, -3.09)  # (9 cm back, 11-29: its relief and the face body's
    # met in one plane wherever they overlap, ZFIGHT; nothing nearer clears it)
    outcrop(-216.0, 642.8, BODY_FACE, "grass")
    outcrop(-237.0, 645.5, BODY_FACE, "shrub")
    # The rock fence's frame, moved back to stand on the counter-slope behind you, leaning down it
    # (the kit's; item 7d): its posts, the torn netting and the heap at its foot.
    # (12-03, a7 art pass: the cliffs' own frame, built in place at rot 0: four leaning posts, chock stones, lashings and
    # the netting's heap; the torn netting hangs from rail a's skin. The kit's rock_fence_frame at rot -33 ran downhill.)
    A.deco("riscos_fence_frame", -219.795, 630.173, z=-1.667, size=(12.53, 6.58, 1.3), tone=WOOD, skin=True)  # (12-16: refitted to the remade slope)
    skin("riscos_fence_rail_a", -216.557, -210.343, 638.089, 641.411, tone=WOOD)
    skin("riscos_fence_rail_b", -222.669, -217.831, 633.796, 637.104, tone=WOOD)  # (12-09: the rail hangs 0.4 m lower, over the
    # counter-slope's sag, so the feet stay in the boulders' road)
    skin("riscos_fence_rail_c", -228.711, -223.989, 633.375, 634.025, tone=WOOD)
    # Where the boulders start: the rubble pile on the roof's shelf over the gully's head, moved back
    # out of the play space, and the next three boulders sitting on it (the kit's boulder at 1.1 m,
    # its origin its centre).
    A.deco("rubble_pile", -248.65, 657.8, z=-1.95, size=(3.0, 1.6, 1.0), tone="rock2")
    for x, y, z in ((-249.4, 659.3, -2.0), (-248.2, 659.4, -2.15), (-248.9, 659.95, -1.85)):
        A.deco("boulder", x, y, z=z, scale=0.917, size=(1.2, 1.2, 1.2), tone="rock2")
    # The driver's bench at the back of the lower pocket: a short plank on two iron pegs.
    for x in (-234.7, -234.1):
        A.deco("iron_peg", x, 635.3, z=-1.9, size=(0.14, 0.24, 0.4), tone=IRON)       # origin: where it meets the pocket's back
    board(-234.4, 635.4, -1.7, 1.0)
    # Two outcrops on the west face's front, well inside the rock (foreground, over rock).
    outcrop(-253.5, 637.0, 1.2, "shrub")
    outcrop(-255.5, 668.0, 1.2, "grass")
    # Foreground: a chalk lip at the bottom west corner, in front of the face's solid rock.
    front("riscos_chalk_lip_gully", -252.5, -244.8, 628.5, 632.7, 1.3, 2.2, tone=ROCK)
    tuft(-249.5, 632.4, 1.75)

    # ============================================================ 7.0 The tea cave
    # The room, dug out of the rock under the first burro's ledge, cut away at the front: its floor's
    # back half, its back wall 2.2 m behind the line you walk, its two side walls and its roof, pale
    # chalk with the pick marks still on them, painted amber (the lantern's and brazier's light as
    # colour), the roof black with smoke over the brazier with the crack the smoke goes up. Its floor
    # and doorway in the play space are the course's (item 6a), worn by the gully's skin.
    back("riscos_tea_cave", -245.6, -240.2, 641.17, 643.97, -1.25, CAVE_BACK, tone="#C9A070")
    # The woven rug in the town's colours on the back half of the floor, a cushion at each end.
    A.deco("riscos_tea_rug", -243.3, CAVE, z=-2.15, size=(2.6, 0.03, 1.2), tone=ACCENT)
    for x in (-244.2, -242.4):
        A.deco("tea_cushion", x, round(CAVE + 0.03, 2), z=-2.2, size=(0.53, 0.15, 0.53), tone=ACCENT)
    # The low table, the pot that steams and the cup set out for you at its east end, nearest the door.
    A.deco("tea_table_low", -243.3, round(CAVE + 0.03, 2), z=-2.05, size=(0.9, 0.35, 0.6), tone=WOOD)
    A.deco("tea_pot", -243.45, round(CAVE + 0.38, 2), z=-2.05, size=(0.25, 0.2, 0.18), tone=ACCENT)
    A.deco("tea_cup", -242.97, round(CAVE + 0.38, 2), z=-2.0, size=(0.12, 0.1, 0.11), tone="bone")
    # The frog on the west cushion with its own cup (notes 68, 60): it blinks, and now and then sips.
    A.deco("frog_tea", -244.2, round(CAVE + 0.18, 2), z=-2.1, size=(0.25, 0.26, 0.29), tone=ACCENT)
    # On the back wall: the shelf of tins and cups, and beside it three iron pegs with the pack saddle
    # and a folded burro blanket hanging on them (whose room it was).
    A.deco("tea_tins_shelf", -244.4, 642.9, z=CAVE_BACK, size=(1.0, 0.5, 0.2), tone=WOOD)        # origin: the middle of its back's foot, on the wall
    for x in (-242.5, -242.0, -241.5):
        A.deco("iron_peg", x, 643.0, z=CAVE_BACK, size=(0.14, 0.24, 0.4), tone=IRON)
    A.deco("riscos_pack_saddle", -242.25, 642.55, z=round(CAVE_BACK + 0.2, 2), size=(0.6, 0.5, 0.4), tone=WOOD)
    A.deco("riscos_blanket_folded", -241.5, 642.45, z=round(CAVE_BACK + 0.1, 2), size=(0.5, 0.6, 0.2), tone=ACCENT)
    # The brazier by the door on its three legs, the kettle on it, orange coals (colour) under.
    A.deco("tea_brazier", -241.55, CAVE, z=-2.1, size=(0.4, 0.35, 0.4), tone=IRON)
    A.deco("tea_kettle", -241.55, round(CAVE + 0.35, 2), z=-2.1, size=(0.31, 0.27, 0.24), tone=IRON)
    # The small lantern on a peg under the roof at the back (the kit's lantern_hang: origin its hook).
    A.deco("lantern_hang", -242.9, 643.72, z=round(CAVE_BACK + 0.17, 2), size=(0.28, 0.52, 0.31), tone="gold")
    # The striped burro blanket hung as a door curtain, tied back to a peg on the doorway's far side:
    # from the gully the one patch of bright colour in the rock (made tied back: 0.35 x 1.6 x 0.2).
    A.deco("riscos_door_blanket", -240.43, 641.9, z=-1.35, size=(0.35, 1.6, 0.2), tone=ACCENT)
    # Foreground: the cut edge, a low lip of rock along the floor's front, its top below the floor.
    front("riscos_tea_cut_edge", -245.6, -240.2, 640.75, 641.15, 1.25, 1.55, tone=BODY)

    # ============================================================ 7.7 Los Burros
    # The two needles: each burro ledge is the near edge of the flat top of a needle of grey-tan
    # chalk 4 m wide standing on the arch's body; the top goes back 2 m behind the ledge (dull tan,
    # straw scattered on its west end). Their ledges and supports (skins): the white tops, the dark
    # undersides; straw painted on each ledge's west end where a kick lands you.
    skin("riscos_needle_top_a", -236.0, -232.6, 646.5, 650.0, tone=ROCK)
    skin("riscos_needle_top_b", -226.0, -222.6, 648.7, 652.2, tone=ROCK)
    back("riscos_needle_body_a", -236.8, -232.0, 645.0, 650.0, -1.3, -3.3)
    back("riscos_needle_body_b", -226.8, -221.8, 645.4, 652.2, -1.3, -3.3)
    # The three loads, each behind its burro on the back of its ledge with an iron hitching peg and a
    # frayed end of halter: four paint tins (two in the cableway's red, two in its yellow ochre); a
    # bundle of sawn posts painted ochre; a coil of grey haul cable 0.15 m thick. The first things on
    # the climb that belong to the cableway.
    A.deco("riscos_paint_tins", -248.8, R6, z=-1.8, size=(0.9, 0.45, 0.45), tone="#B8352A")
    hitch_peg(-246.6, R6)
    A.deco("riscos_post_bundle", -234.8, 650.0, z=-2.2, size=(1.8, 0.4, 0.5), tone="#C8962E")
    hitch_peg(-232.9, 650.0)
    A.deco("riscos_cable_coil", -225.2, 652.2, z=-2.2, size=(0.9, 0.9, 0.3), tone=IRON)
    hitch_peg(-222.9, 652.2)
    tuft(-232.7, 650.0, -2.9)
    # The standing hoist on the back of the tower's balcony at its west end: the same as the one on El
    # Balcon, standing: two lashed poles 4.3 m leaning out west over the gap toward the second needle,
    # a pulley block at the head and no rope (origin the middle of its two feet; the head 2.1 m west).
    A.deco("riscos_hoist_standing", -215.3, R7, z=-2.4, size=(2.8, 4.1, 0.6), tone=WOOD)
    # The scaffold's four legs (item 7g): raking struts in yellow ochre from the catwalk's posts down
    # to iron shoes in the needles' sides and onto the balcony's back, each meeting the rock under a
    # ledge, so nothing stands on a ledge you land on (also 7.10's).
    # (12-03, a7 art pass, 0b8bc02e: the framework's legs re-made, each on an iron shoe bolted to the rock it stands on;
    # the 7.7 leg upright on the arch's top with a knee brace from its own shoe (Parker: "make it connect to something,
    # like it is bolted onto rock"). Placed as their maker measured them: Top Dog Kit source/riscos_scaffold_wire.json.)
    for m, at, rot, sc, size in (("riscos_scaffold_strut", (-237.1, 649.99), -0.46, 0.968, (0.65, 12.88, 0.64)),
                                 ("riscos_scaffold_strut", (-225.5, 651.77), 19.24, 0.877, (0.65, 12.88, 0.64)),
                                 ("riscos_scaffold_strut", (-222.3, 652.45), -9.15, 0.786, (0.65, 12.88, 0.64)),
                                 ("riscos_scaffold_strut_short", (-212.1, 654.0), 6.13, 1.003, (0.65, 8.48, 0.64))):
        A.deco(m, at[0], at[1], z=-2.3, rot=rot, scale=sc, size=size, tone="#C8962E")
    A.deco("riscos_scaffold_knee", -238.3, 649.94, z=-2.3, size=(1.74, 2.86, 0.59), tone="#C8962E")
    # One short dead tree on the arch's body, behind the first kick.
    A.deco("dead_tree", -241.0, 649.7, z=-2.4, scale=0.4, size=(6.0, 8.0, 1.0), tone="bone")

    # ============================================================ 7.8 Viento a Favor
    # The horn (skin): a lone horn of chalk, its 3 m of flat top white, its sides slick; the snag on
    # it (skin): its stub with a strip of bark, the knot a round of pale end grain 0.4 across, the
    # bough's end a bigger one 0.5 across, worn smooth.
    skin("riscos_horn", -185.2, -181.8, 642.0, R7)
    skin("riscos_snag", -184.92, -182.25, 653.98, 659.85, tone="bone")
    # The horn's stalk: grey-tan chalk coming up out of the throat, wider at the bottom (4.4 m under
    # the top, 9 m at its foot); on the back of its top (carried back to z -2.6) the round's other
    # nest, a white streak down the stalk under it. The one thing of ours east of the tower.
    back("riscos_horn_stalk", -188.5, -179.5, 560.0, R7, BODY_FACE, -3.0)
    nest(-184.3, R7, -2.1, 1.2)
    # The snag's trunk, leaning back away from you out of the play space above the stub and going on
    # up to 6.4 m, grey-white (origin its foot on the horn's top, behind the stub).
    A.deco("riscos_snag_trunk", -182.55, R7, z=-1.85, size=(2.0, 6.4, 0.4), tone="bone")
    # The window's end of the round: a nest and a bone pile in the back of the upper window's east
    # mouth, 1 m further back than you can walk.
    nest(-205.0, R7, -2.0, 1.3)
    bones(-206.2, R7, -2.15)
    # The perch plank's pole bearer, out of the window's mouth under the plank (the bridge's bearer
    # at 0.75).
    A.deco("riscos_bearer_strut", -204.0, 652.535, z=-1.35, scale=0.75, size=(1.5, 1.42, 0.2), tone=WOOD)
    # Seven peg stubs up the body's east edge from the plank to the porch: the trail's way, gone.
    # (Above 656 the body is the tower top's, its face about z -1.8 there.)
    for y in (654.26, 655.46, 656.86, 658.26, 659.66, 661.06, 662.46):
        peg_stub(-203.1, y, z=(BODY_FACE if y < 656.0 else -1.8))
    # Two flags streaming west in the gust: 2.4 m at the back of the window's mouth; 1.6 m on the back
    # of the horn's top at its west end (moved 2.5 m west, clear of the snag and the bird's hover).
    flag(-203.4, R7, 2.4, east=False)
    flag(-184.8, R7, 1.6, east=False, z=-1.55)  # (12-03: on the stalk's top; at -1.4 it stood in the gap between the horn's back and the stalk)
    # The wind sock on the porch (where today's third flag is): on a post at the porch's back, red and
    # white bands, filling and pointing west into the porch in the gust (the kit's wind_sock, its eye
    # on the post's top; the kit's bunting_pole at 0.75 as the post, 2.4 m).
    A.deco("bunting_pole", -203.6, PORCH, z=-1.45, scale=0.75, size=(0.17, 3.2, 0.17), tone=WOOD)
    A.deco("wind_sock", -204.05, 664.96, z=-1.45, size=(0.99, 1.48, 0.42), tone=ACCENT)

    # ============================================================ 7.9 Chimenea de Roca
    # The tower's split top: THE WORKED EXAMPLE, the kit's ex_riscos_tower_top as the game piece
    # (skin; measured x -4.80 .. 5.12, y 0 .. 22.4, z -3.6 .. 1.2 about its origin, the course's
    # (-207.0, 656.0, 0): the foot of the chimney's middle on the play plane). The two fins and their
    # five white bands, the porch's ledge and its tooth, the west fin's standing top, the overhang
    # with its shadow painted, the small ledge with grass, the leaning slab, the broken tip, and the
    # body behind with the split's back wall (its one cut and one addition: item 7a here, and
    # a7_models.md section 1).
    A.deco("ex_riscos_tower_top", -207.0, 656.0, z=0.0, size=(9.92, 22.4, 4.8), tone=SLICK, skin=True)

    # ============================================================ 7.10 La Estacion Baja
    # The station's scaffold, moved back out of the play space (made in place): four square posts in
    # yellow ochre at x -237, -229.2, -220.7, -213 from the catwalk (663) to the deck (688); a ledger
    # under every plank you stand on (662.5 all along; 676.5 west of -220.5 under the stage; 671.5
    # from -220.9 to -208.4 under the platform; 682.45; 687.5 under the deck); red braces crossed in
    # the bays (x -237 .. -229.2 663 .. 676.3; -229.2 .. -220.7 and -220.7 .. -213 663 .. 671;
    # -229.2 .. -213 682.6 .. 687.3), NO BRACE behind the wheel or the long brace; an iron plate with
    # the pug's face at every joint; each plank deck the near edge of a floor going back 1.4 m onto
    # its ledger (z -1.25 .. -2.6). Its legs are 7.7's struts.
    back("riscos_scaffold", -237.4, -208.2, 662.2, DECK, -1.25, -2.8, tone="#C8962E")
    # The pylon head, moved back out of the play space onto the west fin's body (the kit's; item 7f).
    A.deco("pylon_head_low", -214.2, 672.0, z=-2.0, scale=0.75, size=(8.3, 4.98, 0.89), tone="#B8352A")  # (12-16: clear of the stack, standing on the platform, its sheaves in the rope's plane)
    # The wheel's bay closed at the back with plain ochre boards, so the red rim reads against one
    # flat colour; in front of them on the wheel's axle, 2 m behind it, a plain grey drum 5 m across
    # with the haul cable round it (why the wheel turns: item 8, it follows the wheel); the axle in an
    # iron bearing under a pug plate on the scaffold's third post.
    # (12-16: the backboard is out: a flat ruled square; the red rim reads against the sky and the open frame)
    A.deco("riscos_wheel_drum", -220.2, 675.0, z=-2.0, size=(5.0, 5.0, 0.6), tone=IRON)      # origin: its axle
    A.deco("riscos_axle_bearing", -220.2, 674.5, z=-2.45, size=(1.0, 1.0, 0.3), tone=IRON)
    # The haul cable (one piece, made in place): black, greased, 0.15 m thick and taut, 2 m behind
    # you: from biome 8's pulley at the foot of the station's end frame (r 0.4 at (-233.0, 688.6), page
    # 8.1: from there the cable goes on up the frame to the wind engine, a8_dress's piece) down over the
    # pylon head's first sheave, round the top of the drum ... the bottom of the drum, over the second
    # sheave and back up to the pulley; the two long runs side by side, never crossing, about 5 m over
    # the brace, the short ones 2.5 m over the platform. Corners of its road: (-233.2, 688.25) -
    # (-213.4, 677.5) - (-220, 677.5) / drum / (-220, 672.5) - (-211.4, 676.5) - (-211.0, 677.5) -
    # (-232.8, 688.95) (pages 7.10, 7 to 8 and 8.1).
    # (12-16: re-cut, dark and matte, tangent to each wheel: the pulley, the pylon's east sheave, the drum, the pylon's west sheave)
    A.deco("riscos_haul_cable", -224.7, 672.35, z=-2.0, size=(22.54, 16.58, 0.12), tone="back3")
    # 7.10's running tags (never built till now): six on the loop, riding it (E5 belt)
    run = [math.dist(a, b) for a, b in zip(HAUL, HAUL[1:] + HAUL[:1])]
    for i in range(6):
        left, k = (i + 0.35) / 6.0 * sum(run), 0
        while left > run[k]:
            left, k = left - run[k], k + 1
        (xa, ya), (xb, yb) = HAUL[k], HAUL[(k + 1) % len(HAUL)]
        t = left / run[k]
        x, y = round(xa + (xb - xa) * t, 3), round(ya + (yb - ya) * t, 3)
        A.deco("riscos_haul_tag", x, y, z=-2.0, size=(0.31, 0.465, 0.61), tone=WOOD)
        A.follow("riscos_haul_tag", (x, y), None, "belt", within=0.05, path=HAUL, speed=0.7, at=round((i + 0.35) / 6.0, 4))
    # Along the back of the old catwalk: the trail's handrail of lashed poles, 1.1 m high, unpainted,
    # one rag of bunting; against it a stack of ochre posts carried up and never used; and the
    # platform's missing board lying on the catwalk below the gap.
    A.deco("riscos_trail_rail", -225.0, CATWALK, z=-2.45, size=(23.2, 1.15, 0.15), tone=WOOD)
    A.deco("riscos_post_stack", -227.0, CATWALK, z=-1.9, size=(2.8, 0.45, 0.6), tone="#C8962E")
    board(-213.95, CATWALK, -1.6, 1.3, rot=4.0)
    # The long brace (skins): one of the scaffold's own braces, 0.3 m, in the cableway's red, matte,
    # worn to bare honey wood along its top; its head bolted to the deck's end beam through an iron
    # plate with the pug's face (the rotten middle is item 8's).
    skin("riscos_brace_foot", -231.47, -228.88, 677.22, 680.87, tone=WOOD)
    skin("riscos_brace_head", -235.92, -232.67, 682.86, 687.48, tone=WOOD)
    # Foreground: the scaffold's front west post, 0.3 m, from the catwalk up to the deck's underside,
    # at the frame's west edge in front of air nobody climbs through, 1.4 m clear of the brace's head.
    A.deco("riscos_front_post", -236.76, CATWALK, z=1.0, size=(0.48, 24.5, 0.4), tone="#C8962E")  # (12-03, a7 art pass f3c523ab: in its iron shoe on the catwalk plank's west end, up to the deck's underside; its old foot stood on nothing)
    # top under the deck's underside, 687.5; it stopped 10 cm short, note 215)

    # ============================================================ 7 to 8: the low station
    # The last chalk (skin): the plug at the deck's west end, dry and matte, a grass tuft on its back;
    # the deck's first plank cut to fit against it; above it the face is dark scree (biome 8's).
    skin("riscos_chalk_plug", -253.0, -250.0, 686.0, DECK, tone=ROCK)
    tuft(-251.7, DECK, -1.28)
    # The station house, moved back to stand 2.5 m behind you under biome 8's real roof (x -251 ..
    # -237.6; its skin `tele_roof_low` carries the tin back to the ridge), no roof and no post of its own
    # (note 77; page 8.1): the kit's cable_station_low RE-MADE as a board house 12 m wide (x -250 ..
    # -238), 6.0 m at its back wall and 4.9 m at its front under the roof's slope, board walls in the
    # greyed red below bare grey boards, dark windows and door, NO CREAM.
    A.deco("cable_station_low_tele", -244.0, DECK, z=-4.0, size=(12.0, 6.0, 3.12), tone="#9A5A4C")
    # The deck's planks carried back to its door: honey planks 0.3 m wide, two rows of nail heads,
    # sawn square and nailed.
    back("riscos_deck_back", -250.0, -236.0, 687.5, DECK, -1.25, HOUSE_FRONT, tone=WOOD)
    # What carries the deck: a ledger under its planks, two raking struts in yellow ochre from the
    # ledger down to iron shoes in the face, a pug plate at each strut's head (made in place: the
    # ledger x -250 .. -236 at 687.05 .. 687.35; struts (-244, 687.05) to (-250.8, 681.4) and
    # (-239, 687.05) to (-247.6, 679.5)). The scaffold's west post is under its east end.
    A.deco("riscos_deck_frame", -243.85, 679.3, z=-2.3, size=(12.9, 8.41, 0.48), tone="#C8962E")  # (12-03, 0b8bc02e: back on its post, its struts bolted to the face)
    # The cold lantern, moved back to hang on a bracket beside the house's door: not lit (the last lit
    # lantern was the tea cave's). The kit's mine_lantern_bracket (origin its plate on the wall, the
    # strap +x, the hook 0.42 along) and lantern_cold hanging from its hook.
    A.deco("mine_lantern_bracket", -243.4, 689.5, z=round(HOUSE_FRONT + 0.03, 2), size=(0.48, 0.15, 0.06), tone=IRON)
    A.deco("lantern_cold", -242.98, 689.02, z=-2.3, size=(0.28, 0.48, 0.28), tone="gold")
    # The wind sock on a post 3 m tall at the deck's back west corner: the same sock as the porch's,
    # pointing east and staying there, full (flipped; the kit's bunting_pole at 0.9375 as its post).
    A.deco("bunting_pole", -249.2, DECK, z=-2.3, scale=0.9375, size=(0.17, 3.2, 0.17), tone=WOOD)
    A.deco("wind_sock", -248.75, 689.56, z=-2.3, size=(0.99, 1.48, 0.42), tone=ACCENT, flip=True)
    # The line of pennants: the town's bunting from the station's end frame (its west leg, biome 8's)
    # out to a pole on the scaffold's top ledger, 2 m back and well over every hand (two of the kit's
    # 6 m units, tiled, at about 1.01; each unit's cord ends at y 0.68 above its origin), all pointing
    # east. (It was tied to the old house's east gable, which now stops 1.6 m further west.)
    A.deco("bunting_pole", -224.0, DECK, z=-2.3, size=(0.17, 3.2, 0.17), tone=WOOD)
    p0, p1 = (-235.9, 693.6), (-224.0, 691.0)
    rot = math.atan2(p1[1] - p0[1], p1[0] - p0[0])
    s = math.dist(p0, p1) / 12.0
    for t in (0.25, 0.75):
        mx, my = p0[0] + (p1[0] - p0[0]) * t, p0[1] + (p1[1] - p0[1]) * t
        ox, oy = mx + math.sin(rot) * 0.68 * s, my - math.cos(rot) * 0.68 * s
        A.deco("pennant_line", round(ox, 3), round(oy, 3), z=-2.3, rot=round(math.degrees(rot), 2), scale=round(s, 3), size=(6.0, 0.68, 0.02), tone=ACCENT)
    # Foreground: one painted post in front of the deck's west end, from below the frame up to just
    # under the deck's top, in front of the air under the deck where nobody is (biome 8 counts on it).
    A.deco("riscos_front_post_short", -249.4, 681.0, z=0.5, rot=-21.19, scale=1.07, size=(0.65, 6.68, 0.64), tone="#C8962E")  # (12-03, 0b8bc02e: a raking prop on the west face's step; it hung over 32 m of air)
