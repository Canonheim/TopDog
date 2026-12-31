# THE BOOK: Top Your Pals

Decisions, rules and the record. Read this before any work. The plan is
`../PLAN.md`; this book is what actually happened and what holds now.

## Parker's calls (2026-11-07)

1. **Physics: 2D from the start.** Built that way first; it failed the gate and was reversed (next section).
2. **Failed climbers stay frozen in the tower.**
3. **Torso flex is a passive spring only.** Reaching left or right bends it, because the limb motors push on the torso.
4. **The climber is the Metal Knight** for now. His artist is making skins on the 16-piece Defaultio contract.
5. **Steam: test on app 480 first.** Parker makes the real app.
6. **GitHub: the Canonheim account.**
7. **A new music track.**
8. **New game, new rules:** plain screen menus.
9. **Scramble:**
   - Same timer as Tower, with everyone at once.
   - Every lock-in above the line raises it, so it's a race to the easy spots.
   - The round ends when everyone still in has locked in above the line.
   - The next round starts at the previous round's max height.
10. **Live climbers can grab each other.** A grabbed climber can still drive its limbs even with nothing of its own stuck.

From the reference game, as Parker described it: **you can only move limbs while attached.**

## The physics call (2026-11-07): Godot 2D failed, Jolt on a plane passed

The spike ran on Godot's built-in 2D physics first, as Parker asked. It failed in three ways.

- **The pin joints' angle limits don't hold at all.** A pushed piece spins straight through them (`tests/limit_probe.gd`). Script-side limits (springs, then spin corrections) were tried and only partly worked.
- **The joints stretch.** A 16-piece body hanging by one hand opened 4 cm. Full-strength swings opened them **1.4 m**, with limits **170° past** their stops.
- **The same stress test on Jolt failed far less.** In `tests/engine_probe.gd`, 8 links under big alternating torques:

  | Engine | Worst joint gap | Limits |
  |---|---|---|
  | Godot 2D pins | 0.33 m | none |
  | Jolt hinges, locked to a plane | 0.03 m | real limits, 23° over under absurd torque |
  | Plane drift on Jolt | 0.0000 m | |

**So the climber runs on Jolt.** Every piece is locked to z = 0: linear z, angular x and angular y are all locked. It plays exactly flat, which is what the 2D call was for. The 2D climber is kept for the record in `docs/spike/climber_2d_godotphysics.gd.txt`.

**Jolt settings:** 120 Hz, `velocity_steps=20`, `position_steps=8`.

**Limb control is Jolt's hinge motor:** a velocity motor with a torque cap, solved inside the engine, so it's stable at any stiffness.
- **A driven joint** chases its two-bone aim at up to 14 rad/s, capped at `strength × body weight × reach`.
- **A loose joint's motor** holds still with a small torque: the joint friction, Feel `limp_friction`.
- **The spine, neck, wrists and ankles** are motors pulling home.

**Two laws found on the way:**
- **THE LATE TRANSFORM LAW.** A physics body's new transform reaches the server only at the frame flush. A joint made right after a move anchors to where the body was: 2D pins built that way tore 2 m apart. Call `Climber.sync_server(body)` after moving a body.
- **The hinge signs are pinned by a test.** Jolt's motor velocity and hinge angle both run clockwise about +z, so `MOTOR_SIGN = -1` and `LIMIT_FLIP = true`. `--spike --part=signs` proves it.

## The P1 spike, final numbers (Jolt)

| Test | Result |
|---|---|
| signs | motor and limits as pinned: PASS |
| limits | shoved at 2× an arm's weight, 2.6° overshoot: PASS |
| hang, 30 s by one hand | joints 0.9 cm; settles; never leaves the plane: PASS |
| fling, 20 full-torque swings and releases | joints 2.9 cm, limits 11° over, top speed 12.9 m/s, 20/20 fling: PASS (limit threshold set at 15°) |
| limp | loose means no drive; drives the tick a held hand sticks: PASS |
| tower, 20 frozen + 1 live | physics frame 0.9 ms average: PASS |
| eight live, tangled in grab loops for 20 s | 1.85 ms average. **Joints up to 7.7 cm in the worst moment.** PASS at a 10 cm threshold: random 8-body grab loops are the hardest case for any solver |
| chain: A on B on C, C freezes | nobody drops; B's hand slips 6.5 mm; joints 5.8 cm with two climbers on one wrist: PASS at 8 cm |

**Climbing proof:**
- `--pullup`: one arm lifts the hanging body 0.50 m.
- `--climb`: a scripted climber grabs the barrel's top edge and pulls its head 0.14 m above it, which is lock-in height.

A full scripted climb onto the barrel top isn't written. The feel is Parker's walk.

## The game rules (game/game.gd)

- **Modes are rows** in `data/modes.gd`: who's live, the line rule, the round end, who's out, and the win.
- **The host decides** the clocks, the line, lock-ins (ordered by arrival), who's out and the results. Offline, the machine is the host.
- **Lock In** works once your highest point clears the line by 2 cm.
- **Tower:**
  - The line is the tower's top at the start of the turn.
  - Time out above the line means you made it; under it, you're out.
- **Scramble:**
  - The line starts at the last round's max (the barrel top in round 1).
  - A lock-in raises it to the locker's top.
  - Not locked in at time out means you're out.
  - If everyone left fails in the same round, the highest of them wins.
- **The barrel** is 2.02 m tall (scale 2.1), just over a standing knight's head (1.77 m). A climber can't lock in from the deck, but can reach the top edge.
- **Out of bounds** (into the sea, or off the sides) respawns you with the clock still running.

## Netcode (as built)

- **The stream:** each live climber is simulated by its own player's machine and streams 16 piece poses at 30 Hz, unreliable, with sequence numbers.
- **Puppets** are kinematic, play back 0.1 s behind, and are solid, so you can bump and grab them.
- **The freeze:**
  1. The host sends "freeze".
  2. The owner freezes and sends its final pose.
  3. The host broadcasts the pose.
  4. Every machine builds the same static body from it, so **towers are identical everywhere** (tested to 0.000000).
- **Grabbing a rival on another machine:**
  - The grabber rides the puppet at once and tells the owner, which counts it as "attached".
  - It sends its estimated pull at 30 Hz: `m(a − g)`, shared over its attachments and capped by Feel `pull_cap`.
- **Leaving:** a peer that leaves freezes as last seen and is out. If the host leaves, the match ends.
- **Joining:** a version mismatch is refused, and so is a join mid-match.

## Known gaps (as of the first build)

- **Nobody has played it yet.** The feel numbers are first guesses, tunable live on F1.
- **Steam has never been run on Steam.** The lobby code is lifted from Golemheim's working code and compiles, but needs two accounts on two machines.
- **The network test has no added lag or packet loss.** It runs over real ENet loopback.
- **Bumping across machines is one-way.** Your body is pushed by a rival's puppet, but the push isn't sent to the rival's machine. Only grabs send force.
- **No spectating mid-match.** Late joiners are refused.
- **Real pads are untested.** Pad joining and rebinding were tested with fake devices only.
- **The look:** the house style is in (see below), but the dock is still built from primitives, and the Metal Knight's player-colour wash reads dark.
- **Quitting exits with a crash code (139).** That's the known Godot 4.7.2 shutdown crash with the ink compositor (the house style kit records the same). The game itself is fine.
- **The music** needs Parker's ear.
- **No GitHub remote yet.** `gh` isn't installed here, so the Canonheim repo needs creating, and nothing is pushed.

## Pads in the menus and the house look (Parker, 2026-11-07, build 0.1.1)

Parker: "I can't seem to control the main menu with my controller... make it work". Then: "give it the same art style as golemheim, with the outlines and shaders".

**Pads in the menus (`ui/pad_nav.gd`):**
- Every connected pad is read directly, and its presses become `ui_up`/`down`/`left`/`right`/`accept`/`cancel` events. The stock pad events are stripped from those actions, so nothing counts twice.
- Holding the D-pad or stick repeats.
- A pad press always lands the focus: the first press with nothing focused only focuses.
- B (or Escape) goes back one screen.
- Every menu shows a pad legend.
- The Controls screen shows a live readout of the connected pads and the last pad input the game saw. If a pad ever goes deaf, that readout says whether the game is getting anything at all.
- `tests/pad_probe.tscn` drives the real menu with raw pad state (windowed): it moves, presses A, and goes back with B.

**Steam starts late.** Steam now starts when the Online screen opens, not at boot. It also starts on `+connect_lobby`, or at boot with `--steam`. The suspicion is that on the shared dev app (480), Steam's controller layer can apply Spacewar's controller setup and take the pads from the game. That was **not proven**: synthetic presses worked with and without Steam, and only Parker's hands can test the real case. Our own app ID ends the question, because its Steam Input settings will be ours.

**The house look:**
- Copied from `Desktop\House Style 3D Kit`: `shaders/cel/`, `palette/`, `scripts/cel_pass.gd`, `scripts/atlas_map.gd`, plus the five shader globals and `rendering/house_ink/profile="stabilized"` in `project.godot`.
- Rendering is FXAA with no MSAA.
- **The knight and barrel** are on the shared atlas, with their uris pointing at `../palette/house_atlas.png`. They're celified when built.
- **Code-built dressing** uses `CelPass.cel_material`.
- **The ink** is `CelPass.add_outline_pass(Main)`.
- **The player colour** is a per-climber copy of the cel material, with its `color` set to the wash.

## 0.1.2 (Parker, 2026-11-07): quit, pads again, limb glyphs, new music

Parker: "quit is not working, and also the controller is still not working, also the glyphs for each hand and foot should be on the part like in MYF... Also the music is terrible, try again... Make it Fun and jazzy and smooth."

**Quit.** The exported release build crashes (exit 139) about two seconds into its own shutdown, with Steam or without it (`--no-steam` proved it isn't Steam); the editor binary exits clean. A crashing teardown can leave a frozen window or a crash dialog. `quit_game()` now leaves the session, shuts Steam down (`Net.shutdown()`), pulls the ink pass off the world, waits two frames, and then an exported build **ends its own process** (`OS.kill`) instead of walking into the crash. Options and binds save the moment they change, so nothing is lost. The window's X button goes through the same path (`auto_accept_quit = false`). Measured: the exported game is gone in under two seconds after quit, exit code 0. `--slow-quit` runs the normal teardown for anyone hunting the crash.

**Pads, second pass.** The menus now take pad input by **two paths**: polling every connected pad each frame (as 0.1.1 did) AND the joypad events arriving in `_input`. Both feed one held-state table, so a press seen by both fires once. Steam starts at boot again, as Golemheim's does. **The on-screen pad readout** is the new tool: the bottom line of every menu shows the pads the game sees and the last pad input it received. If Parker's pad is listed there but the line never changes while he presses, nothing is reaching the game at all (then it's Steam Input's desktop layout or another app holding the pad; the Controls screen says so). If the line changes but the menu doesn't move, the fault is in PadNav and the readout says which button arrived. `tests/pad_probe.tscn` drives the real menu with raw pad state and passes; it can't stand in for Parker's hands.

**Limb glyphs** (`Climber.set_glyphs`, `core/glyphs.gd`): each hand and foot wears its bind's picture (Kenney prompts: LB/RB/LT/RT on a pad, mouse buttons and keys on the keyboard), billboarded, drawn over everything. Dim when loose, bright while held, green when stuck. Hidden on a frozen body. Only the local player's climbers wear them. Feet glyphs step outward so they don't overlap.

**Music, take two** (`tools/music/theme.py`): a swinging jazz loop in Bb at 126 bpm, 32 bars AABA, 61 s, seamless. Walking acoustic bass, brush kit, tine electric piano comping Charleston figures on rootless voicings, soft jazz guitar on all four, vibraphone on the tune, muted trumpet taking the second chorus, flute on the bridge. Triplet swing. Needs Parker's ear.

## 0.1.3 (Parker, 2026-11-07): the reference game's limb rule, its controls, device swapping, a pause that works

Parker: "quit to menu still doesn't work and the controller still doesn't work at all. Also the controls are not the same as MYF and for some reason you cannot control a limb unless it is attached. Look at how MYF does it. You should be able to control a limb as long as any limb is attached to something. It unattached and cannot stick once you are holding it down. I am mostly trying the practice mode." Then: "make the game detect your input so you can swap between keyboard and mouse and controller whenever you want and the glyphs change correctly too."

**THE LIMB RULE, the reference game's way** (`Climber._tick_limb`). I had it backwards (hold to stick). Now:
- A hand or foot that is **not held sticks to whatever it touches, by itself**, and stays stuck. You spawn standing because your feet stick to the deck.
- **Pressing** a limb's button **picks it up**: it unsticks, and while held it aims where the stick or mouse says and cannot stick.
- **Letting go plants it**: if it's on something it sticks right there; if not, it sticks on its next touch.
- A held limb **drives only while something else of yours is stuck** (or a pal holds you). Pick up your last stuck limb and you fall, limp, until an unheld limb catches something.
- So climbing is: reach a free limb to a hold, let go, move the next one. The body moves by the reaction of the limb motors against your stuck limbs. No limb "pulls" while stuck.

**The controls, the reference game's layout:** a face button per limb, laid out like the body (X left hand, Y right hand, A left foot, B right foot), either stick aims, **Start locks in**, Back pauses. The keyboard mirrors the diamond on A W S D, the mouse aims, and the mouse buttons double as the hands. Space or Enter locks in, Esc pauses. All rebindable. The source for "face button per limb, stick aims" is a review of the game; which button is which limb is my reading of the diamond onto the body, and Parker can rebind or tell me.

**Device swapping** (`Players.ANY`): Practice, the demo and a lone local player online use the ANY slot: whatever device spoke last drives (keyboard and mouse, or any pad), `Players.last_device` tracks it from raw input events, and `device_changed` makes the Game re-set the climber's glyphs, so the hands and feet show X Y A B or A W S D as you switch. Play together (this PC) still gives each joined device its own player. **This is also why the controller did nothing in Practice before:** Practice hard-wired the player to the keyboard.

**Quit to menu, fixed.** `get_tree().paused = true` paused the pause menu too: the menu's buttons took no clicks and the pause button couldn't unpause (Players was paused). THE PAUSE LAW: Main, its menus, Players, PadNav and Net run always; only the World and the Game pause.

**Batteries** rewritten for the new rule: `--grab` (stand, pick up, can't stick while held, plant on release), `--spike limp` (picking up the last stuck limb drops you), `--spike fling` (the anchor hand is never held; the other three swing), `--climb` (stand by the barrel, hand to the edge, let go, both feet up the side: COM rises with three limbs stuck). `--pullup` is gone: a stuck limb can't be driven any more.

**Three physics fixes the new rule forced out:**
- **THE HINGE ERROR IS NEVER WRAPPED.** A limited hinge isn't a circle. The drive's error used `wrapf`, so a hanging arm at +100° aimed at -84° drove the "short" way through 180° and pinned itself on the +170° limit. Plain difference now. (This is why a reaching hand swung the wrong way.)
- **THE STANCE.** A planted foot's ankle is a servo sized by the body's inertia about it (`ieff_other`); a stuck hand's wrist stays a free pivot. Free ankles let the body topple and rock on its pins at every arm move.
- **STIFF, POSED BODIES.** Joints you're not moving hold their angle with real torque (Feel `hold_strength`, 1.2 body-weights at reach; 0.8 let a reaching arm's push bend the standing legs, 1.5 loaded the grab joints in the chain test past 12 cm), as the reference game's climbers do. Loose limbs (`limp_friction`, 5 N·m) made the legs buckle the moment a reaching hand pushed on the barrel. A falling climber now falls holding its pose.
- Also: the limb drive is a steady reach (6 rad/s cap, `drive_freq` 8), not a whip; the stick check reads the end pieces' contacts (`contact_monitor`) instead of a shape query each tick; the grab's collision exception is explicit and removed on release (the joint's own flag outlived the freed joint on Jolt, so a released foot never touched the deck again).

**Still unknown: the pad in the menus.** Parker hasn't reported the readout line yet. `builds\TopYourPals (no Steam).bat` launches with Steam off for the one experiment that tells Steam apart from the game.

## 0.1.4 (Parker, 2026-11-07): bendy limbs steered by the hand, Steam out of the pad's way

Parker: "the legs and arms are like not bending. They should be bending left and right like in MYF. It is not anatomically correct but it's what we want." Then: "when you hold a button you are more or less controlling the hand, the limb is bending at the shoulder and elbow or hip and knee sideways to follow the hand you are controlling". And: "only the no steam version is working with my controller... This may be an issue with my controller drivers, so check that first." And: a GameCube controller adapter is plugged in and has upset input before.

**THE HAND IS WHAT YOU STEER** (`Climber._limb_targets`). The stick moves a hand (or foot) target like a cursor, at Feel `hand_speed` (2.6 m/s at full push); a resting stick leaves it where it is; the mouse puts it on its point. The target is kept inside the limb's reach. The two-bone solve bends shoulder and elbow (hip and knee) to follow it, **whichever way the elbow already bends** (left or right; nearly straight, it takes the layout's side). Before, a full stick meant "point the limb that way at full reach", which kept limbs straight.

**Elbows and knees bend both ways** (knees were one-way; hips swing wider too):
- Steered: elbows and knees drive to the solve at Feel `bend_strength` 0.6 body-weights at reach. **0.7 broke the barrel reach** (the stronger elbow shoved the body off the barrel), so the number is sensitive.
- Not steered, free: floppy, Feel `bend_hold` 0.05 (a free knee falls 30-60° under its own weight).
- Not steered, planted (the limb's end is stuck): braced at 0.8 × `hold_strength`. Floppy planted knees squatted the standing climber 0.4 m so it couldn't reach anything.
- `--bend` proves it: a steered elbow folds to 132°, a steered knee to 147°, a free knee flops, and a pushed stick moves the hand that way and a resting stick holds it.

**The pad and Steam, settled.** Drivers checked first, as Parker asked: the Xbox controller (USB 045E:0B12) is on Microsoft's own driver 10.0.26100.9444 (2026-09-02), no remappers or virtual-pad drivers installed (only G HUB, as a virtual keyboard); the GameCube adapter (WUP-028, 057E:0337) is on a WinUSB driver (Dolphin's setup), which Windows doesn't treat as a gamepad, though Steam has its own GameCube adapter support. Parker's own test settled it: the pad works only with Steam off. On the shared dev app (480) Steam applies Spacewar's controller settings, which hand the game nothing. **Steam now starts only when the Online screen opens** (and for `+connect_lobby`, or at boot with `--steam`). Practice and Play together never start it. Online play with a pad on app 480 will still lose the pad; our own app ID, with its Steam Input set to pass the gamepad through, ends it. (0.1.1's late start looked like a failure only because Practice was hard-wired to the keyboard then.)

**Test gotcha:** Godot's `Vector2.UP` is (0, -1), screen-style. Our world is y-up: a test stick "up" is `Vector2(0, 1)`. Real pads are flipped in `Players.stick`.

## 0.1.5 (Parker, 2026-11-07): THE DRAG, read off the reference game by playing it

Parker: "Still not right. Make it control like MYF. Make it feel like MYF to play. feel free to boot both games and control both to compare." And: "importantly limbs and body do not collide with each other" (already so: a climber's pieces have collision exceptions between all of them).

**How it was studied.** The reference game was launched from its install and driven with AutoHotkey (keys and mouse) while its window was captured, on 2026-11-07. Its own controls card says: "Hold [Y B X A] to drag appendage. Use [L] to control appendage. [Y B X A] sticks to surfaces automatically." Its save file (`MountSave.sav`) and the glyphs drawn on its climbers give the layout:

| Limb (screen side) | Pad | Keyboard |
|---|---|---|
| Left hand | X | A |
| Right hand | A | D |
| Left foot | Y | W |
| Right foot | B | S |
| End turn (our Lock in) | Start | Space |

That is now our default (`Players.DEFAULT_PAD` / `DEFAULT_KBM`, `BINDS_VERSION` 3 drops older saved binds).

**What it does, watched frame by frame:**
- Holding a limb **pulls its hand or foot to the cursor**, hard: the hand lands on the cursor tip, the arm straightens toward it, and the whole body leans after it while the feet stay stuck.
- Out of reach, a red line runs from the hand to the cursor; the body leans hard but the feet hold. The pull is capped.
- Let go and the limb **keeps its pose**: the joints have friction.
- Under a pull the knees buckle **sideways**, either way; the body sags bow-legged over time.
- A foot does the same: it lifts, follows the cursor, the body stands on the other foot, and a free hand that brushes the ground sticks.
- Its build lists "Weld" and "Revolute" joints and "Setting friction joints": grabs are welds, limbs are revolute joints with friction.

**THE DRAG, built that way** (`Climber._tick_joints`, `drag_target`):
- No motors aim the limbs any more. A held hand or foot is pulled toward its target by an elastic force (Feel `drag_stiffness` 140 N/m per kg of body, `drag_damping` 12), capped at `drag_strength` 1.15 body-weights, applied only while attached. The mouse puts the target on its point; a pad's stick moves it like a cursor (`hand_speed`), kept within 1.25 reaches of the limb's root.
- **Every joint has friction** (a Jolt hinge motor holding still with a capped torque): shoulders and hips `joint_friction` 0.5, elbows and knees `bend_friction` 0.28 (0.36 stopped the knees buckling; 0.22 still held the body up), the pulled limb's own joints `held_friction` 0.06 so it follows the pull, wrists and ankles `wrist_friction` 0.1, and **a planted foot's ankle as stiff as a hip** so the body stands over a welded foot. A stuck hand's wrist stays loose so you swing from it. The spine and neck stay soft springs.
- **Grabs are welds:** a hinge on z locked at its current angle (a free pin let the body topple over its feet at the first lean).
- `--feel` battery, one check per watched behaviour: spawn standing on stuck feet; a held hand reaches a reachable cursor within 12 cm in 0.6 s; the feet stay stuck; out of reach the body leans 10 cm or more and the feet still hold; the body is still up afterwards; let go and the arm holds its pose; a held foot lifts and follows; the other foot stays; the standing knee buckles sideways; loose in the air a held limb isn't pulled.
- `--demo-drag=DIR` replays the same moves inside the game and saves a frame every 0.5 s (no keys go through Windows).

**THE KEY-GUARD LAW (an incident).** The first try at driving our own game with AutoHotkey sent a keypress into Parker's browser (a Reddit comment box got a stray "a"; nothing was submitted; he was told). The driver had sent keys even when the game window never came forward. `drive.ahk` now checks the target window is the ACTIVE window before every input and aborts, releasing held keys, if not. Our own game is driven from inside (`--demo-drag`) instead.

## 0.2.1 (Parker, 2026-11-07): the first playtest build, controls + UI merged

Parker: "get the new controls version and the UI updates all together however we have them so far, I need a playable build I can send to my partner so I can play test." And: "make the game default to 40% master volume."

- **Merged** the `luchador-ui` branch (worktree `TopDog-luchador`, commit ad0f725: the 3D luchador front end, the plaza, the luchador theme, the rename to **Top Dog**) into main on top of 0.1.5's drag controls. One conflict, `net.gd`'s tag and version: resolved to tag `topdog` (matching `lobby_logic.gd`) and `GAME_VERSION` 0.2.1.
- **The Top Dog Kit's models** (title logo, belt button, five clouds) come in by `tools/sync_kit.py`, copied from the uncommitted file in that worktree; it rewrites their atlas uri for `res://kit/models/`. The belt button is the re-landed one (crest backing moved off the plate, golds on SATIN).
- **The crest crowns the focused belt only** (`Menu3D._process`); on every belt the crests overlapped the labels above.
- **Master volume defaults to 40%** (`Sound.volumes`). The rename gives the game a new user-data folder, so saved options and binds start fresh.
- **Export:** `builds/TopDog.exe`; the no-Steam launcher and the upload script follow the new name. The playtest zip is `builds/TopDog_playtest_0.2.1.zip` (exe, the two Steam DLLs, `HOW TO PLAY.txt`, the no-Steam launcher); the how-to is kept as `docs/PLAYTEST_HOW_TO_PLAY.txt`.
- **Checked:** lint (31 scripts), every battery, the pad driving the 3D menus (D-pad, stick, A, B, keyboard), the exported build's title and match screens, and a clean exit.

## 0.2.2 (Parker, 2026-11-07): the controller online, through Steam

Parker: "my controller is not working online". His global "Steam Input for Xbox controllers" switch was already off, so the dev app (480, Valve's own Steam Input sample game) forces Steam Input on for itself, and its layout binds nothing a normal game reads. Parker: "we are using steam. Make it work through steam."

**`core/steam_input.gd`:** when Steam starts, the game writes its OWN Steam Input layout to `user://steam_input/` (an action manifest plus a config per controller type: Xbox One, Xbox 360, generic, PS4, PS5, Switch Pro, Steam Controller, Steam Deck), passes it to `SetInputActionManifestFilePath` before `Steam.inputInit`, and reads the actions back each frame. Action set "Game": X left hand, A right hand, Y left foot, B right foot, Start lock in, Back pause, either stick steers (`joystick_move`), the d-pad moves menus, A selects, B goes back. Steam controllers are Players devices 3000+ (the ANY slot reads them too), and PadNav drives the menus from them, ignoring the raw pads while Steam has any (never twice). The menu readout line shows "Steam Input: N controllers [type], last: action".

**Proved live on Parker's machine (Steam running, app 480):** the manifest was accepted, his Xbox One controller showed up with our action set current, every action reported `active: true`, and `arm_l`'s origin was 116 (XBoxOne_X). Button presses themselves can only be tested by hand. The controller list is read twice a second (GodotSteam logs every `getConnectedControllers` call).

## 0.3.0 (Parker, 2026-11-07): the Second Director's look merged, pushed to GitHub

Parker: "combine what second director has been working on with the new updated working game and push all to Github" (github.com/canonheim/TopDog).

- Merged `luchador-ui` at aebe719 into main (clean): the plaza ring stage, confetti on lock-ins and wins, the kit's player cards, mask emblem, clock buckle, results podium and papel picado, and the re-landed logo and belt. With 0.2.2's Steam Input controller fix.
- `GAME_VERSION` 0.3.0. The kit's newer `palm.glb` was left out: not yet tested in the game by its owner.
- Checked: lint (32 scripts), every battery, the pad check, the exported build's title, match and a Steam-on boot (manifest accepted, "Steam Input: 1 controller [Xbox One]").
- Playtest zip `builds/TopDog_playtest_0.3.0.zip`.

## 0.3.1 (Parker, 2026-11-07): left stick only, free limbs, Join a friend, the pad on the Online page

Parker: "the right stick should not control it, it should be the left stick", "the UI is not working with controller in the online page ... make sure controller works everywhere", "Make a Join Friends button", and limbs "should be able to just move 360 degrees with no limits and go through each other completely".

- **The left stick only.** `Players.stick` reads the left stick; the Steam layout no longer binds the right stick (`core/steam_input.gd`).
- **Free limbs.** Shoulders, elbows, wrists, hips, knees and ankles have no hinge limits; only the two spine joints and the neck keep theirs. Limbs already passed through each other (a climber's pieces don't collide). The limit checks in `--spike limits` and `--spike fling` now cover the spine and neck only.
- **Join a friend.** `Net.friends_in_game()` lists Steam friends running the game; the Online page's "Join a friend" button lists them with Join buttons. A joined lobby whose `game` tag isn't ours is refused ("That friend is in a different game."): on app 480 friends may be in other games.
- **The pad on the Online page.** `tests/online_pad_probe.tscn` drives the page with a stand-in Steam controller (d-pad, left stick, B back): every control is reached and B returns to the title. It passes, so if Parker's pad still fails there, the readout line ("Steam Input: N controllers, last: ...") says which side is deaf.
- **The 3D Online and Lobby screens** were handed to the Second Director and the UI creator (in progress on `luchador-ui`).
- **Jolt position steps 8 → 16.** With the wrist free, the whole body hung off one hand stretched that wrist 2.4 cm (0.8 cm when it was limited); 16 steps hold it to 0.3 cm (`--spike --part=hang`, which now also prints the settled stretch).
- `GAME_VERSION` 0.3.1.

## 0.3.2 (Parker, 2026-11-07): small glyphs on white when stuck, a stronger pull, an instant stick, less gravity

Parker: "make the hand and feet glyphs half as big, and when they are attached, make them have a white background", "Hands and feet need more force and to move faster when controlled, and gravity is too strong", and "Aren't sticks instant on contact?"

- **Glyphs** are half size. A stuck limb's glyph sits on a white disc with a dark rim (one baked image: two see-through sprites wouldn't sort). The key prompts cut their letter out as a hole, which vanished on white, so the holes are inked dark in both looks.
- **The stick points the limb, at once** (`Climber.drag_target`): the target sits out from the shoulder or hip in the stick's direction, at the stick's push times Feel `stick_reach` (1.15 limb lengths). A resting stick leaves it. Feel `hand_speed` (the old cursor) is gone. My study of the reference used keys and mouse only; the cursor was my guess, Parker corrected it.
- **Stronger pull:** `drag_strength` 1.15 → 1.5, `drag_stiffness` 140 → 190. The cap is now in body-weights at FULL gravity, so lowering gravity never weakens the hands.
- **Gravity** `gravity_scale` 1.0 → 0.75.
- Merged the Second Director's 17d2690 (the kit's Online parts wired in).
- Checked: lint, every battery, pad_probe, online_pad_probe, online3d_probe.

## 0.3.3 to 0.3.8 (2026-11-07 evening): the look pass, Dan's sounds, the build tag, the stick online

- **The look pass** (the Second Director, luchador-ui 9b7e0ef):
  - a bright cartoon-blue sky, no fog, glow off, Linear tonemapping;
  - `CelPass.NO_EMISSION` (no emissive colours anywhere: Parker);
  - UI words are flat Label3D in Luckiest Guy (`fonts/luckiest_guy/`, Apache 2.0) and skip the ink, while the TOP DOG logo keeps its ink;
  - the kit's Online parts, the bell, the piñata and confetti.
- **Dan (GitHub DPisculli), Parker's collaborator, pushes to main too:**
  - da296d8: "Desert Snake" plays in matches and the theme in menus. The match music now plays on through a pause.
  - fa8ff9e: shuffled slap sounds when a released limb sticks, one rare slap at 1 in 100, and `GAME_VERSION` 0.3.6.
  - Always fetch and merge his work before pushing.
- **Docs:** `docs/TOP_DOG_OVERVIEW.md` (everything about the game) and `docs/HOUSE_ATLAS_AND_3D_MODELS.md` (the atlas and the model road), written for Dan's LLM.
- **The build tag:** "BUILD x.y.z" in the title screen's bottom-right corner, read from `GAME_VERSION` (Parker: "so we know what build we are booting").
- **0.3.8, the stick online.** Parker: "controller does not work at all in online. It just makes you twitch a little."
  - The Steam Input layout bound the stick group to `left_joystick`, which isn't a Steam source name (the left stick is `joystick`, the right `right_joystick`), so Steam dropped the binding.
  - Online the stick read zero: a press picked the limb up and the release replanted it in place (the twitch), and the left stick couldn't move the online menus.
  - Proven in a focused windowed probe: `getAnalogActionOrigins` was `[]` with "active false"; after the fix it was `[126]`, active, with full-range values while Parker swirled the stick.
  - 0.3.7 was Dan's local build, so this one is 0.3.8. Zip: `builds/TopDog_playtest_0.3.8.zip`.

## The skeleton knight (Parker, 2026-11-07)

Parker: "replace the default knight with this skeleton in game".
- `models/skeleton_knight.glb` is now the default climber (`Game.KNIGHT`, and the slot skin is `skeleton_knight`). `metal_knight.glb` is kept.
- It's on the 16-piece contract: the same mesh names, transforms applied, one `PALETTE` material, and the same joint positions as the knight. So the physics shapes (measured from the knight) still fit; the bones are just thinner.
- It embedded Golemheim's atlas. Every colour it uses is pixel-identical on the house atlas, so the game copy points at `../palette/house_atlas.png` with nearest sampling.
- **No colour wash** (Parker: "remove color washing towards colors. People can look the same it's fine. Eventually people will pick their own skins"). Every climber wears the model's own colours; `tint` still colours name tags and cards.

## The wide shoulders (Parker, 2026-11-07)

Parker: "Golemheim has a shoulder offset to make the shoulders wider. Add that into this game so the shoulders are wider and a little lower."
- `Layout.shift(name)`: every arm piece, its mesh and its shoulder, elbow and wrist joints sit Feel `shoulder_flare` (0.09 m, Golemheim's `SHOULDER_FLARE`) further out and `shoulder_drop` (0.05 m) lower than the model. The chest stays put. Parker then said "reduce the flair": `shoulder_flare` is 0.05.
- The shift is applied wherever rest positions are read: piece centres, mesh placement, joint anchors, limb lengths, `end_point`, the joint-gap check. Both are F1 knobs and take effect on the next spawn. Every machine must use the same values, since puppets and frozen bodies rebuild from the layout.
- Checked: the full battery passes.

## 0.3.9 (Parker, 2026-11-07): a higher first line, one pull budget, power without speed

Parker: "make the first line slightly higher up. Right now I can reach straight up at spawn and touch it. Also make it so controlling more than one limb does not give you more force, and increase individual torque of a limb so it is more powerful but not faster. One controlled limb should be able to move the whole body."
- **The first line** is `Stage.first_line` = barrel top + `FIRST_LINE_ABOVE` (0.45 m): 2.47 m instead of 2.02. It's the line before the tower passes it, and `tower_top()` starts from it.
- **One budget:** `drag_strength` (now 2.4 body-weights at full gravity) is shared among the held limbs, so two held limbs get half each. `--feel` checks that the summed pull never exceeds one cap.
- **Power, not speed:** the cap went 1.5 → 2.4 and `drag_stiffness` 140 → 240. The new Feel `drag_max_speed` (12.5 m/s, today's peak was 12.6) trims the push along the hand's motion so a tick can't carry it faster. The hand is light: a full pull adds about 10 m/s per tick, so the trim looks one tick ahead.
- **One held limb moves the body:** the out-of-reach lean went from 0.41 to 0.51 m (`--feel` now asks for 0.30).
- `GAME_VERSION` 0.3.9. Full battery passes.

## The follow camera and full power out of reach (Parker, 2026-11-07)

Parker: "the camera should match what it does in MYF, where it looks at you, not at you and the whole structure. Also increase the power of one limb, I am having trouble moving myself upwards with just a limb."
- **The follow camera** (`main._tick_camera`): in play (turn and round phases, someone live) it frames only the live climbers, padded 1.0 m wide and 1.0 below / 1.2 above, at least `FOLLOW_HALF_H` 1.75 m half-height. A climber fills about half the screen. The line comes into view as you near it. With nobody live (menus, between turns) it frames the tower top and the line as before, so the 3D menus riding the camera are unchanged.
- **More power:** `drag_strength` 2.4 → 3.5 body-weights (still one budget shared among held limbs, still the 12.5 m/s speed cap). A target past the limb's reach from its root now pulls at the full cap toward it, instead of the short spring stretch the stick's 1.15-reach target gave.
- New `--feel` checks: hanging by one hand, one held hand pulls the body up (1.42 m), and one held foot lifts it (0.64 m). Both were already near those numbers before, because the limb's reach limits them. So if a climb move still fails, it's a different situation from these two (Parker to say which).
- Full battery passes.

## 0.3.32+: the press stack, the camera a step back, the pause menu on top (Parker, 2026-11-08)

- **Merged Dan's 0.3.13 to 0.3.31:** his limb pull with the swing around one grip, gravity multipliers, grounded lock-ins, arena chairs, the practice partner. Parker: "throw out my changes on the power, main's take precedence here, but keep my camera changes". So the 3.5 cap and the out-of-reach full pull are gone, and the follow camera stays.
- **THE PRESS STACK** (`Climber._select_active_limb`). Parker: "Only one limb can be active at once, the most recent limb held ... hold A and then press X, X will be the one in control, then let go of X, A still being held, A should now be in control."
  - The active limb is the most recent press still held. Releasing it hands control back to the next-newest held button, which picks its limb up again.
  - Same-tick presses: the first limb in controller order ends on top.
  - Dan's rule (an older held button had to be pressed again) is replaced; its `limp` check was updated, and `--grab` checks the A, X, release X sequence.
- **The camera a step back:** `FOLLOW_HALF_H` 1.75 → 2.05, padding 1.2 wide and 1.15 / 1.35.
- **The pause menu in front of everything:** it rides `LuchaUI.PAUSE_DIST` (1.2 m) from the lens instead of 6 m, scaled to the same size on screen. While paused, the overlays that draw over everything on purpose are hidden: the limb glyphs (`Climber.set_glyphs_visible`), name tags, the LINE label and the match HUD with its turn banner.
- **Open:** two `--bend` checks fail on Dan's merged limb control (a steered knee folds only to 17 degrees; a pushed stick moved the hand 1.5 m). They're his tuning, for him to look at. `pad_probe` failed 7 once right after a battery and passed on three runs since.

## The town light pass (Parker, 2026-11-08)

Parker: "have the EM make the town look nicer and the building maker make the buildings nicer. Move the hanging flags slightly back and give them poles to hang on. For this pass, don't spend toooo much effort on it." Two new makers, Top Dog only from now on: the Environment Maker (local_d4a0612b) and the Building Maker (local_a1eb062d), both reporting to Top Dog's Windy.
- **The Environment Maker, `env-pass` d00f76d** (only `ui3d/lucha_ui.gd` `_build_plaza` and its helpers):
  - the papel picado moved back from z -9 to -11.5, on 4 wooden poles with crossbars, gold balls and stone feet; the piñata stays on the right-hand string;
  - the plaza row is a table of kit houses, staggered in depth with no gaps;
  - a bell tower at x -6.5, off-centre so the climber keeps sky behind;
  - a four-terrace hill town to about 18 m;
  - land to the horizon with hazy ridges, so the "sea" under the town is gone;
  - a new frame probe, `tests/env_shot_probe.tscn -- --no-steam --out=DIR`.
- **The Building Maker** re-made `plaza_house_a/b/c` as drop-ins: quoins, string courses, a two-step cornice, eave tile ends, panelled shutters, window hoods, flower boxes, railed balconies, an awning, chimneys and a lantern. It also built `bell_tower` (18.2 m, with an open belfry, a clock and a striped dome; its bell is the object `tower_bell`, pivot y 13.4). Synced with `tools/sync_kit.py`.
- **The full plan for a bigger pass** is in `Top Dog Kit\docs\ENVIRONMENT_PLAN.md` (options A, B and C, with questions for Parker), parked.
- **Second pass, env-pass 1cd18c5:**
  - the canvas is overridden to warm grey `Stage.CANVAS` #ADA28E, so the skeleton's legs read;
  - the flags hang at z -12.6, one span each side plus strings up to the church towers, and none crosses the climbing column at x 0;
  - the piñata hangs mid-span at x 12;
  - house heights are staggered too (scale 0.92 to 1.08);
  - the twin-tower church stands at the centre back.
- **The Building Maker's `plaza_church`** (22 m, twin towers with bells `bell_l` / `bell_r`, a talavera dome) is synced and replaces the code stand-in by name.
- **Open:** the white middle rope still crosses the pelvis. The back ropes are one mesh, so recolouring it means the UI creator re-lands `ring`.
- **Checked:** lint 39, battery `--tower --climb --net`, and the frames in `Top Dog Kit\previews\env_pass\merged\`.

## The clouds, version 2 (Parker, 2026-11-08)

Parker, with a reference picture (`Top Dog Kit\docs\cloud_reference_parker.png`): "make some more rounded clouds with a gray outline that flows into the swirls".
- The UI creator re-made `cloud_a`..`e` (10 review rounds against the reference): rounded overlapping lobes, a soft grey line (#9CA8BA) that rolls into the swirls, and a two-step blue-grey shade along the base. The widths changed: 8.6, 8.6, 5.1, 7.9, 8.6 (`LuchaKit.CLOUDS`).
- **The clouds skip the house ink** (`LuchaKit.skip_ink`: an unshaded, alpha atlas material, drawn after the ink pass). Their grey line is their outline; a black ink edge fought it.
- The Building Maker's re-landed `plaza_church` came in with the same sync, placed by its measured front.

## Grabbing climbers, put back (Parker, 2026-11-08)

Parker: "Dan took out grabbing people. Put it back in ... the practice partner is where I noticed it. You should be able to grab him."
- Dan's 0.3.30 (84a41ba) made only the arena and the frozen stack grippable. It also removed `grabbed_by` / `remote_grabbed`, the network pulls, `grab_lost`, `pull_cap` and the grab tests.
- All restored from that commit, with his chairs and partner kept:
  - `_try_grab` takes live climbers again (solid ground and the tower still win);
  - `attach` counts the grab on a live climber;
  - `is_attached` counts being held (Parker's call 10);
  - `game.gd`'s "grabbing across machines" section (`_on_grab_made`, `_rpc_grabbed`, `_tick_pulls_out`, `_rpc_pull`) is back;
  - Feel `pull_cap` is back.
- The practice partner is a live climber, so he can be grabbed. His own limbs still never stick (`practice_partner._try_grab`). `_remove_partner` releases anyone holding him before he respawns.
- **Tests:** the eight-live blob ("they grabbed each other", 189), the chain, the live-rival and partner grabs in `--grab`, and the network grab in `--net` all pass. The eight-live frame time was 7.4 ms during one full run under load, and 2.7 to 3.1 ms alone. The two `--bend` failures on Dan's limb control are still open.

## Held grabs, no flying, new names, soft folds, hands on hips, hung flags (Parker, 2026-11-08)

- **Grabbing a climber takes a held limb** (Parker: "should work like how it works with the chair, you have to be holding the limb to grab").
  - `_try_grab_climber`: the active limb's hand or foot takes hold of a live climber it touches, and lets go when the limb is let go or another limb takes over.
  - Loose limbs stick only to the arena and the frozen tower.
  - `attach()` still allows any climber (tests, netcode).
- **THE GROUNDED GROUP** (Parker: "you cannot exert force unless at least one connected person is touching something solid like the ground or tower").
  - `is_attached()` walks the chain of grabs: me, whoever I hold, whoever holds me (`held_by`), and on through.
  - Someone in it must be stuck to, or touching with an unheld end, the arena or the frozen tower. The practice partner counts by standing.
  - Online, a rival counts while their pull arrives, and `_tick_pulls_out` only sends it while the holder is grounded on its own machine (`grounded_locally`), so two airborne players can't fly.
- **A new name for every climber:** players with a random name (the slot's `random` flag, carried through the rosters) get a fresh `NameGen` name each new character, i.e. first spawn or after a freeze. A respawn after a fall keeps it, and Steam names stay. The host picks and sends it with `_rpc_spawn`, which also announces "X's turn", so banners and tags match.
- **Elbows and knees turn 360 again, with THE SOFT FOLD** (Parker: "make it so limbs can rotate 360 degrees again but with the resistance").
  - Dan's ±150 degree stops on the `mid` joints are gone, and so is his hand/foot vs upper-segment collision. A climber's pieces never collide with each other again.
  - From `FOLD_START_DEG` (150, the old stop) to 180 the joint pushes back, and past 180 it helps through.
  - Feel `fold_resistance` 3.0 applies to limbs you aren't moving (it keeps a loaded knee up like the old stop). Feel `fold_resistance_held` 0.8 is the lighter hump on the limb you're moving.
  - The steering still keeps its target out of the folded reach (`FOLD_REACH_DEG` 150), so a straight pull back to the shoulder is resisted and swinging the limb around comes easier.
- **Hands on hips at spawn** (`_hands_on_hips`, a two-bone solve, elbows out); it replaces `_arms_down`.
- **The flags hang along their strings** (`LuchaKit.bunting`: each flag is turned about the vertical to the string's run).
- **Arms in front of the torso:** tried, then reverted on Parker's word.
- **Everyone hears everything** (Parker: "All people should hear all noises like farts and slaps and stuff"). Audit: slaps, farts and grunts were already broadcast (`_rpc_slap`, `_rpc_fart`, `_rpc_exertion`), as were the chair sounds and the lock-in, out and short verdicts (`_rpc_freeze`). The freeze thud plays on every machine. Only "fell off" was raised on the host alone, and it now goes out through `_rpc_note`. Private notes ("climb higher", "touch the stage") stay with their player.
- **The slap on every catch** (Parker: "anytime a hand connects, it should make the noise"): any new stick, whether held or loose (a flung limb landing, a held one grabbing someone), emits `release_contact` and plays the slap, broadcast online. The first `SLAP_QUIET_S` (0.6 s) after a spawn is silent, while the feet settle. `--grab` checks a dropped climber slaps.
- **Tests:**
  - New and passing: held grabs, no flying, the elbow turning through 180 under a hand-pull twist, and the press stack.
  - `--feel`'s three lean checks now fail ("one held limb moves the body" 0.29 vs 0.30, "arm holds its pose", "body still up after the big lean"). They pass with the old arms-down spawn, so the hands-on-hips start changes that scripted lean. That's for Parker's feel, not a rigged test.
  - Dan's `--bend` failure stays; the eight-live frame time is slow only under a full run.

## The ropes, RING OUT, and the new ring (Parker, 2026-11-08)

- **The ropes bounce** (Parker: "the ropes on the side of the ring to bounce you if you run into them, with more force than you hit them with").
  - `Climber._tick_ropes`: when any piece of a live climber enters the band at the side ropes (`Climber.rope_x` = the ring's half-width, from y 0.15 to 1.55, within 0.3 m of the rope line) moving outward, the whole climber is thrown back inward at Feel `rope_bounce` (1.5) times its speed, relative motion kept, with a 0.25 s cooldown.
  - The ropes have no colliders, so they can't be grabbed.
- **RING OUT** (Parker: "if you hit the ground outside the ring, it says RING OUT! and you are respawned back in the ring after 3 seconds").
  - The plaza floor outside the ring is solid now (`Stage`, at `PLAZA_GROUND`).
  - The host sees a climber's lowest piece on it (`Stage.ring_out`), sends "RING OUT!" to every machine (`_rpc_note`), and respawns them `Game.RING_OUT_S` (3 s) later. The name is kept: it's the same character. The practice partner rings out the same way.
  - `--ring` checks it: in at 4 m/s, back at 5.8; RING OUT at 0.76 s; back 3.01 s later, inside the ring.
- **The new ring** (Building Maker; Parker asked him directly for "more mexican colors"): rosa mexicano, turquoise, marigold, purple and lime with gold.
  - The back ropes are split into `ring_rope_back_low/mid/high` (pink, turquoise, gold), so the middle one reads against the skeleton.
  - Also new: a padded bumper, a scalloped valance, skirt panels with the pug medallion, taped ropes, octagonal turnbuckles, gold post caps, and `ring_steps` outside the right end (visual only).
  - `ring_canvas` is the canvas alone now, still repainted grey in code.

## The rope spring and boing, and a clean HUD bottom (Parker, 2026-11-08)

- **The ropes spring** (Parker: "the ropes need to have a bouncing animation when they bounce you and put a place holder noise in").
  - `Climber.rope_bounced` goes to every machine (`_rpc_rope`). Each plays the boing at the rope and calls `Stage.bounce_rope`: that side's rope (`ring_ropes_left/right` on the kit ring) is knocked out by up to 0.4 m with the hit, then springs back on an elastic tween.
  - The sound is a PLACEHOLDER, `audio/sfx/rope_boing.wav` (Sound "rope"), synthesized for Dan to replace.
  - `--ring` checks it (a dressed game now): the rope goes out 0.23 m on a 4 m/s hit and settles.
- **The bottom text is gone** (Parker: "The tooltips and dev stuff? Get rid of it"). The controls hint label is removed, and the flat "Above the line! Lock in" prompt is hidden.
- **Ordered:** a HUD nameplate for the current climber's name, sized for the longest name ("Winifred the Drawbridge-Scrambler", 33 characters), and an odometer height counter with rolling drum wheels (references in `Top Dog Kit\docs\`). The UI creator makes the parts and the Second Director wires them, with the lock-in prompt in 3D.

## The cardboard sky, the paved plaza, the HUD bottom (Parker, 2026-11-08)

- **Cardboard mountains** (Parker: "large cardboard cut outs of mountains instead of just blank shapes"). The Building Maker's `mountain_cutout_a/b/c` have hand-cut cards, a corrugated kraft edge, painted haze-blue faces with snow and tree lines, and braces and sandbags behind. The Environment Maker scales them to the old ridge slots, leaned and yawed a little. m5 has smaller snow caps.
- **Cardboard clouds** (Parker: "make the clouds look like cardboard cut outs ... complete redesign as BM sees fit"). The Building Maker redesigned `cloud_a..e` as puffy cards with a kraft edge, a pale stacked back card and a dowel stick. They're back on the normal house ink and cel shading (`skip_ink` dropped).
- **The paved plaza** (Parker to the Environment Maker: "a paved street in front of the houses ... flat so ink doesnt hit it ... raised geometry for like a curb"): `LuchaUI._pave` lays flat setts and slabs in four sandstone tones over a grout bed (one MultiMesh per tone), with a raised kerb at z -9.75.
- **The HUD bottom** (the Second Director wired the UI creator's parts):
  - the climber's name on `hud_nameplate` (long names shrink to fit);
  - your height on `hud_odometer`, with rolling drums 00.00-99.99 m;
  - `hud_lockin_tab` and the end gems turn lime above the line;
  - `tests/hud_probe.tscn` checks it.
- **Balcony French doors** on plaza houses b and c, and the ring's top rope is lime green (Parker).
- **The toaster LOCK IN** (Parker to the UI creator: "make the part that says lock in a toaster pop up that comes out of the main name plate"). The tab waits in the nameplate's slot and pops up above the line (0.15 s, ease-out-back, a high "ding" of the lock bell), then drops back below it.
- **The odometer past 100 m** (Parker: "the '.' drop[s] and the meter counter keep[s] going at 100"). `drum_values` reads whole metres from 100 m (0100-9999) and `odo_point`, the kit's decimal point split out, hides. The UI creator evened the drum gaps so four digits read evenly. `hud_probe` checks 150 m and 1234 m.
- **Mountains m6:** deeper blue-grey on the far pair (the sun washed them near-white) and b's dotted ink line gone.

## The line as flags on growing poles, ropes that bend, the kit banner (Parker, 2026-11-08)

- **The line is a string of flags** (Parker: "get rid of the big red and yellow line height indicator. Make the line a string of flags"). `LuchaUI._restyle_line` drops the red bar's mesh and hides the LINE label, then hangs papel picado across ±12 m at the line's height, just behind the play plane (`LINE_Z`), waving with the plaza flags.
- **The line poles** (Parker: "long decorative poles on either side of the ring holding up the line and those poles constantly grow as the line moves up"). `_tick_line_poles`: a wooden pole at each end of the string on the plaza, its shaft stretched every frame to the line, with a gold band for each whole metre and a gold cap.
- **The first line starts higher** (Parker: "start just a little higher so the flags clear the barrel"): `Stage.FIRST_LINE_ABOVE` 0.45 → 0.8 m, so the line is at 2.82 m.
- **The ropes bend** (Parker: "the middle needs to flex but the sides connected to the posts should stay connected to the posts"). `Stage.bounce_rope` rebuilds the side rope's mesh each frame of the spring, bent on a sine along its length (zero at both posts); the rest mesh comes back after. `--ring` checks a 0.22 m bow and the return.
- **The kit banner** (the UI creator's `hud_banner` / `hud_banner_note`, wired by the Second Director): it slams in at the top centre, and the clock and bell wait above the frame until it leaves (Parker's call). No name tags over heads.

## Outdated checks removed (Parker, 2026-11-08)

Parker: "just get rid of the old stuff, no new checks at this time". Removed five checks written for rules that have since changed:
- `--bend` "a steered knee folds to follow the foot": it steered a hand and a foot at once, which the press stack (one active limb) no longer allows;
- `--bend` "a pushed stick moves the hand that way": a single-grip climber, where Dan's swing about one grip now redirects the push;
- `--feel` "one held limb moves the whole body", "let go, and the arm holds its new pose" and "after the big lean the body is still up": they were written for the arms-down spawn, and the hands-on-hips start changes that scripted lean.

The full battery is green except the eight-live frame time, which runs over 6 ms only under a full run's load and passes alone.

## The town in the round (Parker, 2026-11-08)

Parker: "I want the town arranged in more of a semi circle around the ring. So the church is more visible and the ring feel like it might be more in the town and the town isn't just a grid ... The ground and streets will def need a re work." The Environment Maker, env-pass 9d3a64d (`ui3d/lucha_ui.gd`, `stages/stage.gd` visual slab only, `tests/env_shot_probe.gd`):
- **The arc:** everything is laid on arcs about (0, -2.5), just behind the ring. The first ring of kit houses faces the centre from 24° to 94° each side, so the wings come forward round the ring, with a street opening between houses on each side at 62°.
- **The church:** the centrepiece in the arc's back gap, scaled 1.25, on a raised slabbed forecourt with steps down to the square. It's clear at every play height and shows through the ropes at ground level.
- **The hill town:** four concentric terraces behind, houses facing the centre, an amphitheatre.
- **The ground, reworked:** a round plaza of concentric sett courses (a paler band every seventh), a raised kerbed pavement along the house fronts, sett streets out to steps up the first terrace, and a slabbed forecourt. It's all flat-coloured (flat quads over a grout bed); only the kerbs and steps stand proud.
- **The papel picado poles** stand on a circle round the plaza, and the strings run along the arc and up to the church towers.
- **Unchanged:** gameplay (the ring, deck, plaza floor collider, RING OUT, the line poles; the round plaza covers the whole floor collider) and all the kit models. The church needed no work.
- **Checks:** lint, and `--ring --tower --climb --scramble`.
- **Then** (Parker: "fix the very bottom of the church, it looks like a big brown slab. Also have it build one more house"):
  - the Building Maker's church plinth (a footing course, three courses of rusticated blocks in two stone tones, a moulded cap; the portal steps narrowed to the nave);
  - `plaza_house_d`: narrow, tall, sage green, with a scrolled parapet and a loggia.
  - **The church at street level** (Parker to the Environment Maker: "make the church not on a raised pedistal but on street level with the other houses"; env-pass 560f7e1). The forecourt block and its steps are gone; the church stands on the plaza with flush slabs in its gap, keeping its own steps and plinth.
  - The Environment Maker mixes house_d through the arc and terraces (env-pass a33e39b). The town builds from every delivered house style by name, so a future house_e mixes in with no code change.

## The hill town round the square: half a football (Parker, 2026-11-08)

Parker: "make the ground by the church and the street blend better ... the layout of the town not a perfect half circle, but more of like half a football ... make it look like a town with like stairs and bricks and stuff instead of just blank terraces, and make sure the sides of the church look nice ... some vegetation"; "make sure no 2 buildings right next to each other are the same"; to the Building Maker: arches and pot spots on the church front, poinsettia pots from the UI creator.

- **Layout:** one lens shape, 30 m to its points and 20.5 m deep, flat behind the church. The square, the house row and four terraces are the same lens grown outward (env-pass 2baaa55, 8bfcde9).
- **Ground:** the square's setts run straight up to the church steps, led by one pale course; the courses follow the lens. The grout beds sit 4-5 mm under the stones (a 15 mm step inked at grazing angles).
- **A town:** brick retaining walls on every terrace (flat quads on mortar), parapets, paved lanes with lamp posts, benches and flower boxes, stair flights between levels, and a street through the house row each side up to the stairs. The church has a raised garden each side and a stairway behind, so no blank walls show.
- **No two neighbours alike:** every row and terrace picks a style other than the last placed, across gaps too. The styles are a, b, c, d, and `d_tan` (house d in tan with turquoise shutters, Parker to the Building Maker). The rule compares families, the name before "_", so d and d_tan never stand side by side (env-pass 7818f71).
- **Palms:** each palm gets its own heading, lean and size, chosen from `palm`, `palm_b` (tall, curved) and `palm_c` (a fan palm) so neighbours differ (Parker: "not all face exactly the same way").
- **The church:** blind arches with pot ledges on each tower, `pot_spot_1..4`, carrying the UI creator's `pot_poinsettia_a/b/c`. k2 adds gold ring knockers and fixes the plinth's block courses and pilaster bottoms.

## Fewer green houses, a new blue one, no look-alikes behind, plants by the UI creator (Parker, 2026-11-08)

- **Fewer green and tan houses** (Parker: "there's too many of those green and tan houses"): picks are by building family with weights (`HOUSE_WEIGHT`), and the flat-roofed d family comes up at half weight (env-pass 93347a3).
- **plaza_house_e** (the Building Maker): a pitched tile roof with its gable to the square, sky blue, red shutters, a full-width wooden balcony. It's picked at full weight.
- **No look-alike behind** (Parker: "a yellow house with a yellow house behind it? We dont want that"): each house is logged with its on-screen angle from the play camera, and a terrace house avoids the families of the houses in the two rows in front that it overlaps. Look-alike colours count as the same: tan clashes with cream and ochre (de93dc0).
- **No modelled plants on buildings** (Parker: "tell the BM not to model plants onto his houses ... have UI guy build them"). Every house is re-landed with empty planters and `plant_box_N` / `plant_pot_N` / `plant_vine_N` markers. The UI creator's `plant_box_a/b/c`, `plant_pot_a/b/c` and `plant_vine_a/b` go on them through `_plant_markers()` (3d6f206). They're at default sizes for now; the UI creator re-lands them at the Building Maker's spot sizes under the same names, a plain sync.
- **The pots belong to the plant maker** (Parker: "building maker should not have the pots, the pots belong to the one making the plants"). `plant_pot_a/b/c` carry their pot (pot_body + pot_plant, origin at the base), and the houses carry no loose pots, only markers on the slab and parapet tops. Window boxes stay on the houses, with the UI creator's geraniums in them.
- **Flat paving like vector art** (Parker: "the same height as the grout under them too, should all be flat, so it looks more like vector art and no ink hits the tiles"). Every paved surface (the square, the church front, the streets, the terrace lanes) is now ONE flat surface: stones and joints are coloured areas in a single plane, sharing their edges. Before, each stone floated 4-5 mm over the grout and got its own outline; now the ink draws only the paving's outer edge (env-pass 769e84b).

## The stuck A button online (Parker, 2026-11-09)

Parker: "the A button on my controller is being registered as always held in game, when I am not holding it. Make sure the game can tell when you are NOT holding a button too" (seen online in Scramble).
- **Cause:** once Steam Input has the controllers, it reads them itself and Godot's own joypad state stops updating. A press that was down when Steam took over (A, from the menus) stays "pressed" in `Input` forever. The ANY slot (online and Practice) read both Steam's devices and those raw pads, so the right hand stayed held.
- **Fix** (`core/players.gd`): while Steam has controllers (`_steam_live`), raw joypads are not read. That applies to `_action` (the ANY loop and any raw device), `stick`, and `devices()` for joining. Steam's per-frame action state sees releases. PadNav already did this for the menus.

## The ankle stop (Parker, 2026-11-09)

Parker: "the feet keep breaking at the ankles. Add some rotational limits to the feet so they don't turn more than 30 degrees in either direction." The ankles have a hinge limit of ±`Climber.ANKLE_LIMIT_DEG` (30°), from the build pose. `--feel` checks a foot twisted hard tops out at about 30°.

Also tried on the wrists ("do the same on the hands"), first always on and then only while the hand is free. Either way it broke reaching: a held hand ended 16 cm short of the cursor, because a stiff wrist can't pivot the hand to point at it. The out-of-reach lean dropped, and with the stop always on, the climb onto the barrel failed. Not shipped then.

### The slip and the drawn wrist (Parker, 2026-11-09, later)

Parker: the ankle stop "changed how the climbing feels as you cannot rotate freely around the foot you connect with anymore. Make it so the foot that is connected to the ground rotates on the ground as you move if you hit the rotational limit ... Add this to the hands as well."

- **The slip** (`Climber._tick_slip`). A stuck hand or foot is a weld: a hinge locked at one angle. When its ankle or wrist comes within `SLIP_EDGE_DEG` (3°) of the 30° stop, the weld unlocks into a **friction pivot**, as stiff as that joint: a foot holds like a hip (`joint_friction`), a hand stays loose (`wrist_friction`). The end turns on its hold with the limb, so the body swings all the way round it. Back off the stop, the weld locks where the end now sits. A first try that moved the lock freely (no friction) let the standing body topple over its feet.
- **Wrists: 30° stops (`WRIST_LIMIT_DEG`), except the hand you're steering.** A hard stop on the steered hand hands its whole swing to the body: on a plain reach the shoulder fell 0.64 m sideways, past the hand (knee buckling). A soft spring stop was too weak (wrist at 110°) and broke the climb, and pulling the hand at the wrist tipped the body too. So while held, its stop is off and it moves exactly as before. Let go, and the stop closes back in from wherever the wrist is (`WRIST_CLOSE_RATE`, 4 rad/s), so it never snaps.
- **The drawn wrist** (`Climber._draw_wrists`, every frame, puppets too). A hand's mesh is drawn turned back about the wrist to within 30°, so the steered hand never looks broken.
- **Checks in `--feel`:** a stuck foot and a stuck hand twisted hard each swing over 60° past the stop both ways, with the joint itself staying within the stop. A hand bent 100° is drawn at 30°.

## The input law, ghosts, and twenty players (Parker, 2026-11-10)

Parker hosted, Dan joined, and Dan's "controller randomly stopped working". Parker: "I
want you to make it so our controller and input system never fails even if there is 20
people in a loby. And raise loby cap to 20." The log on the host's PC was empty and the
client's wasn't to hand, so the cause was not seen; the whole input chain was read and
every way it could go quiet was closed. `core/players.gd` was rewritten and carries the
law at its top.

- **Ghosts (the likeliest cause).** A climber's pieces live in the world, not under the
  climber. A piece whose climber no longer existed made `touches_solid` and `_try_grab`
  throw a script error (a typed read of a freed climber) on every tick it was touched.
  That climber then had no grabs and no "touching the ground", so no steering: the pad
  looked dead. Every lookup now goes through `Climber.climber_of`; a ghost touches
  nothing; a climber freed any way takes its pieces with it; a hold on something freed
  is forgotten cleanly.
- **The one-player slot reads everything.** Practice and every online player (device
  `ANY`) read the keyboard, every raw pad and every Steam controller at once. Nothing
  is switched by "who spoke last" any more: before, any key press (push to talk), a
  mouse nudge or a second pad's drifting stick took the aim away from the pad in use.
  `last_device` now only picks the glyphs.
- **Who holds a limb aims it.** A limb held by a pad's button is steered by that pad's
  stick; a limb held by a key is steered by the mouse.
- **The stale guard.** When Steam Input takes a pad, Godot never sees what was down
  come up (the 11-09 stuck A). Whatever a raw pad holds at that moment is ignored until
  Godot hears from that input again. So raw pads are read all the time now, and a pad
  Steam doesn't manage keeps working while Steam is live (before, it went dead).
- **Steam's blinks.** An action Steam reports "inactive" keeps its last state for
  250 ms (`HOLD_MS`); a controller missing from Steam's list is kept 1.6 s; "our layout
  is live" outlasts a blink by 1.5 s. A one-frame blink used to drop a held limb.
- **The latch.** A press that comes and goes between two physics ticks is still seen
  by exactly one (keys, mouse buttons, raw pads, Steam).
- **The driver's slot.** A climber this machine owns always has a driver: a roster slot
  that doesn't exist here falls back, a machine with no local player gets one.
- **Seeing it.** F2 shows the input readout in game. Every device event goes to
  `user://input_log.txt` (on Windows: `%APPDATA%\Godotpp_userdata\Top Dog\`). A
  notice tells the player to click the game when its window has lost the focus: Steam
  hands the pad to its desktop layout then, and nothing in the game can read it.
- **Couch players in an online lobby are parked** (`main.COUCH_JOIN_ONLINE`) with Play
  Together. A host on a pad who pressed Space or Enter got a second climber on the
  keyboard and player one pinned to the pad.
- **Twenty.** `Net.MAX_MACHINES` and `MAX_CLIMBERS` are 20. The pose stream slows as
  more climbers move at once (30 a second up to four, 10 a second at twenty, the
  waiting room's case), so the host relays about the same in total; a match has one or
  two live climbers and always streams at the full rate.
- **Not changed, and worth knowing:** steering only works while a hand or foot (yours
  or a linked climber's) is planted or touching something solid. Lying on your body
  with no hand or foot down, the stick does nothing, by the 11-08 rule.
- **Checks:** `--input` (22: each point above, ghosts, twenty). `--inputreconnect` and
  `--scramble` updated to the new law and cap. Not run: the two-process
  `--joinpadhost` / `--joinpadclient` pair (one Godot at a time). Never tried on a real
  pad or on Steam by this session: Parker and Dan's next game is the test.

## The bug sweep and optimisation pass (Parker, 2026-11-10)

Parker: "do a full code bug sweep and optimization pass". Five reviewers read the whole
codebase (climber; game rules and netcode; session, lobby and app flow; the 3D UI; the
stage and Del Mar). Each finding was checked against the code before it was fixed.
Commits 4714920, 7f37818 and the one after.

**Bugs fixed (the ones a player would meet):**
- The Esc that left Results was read again as Pause on the lobby and threw a guest out
  of the session; an Enter on FIGHT! arrived as a Lock In. A screen change now mutes
  queued Lock In / Pause presses (`Players.mute_edges`).
- A refused rematch (a guest had left) set `in_match` and shut the lobby for good.
- After a match the host's waiting room stayed empty until someone joined or left.
- Guests in Tower read "? CLIMBING" (only the host knew whose turn it was).
- Time-up could wait for ever on a climber who never touched down. Now a weld counts,
  and 8 s past the clock an airborne climber is out (`OVERTIME_CAP_S`).
- A turn change closed Controls / Options opened from the pause menu.
- Del Mar on a rematch kept the old mast sections, floaties and seed.
- Del Mar: no ground between the plaza's floor (x 60) and the pier's root (x 74); a
  climber walking back off the root fell through the sand and was "in the sea".
- Del Mar: `Basis.scaled()` stretches in the parent's frame. The mast's backstay drew as
  an upright sliver and the rope's cut last segment was sheared (`scaled_local`).
- Del Mar: about one floatie in five started pinned between the buoy and the pier.
- The slip's friction used 1/96 s in a match whose step is 1/120 s: it ran 25% stiff.
  **This changes the feel of a slipping hand or foot in a match slightly**, to the value
  the `--feel` battery always tested.
- Remote players never saw the drawn wrist (a steered hand looked bent past its stop).
- A freeze or a pose during the grow-in used the collapsed pose; a climber shoved by a
  spawn kept its feet welded and wasn't moved; glyphs sat full size at the feet.
- The header of a menu reopened mid-drop settled higher each time; Options reopened
  mid fly-out landed in mid-air; Browse stayed on "Looking for games..." with none; the
  pinata stayed burst online after the first match.
- Smaller: a carrier dropped with the chair in hand, a stale pose after a waiting-room
  respawn, `_check_bounds` erasing from the dictionary it walked, ring-out on scaled
  time, a Practice name going online, hosting with no timeout, chat from non-members.

**Faster:**
- One cel material per colour and finish, shared (`CelPass.cel_material`): the plaza
  made about 1,200 identical ones. **Nobody may change a material it returns**; tint a
  copy (`LuchaKit.tint_part`, itself cached now).
- Kit scenes are kept once loaded (`LuchaKit.kit_model` re-read the file on every call).
- Plaza balls share a mesh per radius at 16 to 32 segments (each was 64 x 32, about
  1.2 million triangles in all); the paving is indexed.
- Del Mar's rope, streamers, mast, buoy rocking and scenery are drawn once a frame, not
  once a physics tick (120 a second); only the buoy's collider moves in the tick.
- The pose stream: a climber standing still sends a keepalive twice a second; a puppet
  on its newest sample isn't re-posed.
- `touches_solid` answers once per physics frame; frozen climbers stop ticking; no rope
  maths well inside the ring; glyph discs are built once, not on every spawn.
- Hidden HUD labels aren't rebuilt each frame; the pad readout four times a second; one
  pad list per tick; music and fart clips stay loaded; one options save per fader drag.

**Found and left (not small, or a look/feel call):**
- The sea shader is heavy per pixel (150 circle tests and a 6-octave noise over half the
  screen). Baking the circles into a texture would cut most of it; the look must be
  compared by eye first.
- The plaza is still about 1,200 separate meshes (stairs, lamps, benches). Merging them
  per colour is the next big win. Del Mar's grass is one mesh per blade.
- The 3D menus' 55 mouse areas ride the camera; the lobby menu is rebuilt on every
  change; `_tick_hud_occlusion` and `_to_corners` search the HUD every frame.
- A knocked-out climber passes through the ring ropes (no rope maths while out). Maybe
  meant.
- `set_ready` / "I'M READY" has no button in the 3D lobby; the HUD odometer is built by
  nothing (`tests/hud_probe.gd` still expects it).
- RPCs trust a buggy or hostile client's numbers more than they should (a lock pose far
  from the last streamed one is accepted).

## The one material, and the evening's calls (Parker, 2026-11-10)

- **THE ONE MATERIAL.** Parker: "the whole game should be using one material, that's the
  benefit of the color atlas ... except maybe clear things". `CelPass.one()` is the atlas
  material; every kit model's PALETTE material is it; everything built in code wears it
  through `CelPass.paint(thing, colour)`, which hands the cel shader one atlas texel per
  instance (`instance uniform swatch_uv`). The texel is the nearest of the atlas's matte
  block (188,000 colours: every colour the code asks for is within about 3%). A tint
  (`LuchaKit.tint_part`) is per instance too (`instance uniform tint`). Meshes of several
  one-colour surfaces take the texel as their UVs (`CelPass.unify`).
  - Counted: the title draws about 2,400 things with ONE material. A Del Mar match has
    four: the one, the sea, and the chair's bubble and its ink (the clear things).
  - `rendering/limits/global_shader_variables/buffer_size` is 524288 for it: the default
    allows 4,096 instances with per-instance values, and Del Mar alone has more.
  - The folding chair is cel-shaded now; it was the one piece still on plain PBR.
  - Not on it yet: `Stage._mat` (the old dock stage's props) and text (Label3D).
- **Knocked out, still bounced:** the ring ropes throw a knocked-out climber back
  (the floaties already did). `--korope`.
- **A guest's lobby** says "Waiting for host [Steam name] to start the game", with the
  mode, clock and base. Nobody is told to ready up.
- **The HUD odometer is out of the game** (its code and checks removed).
- **Del Mar:** the ships are spread out to the right, most out of view until the tower
  and the camera move out; the floaties are shaded smooth.
- **(Replaced 12-25 by our own water: see the last entry.)** The cheaper water (Parker 11-11: "make it the cheap water").
  `stages/delmar/sea_surface_fast.gdshader` reads the 75-circle foam tile from
  `sea_circles.png` and runs the warp noise at 4 octaves. It is ON (`DelMarSea.fast`);
  `-- --fullsea` brings Golemheim's back. Side by side: `docs/compare/sea_now_vs_cheaper.png`.
  Measured on Parker's PC: the whole frame is about 1.9 ms on the graphics card and the
  cheaper water saves about 0.17 ms of it.
- **The floaties drift free; the buoy stands back (Parker 11-11).** The floaties float on
  the climbers' plane over all the open water, no longer herded right of the buoy, and the
  buoy floats 2 m behind the plane (`Stage.BUOY_Z`) so nothing clips it. DEL_MAR.md §7.
- **The boot screens and PRESS ANY BUTTON (Parker 11-11).** After Godot's splash:
  the DANGADORF studio logo fades in, beats like a heart on its drums (lub-dub, lub-dub:
  Parker 11-12, "more of a heartbeat cadence"), and fades out.
  Then a game pad with "THIS GAME IS BEST EXPERIENCED WITH A CONTROLLER" fades in quickly,
  holds and fades out. Then the title, waiting on "PRESS ANY BUTTON TO START" under a big
  logo. A press shrinks the logo back to its spot, and the belts fall in from above the
  top of the screen. Any button skips the boot cards straight to the title. Code:
  `ui3d/boot_screens.gd` (its own world in a SubViewport), `ui3d/any_press.gd` (keys,
  mouse, every pad button polled and as events, and PadNav's actions for Steam pads), and
  `Menu3D.open_attract` / `leave_attract`. They play only on a real launch: never headless,
  inside a test scene, with `--shot` / `--demo`, or with `-- --no-boot`. Pieces: `boot_pad`,
  `boot_controller_text`, `title_press_any` and the drums (`boot_drum_1/2`) by the UI
  creator; `studio_logo` by the Building Maker (a stand-in until it lands).
- **Hot swapping is tested (Parker 11-11: "make sure we can... make sure it all works
  online correctly too").** Nothing needed changing: the one-player slot (Practice,
  and the player online) reads every device at once, and the pad list is rebuilt the
  frame a pad appears. Steam controllers are re-listed twice a second. A new pad never
  makes a second player online (`COUCH_JOIN_ONLINE` is off, and pad routing skips the
  lone ANY slot). `--hotswap`, also run inside every `--input`, proves it with 14 checks:
  - keyboard first, then a pad plugged in mid-hold steers that hand at once;
  - the key letting go never drops a hand the pad holds;
  - every limb and Lock In work from the new pad;
  - back on the keys, the mouse aims and the resting pad doesn't;
  - unplugged mid-hold, the key's hand stays held;
  - a raw pad's connect and first press drive the online player, which stays one ANY
    slot and is never marked disconnected;
  - the glyphs flip X/A both ways;
  - a Steam controller appearing mid-session holds and steers.
  Online the owner simulates its own climber with this same driver, so a swap there is
  the same local read.
- **Del Mar's sea, round two (Parker 11-11).** Four notes, one pass:
  - **The camera rides up** ("too much sea being shown"): the frame lifts by
    `DELMAR_CAM_LIFT` (0.14 of its height, main.gd), never so far a live climber's lowest
    point leaves the bottom.
  - **The floaties animate and boing:** a hit dunks the floatie, squashes it flat and
    wide, then it springs up tall and wobbles back, rocking away from the hit (1.1 s).
    The boing is synthesized (`tools/make_floatie_sfx.py`, `floatie_boing_01..03`),
    pitched by kind (ball high, tube low), with rings and spray on the water.
  - **Stronger:** the throw is worked out from the height fallen (the highest the
    climber's centre was since it last held on), against the free-fall gravity and the
    air drag, 1.12x plus 0.35 m. `--delmar` drops from 3 m and 6 m: both come back higher.
  - **Into the sea, then under:** the first piece in (`Stage.SINK_LINE`, 0.15 m under)
    makes the climber limp on its owner's machine (`Climber.sink`: every grip let go,
    motors off, no Lock In), and the water slows it to a sink. The host calls it out once
    every piece's centre is `UNDER_DEPTH` (1.1 m) under, or after `SINK_MAX_S` (3.5 s).
    The splash and the "fell in the sea!" banner come as it goes in, on every machine
    (`_rpc_sea_splash`); a bubble marks where it went under. The practice partner sinks
    the same way.
  - **Chairs splash too:** once per dunk, then the water takes most of their weight and
    they sink slowly until retired under the sea.
- **Del Mar's water: nothing in front of anything (Parker 11-11: "make all the
  background stuff in the water spread out more so it's not in front of eachother"; he
  picked "no overlaps, the rest to the right").** From the match camera (measured: x 103
  to 115, pulled back 13 to 31 m) the open water is a narrow strip, and only four of the
  nine pieces fit side by side there. Each now has its own slice of the view, drift
  included, from every one of those cameras, with nearer pieces left of farther ones so
  the camera moving out only widens the gaps, and every piece at least 12 m off the
  shore. From the start: the band raft, the yellow sloop, the palm island, the red
  brigantine at the edge. The party boat, the lighthouse island, the teal sloop, the blue
  brigantine and the pinata island wait further right and are rarely seen in a match.
  The tables are `SHIPS` and `ISLES` in delmar_scenery.gd.
- **The results board (Parker 11-11: "make all of that, including the buttons built into
  one UI thing over on the left of the screen ... a leaderboard with all the heights that
  people in the lobby made it to, one that auto scrolls. But the Top Dog's name should
  always be displayed at the top").** The UI creator's marquee (Top Dog Kit PARTS.md J),
  wired as `ui3d/results_board.gd` (the results Menu3D):
  - TOP DOG and the winner's plate (gold medal, the name, the height) are pinned.
  - A six-slot roll holds everyone else in finishing order, then the tower's line. Past
    six it steps round like a flip board: hold 3 s, a step every 0.7 s.
  - REMATCH! and BACK sit in its footer. A non-host online sees WAITING FOR HOST and a
    turning hourglass.
  - The camera stands left of the podium and of the tower it pans, so they sit centred in
    the space right of the board, in every mode (`RESULTS_BOARD_EDGE`, main.gd).
  - Climbers' button letters hide on the results screen, as on pause (they drew over the
    board).
  - **The name flip** (Parker: "after 4 seconds on the screen, the names section on the
    winner screen should flip like they do in the options menu, 360 degrees ... show the
    person's steam username, then after another 4 seconds, it will flip back"): every
    4 s the name tiles turn a full circle. Online with Steam, each player's tile shows
    their machine's Steam name, then their game name. The roll waits out a flip. A
    local game has no Steam names, so nothing flips.
- **The UI pass, batch 1 (Parker 11-11: "have it do a whole UI pass to make sure
  everything makes sense. See how the word lobby is under the 3d UI here? It has full
  authority to completely rework anything it doesn't like").** The UI creator's plan is
  Top Dog Kit/docs/UI_PASS.md. Batch 1 (code only):
  - Every screen's name is on the hud_banner at the top centre (`LuchaKit.banner`, 1.1 at
    menu (0, 3.2)): Play together, Practice, Practice AI, Customize, Online, Join a friend,
    Browse, Lobby, TIME OUT!. This fixed LOBBY sitting under the crest.
  - `Menu3D.MENU_TOP_Y` is now 2.25.
  - Controls' and Options' footers are on the status ribbon with A / B discs
    (`LuchaKit.footer`); Options' BACK moved up to y -2.55.
  - ROUND n and PRACTICE sit on a cream tab at the bottom right of the match.
  - The "Pads: ..." line shows only with the F2 readout open.
  - Customize: its column is where every column stands, the order ends ADD, DELETE,
    BACK, and the four choice belts write their value alone (`value_only`).
  - The pop rule (Parker: "make them pop up an off the back ground thing before landing,
    dont just have them clip as they flip"): the Controls keycaps and the results name
    tiles lift off, turn, then land.
- **The UI pass, batches 2 to 8 (closed 11-11).** The whole record is in Top Dog
  Kit/docs/UI_PASS.md.
  - **2. The picker belt** (`belt_picker`, `LuchaKit.belt_picker`): every choice belt has a
    label cell, its value alone on the face, and its own arrows. The arrows pulse on the
    focused belt.
  - **3 and 4. Cards and lobby:**
    - Play together's cards sit in one lower row of five at 0.9.
    - A guest's lobby shows the host's settings on locked pickers (`Menu3D.lock_choice`),
      with LEAVE focused and "WAITING FOR <HOST> TO START".
    - The match's "X CLIMBING" sits on a plate beside the ROUND tab.
  - **5. The star marks the focus in every menu.** Parker chose this on 11-11, reversing
    his 11-10 "Options only". The pug crest stood over the belt above and hid its words.
    The crest now crowns each column's top belt.
  - **6.** The star is drawn at 1.45.
  - **7 and 8. Narrow windows:**
    - From 16:10 up, column menus anchor to the left edge (`Menu3D.anchor_to`). The cards,
      the online boards and the title logo follow.
    - Narrower, every camera-hung UI root (group `LuchaUI.UI_ROOT`) shrinks by
      half_w / 6.11 and lays out as at 16:10 (`LuchaUI._tick_narrow`).
    - The results camera finds the board's free space at any window shape.
    - The card row scales itself to stay inside the right edge.
  - **Still to check:** a real guest lobby on a second machine.
- **The line you can see (Parker 11-11: "there are times in both modes where my hand
  seems to be over the line but I cannot lock in").**
  - **First pass (bcda0c9), half undone.** It moved the pieces to fit the line:
    - the plaza's flags snapped and were lifted;
    - Del Mar's mast eye and buoy slid along the camera's sight lines;
    - the rope's sag was taken out.

    Parker: "I liked the way the flags slid up and the way location of things, I
    wanted only the invisible boundary line that you had to get over to be changed to
    match how it looked from the camera. That's all, i didn't want it to move the
    flags or ropes or the buoy."
  - **Back as they were:**
    - the flag string glides up and sags 0.12 (`LuchaUI.LINE_SAG`);
    - Del Mar's rope hangs from the mast's eye (z -1.15) to the buoy (z -2) with its 3.5%
      sag.
  - **The line follows the picture instead (`Game.lock_gap`).**
    - Main tells the game, every frame, where the camera is, and where the string hangs
      and how far it has glided.
    - A lock-in must clear what the string or the rope covers on screen, carried onto
      the climbers' plane along the camera's sight lines.
    - Each piece's furthest point counts (`Climber.reach_points`). The plaza uses the
      string's sag at that x; Del Mar uses the rope drawn as 12 points.
    - A host judging another machine's climber gives it `REMOTE_SLACK` (6 cm), since that
      camera frames the same way but may lag.
    - With `judge_by_view` off, it is the plain line.
  - **Kept from the first pass:**
    - Lock In stays wanted for `LOCK_BUFFER_S` (0.3 s), so a press a moment early locks
      the first tick you're over.
    - The line judged is the lesser of the line and the line as drawn
      (`Game.lock_line()`), so the rope's glide out and the string's glide up never
      count against you.
  - **Checked, not changed:**
    - The drawn hands reach 1.1 cm past their collision circles.
    - The drawn head reaches 7-12 cm past the head's ball, and only the ball counts: an
      open call for Parker.
  - `--lockline` proves it (8 checks):
    - a hand where the rope shows is on the line within 5 mm, though the view moves the
      line up to 0.72 m;
    - the gliding, sagging string within 0.01 mm.

## The Peak of DeGayo: the solo climb (Parker, 2026-11-11 night, built 11-12)

Parker: "you are now going to become my game designer on this next project ... design
the solo mode ... To the left of the town there is a great mountain called the Peak of
DeGayo. The goal of the solo mode is to scale this massive mountain ... at least 100
different distinct challenges ... It will be a rage game ... No where should feel super
safe." He was away for the night and asked for a showcase in the morning.

**Read `docs/peak/PEAK_DESIGN.md` before any solo work.** The rest of the record is
beside it: `CHALLENGES.md` (the 111), `AUTHORING.md` (how area data is written),
`PARTS.md` (the makers' parts), `AUTHOR_REPORTS.md` (each area author's doubts),
`MUSIC.md`, `SFX.md`, `FALLS.md`, `showcase.html`.

- **What it is.** One mountain as one cross-section, 1,030 m from the Sump to the bell,
  12 areas, 111 challenges, no checkpoints. Every fall is physical and lands somewhere
  real: the well (El Pozo) through the middle, the throat and slide tube outside, and
  the black river that carries everything over a 113 m waterfall into the Sump.
- **The course is data.** `tools/peak/areas/<id>.py` (one Python file an area, on
  `tools/peak/peaklib.py`) writes `stages/peak/course/<id>.json`. Never edit the JSON.
  `tools/peak/preview.py` draws an area, a challenge's window, or the whole mountain,
  and floods the air to find leaks.
- **The engine** is `stages/peak/`: `peak.gd` (the loader, cardboard rock, the save,
  the warp), `peak_things.gd` (movers, physics ropes, free bodies, fallers, holds that
  crumble, let go or get wet, the frozen climbers), `peak_zones.gd` (water and the
  swim, wind, geysers, bounce, puffballs, lightning, the dark), `peak_audio.gd` (twelve
  loops in step, mixed by where you are), `peak_backdrop.gd` (the Environment Maker's
  far layers). Slick is the meta `no_weld`, as Del Mar's buoy already was.
- **In the game.** Mode row `peak`; `Game.peak` and `peak_on`; `main._start_peak`,
  `_peak_camera`, `_tick_peak`; the title belt SOLO: THE PEAK; `PeakHud` (the Second
  Director's). No line, no lock-in, no chair. The save is `user://peak.cfg`: the pose,
  the course's clock, the time, the falls, the best height, the summits.
- **Two things added to the climber** (`climber.gd`): `float_mode` (in water the limbs
  work with nothing gripped, and a held limb's pull is paid by the chest, so only the
  water's push on a moving hand carries the body: THE SWIM; a spun stick turns the arm
  at up to 1.25 turns a second however fast it is spun) and `scramble` (the softlock
  net: lying on slick with nothing to hold, a weak pull that drags along the ground).
- **Measured** (`tests/peak_probe.tscn`, `peak_swim_probe.tscn`): the climber is 1.8 m,
  reaches 2.13 m, falls at 2.79 m/s². A pumped one-hand swing has no ceiling (3 s gives
  8 m/s: 23 m out or 11 m up). The swim tops out near 2.0 m/s.
- **Checks.** `--peak` (the lab: one of each mechanic, 20 checks), `--peakride` (the
  cart), `tests/peak_falls.tscn` (the rain test: three bodies at every challenge; 321
  dropped, none stuck, none lost), `tests/peak_drop.tscn` (a real climber down each
  great fall). Launch flags: `-- --peak`, `--warp=7.3`, `--peaktour=DIR`. In game F4
  arms the warp keys, `[` and `]` step through the challenges; a warped run isn't saved.
- **How it was built.** Eleven subagents each wrote one area from its row of the
  design; one composed the music, one synthesised the sound. The five maker sessions
  were briefed once each from `PARTS.md` and landed about 190 models. Top Dog wrote the
  design, the tools, the engine, the trailhead and the mountain's shared structure.
- **NOT DONE: nobody has played it.** Every challenge is right on paper only. Nobody
  has heard the music or the sound. Nothing is pushed and no build was made.

## Far backgrounds are flat facade pieces (Parker, 2026-11-13)

Said to the Second Director, of the dry hills behind the Peak's station, and passed on
to this book at his word: "I like how you made the background back there a flat facade
piece, that was good. You did a good job coloring it too to make it look nice, well
done", and then: "yes that is now the correct way to do far backgrounds, let top dog
know and make sure to put instructions on that in our main MDs".

- **The rule.** What stands far behind a scene (far hills, a far town, a far range, the
  far wall of a cavern) is ONE flat cut-out card standing well back. It is painted in a
  few broad rows that haze toward the horizon, with a few bold silhouettes cut into its
  ridge. It is not modelled terrain, and never an empty plane running to a ruled horizon.
- **The worked example** is the kit's `stn_far_hills` (`Top Dog Kit\source\stn_b_ground.py`
  and `stn_far_hills_design.py`; `Top Dog Kit\docs\PARTS.md`, P-B, the second list): one
  card 160 m wide and 6 to 14 m tall, standing 95 m behind the climb. A back row hazed
  toward the mountains' blue; a front row in ochre with a shade flank to each hill; olive
  scrub in drifts along the foot; cactus and scrub cut into the ridge, a trunk 1 m across
  so the ink cannot swallow it; mid-value colours, because the game's light lifts lit
  faces a long way.
- **The how-to** is in `Top Dog Kit\docs\HOW_WE_MAKE_KIT_PIECES.md` (section 7, "Far
  backgrounds are flat facades"), and for the Peak in `docs\peak\PEAK_DESIGN.md` section 7
  and `docs\peak\AUTHORING.md` under Looks on the `luchador-ui` branch.
- This is the same language as the cardboard sky and the modelled mountains of the plaza:
  the far layer is a painted card, the near layers carry the modelling.

## Open ground is designed, never a flat plane (Parker, 2026-11-13)

Said to the Second Director, of the Peak's station, and passed on to this book at his
word. Of the first ground: "make the entire ground area look beter since right now it is
a massive flat tan plane". Of the ground that replaced it: "your ground work was also very
good, make sure that info on how you did it is written down".

- **The rule.** Open ground is never one flat colour running to the horizon. It is one
  painted slab, 2 cm thick, all flush colour regions on one plane and no height, that runs
  off every edge of the screen at the close and the pulled-back camera.
- **It is laid out as a real place, in bands from the camera back:** tufts and flat
  stones; a worn road with a darker verge and ruts; a trodden yard with cart tracks;
  paving where people built; patched open country with one wandering line; two or three
  paler far bands. No more than about 4 m of one flat colour on screen. Real plants and
  rocks stand on its darker patches. Then a far facade card on the horizon (the rule above).
- **The worked example** is the kit's `stn_yard_floor` (`Top Dog Kit\source\build_stn_yard_floor.py`
  and `stn_yard_floor_design.py`; `Top Dog Kit\docs\PARTS.md`, P-A) with the props of
  `stn_b_ground.py`.
- **A trap for every maker of foreground:** the camera sits at about the climber's chest
  height, so anything standing in front of the play plane covers the climber up to its
  own height wherever the climber stands behind it. Foreground there is under 0.3 m, or
  stands where nobody stands behind it.
- **The how-to**, with the traps met on the way, is in `Top Dog Kit\docs\HOW_WE_MAKE_KIT_PIECES.md`
  (section 7, after the far facades), and for the Peak in `docs\peak\PEAK_DESIGN.md`
  section 7 and `docs\peak\AUTHORING.md` under Looks on the `luchador-ui` branch.

## The new climber replaces Defaultio (Parker, 2026-11-18)

Parker: "this is the new character model that will replace defaultio. Lets get it in game and
see how it looks", then "it will have different proportions, that is fine".

- **The model** is `models/character_cufinalt.glb` (his `Desktop\Character_Cufinalt.glb`): the
  moustached strongman in black trunks, on the 16-piece contract. It is now `Game.KNIGHT` and
  `Wardrobe.CLIMBER`, so every climber, the podium and the wardrobe preview wear it. Defaultio
  and both knights are kept.
- **The game copy:** the file named its left hand `L_HAnd`; the copy says `L_Hand` (the artist's
  file should too). Its six colours are pixel-identical on the house atlas, so it points at
  `../palette/house_atlas.png` with nearest sampling, like the Skeleton Knight.
- **The body layout is measured from it** (`climber/body_layout.gd`): each joint where its two
  pieces overlap, each shape inside its piece, so every mesh turns about its own joint. It is a
  different body from the knight: a bigger head, a longer torso, shorter shins, and wide hips
  with the feet set 0.54 m apart (the knight's were 0.18 m). The arm span and arm length are
  about the same. `shoulder_flare` and `shoulder_drop` are 0: its shoulders are modelled wide.
  The podium and wardrobe poses read the joints through `Layout.model_at()`.
- **The wardrobe, tuned for him** (Parker: "yes make the skin customization tuned for this
  model. There will be may more heads coming in for him in the future, so you can use the place
  holder pug and spiral heads for now too, those are also place holder though"):
  - SKIN recolours his skin and its darker muscle lines; SPEEDO his trunks and their shade. Each
    shade keeps the model's own ratio to its colour; his hair and moustache keep their browns.
    `Wardrobe` sorts each piece's vertices once by the atlas colour under them (his four:
    `CLIMBER_SKIN`, `_SKIN_SHADE`, `_SUIT`, `_SUIT_SHADE`) and makes one recoloured copy of the
    mesh per look, shared by everyone wearing it. Pieces, poses and collision never change.
  - HEAD is `HEAD_NAMES`: MOUSTACHE (his own), then Defaultio's PUG and SPIRAL heads worn on his
    neck as placeholders, in their own colours. A new head is a glb with a `Head` piece modelled
    on his neck (its top at 1.70 m), added to `HEAD_NAMES` and `HEAD_SCENES`.
  - The podium shows each finisher in their own look.
  - Saved climbers keep their numbers, so a saved PUG head (0) is now his own head, and a saved
    SPIRAL (1) is the pug.
- **A pry bug found on the way:** the pry check turned each contact normal by the defending
  piece's own rotation, but Jolt hands it over in world space already, so a push from a turned
  hand was misread. It reads the normal as given now.
- **Two tests followed the body, not the game:** `--swing` hangs the climber from a bar at its
  hip, and the wide-set left foot hung right under it (the idle foot now passes through that
  bar); `--prying` laid the defending hand straight above the upper arm, which the new
  hands-on-hips pose slopes at 55 degrees (the hand now sits on the arm's upper side and pushes
  along its normal).
- **One feel change, left for Parker's hands:** standing on wide feet, the body leans less into a
  reach, so a held hand overshoots its cursor and settles in about 1.5 s (the knight's took
  about 0.8). `--feel`'s "within 12 cm in 0.6 s" fails at 17 cm.
- **Checked:** lint 107; the batteries spike (signs), grab, frozen, groundlock, tower, scramble,
  climb, bend, feel, recovery, freeflight, swing, horizontal, floor, pace, fullreach,
  partialreach, neutral, selffold, chair, wrestling, chairwear, ring, roundchair, teamtoss,
  spawnspacing, practicespacing, chairsolid, bell, plazafloor, delmar, lockline, grow,
  startingbase, classicspawns, lockrecovery, personalcamera, korope, chairbodyhits, kostars,
  donkey, ropesides, prying, grapple_stability, peak, peakride. All pass but `--feel`'s one
  check above and `--selffold`'s eight "bends then stalls" checks, which fail the same way on
  main with the knight. Frames of it posed and in play: `builds\new_climber_look.jpg`.

## The lock-in burst comes from the climber, in the world (Parker, 2026-11-14 and 11-19)

Parker: "when you lock in in the vs modes, the confetti explosion should stay where the character locked
in, not change with the camera, so it should be worldspace not screen space", then "my lock in confetti
is not coming out of me, it is sill coming out of screen space".
- Every lock-in effect still builds its burst under the camera (each lays its pieces out by screen
  thirds). For a match lock-in, `lucha_ui.play_lock_effect` then calls
  `lock_effect_preparation.into_world()`: the root moves to `main.world`, scaled about the camera so
  the first frame looks the size it was made at, centred on the climber's centre
  (`Game.lock_effect_at`, set as the "made" freeze fires), 0.8 m toward the camera so the body and
  the stage don't hide it. It stays there while the camera moves on. All 60-odd effects take it,
  because every piece moves in its root's own frame.
- The wardrobe's preview and the winner's big confetti stay on the camera. The rule is in
  `docs/LOCK_IN_EFFECTS.md`.
- Checked: lint 281; customization_probe (the match burst leaves the camera and comes from the
  climber); rendered match lock-ins of confetti, bills and popcorn with the camera panning away.

## Dan's XP screens in the kit look (Parker, 2026-11-19)

Parker: "Dan added a bunch of XP stuff and the UI is a little different than ours. Have our UI guy
redo the new UI things so they are in our UI style. It already looks good, but it's a different style
with outlines and stuff".
- The UI creator's kit models (Top Dog Kit `docs\PARTS.md`, X) replace Dan's built looks; the code
  writes the numbers on their faces, and Dan's look stays as the stand-in when a model is missing:
  - `xp_title_belt`, the title's PLAYER XP belt (`ui3d/xp_championship.gd`): the level on the
    medallion, the amount and the next reward on cream faces, the fill only stretches. It hangs
    0.25 further left (3.60) so its wing keeps inside the edge at 16:10.
  - `xp_match_panel`, the results' MATCH XP panel (`ui3d/xp_results_compact.gd`): the category and
    its XP in the cream window (`window_top/bottom/width`, `feed_top`, read by the summary), hung at
    x 3.42 from the board's middle, its straps under the board's rim.
  - Lit stars no longer glow (the kit is matte): they grow 1.3 and turn the title's gold.
  - `reward_card` and `xp_notice`, the in-match notices (`ui/pinata_reward_notice.gd`): 3D pieces on
    the camera with the other UI, top left, at 0.9 of the UI's scale. The gem and the stars carry the
    rarity's colour (pips one to five); the two top rarities give off a puff of `xp_burst_star`.
    They slide in from the left edge and out the same way. Without the 3D UI (a unit test) the 2D
    cards stand in.
- Left as Dan made them: the level-up fireworks (glow sprites; Parker asked the UI creator for a video
  of a solid version, not a game change), and the layouts that aren't live.
- Checked: lint 283; customization_probe, match_xp_probe, xp_star_tail_probe, landing_xp_probe pass.
  xp_display_probe (still on the old 500 XP curve), xp_tally_probe and xp_gain_probe (both time out)
  fail the same way on main before this. Frames: `builds\xp_kit_look.jpg`, `builds\xp_kit_notices.jpg`.

## The results board hangs still (Parker, 2026-11-22)

Parker: "when you end a game, the screen that hands down sways back and forth slightly. Make it not
sway", then "it can keep the settling swing", then "the settle swing glitches into position after
it drops".
- `ui3d/results_board.gd`: the half-degree idle sway that never stopped is gone. The settling swing
  stays, and now grows from zero in the last part of the drop (`SWING_FROM` 0.4 s, a damped sine
  peaking near 2.2 degrees): it used to start at 2.5 degrees the frame the drop ended, a jump.
- The same day's look at the UI's pulsing while it drifts ended with nothing changed: the ink's
  thinning and steadying, sub-pixel crease lines, inverse hulls on the UI, lines baked into the UI's
  meshes, FXAA off, MSAA (the ink does not draw under it) and SMAA were each tried and put back.
  Rendering at 1.5 and scaling down did help, at about 43% of the frame rate (395 to 225 fps on the
  title, RTX 5060): too much for weak PCs. "We are keeping FXAA."

## One branch: main (Parker, 2026-11-22)

Parker: "make main the only branch, so like catch up second director so he is on main too and make
sure we dont lose his work".
- Every session now works on `main` in this checkout (`TopYourPals`). The worktrees `TopDog-luchador`
  (branch `luchador-ui`) and `TopDog-env` (`env-pass`) are retired, and the branches `luchador-ui`,
  `env-pass`, `new-climber` and `merge-test` are deleted. All but `merge-test` were wholly in main;
  `merge-test` (85b7776d) was an old trial merge whose two parents are both in main.
- Kept: the Second Director's playtest-shot ledger (`docs/peak/playtest/shots/_seen.json`), and the
  worktree's own builds 0.3.104-0.3.140 (1.9 GB, now `builds\luchador_worktree_builds`).
- The title logo: the worktree's uncommitted `kit/models/title_logo.glb` was the kit's older file
  over Dan's patch (11-10: two triangles filling a small hole in the banner slab). It was dropped,
  and the kit's own `models/title_logo.glb` now carries Dan's patch, so a kit sync can't undo it.

## The VS card, the last lock-in's linger, and three fixes (Parker, 2026-11-22)

- **THE VS CARD** (Parker: "Each round, I want a 'VS' title card to come in from left and right of
  screen, connecting at the middle ... slam together, sit there for 2 seconds, then split and fly
  away into the background, and the round starts"; "we do want the FULL name of the climber").
  The design is `docs/VS_CARD.md`; the pieces are the UI creator's `vs_half_l`, `vs_half_r`,
  `vs_spark` (Top Dog Kit PARTS.md V). `ui3d/vs_card.gd` plays it in the HUD's near space: in 0.35 s,
  slam 0.15 s, hold 2.0 s, then out in 0.4 s, back off to the left and right the way they came (Parker, later the same day: "instead of it flying into the background, just have it fly back off to the left and right"; a launch over the horizon came first). The host shows it before every round of the round modes
  (`Game._rpc_versus`, two or more fighters, not practice, not the Peak), picks each climber's made
  name early so the card can show it (`_next_names`), and starts the round as the halves leave
  (`VsCard.ROUND_STARTS_AT`). One fighter a side: the full name on two lines, its "THE ..." title
  under it; the Steam name on the strip (hidden offline). Box stand-ins if the kit pieces are missing.
- **The last lock-in lingers** ("have the last person to lock in have the camera linger on them for
  one second longer"): through the pause a lock-in ended (Dan's 0.3.147 made every pause 3.0 s, up from 1.6, so no second is added on top: `Game.LOCK_LINGER_S` 0),
  the camera held on that climber (`lock_linger_climber`), until the next turn or the VS card.
- **The Steam name is top right, over the clock** ("steam name is drawn in the top left over the EXP
  stuff"): centred over the buckle, a long name kept on screen (`LuchaUI.STEAM_CHAR_W`).
- **A climber frozen inside a live one** ("this foot has penetrated and severed and made this guy
  stuck ... This sort of thing can't happen"): online, a freeze poses the frozen climber where its
  owner had it, which can be inside another. The piece-by-piece nudge left the live climber stuck 8
  times in 9 (`tests/frozen_inside_probe.tscn -- --old`). Now `Climber.free_from`: overlapped planted
  ends let go, the nudge, then, if still sunk past `IMPALE_DEPTH`, the whole climber lets go and
  moves to the nearest clear spot (up first). 0 in 9. A drop onto a frozen foot never stuck (0 in 15).
- **The triggers under Steam Input** (Dan's triggers moved the match camera, Parker's did not): the
  layout bound the camera actions to a trigger input named "soft_pull", which Steam does not have
  (its layouts use "click" with a "Soft_Press" activator) and dropped without a word. Now
  `SteamInput._trigger_click`. A raw pad always worked. Not yet tried on a pad under Steam.
- **The announcer, a stand-in** ("do option 1 first for now as a place holder"; Parker will record the
  names' words himself): the VS card has the system's text-to-speech voice read "NAME! Versus! NAME!"
  (`VsCard._announce`, rate 1.35, pitch 0.85, the master volume; `audio/general/text_to_speech` on).
  The call outlasts the card; Parker's recordings will be timed to it.
- **The XP meters flush** ("make the EXP bar and the filling behind it on the same geometric plane so
  the outline shader doesn't ink the yellow bars"): the UI creator's round 8 of `xp_title_belt` and
  `xp_match_panel`; the ticks and the fill's edge carry no ink now (`builds\xp_meter_flush.jpg`).
- **The drawn hand left the wrist when spun** ("my hand was like glitching off my body a bunch for a few
  frames while I was spinning"): the physics hand never left (7.5 cm at most), but its mesh, turned
  every frame by THE DRAWN WRIST, was also blended between physics ticks by smooth motion and smeared
  up to 0.5 m off. The hand mesh's own blending is off now (it still rides the blended hand):
  `tests/hand_spin_probe.tscn` (windowed, `-- --rate=N` turns a second), at most 0.18 m at every rate.
- Checked: lint; hud_probe (its one failure, the clock lifting for a banner, fails the same without
  these changes); frozen_inside_probe; frames `builds\vs_card_beats.jpg`, `builds\vs_card_hold.jpg`.

## The code sweep, online first (Parker, 2026-11-23)

Parker: "do a code sweep for bugs and optimizations, with an emphasis on online net code", then "Fix
them all. Also the line should not be camera dependant, I just wanted the line moved to be more in
line with where it looked like it should be based on the camera, but it should not actually de
dependant on the camera. Originally it was just not close". Four reviewers read the match flow, the
lobby, the stream and the per-frame paths; every finding was checked against the code, then fixed.

- **The line where it hangs** (`Game.lock_gap`, `bar_y`, `_rope_line`): a lock-in is judged against the
  drawn line's own shape on the play plane, the plaza's flag string with its sag, Del Mar's rope with
  its sag. No camera, no glide: every machine judges a pose the same. `REMOTE_SLACK` 0.06 -> 0.01.
- **Match flow** (`game/game.gd`): a lock-in or final pose is refused unless it is in the arena, a
  whole body, and (another machine's climber) within 2.5 m of its last streamed pose
  (`_valid_lock_pose`: a forged pose 1e20 m up hung the host's spawn search); the spawn search is
  bounded; a fighter who leaves during the VS card takes the card down and the next pair is picked
  (no ghost); the last match's failed tops, sinkings and lock presses are cleared at a start; a
  held-up claim at time-up is asked three times then judged in the air (it asked every tick for 16 s);
  the time-up pass runs 10 times a second; guests count the clock down between packets and ignore a
  late one; the cosmetic RPCs (bell, exertion, slap, fart, floatie) are rate-limited per machine.
- **The stream** (`net/pose_wire.gd`, `_rpc_pose_q`, `_rpc_still`, `_owner_clock`): a pose is 100 bytes
  on the wire (was 200) and carries its owner's clock, so puppets play back evenly; an unmoved climber
  sends a few bytes, not its pose (an idle full lobby cost the host about 180 KB/s); a repeated pose
  adds no sample; a puppet jump over 0.6 m is placed outright and anything this machine runs lets go
  of it (it swept through everything at 90 m/s); blended poses reuse one array; `stream_hz` is worked
  out once a tick. The old dead pull pass is gone; holds by a machine that left are forgotten; two
  players taking each other in one round trip no longer both lose their grip (the higher id lets go).
- **The chair**: other machines' copies touch only the arena and the tower while held or for 1.5 s
  after a throw (the host judges every hit; hits landed twice); my own throw no longer snaps back; an
  unchanged chair pose goes out as a keepalive twice a second, not every tick.
- **The pinata**: its numbering restarts with every match (a machine that had seen more pinatas
  under another host dropped the new host's first ones and their rewards).
- **The lobby** (`net/net.gd`, `ui3d/lucha_online.gd`, main): a late Steam "lobby created" is left; a
  refused or failed join no longer wipes local play, and joining ends a local match first; member
  updates are coalesced (every ready toggle resent every climber's pose to everyone) and poses go only
  to a machine new to the room; "host left" is said once; the player's own settings come back on
  leaving and the chat is cleared; guests' chat and names are cleaned and their "[" escaped (no
  markup); the host's lobby opens again after a failed match load (`leave_results`).
- **Start-up effects** (Dan's `ui3d/lock_effect_preparation.gd` and the effect groups): at most three
  loads in flight, a slow load is never failed on time alone, a failed effect is retried at the next
  match; the common effects load on worker threads, one heavy unit a frame; `drain()` collects every
  load before the game quits (`main.quit_game`): quitting mid-load segfaulted.
- **Per frame**: the camera isn't moved once settled (`_cam_move`); the narrow-window pass, the HUD
  fade and the nameplate edge write only on change; glyphs and drawn wrists write only on change;
  `tower_top` is kept until the tower changes; the VS card's sparks are built before the slam.
- Tests: `tests/pose_wire_probe.tscn` new; the lockline battery now checks no camera moves the line;
  the net battery's "a load arrives" check is retired (no loads since Dan's rework); a bare Game in a
  test starts its rounds without the VS card (`versus` with no listener).
- **Wire change**: Dan's build and ours must both have this before playing together (GAME_VERSION).

## The star wipe says LOADING, both ways (Parker, 2026-11-23)

Parker: "make sure the star screen transition has a little spinning star that says loading in the
corner and also that it shows up when you leave the solo mode too".
- `main._wipe_through(work, ready)`: the star closes, a small turning gold star and LOADING (the
  title font, ink edge) fade in at the bottom right, the work runs on the black, and the star opens
  once the new scene is ready. `start_peak_wiped` uses it, and so does the new `leave_peak_wiped`:
  QUIT TO MENU from the Peak (offline) closes the star, puts the menu up behind it, opens on it.
- The loading star turns whenever the game draws frames; while the climb itself is being built the
  game is busy and it holds still for that moment.

## The Options table, Controls in Options, the menus' glyphs (Parker, 2026-11-23)

Parker: "The options screen needs a complete upgrade. Make this stuff land on a table and make it always
draw on top of the scene. Like it also sinks into the ring sometimes. Also make sure the controls page
has all the keybinds like Dan's new camera controls. Also have the controls button be in the Options
menu instead of the main menu. Also make sure these glyphs are not being drawn when you pause so they
are not showing up on the menu screens", then "have the controls menu be a controller on the table
that when you highlight floats into the air", "it can be based on the one we use in the game start
game pad recommendation screen".
- `ui3d/lucha_settings.gd`: the UI creator's `options_table` (PARTS.md O2) with the mixer desk, the TV
  and the boot screen's `boot_pad` standing on it, the whole set hung on the camera in the banner's
  frame (it can never sink into the world). They drop onto the table one after another (6% squash,
  the table hops). The pad, focused, floats up and bobs with `controller_focus` round it; picked, it
  opens Controls; Controls' BACK returns to Options. BACK sits alone, centred.
- CONTROLS is off the title menu (the pause menu keeps its own).
- The Controls board's second page: LOOK AROUND, ZOOM OUT, PLAYERS CAMERA, PINATA CAMERA, FART, with the
  kit's new icons; `Players.EXTRA_ACTIONS` are saved and swapped like the rest (the camera toggles have
  no keyboard key by default).
- The limb letters are hidden on every menu screen (pause, Options, Controls, the AI settings,
  customize, results).
- The title belt's medal: Dan's 0.3.145 patch (no disc behind the LEVEL rosette) had been lost to the
  flat-meter re-land; re-applied to both copies (game and kit). Dan's reward_card edit (no pips) is
  newer than the kit's copy: the UI creator was told. Frames: `builds\options_table.png`.

## Record

- **2026-11-07:** plan, then P0–P7 in one session.
  - The 2D spike failed; the game moved to Jolt on a plane.
  - All batteries pass.
  - A release export boots.
- **2026-11-07, 0.1.1:** pads drive the menus, Steam starts late, the house cel and ink look is in.
  - The random crowd and tower tests are now seeded, so runs repeat. An unseeded run once reached 11.4 cm in the crowd test.

## Lock-in preparation and performance gates (2026-11-13)
All registered cosmetic effects now route through ui3d/lock_effect_preparation.gd. Background preparation prioritizes the selected effect and fairly advances other variants in bounded menu batches; early requests still play immediately. Bills, Dog Toys and Roses use 48 lossless baked meshes verified against original arrays. Math's identical material is explicitly preloaded during scene loading, and Math/Autumn prepare individual variants. Atlas swatches use exact existing metadata bytes, audited against every named PNG texel. Visuals, quotas, shadows and motion are unchanged. See docs/LOCK_IN_PERFORMANCE.md for mandatory cold/prepared CPU, geometry/resource, cleanup, overlap and rendered gates, memory tradeoffs and startup/GPU limitations. This work was not exported, versioned, committed or pushed.


## Approved common lock-in effects (2026-11-15)
35 approved common cosmetics integrated into saved customization, network appearance validation and real match dispatch. Names, exact budgets and measured cold/prepared/cleanup results documented in LOCK_IN_EFFECTS.md. Latest reviewed artwork retained; cancelled effects excluded.


### Approved Food and Onions revision (2026-11-19)

Installed ten revised non-elote Food meshes, including the open husk-wrapped tamale; elote remains byte-identical. Food retains90pieces/11cachedmeshes/one shared atlas material. Added two onion half meshes with concentric cut faces; Onions now81pieces (9whole,18halves,27crescents,27dice),14cachedmeshes. Whole bulbs reduced by50percent from the reviewed18; omitted slots still consume their original random samples to preserve other trajectories. Food/Onions scoped preparation, triangle, mesh-array and node budgets updated from measured costs. Four fresh cold/prepared audits passed; actual match freeze dispatch validated90/81pieces and catalog IDs. Prepared maximum CPU3.369ms Food/2.222ms Onions; CPU figures do not measure GPU cost. No export or version change. Review/installation records: C:/Users/growi/Documents/ChatGPT/Top Dog/effect-reviews/tamale-onion-revision/handoff.json.


## Vines installed (2026-11-22)

Approved Vines installed in customization and attached match freeze dispatch. Uses the reviewed character_cufinalt surface bakes, eleven body wraps plus ten batched joint bridges, randomized per-part variants and 3.2-second upward growth. Settled decoration remains with its frozen owner and stops processing. Shared atlas/shader material, 34 cached meshes, 17,068,832 serialized mesh-array bytes plus surface metadata; 35,136 triangles and 22 total nodes per decorated climber. Total retained geometry scales with decorated climber count. Incremental background loading and deferred cold attachment prevent missing the first request. No runtime geometry generation or gameplay physics added. Four customization replays produced four profiles; actual Game._rpc_freeze dispatch, network appearance normalization, duplicate attachment, settled restoration and wrap cleanup passed. Geometry regression: 710,976 surface samples and 107,520 bridge samples, zero measured penetration in tested fixtures. Not a proof for all self-intersecting poses; GPU cost unmeasured. No executable export or version bump. Evidence: C:/Users/growi/Documents/ChatGPT/Top Dog/effect-reviews/vines-new-model/installation/.


## Spiders installed (2026-11-22)

User-approved effect registered as Spiders (spiders), persistent attached cosmetic. Corrected larger rear body, eight legs shortened10%, twelve cached gait poses, forward distance-based crawling over the current character's mesh surfaces. Up to two random available pose pockets receive webs; nearby static world-layer tower collision surfaces may complete a pocket. Shared world-space outlines reserve the full web before weaving, reject edge-crossing/containment with8mm clearance across all owners, retry alternate pockets, and permit fewer webs when blocked. Removal releases reservations; separate preview worlds remain isolated. Six roaming spiders plus up to two weavers, at most11nodes; no extra physics bodies. Pose setup is frame-sliced, temporary query caches discarded after setup. Shared atlas and13cached meshes,517420serialized-array bytes; continuous crawl processing persists with the frozen owner. Customization replay, rapid preview cancellation, network selection normalization, actual Game._rpc_freeze dispatch for simultaneous owners, overlap isolation and cleanup passed. Tested maximum2512triangles/9nodes for those random matches, not the configured worst-case limit. GPU cost not measured. No executable build or version change. Evidence: C:/Users/growi/Documents/ChatGPT/Top Dog/effect-reviews/spider-webs/installation/checks.json.

### 2026-11-22 — Gold, Absolute Zero, Spiders approved integration
Gold and Absolute Zero now appear in the catalog and attached-effect dispatcher; latest seamless Spiders routes and shared legendary distance throttling retained. Actual customization and match-freeze integration checks passed without errors or preparation-budget warnings. Source installed only; no build requested or exported.

## Spiders web rendering and lock-in stall fix (2026-11-22)
Webs and spiders now have separate shared alpha materials sampling the house atlas; white web strands are double-sided and bypass opaque ink. MultiMeshes start with zero visible strands, and spiders remain hidden until initialized, preventing the complete-web setup flash. Surface fitting and crawl sampling yield in bounded slices. Rendered profiling traced recurring 24-30 ms stalls per body part to surface_get_arrays GPU readback. A shared CPU geometry bake for the shipped climber and head scenes removes those reads; UV-recoloured meshes retain their geometry-source key. Unknown meshes retain a once-per-mesh fallback cache. Regenerate ui3d/spider_body_geometry.res with tests/deep_freeze_review/bake_spider_geometry.gd when source geometry changes. Compressed bake: 297,061 bytes (not a GPU mesh). Two fresh rendered customization/match tests measured zero runtime mesh readbacks and maximum setup slices 2.514-2.767 ms; these are CPU slice measurements, not whole-frame GPU timings. Cold material preparation still measured about 8.3-8.6 ms in the preparation harness. Preview web creation, hidden setup, cancellation, actual match dispatch, duplicate attachment, node budgets and cleanup passed. Source installed; no executable export or version bump. Evidence: chat workspace effect-reviews/legendary-install/visual-integration.log and effect-reviews/spider-webs/.

## Absolute Zero cold lock-in and icicle count (2026-11-22)
User requested first-use hitch correction and 6-10 icicles. MIN_ICICLES/MAX_ICICLES now 6/10; runtime budgets are 11 mesh instances, 450 triangles and 12 nodes including the effect root. Frost shares the CPU body-geometry bake with Spiders, now including vertex normals, and uses the Wardrobe recolour source key. Shipped models no longer read geometry back from the GPU on lock-in. Candidate filtering, obstruction checks and root fitting yield in approximately 1.5 ms slices. Static frost/mist materials and base meshes are serialized and preloaded with the effect script, removing the measured 42.761 ms first preparation call. Rendered cold test: preview 10 icicles, maximum setup slice 1.522 ms; actual match 7 icicles, 1.520 ms; zero geometry readbacks, no preparation warning, hidden initialization/cancellation/cleanup and catalog budgets passed. CPU setup measurements, not a GPU frame benchmark. Existing downward mist, shine and shared legendary LOD retained. Unknown meshes retain a cached runtime fallback; regenerate the shared bake when character geometry changes. Source installed, no executable export/version bump. Evidence: chat workspace effect-reviews/deep-freeze/frost-cold-integration.log.

## Mandatory legendary cold-start audits; Gold quality revision (2026-11-22)
Parker requires millisecond audits for all future effects of this kind so first loading/lock-in does not hitch. The standing acceptance procedure is now in docs/LOCK_IN_PERFORMANCE.md under Mandatory first-lock-in audit: cold/prepared actual menu and match, asynchronous slices, first draw, baseline GPU/frame comparison, simultaneous/persistent instances, cleanup and visual startup checks. CPU timings alone are insufficient.
Gold audit found 43.677 ms material preparation and 26.066 ms actual freeze before correction; rendered first draw separately reached 50.622 ms. Gold now preloads serialized atlas materials/star mesh, samples the shared CPU body bake instead of get_faces, and chooses a cached surface only when a twinkle begins. A 32-square loading viewport draws the immutable body/star layouts for four frames to prepare render pipelines; it never plays a burst or sound. Unexpected early attachment waits for preparation; normal menu-prepared transformation and sound remain atomic. Loading/pipeline time is not claimed eliminated, only moved before activation. Final rendered actual menu/match setup 0.234/0.202 ms, freeze call 0.420 ms, zero readbacks; visual/material, save/network dispatch, duplicate attachment, three-star budget, cancellation and owner cleanup passed. Sound remains unchanged. Persistent node budget includes the transient audio player (five nodes maximum).
RTX 2080, 1920x1080 Forward+, isolated 50-body scene: final 1/3/50 Gold GPU medians ~1.575/1.584/1.576 ms versus baseline ~1.571-1.580 ms, within run variance. Single first-draw frame max 2.558 ms versus baseline max 2.945 ms; driver caches were not cleared, so this is not proof for every GPU or a clean-driver install. CPU setup across 50: median 0.187/max 0.323 ms; adding 47 Gold effects synchronously still costs 10.329 ms in aggregate. 24 distant effects throttled under shared legendary LOD. No universal no-lag claim. Full-game and weak-hardware testing remain distinct from this isolated benchmark. Source installed, no executable export/version bump. Logs and report: chat workspace effect-reviews/gold/quality_integration.log, gpu_quality.log, gpu-quality.json.

## Match effect preloading and Pi�ata audit (2026-11-22)
Parker requested a pre-match loading opportunity for every player's equipped lock-in effect, including Pi�ata, preserving outlines and atlas colors. Added game/match_effect_preloader.gd and a host-authoritative ready barrier before gameplay. Offline, real UI and two-peer ENet readiness checks passed, including stale-message rejection and disconnected waiters. All64 current registry entries have validated render warmup. Pi�ata retains its original shaders/colors/sound; CPU collider sampling and bounded async placement replace gameplay GPU geometry readbacks. Outlined 50-body first/repeated/concurrent collection audits passed; detailed limits/evidence are in LOCK_IN_PERFORMANCE.md. Source updated, no executable export. Petrified remains staged for visual approval.


## Petrified installed (2026-11-22)
User-approved Petrified registered as a legendary persistent body-surface effect in saved/network appearance, customization and actual match freeze dispatch. Installed assets live under ui3d/petrified, independent of review tests. Random grey stone cracks and moss, targets 16-22 six-blade grass tufts on valid moss cracks (fewer when placement search exhausts), rare outward-curving dandelion, event-driven randomized dust/rubble on grabs with overlap suppression. Shared legendary owner counting retained; settled processing stops. Maximum 22 grass tufts/2112 grass triangles, optional 264-triangle flower, bounded 7 rocks/18 dust; 27-node and2600-triangle decoration budgets. Match preloading includes rendered stone, flower, grass and debris pipelines before readiness. No sound yet: user will supply recordings. Installed integration test passed catalog/menu/profile/network selection, randomized replay, cancellation, actual Game._rpc_freeze, duplicate attachment, grab overlap, original material restoration, frozen restoration and cleanup. Full freeze dispatch measured5.686ms in rendered test; isolated50-character prior audit: settledGPU1.680ms versus1.591ms baseline, shared grass placement peak1.117ms. These are scoped results, not full-match guarantees. Native renderer exited abnormally after successful results/capture, consistent with prior review shutdown behavior. No executable export/version bump. Evidence: chat workspace effect-reviews/petrified/installed_check.log, gpu-quality.json and installation/menu.png.


### Cosmetic rename (2026-11-22)
Petrified display name changed to Ruined at user request. Internal petrified ID retained for saved/network selection compatibility. No executable export.


## Named crystal effects installed (2026-11-22)
Approved eight separate legendary lock-in choices: Ruby (ruby), Sapphire (sapphire), Emerald (emerald), Quartz (quartz), Rose Quartz (rose_quartz), Topaz (topaz), Amethyst (amethyst), Rainbow Quartz (rainbow_quartz). Color is fixed by selection; growth positions/timing, facets and sparkles remain random. Shared resources under ui3d/crystal_growth; no dependency on review scenes. Uses latest cooler body/triangular film, tuned body/spike tints, geometry-contained interior crystal origins and32 outward-drifting sparkles split between body and crystal faces. No fog, large enclosure or sound. Original effect backup retained in chat workspace. Shared outline/shader code unchanged.
All eight registered in saved/network appearance, menu, attached freeze dispatch, persistent budgets and existing match preloader. Shared prepare draws skin, shards and sparkle pipelines before readiness. Max70shards/1680triangles plus32sparkle quads/64triangles;18total nodes; cached CPU root clearance data, no runtime GPU geometry readbacks. Shared legendary population controls15/10/5Hz persistent sparkle updates. Installed rendered integration passed two menu replays per variant, correct fixed color, random growth, actual Game._rpc_freeze, duplicate prevention, material restoration, frozen restoration, rapid cancellation and cleanup. Prepared menu attachment max1.232ms; whole freeze dispatch max1.065ms in this test. Prior isolated50-character current shader audit: settledGPU1.752ms versus baseline1.581ms, largest pose slice.295ms/shared setup1.125ms, RTX2080/1920x1080/Forward+, driver cache retained. Not a universal full-match no-hitch guarantee. Native renderer returned abnormal shutdown after successful reports/captures as in prior reviews. No executable export/version bump. Evidence: chat workspace effect-reviews/crystal-growth-enclosure/installation/, installed_check.log and gpu-quality.json.


## Customization previews and mineral readability (2026-11-22)
Customization now restores attached previews after rebuilding the model, including entry/head/skin/profile changes; deferred restoration uses WeakRef cancellation and waits for the turning pose to settle. Spiders webs and Absolute Zero frost/icicles verified in actual customization captures. Strengthened installed mineral film to .90 hue saturation with .88 chosen-color blend; spikes .95 shade blend/.55 base opacity. Atlas and outline retained; no extra geometry/particles. All eight auto-preview/color and actual-match dispatch/cancellation/cleanup checks passed. 50-character installed shader GPU audit: settled median1.858ms versus1.607ms baseline (about+.251ms), max setup slice.593ms, shared frame1.163ms on RTX2080. Combined preloader audit flagged existing Spiders preparation steps13-36ms during loading; not a clean all-effects prep-budget pass. Native renderer abnormal shutdown follows completed reports. No executable export. Evidence: workspace effect-reviews/crystal-growth-enclosure/{menu_fix_check.log,color_fix_check.log,installed_check.log,gpu-tuned.json,installation/tuned-*.png}.

Build 0.3.149 exported to builds/TopDog.exe with customization preview restoration and stronger mineral colors. Release title and match smoke checks both passed with exit 0 and rendered screenshots. Existing Spiders loading preparation warnings remain documented above.


## Build 0.3.150: crystal film and natural previews
User requested softer mineral body film with readable facets, unchanged spike strength, and working customization previews. Film now uses .50 hue saturation (cap .68), .72 underlying tint blend and increased triangular value contrast. Crystal/spangle shaders retain strength; per-instance crystal_opacity, sparkle_opacity and film_coverage isolate layer opacity from atlas alpha and other characters. Body remains opaque.
Natural menu selection revealed seconds of invisible async setup missed by prior forced-tick tests. Frost now starts visibly while icicles fit; XZ broadphase prunes impossible ray/triangle tests. Spiders starts weaving before remaining crawl routes finish, preserving age. Twelve original gait meshes/materials saved losslessly as ui3d/spider_prepared.res; runtime prep uses cache. Preview disposal cancels bounded setup before freeing script instances. Menu and match validation passed, no GPU geometry reads; observed spider setup slices roughly3ms. Existing Vines background preparation warning remains outside this fix.
Windows export0.3.150 succeeded. Direct computer-use test of the exported executable selected effects with actual menu arrows and observed Absolute Zero icicles, Spiders web/crawlers, and softened faceted Amethyst. User resumed control during verification, so game left open. No claim of universal zero-hitch performance. Evidence: workspace crystal-growth-enclosure natural_preview_check.log, surface_match_check.log, color_fix_check.log, build-preview-fix.log, installation/tuned-*.png.


Rainbow Quartz retired at user request. Removed from menu, catalog metadata, attached/preparation registries and preloader; old selections migrate to Quartz. Seven mineral choices remain. Review backup retained; executable not rebuilt.

## Build 0.3.151 (2026-11-23)
Exported builds/TopDog.exe with Rainbow Quartz retirement, Quartz-specific facet contrast softened from .55 to .72 on the dark swatch multiplier, and 10 percent crystal-section color boost except Amethyst. No added geometry or effects. Release title screenshot confirms version0.3.151; title and demo processes exited0. Demo screenshots showed the plaza without a visible climber/HUD, so match-entry validation is inconclusive, not a confirmed gameplay pass. Evidence: workspace effect-reviews/crystal-growth-enclosure/build151-*.png and logs.

## Crystal ink and white-wash trial (2026-11-23)
Effect-local transparent crystal shader now uses derivative-scaled thin facet-edge ink, with matching growth/opacity. Global outline compositor is unchanged because it executes before transparent crystals. White rim/edge albedo mix reduced .55/.22 to .12/.05; specular .95 to .45, roughness .10 to .18, reduced emission. Body film and mineral swatches unchanged; previous shader backed up in workspace crystal-before-ink.gdshader. Seven-variant render completed without shader errors. Prepared50-character RTX2080 1080p GPU median1.748ms vs1.573ms baseline; max CPU setup slice.236ms, shared1.119ms. No added geometry/draw passes. Audit reports completed, then native renderer returned abnormal shutdown as in prior reviews; not a clean-exit claim. Trial source only, no new executable. Evidence: workspace effect-reviews/crystal-growth-enclosure/mineral-ink-frames/000.png, gpu-ink.json, gpu_ink.log.


Build0.3.152 exported in place on2026-11-23 with effect-local crystal ink edges and reduced white rim/specular wash. Export and packaged startup exited0; screenshot confirms0.3.152. No script errors in export/launch logs. Background preparation still emitted over-budget warnings for other cosmetics (including sewing_kit9.136ms); this is not an all-effects hitch-free certification. Evidence: workspace crystal-growth-enclosure/build152-engine.log, build152-launch.log, build152-title.png.


## Build0.3.153 and separate bump trial (2026-11-23)
Approved stronger body facet values installed for Sapphire, Emerald, Rose Quartz, Topaz and Amethyst; Ruby and Quartz retained. Exported builds/TopDog.exe0.3.153, packaged launch/normal exit passed. Separate film_bump.gdshader remains under export-excluded tests/crystal_growth_enclosure and workspace only; no production effect references it. Procedural derivative normal relief follows triangular boundaries with1.8mm apparent height and capped slope, no added geometry. Review50-body RTX2080 1080p settledGPU1.773ms vs1.566ms baseline; max setup slice.223ms/shared1.109ms. Reports and rendered comparisons completed; native review shutdown returned abnormal as previously observed. Bump not approved/installed. Evidence workspace crystal-growth-enclosure/{gpu-bump.json,bump-closeup.png,facets-closeup.png,build153-launch.log}.


## Crystal missing sides corrected (2026-11-23)
Actual shard mesh audit found all30 tested side vertices had inward normals. Reversed triangle winding and normals in ui3d/crystal_growth/shard.res; verified all24 triangles outward and every geometric edge shared by exactly2 triangles. Positions, UVs,72vertices,24triangles unchanged; no extra passes/material changes. Corrected original review baker too. Rendered close-up completed; skin film untouched and bump remains separate. Source correction only, no new build. Evidence workspace crystal-growth-enclosure/shard_audit.log, shard_fix.log, crystal-sides-fixed.png. Backup shard-before-winding-fix.res retained.


Build0.3.154 exported in place on2026-11-23 with corrected outward crystal face winding/normals. Skin pattern unchanged; separate bump trial excluded. Export and packaged launch/normal exit returned0; screenshot confirms0.3.154. No script/export errors in build154-engine.log or build154-launch.log. Evidence in workspace effect-reviews/crystal-growth-enclosure/.

## Build 0.3.155 (2026-11-24)
Rebuilt the single builds/TopDog.exe from combined main 783186dc and bumped the local network version to0.3.155. Windows release export succeeded without script/export errors. Two bounded rendered launch checks (240 and900 frames) returned native access-violation code -1073741819; the longer run remained alive beyond10seconds. Both logged Vines preparation warnings (about120–136ms). This is not a clean launch/shutdown validation; no gameplay verification or crash fix is claimed. Logs: %TEMP%/topdog-build155.log, topdog-build155-launch.log, topdog-build155-launch-long.log. No push performed.

## Held chair replica correction (2026-11-24)
Host/client screenshots exposed independent client grip joints ignoring subsequent host chair rotations. Chair snapshots now carry the host grip basis relative to the gripping body. Client chairs stay frozen, follow that basis on the displayed carrier, and retain the authoritative contact offset; no client grip joint competes with the host solver. Replica pose deltas provide release motion. Damage and generation rejection retained. Focused chairreplica, chairhandoff and chairlatency batteries passed with fails=0; live two-computer validation remains outstanding. Source only, not rebuilt/pushed. Historical grapple requested for discussion identified as0.3.101 (parent of bfbe800b), before0.3.102 deliberate prying. Grappling unchanged pending user review of that behavior.

## Restored spring grappling, first refinement (2026-11-24)
Restored0.3.101 live spring contacts, equal opposing local forces, remote owner force samples with250ms expiry, grounded-group support, strain/stretch breakaway and0.22s regrip protection. No deliberate shove/pry meter. Kept later cyclic-grab prevention, reciprocal collision cleanup, ghost/rope fixes and chair replica correction. Spring integration now accounts for both simulated masses, off-center rotational response and next-step stiffness; grabbed neutral limbs yield rather than servo to stale poses, with0.25 passive end-joint friction while unsteered. Main live-grip knobs are in Feel under grapple_*. Defaults retain0.60m maximum stretch and original strain thresholds. Remote spring behavior requires live multiplayer tuning.
Batteries springgrapple, neutralgrapple, chairreplica and chairhandoff completed with fails=0. Tests cover two-way force/momentum, tension and stretch releases, no shove load, fresh/stale remote samples, small-DI grip retention and chair regression. Initial exact restoration reproduced26rad/s held-wrist motion; final fixture wrist-relative peaks2.70/1.55rad/s, with whole-body settling still present. Neutral test now distinguishes forearm motion from wrist-relative spin and checks final-second settling (whole-hand peaks1.83/4.86rad/s), rather than mislabeling all early world-space motion as wrist jitter. Not a universal no-jitter guarantee. No rebuild or push; executable remains0.3.155. Evidence: %TEMP%/topdog-spring-verified.log.

## Absolute Zero smaller fallback (2026-11-28)
If regular placements leave fewer than6icicles, retry half-size then quarter-size placements, stopping at6. Smaller passes use size-aware separation and permit more than2per part, keeping tower/body blocking and fitted-root checks. Each pass caps expensive attempts at64 and retains frame slicing/cancellation; maximum count10 and render budgets unchanged. Rendered actual-body validation: regular6, forced small-only6/6 across2runs, impossible fitting0 with clean completion; zero geometry readbacks. Observed max CPU setup slice5.990ms on first normal run,1.621/1.678ms fallback runs,1.593ms no-fit; no universal hitch-free claim. Cannot promise6when even tiny placements have no safe surface. Source only, no new build. Evidence workspace crystal-growth-enclosure/frost_small_check.log. Emerald/Topaz saturation changes also remain source-only.

## Build 0.3.156 (2026-11-28)
Rebuilt the single builds/TopDog.exe from main32a609f3, including restored spring grappling, chair replica correction, cosmetic updates and pulled Peak changes. Local version bumped to0.3.156. Export returned0; importer logged f.is_null errors. Bounded rendered packaged launch returned native access-violation code -1073741819; atlas UID fallback warnings appeared. Build completed but runtime validation is not clean. Logs: %TEMP%/topdog-build156.log and topdog-build156-launch.log. No push performed; GitHub version remains0.3.155.

## Correction: 0.3.156 shutdown diagnosis (2026-11-28)
The earlier reported startup failure was a test-path error: --quit-after bypassed Main.quit_game and reproduced the documented exported Godot native teardown access violation. The unchanged0.3.156 executable rendered its title and exited0 using --shot through the real quit path. Existing tools/check_windows_build.ps1 title and demo checks both returnedPASS/exit0 with no runtime errors. Inspected title shows0.3.156; demo capture shows only the arena, so gameplay entry is not verified. Engine forced-teardown behavior itself is not repaired; normal game shutdown already has the workaround. Added explicit supported validation guidance to CLAUDE.md to prevent repeating this mistake.
Import also regenerated palette/house_atlas.png.import with a different UID and default settings, causing atlas UID fallback warnings in the packaged build. Restored the tracked canonical import file without changing atlas pixels or shaders; current binary still contains fallback warnings until re-export. No rebuild/version change/push in this diagnosis. Evidence: %TEMP%/topdog156-real-quit.log, topdog156-title.png, topdog-check-b43bc722d3ed498e9164448f63e9b524, topdog-check-97f21f3f42fa45ec9b01610d40defc78.

## Immediate Absolute Zero branch (2026-11-28)
Branch codex/absolute-zero-immediate-lock. Frost material and world bounds are bound synchronously before first yield; visible onset begins at10percent progress, continuing3.5s freeze timing while icicles fit in bounded background slices. Preview and match share this path; nonanimated restoration starts settled and preserves age. No extra meshes/passes or runtime readbacks. Test immediate film/process visibility, age monotonicity through setup,6-10icicles, settled restoration and cancellation material cleanup passed. Synchronous activation226/202us, setup max5.958ms cold and1.521ms subsequent (cold fitting spike remains; not a zero-hitch claim). Source only, no export/push. Evidence workspace crystal-growth-enclosure/frost_immediate.log; reusable tests/absolute_zero_immediate.tscn.



### 2026-11-29 — Host development network NPC and grappling investigation

F4 development mode, then numpad * during a hosted match adds one Network test NPC; repeating replaces it. The NPC uses a separate physics world and exchanges quantized poses and interaction forces through a synthetic delay/loss queue (100 ms RTT, +/-15 ms one-way jitter, 1% packet loss). It is a passive physical target with a ScriptDriver for controlled tests, not a competitive AI player or an actual Steam client. Test matches are excluded from XP. It does not take a turn or lock in. Moving props are sampled collision proxies, so this harness is not a chair ownership or Steam routing test.

Battery --devnetworknpc controls both actors through neutral, light-input, opposing-pull, and released-input phases at 0/100/200 ms RTT. Functional checks cover isolated ownership, delayed pose delivery, bidirectional forces, replacement, finite simulation, and cleanup. The stress fixture aligns a hand contact directly and can introduce overlap; measured instability is a reproduction lead, not a representative real-network benchmark. All three initial profiles reproduced rapid relative wrist rotation and a grip release. Existing springgrapple and chairreplica checks also passed. No general grappling feel constants changed in this task.

Proposed follow-up: first stabilize spring response to remote contact-point corrections and neutral wrist constraints; then ramp newly caught forces, require briefly stable contact before catching, and expose strain before sustained-load breakaway. Preserve swings and cooperative pulls. These are proposals, not changes already applied.


## Grapple feedback and passive-catch trial (2026-11-29)
Isolated on codex/grapple-feedback-passive-catches. See docs/GRAPPLE_FEEDBACK_TRIAL.md for implementation, verified tests and remaining jitter limitations. Local glyph strain arcs and remote limb glow only; no shake or latch dwell. Skips cycle-blocked candidates before passive-contact selection; end contact capacity increased. No main-build replacement or push.


## Neutral grappling jitter investigation (2026-11-29)
Experiment branch codex/grapple-feedback-passive-catches; see docs/GRAPPLE_JITTER_TESTS.md for reproducible cases, fixes, measurements and limitations. Receiving-side grip collision suppression, reliable held-limb state across force packet gaps, coupled planar spring solve, instant catch with50ms force ramp, neutral-only end damping and passive folded-joint braking. No camera or limb shake effects. No export/main push.


## Chair body-hit nudge audit (2026-11-29)
Confirmed6f8c3956 selectively restored grappling, retained chair changes, and added chair replica orientation correction. Body-hit nudge was still present but piece-mass capping made it nearly disappear into intact joints. Experiment branch now budgets articulated arm/leg nudges by connected limb mass; incoming impulse remains capped, head-only KO unchanged. See docs/CHAIR_BODY_NUDGE.md for before/after measurements and validation.

## The ropes again: taken by touch, a length that cannot stretch, nothing that throws (Parker, 2026-11-28; playtest three, notes 149, 151, 165)

Parker, playing the Peak in 0.3.156: "ropes are weirdly springy, they should not stretch and launch you" (149); "when it comes to a moving object and a rope, the rope should be prioritized" (151); "ok ropes must be reworked again. They should be on the auto grab thing again like the walls, so a regression of how hands connect with them, but still we need them not bouncing and flying around" (165). Then, to Top Dog: "read the notes over in second director, see if you can fix the swinging on ropes as they are shit right now." The notes and their first plans are the Second Director's (`docs/peak/playtest/PLAYTEST_NOTES.html`); the work is here, on main. Not built: on Parker's word.

**What was throwing him.** Measured, the stretch at rest was small (1 cm on a 9 m chain). The throw came from two other places:
- **The hand on the rope was the hand being steered** (the 11-19 lever rule: a rope was held only while its button was down). A steered limb is driven at over two body-weights, paid by the chest: stick down, the hand hauled the rope's pieces apart (the stretch he saw) and the chest was shoved up past the grip (the launch).
- **A moving limb's pull was handed whole to the gripping hand, sideways part and all**, and a hanging rope answers nothing sideways: the grip was shoved across, the rope swung out, and the body went with it. The bench: reaching the free hand straight up for 3 s carried the body 1.4 m sideways and its GRIP a metre up.

**What changed.**
- **ROPES ARE TAKEN BY TOUCH, LIKE THE WALLS** (`peak_things._tick_rope_grabs`). Any free hand or foot (its button up, holding nothing) that touches a rope takes it and keeps it; press that limb's button and it lets go, as it does of rock. Nothing collides with a rope, so "touching" is the end's distance to the rope's line (`ROPE_REACH` 0.2 m). The lever rule (11-19), "only while the button is held" (11-20) and "only the steered limb" (11-23) are gone.
- **A ROPE BESIDE A MOVING THING WINS** (151): a free hand or foot stuck to a mover's body lets it go for a rope it touches.
- **THE TETHER** (`_tick_rope_tethers`): each hand or foot on a rope may be no further from the rope's top than the rope's own length to where it holds. Past that, the speed AWAY from the top is taken off (`ROPE_BRAKE`) and never given back (nothing stored, nothing thrown), and what has gone past is brought back at `ROPE_CREEP`, moved not pushed. Done to the whole climber as one, so its limbs keep their own swing about the grip; when rock or a mover also holds it, only the gripping end is held to the length. A line strung between two points holds from both ends. The weight on a rope's end is held the same way.
- **NOTHING THROWS** (`ROPE_RISE` 1.5 m/s, `ROPE_RISE_SLACK` 0.4): hanging by ropes alone, the body goes TOWARD the rope's top at a climbing pace at most, and slower once its middle is within half a metre of its highest grip (a rope cannot push: a body that rises past its grip was thrown). Across the rope, the swing, it goes as fast as it likes.
- **A ROPE ANSWERS ONLY A PULL ALONG ITSELF** (`climber._tick_joints`, the rope payers): the gripping hand is given only the part of a moving limb's pull that lies along its rope and pulls on it. The rest, and any push up the rope, is paid by the chest: the limb moves against the body, and the rope hangs where it hung. Swinging is the pump's (`_pump`), on purpose.
- The rope's pieces are as light as they were (note 20: rope and climber swing as one pendulum).

**The bench** (`tests/peak_rope_bench.tscn`; it had gone stale: under the lever rule its climber, no button held, let go at once and fell). New parts: STRETCH (at rest), DROP (let fall with one hand on the rope's line: it takes the rope by touch as it passes). `-- --no-tether` runs the ropes without THE TETHER, to measure against. On the 9 m chain:
- reaching the free hand straight up 3 s: the body went 1.4 m sideways, got 0.24 m above its own grip, and the grip was carried 0.99 m up; now 0.7 m, 0.10 m and 0.10 m, fastest upward 1.1 m/s (was 1.8);
- a fall caught at 1.6, 2.6 and 3.5 m/s: 1 cm past the rope's length at most (5 cm without the tether), back up at 0.7 m/s at most;
- five pushes of the pump still swing it out to 43 degrees, as before; hand over hand it climbs 3 m in 5.4 s.

**Known and left:**
- Any free hand or foot now catches a rope it brushes, a falling one included: that is the walls' rule, as asked. If a dangling foot catching the rope below gets in the way, that is the next call for Parker.
- Riding a mover past a rope, a free hand holding the mover swaps to the rope (151, as asked).
- Note 177 (the winch crank and levers following the hand from 0.8 m) is the Second Director's and untouched.
- The numbers (`ROPE_REACH`, `ROPE_BRAKE`, `ROPE_CREEP`, `ROPE_RISE`) are constants in `peak_things.gd`, first guesses from the bench.
- **Checked:** lint 385; `--peakrope` (rewritten to the touch rule, the tether and the rope against a mover), `--peak` (its rope check no longer presses the button; its pump is timed by the whole body's speed, as the bench's is), `--peakrules`, `--peakride`, `--peakdonkey` all pass; the mine's own rope (`cuerda_minero`) on the bench: no stretch at rest, a fall caught within 1 cm, 3 m climbed in 4.8 s. Not played by a person yet.

## Combined main and left-bumper reset (2026-11-29)
Merged all local branch tips and origin/main d0df7efa into local main, preserving soft-body contacts, grapple feedback/jitter refinements, chair limb-mass nudges and Peak updates. Left bumper alone held for three real seconds resets a live climber to their original round spawn (nearby clearance if occupied); centered countdown and increasing grayscale cancel on release and clear on success. Online requests validate ownership and reject stale/rapid repeats. Merge integration passes soft contacts into candidate selection and isolates soft-body contacts/holder lookup by physics world. Reset, ENet ownership, spring/neutral grappling, chair replica/handoff and articulated-body reaction checks passed, RESULT fails=0 without runtime errors. Version advanced to0.3.158 for the requested single Windows rebuild. No push requested.

Build0.3.158 export completed successfully in builds/TopDog.exe; atlas import UID/settings unchanged. Packaged title and demo launch/capture/normal shutdown checks returned0 with no runtime errors. Inspected title confirms0.3.158; demo capture shows the arena without players, so full packaged gameplay is not confirmed. Soft bench scrape, hang, stand and eight completed fails=0; local tug exceeded the steady-motion threshold (online tug passed), retained as an outstanding stress limitation. The first broad bench reached the frame watchdog during scrape after earlier cases passed; remaining cases were run separately. Logs: %TEMP%/topdog-build158.log, topdog-158-merged-tests.log, topdog-158-bench-*.log. No push performed.


## Standalone grip, chair, reset and camera refinements (2026-11-29)
Kept separate from partner soft-body changes. Reciprocal catches enabled, capped render-only contact closure, stronger red enemy grip feedback, collision-time thrown-chair nudges, chair slide-out removed, reset tremble/confetti, and LT Players -> Personal -> Pinata cycle (RT camera action removed). See docs/GRAPPLE_REFINEMENTS.md for validation and remaining overlap-stress jitter. Source only; no rebuild or upload.


## Shared main release 0.3.160 (2026-11-29)
Merged origin/main90b6da71 (including Parker's explicit soft-body removal6e2e1f77) and all local branch tips. Our latest reciprocal grips, chair impacts, reset effects, stronger red indicator and LT camera cycle now live on main; Peak rope updates are retained. Removed the obsolete soft-contact merge argument. Shared version0.3.160 is committed once; local exports must not bump it. See docs/SHARED_BUILDS.md and tools/build_windows.ps1 for same-commit/same-engine exports and build-info.json. No executable rebuilt during this merge/push task.


## Controller loading screen (2026-11-30)
Replaced the corner spinner and plain match-preparation overlay with a shared full-screen controller guide, current saved pad/keyboard binds, and a bottom progress bar. Match progress counts prepared effects and five piñata variants; completed local loading explicitly waits for peers. Peak reports completed area builds before final preparation. Error return remains available. Visual preview and offline loading passed; simulated online fixture failed its final phase assertion (line46), so online completion is not validated. Source only; executable not rebuilt.

## Loading-screen visual style (2026-12-01)
Matched the controller guide and progress bar to LuchaKit colors, ink outlines, gold/red panels, stars and bunting. Replaced the enlarged raster controller with a crisp vector illustration. Renamed player-facing Fart labels to Taunt in the guide, controls settings and Steam Input manifest generation; action IDs and bindings unchanged. Rendered preview passed without script errors. Source updated; packaged executable not rebuilt during this styling task.

## A warp stands the climber up (2026-12-02; the a6 frames)

Parker, through the Second Director: "see if he can bug fix whatever issues you ran into." The a6 FRAMES agent found every w4 frame showed the climber limp after a warp (knockout 0, LIVE) once it had stayed 9-12 s somewhere, worst under 6.1's vent. **The cause:** `Peak.warp` (and `tests/peak_watch.gd`'s `stand()`) moved the climber's current pose to the new spot, and nothing ever stands a crumpled climber back up, so a body heaped by the vent's throws arrived heaped, and stayed so through every warp after. **The fix:** `Climber.standing_pose(feet)` is the body exactly as `build` left it (hands on hips), recorded at the end of `build`; the warp and `stand()` put the climber in it. Warps are a dev tool only (F4 and the brackets, `--warp=`, the frames), so play is unchanged.
- `tests/peak_limp_probe.tscn` (`--watch=limp:6.1:20:6.2,heap:6.1:6.2`): after 20 s at 6.1 the body was 0.47 m from its middle to its lowest piece (heaped); warped to 6.2 it stands, 0.84 m, both feet stuck; the warp's pose equals a freshly built climber's to the millimetre.
- **Checked:** lint 399, `--peak` and `--peakrules` pass.

## Parker's a6 calls, and the break pieces (2026-12-02)
Parker answered the a6 La Chimenea calls one by one, then: "do everything, when done, push to main".
- **The bellows:** the sole stays on its bracket; only the pleats and the top board move (`PeakThings._frame_bellows`).
- **The statues:** both carved in one stone (statue tone `carved:#hex`), so neither reads as a second climber.
- **Breakables:** "i think right now we are using place holder breaking animations. So when we make breakable objects in art passes, their breaking chunks need a pass too." A breakable's chunks are now its own model, a broken piece of it (`PeakThings.CHUNK_BY_SKIN / _KIND / _AREA`), scaled to each chunk. a1-a6 have theirs: forja_chalk_shard, gruta_crazed_shard, templo_stone_shard, rotten_wood_shard, boulder_chunk (aguas_catwalk_shard and glaciar_ice_shard as before). An uncracked breakable goes in a dust puff, and a falling rock breaks up at the end of its life instead of blinking out. **The rule from now on:** every art pass that makes a breakable also makes its break piece.
- **a7's chalk and strata, seen through a6's way out:** in a7's own pass.
- **The pan chains:** they hang from an iron hanger beam (forja_hanger_beam).
- **Sparks:** a burst and a clang at each drop hammer's landing (mover def `strike`).
- **The dynamite fuse:** the spark burns into the stick.
- **The east wall's ring sockets in 6.7:** they stay where they are.
- **Grates 2 and 3:** their collision is trimmed to the drawn grate.
- **The cool bosses:** a per-placement tint (deco `tint`).
- **The rake handles:** they follow the rafts (follower how "reach").
- **The three held flint knobs:** each is rooted in the wall on its own boss, and the ruled line is broken (forja_flint_knob_held).
- **The right-stick look-around:** the art reviews judge the fixed cameras only.
- **Dan's work on origin/main:** merged into main before the push.
- **Checked:** `tests/peak_calls_probe.tscn` (chunks, bellows, strike, rakes, statues, tint) all pass. The a6 w9 frames show every fix in game. peak_things_probe's "wrap: a wrapping mover waiting past its far end is not solid" fails, but it was failing before this work.

## Shared source 0.3.161 (2026-12-02)
Pulled partner Peak updates through f2fa6f97 and combined our styled loading guide, straight connector lines, dedicated LB reset tile, camera cycle inside the LT tile, and Taunt labels. Both previous local branch tips were already included. Shared version advances once in source; both machines must pull the same main commit and use tools/build_windows.ps1 with Godot4.7.2. Rebuild explicitly cancelled by user; existing executable remains0.3.160.

## Peak menu launch heap-crash fix (2026-12-02)
Reproduced the real sliced menu launch exiting with 0xC0000374 while the all-area threaded prop prefetch ran alongside main-thread scene loads. Removed those uncollected parallel requests; area dressing continues incrementally through LuchaKit's retained scene cache. Source regression reached a live player (development-engine teardown still hit its separate access violation). Rebuilt builds/TopDog.exe in place, version0.3.161 plus local fix. Two real packaged menu-path checks reached PEAK_MENU_READY, rendered the climber in Peak and exited0 without runtime errors (TEMP/topdog-check-8413f8a710f14d1eabca6d62e56a89d7 and topdog-check-5c540963b01a48b7a1bee1dd96fcb343). Added --peak-menu-check and Scene peak to the packaged validation tool. No push performed; partner does not have this local fix yet.

## The live grip holds: a joint, and who hangs holds (2026-12-02, Parker's playtest with Dan)

Parker, after playing the new grapple online: "when we were attached to each other, the location of our limbs was still sliding a decent amount, instead of being better attached. Also, for some reason, the feet when attaching to any part of the tower were weirdly teleporting around and through the tower. Also, when grappling each other, there was still a large amount of shaking back and forth, even with no inputs from us. Please fix that, it seems like some kind of physics bug. Also get rid of red circles and aura indicating pull and tension." Grappling is Dan's; these four are Parker's ask to Top Dog. Not built, not pushed: on Parker's word.

- **The red circles and the aura are gone.** `climber/grip_strain_overlay.gd` is deleted and nothing draws strain (the local arcs too: they were the same indicator). The strain numbers still travel (`grip_strain_bytes`), unused.
- **The feet on the tower.** `grip_presentation.gd` draws a grip closed by sliding the hand or foot's mesh to its contact. It did that for a hold on a FROZEN climber too, which is a weld with no contact offsets of its own: it read the last live grip's (or none: the two pieces' centres) and drew the foot up to 0.3 m into the tower. Only a hold on a live climber is closed up now.
- **The sliding: the grip is a spring JOINT.** The grip was a force the script put on the hand each tick, divided down so a 0.4 kg hand could take it. It came out five times softer than its number: a player hanging from another sat 6 to 11 cm off the grip (the probe, both on one machine). Now the hand is tied to the held piece by a spring joint the solver works with the body's own joints (`Climber._make_live_spring`: a 6DOF joint, linear springs on x and y, free to turn), 80 body weights a metre: 4 to 12 mm under the same load. `_tick_live_contact` only measures it, softens it at the force cap, and peels it on strain. Three things came with a grip that really holds:
  - **The tie is through the hand's own middle** (where the middle of the hand is on the held piece), not the touching point on its rim. A stiff tie on the rim of a small hand turns the hand instead of holding it, and the solver cannot keep that (two hands tied rim to rim were driven 12 cm through each other).
  - **A hand in a hand is one tie**: the second to close borrows the first one's and only draws by it. If the first lets go, the second ties its own middle.
  - **The hand that holds a climber passes through it; the arm behind it does not** (`_pass_through`: the holding hand or foot against the held climber's body and limbs, not its hands and feet, so it can still catch that hand back). First built with the whole holding arm passing through; Parker took that back the next day (see "The holding arm is solid", 2026-12-03).
  - **The strain is what the grip really pulls with** (the cap at most). At the cap a grip lets go after about a second, or at once past 0.6 m of stretch. Read off the stiff joint's own number, every grip in a pile of jostling bodies was shed.
- **The shaking: online, whoever hangs by the grip holds it on their own machine.** The cause (tests/grapple_shake_probe, two machines' worth of physics with the stream's delay between them): the held climber is a puppet a fifth of a second behind, and the pull sent back arrives later still. One player hanging from another's foot whipped it to and fro, harder each swing, until the grip tore after 1 to 4 s with nobody steering, at every delay from 0 to 200 ms. A stiff tie answered late cannot be made steady, so nothing stiff crosses the network any more. The grip's owner decides how it is held (`_grip_mode`), from who hangs by it (nothing else holds them up), and says so with every pull it sends:
  - **TIGHT:** I hang by my grip. My hand follows the held piece, tight, on my machine: my weight is carried where I am. On the other machine the held piece carries my mass at once (`_carry`: a lump pinned to it, weighing what I weigh), and only what is left of my pull crosses, smoothed (`_send_link`), aimed at a point instead of along a line (`_apply_led_pull`).
  - **LED:** the one I hold hangs by my grip (I caught them). The same the other way round: THEIR piece follows my hand on their machine (`_tick_follow`), my hand carries their mass here, and their machine answers each tick (`hold_out`, `Game._rpc_hold`, `accept_hold`).
  - **SOFT:** both stand on something. A soft, well damped tether on each machine, nothing sent across.
  - **LOCAL:** both on one machine: tight, no delay.
- **Checked** (headless, `--no-steam`):
  - `tests/grapple_shake_probe.tscn -- --frozenfeet --shake`: 0, 100 and 200 ms round trip. Hanging from another's foot, hand in hand while hanging, and both standing: no release, the grip within 1 cm (hanging) or 6 cm (standing, soft). Caught while falling: held at every delay, the caught player does not drop (it fell 1 to 2 m and tore loose before). On one machine: 12 mm.
  - Dan's batteries pass with 0 fails: `--springgrapple --neutralgrapple --grapplerefine --gripfeedback --gripmotors --incomingjitter --contactjitter --devnetworknpc --neutralnetwork --net --grab --wrestling --frozen --tower --climb --scramble --neutral --recovery --swing --horizontal --groundlock --chairbodyhits --roundreset --resetnet --thrownbodyhit --chairreplica --chairhandoff`; lint 409/0 (two scripts fewer: the overlay and a spike). `--net` passed five times running after one more fix: a caught player that is warped lets go of the hand that caught it (`apply_pose`), or it was hauled back and its lock-in refused. Three of his checks were changed to the new rules (a load at the cap takes a second to peel, not a quarter; two fixtures no longer move the tie to the hand's rim).
  - `--selffold` fails 8, the same 8 as before this work.
- **Not checked:** two real computers over Steam. The probe is two physics worlds with a delayed, lossy link in one process.
- **Left over:** a standing player with a grip sometimes sways about 5 mm at 3 Hz in its own body, with the tether set to almost nothing too (so not the grip); the old build did about the same. A hanging pair swings as a pendulum does and settles slowly online, because little of the swing crosses.
- **The knobs** (`data/feel.gd`): `grapple_stiffness` 80, `grapple_damping`, `grapple_soft_stiffness` 6, `grapple_soft_damping`, `grapple_load_smooth`, `grapple_load_gain`, `grapple_carried_mass`, `grapple_load_lead`.

## The holding arm is solid: only the hand passes through (2026-12-03)

Parker, on the 12-02 grip: "Arms that hold players should not pass through them. Maybe just their hands can to prevent the shaking, but the arm shouldn't be able to phase through people other than just the hand. Fix that then push."

- **Only the holding hand (or foot) passes through the climber it holds** (`Climber._pass_through`): its body and limbs, never its hands and feet. The forearm and upper arm behind it meet that climber as any body does. The same on a machine that only sees the grip (`set_remote_grip`).
- **Why the whole arm had been let through:** two of Dan's fixtures (`--neutralgrapple`, `--contactjitter`) and the probe's standing case began with one forearm inside the other's (bodies teleported together in the standing stance, where the elbows stick out past the hands). A solid arm is shoved out of that, and the grip strains at its cap until it lets go. Nothing in play starts that way: a hand reaches a body before the arm behind it can. The fixtures now reach hand first (`battery.gd` `arm_out`: the arm straight out, as the body is drawn), and the probe stands its two side by side, hands 0.4 m apart.
- **What a solid arm costs:** an arm jammed against the body it holds pulls on its grip; at the force cap the grip lets go after about a second, as any overloaded grip does. A soft standing grip gives a few centimetres instead (two bodies stood overlapped on purpose: 8 to 13 cm; side by side: under 1 cm).
- **Checked** (headless, `--no-steam`): `tests/grapple_shake_probe.tscn -- --frozenfeet --solidarm --shake --case=hanglocal,hanglocalrecip,hang,hangrecip,hangcatch,oneway,recip,pull,pullrecip`, 0 fails (hanging: within 1 cm at 0, 100 and 200 ms; caught while falling: held; standing: within 6 mm). `--solidarm` is new: the forearm and upper arm have no exception against the held climber, the hand has, on both machines, and letting go takes them away. Batteries, 0 fails: `--springgrapple --neutralgrapple --grapplerefine --gripfeedback --gripmotors --incomingjitter --contactjitter --devnetworknpc --neutralnetwork --grab --wrestling --frozen --roundreset --resetnet --tower --climb --scramble --neutral --recovery --swing --horizontal --groundlock --chairbodyhits --thrownbodyhit --chairreplica --chairhandoff`. Lint 409/0.
- **`--net` flakes on its bell check** ("bell clip reaches all peers"): 3 runs of 5 failed it today, 2 passed all. One clip's message lands a few frames late on two of the three machines and is counted with the next clip. It is a sound message timed against 4 frames, nothing of the grip's; not looked into.
- **Shared version 0.3.163.** Merged Dan's 0.3.162 (the Peak menu launch crash fix) and advanced once: the grip's network messages changed on 12-02 (`_rpc_pull`'s arguments, the new `_rpc_hold`), so a 0.3.162 build must not meet this one. Both machines pull this commit and build with tools/build_windows.ps1. Not built here.
- **Dan's 0.3.162 commit did not load from source:** `Main._check_peak_menu_launch` came indented with spaces in a file indented with tabs, which Godot 4.7.2 refuses ("Used space character for indentation instead of tab"), so `game/main.gd` and everything that loads it failed lint. Those five lines are tabs now; nothing else of his is changed. Lint on the merged tree: 410/0.
- **Not checked:** two real computers over Steam.

## A did nothing in the menus: Steam's action numbers, read once (2026-12-05)

Parker: "a controller is currently plugged in, the game is running, but the controller does not work. Weirdly, the sticks work, but the A button does not. I tried 2 different Xbox One controllers." The game's log said why: at start every action's number came back 0 except menu_up, menu_down, menu_left, menu_right and menu_select, at 7 to 11. Steam had not finished loading our layout list and answered from the shared dev app's own (app 480), which has those five names under other numbers and none of ours. `SteamInput` asked again only for the zeros, so the stick and the limbs came right and "menu select" kept reading 11: the d-pad's down in our list.

- **Fix:** `SteamInput._ask_handles` asks for every number again twice a second and takes any new non-zero answer; a change is written to `input_log.txt` ("Steam's action numbers read").
- **Checked:** lint 410/0; `--input --inputreconnect --devices` 0 fails. Those run without Steam, so the race itself is NOT reproduced or checked: the next launch under Steam is the test (the log line above shows what Steam answered).

## Ropes: one limb at a time (2026-12-05, playtest note 236)

Parker: "only one limb can attach at once. So whichever limb touches first, it attaches. You can still use all your limbs, but until you unnatach the one that is attached, no limb can connect to a rope, other or the same rope you are on." `PeakThings._tick_rope_grabs`: while any hand or foot holds a rope piece, none takes a rope; with none on, the limb nearest a rope that tick takes it, and only that one. Rock, walls, movers and a rope bridge's planks are untouched (`_is_rope_piece` leaves planks out), and the tether is unchanged. Checked: `--peak --peakrope --peakrules --peakride` 0 fails with two new checks (a second hand touching does not take the rope; once the first lets go, the other takes it and one limb is on); lint 410/0. Not checked: the written two-hand rope climbs (a1's ropes, a4's vines) played by hand with one limb on.


## Crystal Caverns and Magma variants (2026-12-05)

Parker requested a Crystal variation matching solo-climb Crystal Caverns and a coal/forged-magma variation of Ruined. Added `crystal_caverns` (Crystal Caverns) and `magma` (Magma) to the effect catalog, attached dispatcher and finite preparation registry. No Windows export or release-version change.

- Crystal Caverns retains the established bounded, randomized crystal fitting, local transparency, facet outlines and 32 sparkles. Its independent materials use the same matte-atlas UV lookup as the cavern: #CDB6F2, #B59BE6, #7FE3F0, #EDE3FF, #E2D2FF and the #C3A6EE crystal-thread tone. Atlas UVs are baked at authoring time; no gameplay texture readback. Lighting still affects perceived colors. Existing mineral variants are untouched.
- Magma uses randomized Ruined-style fissures over coal shades, shader-driven magma pulses, eight persistent soft rising steam quads, and shared Ruined grab detection. One pooled 4–7 coal-piece/18-dust reaction at a time, with the existing Forge `sizzle_01.wav` or `sizzle_02.wav`. No foliage. Three additional meshes, at most 108 triangles; seven-node cap includes the shared grab watcher. Transformation completion is separate from continuing steam. Steam updates use the shared legendary population LOD; body uniforms stop updating after transformation. Cleanup restores materials and removes the legendary membership when no other attached effect needs it.
- Preparation renders the new body/shard/steam/debris pipelines and silently warms the two existing sizzle streams. Actual customization menu, twice-randomized previews, saved/network IDs, match `_rpc_freeze` -> UI attachment, duplicate guards, restored effects, no-overlap touch reactions, material and LOD cleanup all passed in `tests/solo_variants_installed.gd` (exit 0). No Steam/WAN test.
- 50-character RTX 2080/1080p local render audit: median GPU 1.645 ms baseline, 1.643 ms persistent Magma, 1.783 ms persistent Crystal Caverns, 1.949 ms during 50 simultaneous magma touch reactions. First prepared two-effect attachment 5.152 ms combined; maximum observed Magma setup 4.522 ms, shared crystal fitting slice 1.288 ms. First-activation rendered-frame maximum 14.294 ms for the 50-Magma run and 10.094 ms for the 50-crystal run, with four activations admitted per frame. These are local scene observations, not an incremental-cost guarantee: another game executable was open, driver cache was not cleared, and frame pacing was capped at 120. Visual GPU harness printed SOLO_VARIANTS_PASS before the known native renderer shutdown exit; the real-menu integration harness exited cleanly. Audit/preview: workspace `effect-reviews/solo-variants/`.

## Crystaline approved (2026-12-07)
Parker approved adding the cavern-colored crystal variant and named it Crystaline. Updated its customization display name; retained crystal_caverns as the stable saved/network ID and its existing match/preload registration. Existing 50-player audit remains applicable: cosmetic label only. No Windows export requested or performed.


## Forged approval; Miner and mushroom-growth review prototypes (2026-12-07)

Parker approved the lava skin as **Forged**. Its stable ID remains `magma`, with existing catalog, match and preload integration. No Windows export requested or performed.

Two new effects are **ready for visual review, not registered in the gameplay catalog or exported** (standing approval requirement):

- **Miner**: six cached, atlas-mapped meshes (yellow/orange hollow lamp helmets, steel pickaxe, coal, gold ore, lantern). 63 pieces and 18,036 triangles. Every left/center/right region gets 2 yellow hats, 2 orange hats, 4 pickaxes, 6 coal, 4 ore, 3 lanterns. Three size classes, bounded launch jitter and lanes, original .4 launch height, upward toss, drag, gravity, tumbling, grow/shrink and 3.2-second cleanup. Twelve random activations passed quotas, distinct profiles and cleanup. Spawn max 1.769 ms in the visual audit; 50-burst stress max spawn 1.201 ms, aggregate animation update max 7.880 ms for all 50. Review source/assets: `tests/miner_review/`; workspace `effect-reviews/miner/`.
- **Mushroom growth**: four actual garden-kit forms: jardin_bell_mushroom, jardin_bell_young, fit_shroom_cap_thick and fit_shroom_cap_b. Bell stem height is compressed separately to retain readable cap thickness; standalone caps receive matching cream stems. Atlas colors are preserved. Skin uses warped, fine-grained moss with the garden palette. Same baked body roots/interior clearance and paced setup as Crystaline. Cap envelopes are checked against all captured body/accessory mesh boxes throughout continuous growth (union with the growth origin), and against earlier caps. Shrink trials precede rejection; the final cap must also clear its own attachment body. Conservative boxes may omit visually available spots. No gameplay geometry readback, no new colliders, no persistent update after growth. Review source/assets: `tests/fungal_review/`; workspace `effect-reviews/fungal/`.
- **Audit:** RTX 2080, 1920x1080, driver cache not cleared. 50 upright/sideways/inverted climbers produced 446 mushrooms across all four forms, 173 reduced caps and 17,604 rejected candidate placements; independent intermediate-growth checks found no body-box intersections. Fitting max slice 1.366 ms, shared slice 2.339 ms. Median GPU: baseline 1.917 ms, 50 settled fungal effects 2.685 ms, 50 miner bursts held at peak coverage 2.950 ms. These are local fixture observations, not packaged-match/WAN guarantees. Harnesses printed MINER_REVIEW_PASS, FUNGAL_REVIEW_PASS, NEW_EFFECTS_AUDIT_PASS; known native renderer shutdown exit followed successful capture. Both new effects still need approval before menu integration and a packaged build.

## Two fight tags at the bottom (2026-12-05)

Parker: "have a mirrored version of the current name/lockin display that shows the enemy name and instead of the lock in notification toaster it shows a constant round number. remove the current round number display that is in the right corner as this enemy name will be there instead. reduce the size of the name/lock in display to 60 percent of the current size before the mirroring. Also re design it from scratch, make it look nice." Then: "make the flags get longer if the names are longer, that way the names dont get too small."

- **The design is the UI creator's** (Top Dog Kit PARTS.md D4, `kit/models/hud_tag_l.glb` / `hud_tag_r.glb`): a gold fight-card bar, a star medallion at the outer end, a cream name face, a swallowtail at the inner end, a tab behind the top edge. Yours bottom left in red (the star lime while you can lock in, the tab pops LOCK IN!); the enemy's bottom right, the mirror in blue, its tab always up with ROUND n (none in practice). Scale 1.44, the old plate's 2.4 at 60%. Wired by Top Dog in `ui3d/lucha_hud_bottom.gd`; the old `hud_nameplate` / `hud_lockin_tab` models are no longer used.
- **The enemy** is the other climber climbing now (a round's other fighter; in turns, whoever's turn it is); on your own turn or between, the last one stays; before any, GET READY... or PRACTICE.
- **The corner's old line is gone** (`LuchaUI._info`: ROUND n, NAME CLIMBING, GET READY..., PRACTICE).
- **The flag grows with its name** (`LuchaHudBottom._stretch`): the bar and the face between the face's two ends stretch, past them everything moves along, so the medallion and the swallowtail keep their shape; letters stay 72% of the face's height until the two flags would come within 0.6 HUD units of each other (on a 4:3 window there is little room and long names shrink).
- **Checked:** lint 410/0; `tests/hud_probe.tscn` (new checks: the enemy's tag mirrored and level, the round on its tab, the old line gone, scale 1.44) all pass but one already dead before this ("with a banner up, the clock waits above the frame": `_clock_up` is never set anywhere); `--net --scramble --tower --roundreset` 0 fails (one `--net` sound check, the grunts, failed once and passed the next two runs). Frames: a 1v1 round at 1920x1080 and 1024x768. Not seen online.

## 0.3.174 (Parker, 2026-12-16/17): the code review and optimization pass

Parker: "do a code review and optimization pass tonight, and push when done". Six read-only reviewers (the Peak's things in two halves, its zones and core, the climber, game/main/net, the 3D UI and effects), every finding checked against the code before it went in. Also committed on his word: **the first launch is full screen** (his call of 11-23).

**Bugs fixed:**
- **The summit rang again on every Continue.** `finished` was cleared at each start and never saved; a climb saved with a hand on the bell replayed the card, confetti and tally. It is saved now; `reset_run()` clears it.
- **Online, the pause menu's buttons played your climber.** The tree is not paused online, A is accept and the right hand, Enter and Space are accept and Lock In: a press in Pause, Options or Controls lifted a hand and could lock you in for good. `Players.play_muted`, set by `show_screen`.
- **A cart reset mid roll-home or mid slam** kept `homing` (the next ride rolled back at once) or lost its collision for good (`mover_reset`).
- **A lever held as its area fell asleep** kept the hand pinned; a disc's spike under the stuck rule read keys it did not have; a chain let go by the strain rule sounded like a rope; a cart's rolling loop played on after its area slept or the climb was left; the void's dark could stay over the menu (`zones.leave()`).
- **The match loading card could stay up** for a guest whose host moved on while it finished, and after a failed load once the host returned to the lobby; a guest watching its own lock-in when the host left the results sat on the HUD in the lobby.
- **The fall receipt's number and LONGEST YET** carried over a START OVER. `grip_presentation.draw` stopped with an error on a freed grabbed thing.

**Frames (the Peak, vsync off, the same spots):** 4.10 6.0 to 4.7 ms, 7.9 5.0 to 4.2, 10.3 6.0 to 5.2; the Peak's own tick 20 to 35% cheaper (4.10 1.84 to 1.41 ms, 6.3 1.93 to 1.35, the station 0.75 to 0.49). What went: every rope and mover searched for each gripping limb each tick (a piece now carries its rope's number); the player's place worked out about 30 times a tick (`peak.near_p`, once a tick and once a frame); emit lists walked when nothing had changed; followers of a mover that has not moved rewritten each frame; 62 gear teeth placed each tick; the altar cross's outlines rebuilt each tick; every burst built from nothing (now a copy of a kept one); the lock's water redrawn from anywhere; far flags, resting puffballs, silent sound loops and music players set each frame; the sky's colours written each frame (each write redraws its light map); the torn-body guard's anchors and `Feel.get_k`'s default worked out each call; the plaza's flags and clouds moved while hidden; the save file written every 2 s while standing still (now on a move, and every 10 s).

**Left alone, for Dan (his grapple and netcode; sent to Top Dog):** waiting-room climber ids over 32 bits break `Vector2i` grip keys; grip strain streamed every send tick even at zero; `_share_carried(…, 0.0)` on release leaves a carried lump at 0.1 kg; the owner's `welded` flag skips the host's support test; a half-joined peer turns state sync off; motor params written for all 15 joints each tick; the practice bot's 96 to 128 rays a tick with no target. Also not done: the HUD name tag's mesh readback on a name change, the HUD's see-through boxes rebuilt every frame, F4 dev mode has no build gate.

**Checked:** lint 438/0; `--peak --peakrules --peakrope --peakride --peakdetails --grab --grip --wrestling --net --devnetworknpc --climb --spike --waitingroom` 0 fails; the hoist and summit probes pass; the same old probe failures as before (engine e6 and e15, calls rakes, things crunch gears and wrap). Bursts seen in the game, first and copied (`peak_watch` `bursts:CH`).

## The loading screen, re-made as a kit poster (2026-12-17)
Parker: "lets re make that using our better process so it looks nicer". The flat vector card (12-01) is replaced by a small 3D set under the game's own ink (`ui/loading_screen.gd`), shared as before by the star wipe and the match load.
- **The pieces** (`load_pad`, `load_tag`, `load_tag_small`, `load_steps`, `load_belt`, `load_fill`, `load_rider`, `load_key`, `load_burst`) are Sculta, all written by `Top Dog Kit\source\load_screen_design.py`; the rest is the kit's own (banner, flags, clouds, limb badges, pad discs, key caps, the pug).
- **The pad plays through the controls:** a button goes down, the stick aims, it lets go, and that control's tag lifts and turns magenta. This replaces the connector lines. Left limbs stand left of the pad, right limbs right. Buttons and keys are read from the player's own binds.
- **The bar is a championship belt**, the pug riding it; the number and the status are the same completed work as before (the pacing code is unchanged).
- **The solo climb's card** has the mountain behind the pad, and ZOOM OUT and LOOK AROUND in place of CHANGE CAMERA.
- The set is built when the card shows and freed when it hides. The wipe builds it on the full black, then fades it up. Headless runs build nothing.
- Look at it: `tests/loading_look.tscn -- --no-steam --out=DIR [--only=peak_55] [--size=1280x960] [--frames=400]`.
- While the mountain builds, the scene hidden under the card isn't drawn (`disable_3d`), so the climb's load is 16.5 s against 17.6 s with the old card (two rounds each, same machine). A failed match load has a proper RETURN plate, focused for a pad.
- **Checked:** lint 439/0; `--peak --peakrules --net --devnetworknpc --waitingroom` fails=0; in the real game: practice load, a failed load, starting and leaving the climb; 16:9, 4:3 and 21:9.

## The far mountain, Del Mar and the country behind the plaza, re-made (2026-12-17)
Parker: "the flat mountain with the storm on it looks bad, we can take the storm off and redo the gondolas a bit"; then "redo del mar's beach and background in general, it's not at a 8.5 ... some of the little scenes are not, and once the tower gets big, the ground behind the buildings looks super unfinished, you can see just a blank tan plane".
- **The Peak's card** (`plaza_peak`): rock spurs, foothills, a river, a snow head, no storm. The gondolas are their own pieces (`plaza_peak_car`, `_b`) riding the painted line (`PlazaMountains.CableCars`), on the plaza and on the loading screen. The summit and the flag's place are unchanged.
- **Painted ground sheets:** `delmar_land` (waterline to hills: beach, seaside walk, road, lots, river, fields) and `plaza_land` (back of the town to the Peak's foot; `PlazaMountains._country`). Both are drawn by `Top Dog Kit\source\*_land_paint.py` on `flat_paint.py` (`sheet`: one noded net, thousands of patches in seconds). **Del Mar's shore sums live in two places and must agree:** `delmar_plan.py` and `DelMarScenery.shore_y / coast_x / wet_w`.
- **Del Mar:** two streets of houses on painted lots, the seaside walk's wall and lamps, an arena, a chapel, farms, a sea arch off the point, a mural on the headland wall, a high range behind the hills (`delmar_range`). On the sand: fishing boats, a pug sandcastle, a volleyball court, towels, umbrellas; the bar re-made; the cabanas and stalls furnished; stepped thatch on the huts. A floating lucha ring replaces the band raft.
- **Clouds** stand far out behind the land in both arenas (nearer, they hung in front of it once the camera climbed). The plaza's are hidden in Del Mar.
- What repeats is batched (`DelMarScenery._many`); pieces built of many parts are merged to one mesh on landing (`merge_glb.py`). Del Mar's frame: 1.7 / 1.5 / 1.4 / 1.4 ms at start / 10 m / 35 m / out, against 3.0 / 1.8 / 1.5 / 1.6 before.
- Look at it: `tests/delmar_look.tscn -- --no-steam --out=DIR [--only=up35] [--time]`; the plaza from high up: `tests/delmar_shot_probe.tscn -- --plaza-only`.
- **Checked:** lint 440/0; `--delmar --delmarfar --lockline --plazafloor --peak --net --waitingroom` fails=0; the climb still loads in 16.7 s.

## The code review's leftovers, fixed (2026-12-17)
Parker, on the seven findings left for Dan: "Fix it all but the f4 thing we can turn off later. We are still in full dev mode, nothing is being shipped live yet."
- **Waiting room grips:** a waiting climber's id was the machine's 31-bit network id x 16, too big for the `Vector2i` a grip is filed under. The host now hands out small ids (`Game._waiting_id`).
- **A guest's "I'm welded"** is checked by the host: a hand or foot of the pose it sent must be within `WELD_SLACK` (0.3 m) of a support (`_weld_possible`), at a lock-in and at the final pose.
- **The state sync** is decided by the lobby's members only (`Game.lobby_syncs`); a machine still connecting no longer turns it off.
- **A carried lump** left by one hand's release takes the climber's whole weight back (it stayed at 0.1 kg).
- **Grip strain** is sent only while a grip has something to show, and three times as it ends.
- **Joint motors** are written only when their target or torque changes.
- **The practice bot** asks once whether anything is in a limb's reach before casting its 32 rays; its choices are the same. (Looking 20 times a second instead was tried: the hard bot then finished 2 of 4 Del Mar climbs, not 4.)
- **HUD:** a flag's mesh arrays are read back once, as the HUD is built, not on every new name; the see-through boxes are worked out every fourth frame, each group in turn.
- **Left on purpose:** F4 dev mode in every build, to be turned off before a release.
- `--reviewfixes` covers these.
- **Checked:** lint 440/0; 39 batteries 0 fails (every grapple, grip and net one), plus `--waitinghost` with `--waitingclient` in two processes; the bot's Del Mar replays (seeds 47 and 11) finish exactly the climbs they did before, and it skips about 90% of its ray searches.

## Shared 0.3.175 (2026-12-17)
The loading screen, the far mountain, Del Mar and the country behind the plaza, and the code review's leftovers (the sections above). Nothing new from Dan to merge. Both machines need this version to play together: the waiting room, the lock-in check and the strain stream changed. Source only; no executable built.

## The fang house: the frog warns you, and a rail at the balcony's end (2026-12-18)
Parker: "redo the frog to look more concerned, make his arms a little shorter. And add the railing here at the far right"; "he's supposed to be warning you about the fall".
- **The frog** is his own model, `frog_warn_tele` (the cheering frogs elsewhere keep `frog_cheer_tele`): worried brows, small pupils, an open frown, a drop of sweat, shorter arms with the palms out. He turns to the climber within 16 m, his arms shake, he blinks (a8's rig follower).
- **The rail** across the balcony's east end is part of `tele_fang_house`, solid and held (a8.py, x -155.1, 1.0 m high), since it crosses the play space. The long fall is over it now: 724 m, about 47 s, down to the foot of the mountain.
- **Checked:** lint 440/0; `--peak --peakrules --peakdetails --peakride` fails=0; a climber thrown east at 8 m/s is stopped.

## The full sweep (Parker, 2026-12-23)

Parker: "do a full sweep of literally every visible part of every mode in the game ... Everything needs to be at least 8.5
out of 10. There are still some weird things in the solo mode, and make sure anything animated has good animations ...
Also here is 7 of the dog heads to get in game."

- **Pulled first:** nothing new from Dan.
- **The dog heads:** `tools/land_head.py <in> <out>` lands an artist's head (one `Head` node and mesh on the house atlas,
  vertex colours and the embedded atlas copy dropped). All seven match the house atlas exactly. They are
  `models/dog_head_1..7.glb`, after the placeholders in `Wardrobe.HEAD_NAMES` so saved numbers keep: DRAGON PUG,
  GREYHOUND, DACHSHUND, BULLDOG, GOLDEN, XOLO, BORZOI. The spider bake is regenerated.
- **How it was swept:** every menu screen (`_tmp_ui_pass_shot`); Tower, Classic and Del Mar in play; the podium; Del Mar
  and the plaza from tower heights (`delmar_look --mode=scramble` for the plaza); the Peak's tour (238 frames), graded by
  four reviewer agents and every flag checked by eye; moving things filmed with peak_watch's new `film:` scene.
- **Fixed:**
  - The plaza's `lamp_post`, `bench` and `bush` had never been modelled: the game drew a post with a box, three boards and
    green balls. All three are now kit models (Sculta), on the plaza and Del Mar.
  - The wardrobe stand is a circus drum (`customization_platform`, Sculta) in place of a plain red box.
  - 9.10's falling snow slab was a plain white box (`glaciar_snow_slab`): now a torn block of snowpack. Its mouth in the
    ice (`glaciar_slab_mouth`) is re-made and placed (a9_dress).
  - Wide waterfalls (the well's 6 m fall) read as one flat card of hairline streaks: broader streaks, light and dark
    ribbons, deeper torn sides (`peak_water_fall.gdshader`; falls under 1 m wide unchanged).
  - The limb letters showed through the Peak's summit card: hidden while it is up.
  - `customization_probe` waited a fixed 0.8 s for practice, older than the loading screen: it waits for the load now.
- **Checked and left as designed:** the summit engine room's black (note 276, black from outside until the door opens);
  the 9.9 hollow; the storm ridge's grey ranges and wind lines; Los Riscos' big leaning planes (the 12-16 look pass,
  wired, every place 8.5); the burro (a new model is coming).
- **Animation:** the warning and waving frogs, the garden bug's dance and shove, the temple's mallet, the forge's
  bellows wheel and the water wheel all move cleanly in step. The dam frogs only show for a climber at their pipes.
- **Checked:** lint 441/0; peak, peakdetails, peakride, peakrules, plazafloor, delmar, net, waitingroom fails=0;
  customization_probe PASS.

## 12-24, second pass: unlocks, the belt, and everything looked at again

Parker: "redo every single look ... get everything in game looking great, including UI, do net code optimizations ... We want to
ship very soon", "add unlocks for getting to each area in the solo mode", "if you have beaten the peak, you can equip the
belt to a climber", and of tall towers: "They get that tall."

- **Unlocks:** thirteen lock-ins, one for each area and the frogs' baths, won by getting there. The champion's belt is worn from
  Customize once the Peak is beaten. Customize shows what is locked and where to win it.
- **Net:** grips go packed (44 bytes, not 144); a remote climber's playback buffer grows on an uneven line.
- **HUD:** the tags are named with the VS card and trade when one of two on a machine locks in; banner words sized by the font.
- **The plaza from a tall tower:** a hazy far range and woods at the foothills' feet (`tools/make_far_country.py`), seen 16-110 m up.
- **The storm:** bolts light the ridge, far flashes catch the cloud edges (`peak_backdrop.gd`).
- **The bare walls:** `tools/peak/barewalls.py` finds every stretch with nothing on it that a player looking round can see;
  `dress_walls.py` hangs one of the area's own landmarks there with its own lamp (a1 a2 a3 a4 a5 a6 a9; rows in
  `areas/look_rows/`, joined into `look_walls.py`). **What stands needs a ledge:** `glaciar_perch` goes under the igloo, the
  dog and the snow frog by itself (`PERCH`). Look at the pictures after a run of the tool: it can hang a piece over the edge
  of a cliff, sink one in a slope, or crowd a view (three were taken out by hand).
- **Also:** 2.11's lake has a stone rim; the summit's dark room is seen through a broken mouth in the rock.
- **Checked:** lint 461/0; `--peak --peakdetails --peakrules --peakride --peakrope` fails=0; hud, unlocks and wire probes 0,
  customization PASS; pictures of a2 a3 a4 a5 a6 a9 a11 looking every way.
- **The lamps' cost, measured 12-25:** every light together is at most 0.22 ms of a frame on the graphics card (six spots, 1080p).
- **Not checked:** a two-row banner in play; the net changes between two real machines.

## 12-25: our own water

Parker: "Windy made new water that's our own ... put it into top dog in a way that makes the most sense."

- **The old surface is gone and must not come back.** Del Mar's sea and the top of every pool on the Peak wore a copy of
  Golemheim's old water, parts of which were borrowed and may not be sellable. Its two shaders and `sea_circles.png` are deleted.
- **The surface** is `shaders/water/water_sea.gdshader` with `water_common.gdshaderinc` and `water_web.png`, copied as they are
  from Golemheim's commit 310dfd48 (Parker approved it there). `DelMarSea` puts it on; every setting kept its name and value.
- **The Peak's rivers and falls** keep their own shapes, made for a side view. The falls' white strands now come from the same
  picture (`peak_water_fall.gdshader`), and falling water has a top speed (9 m/s), so a tall fall is no longer a barcode. A
  wide fall draws its near side only: rock standing inside it used to cut grey bands across it (2.7's well). The rivers' long
  flow lines stay: the net was tried on them and read as netting from the side.
- **Not taken:** Golemheim's `water.gd` and its river kit (swimming rules, meshes for a free camera).
- **Checked:** lint 463/0; `--delmar --peakdetails --peakrules --peak --peakride --peakrope` fails=0; old and new from the same
  cameras in Del Mar and on the Peak: the frame costs the same (within 0.04 ms). Shared as 0.3.178.

## 12-30: every seen part again, and the old notes that never made it in

Parker: "do a pass on literally every seen part of the game again and make sure it is all at 8.5/10"; "if there is any notes
from previous note sessions, make sure we implement them"; "remove this rattle snake tail thing"; "put in the next reward thing".
Lock-in effects are Dan's: not judged, not touched.

- **Look:** the ring's canvas is painted (`ring_canvas_paint`); podium numerals and the friends sign cleaned up. Las Aguas,
  the fungus garden, La Forja, the mine and the temple have brighter light (`amb`, in `peaklib.py` AND `_meta.json`). New
  things to see when looking round: a2's door, gallery, rose and organ, a4's glowcaps and snail, a6's furnace and crucible,
  a9's fossils. The cloud banks are recoloured.
- **The title's XP card** names the solo climb's next unlock and where it is won (`PeakUnlocks.next_reward`). Levels give nothing yet.
- **101, the belt ceremony** (`stages/peak/peak_ceremony.gd`): at the summit a figure in your look lifts the belt overhead,
  turns and rises in fanning light for 11 s, to `peak_belt_ceremony` (`tools/music/peak/stingers.py`); then the TOP DOG card.
  Any button skips it after 3 s. The climber himself waits hidden, standing on first place. Headless runs skip it. There are TWO
  `champion_belt` decos on the mountain: `podium_belt()` takes the highest.
- **Others:** the summit's real bell (105), the lift cage without its roof bar (118), crystal nubs that lean (122), a frog
  asleep on a log and a snail that walks the terrace and hurts nobody (135; mover flag `gentle`), the "!" sign at the 4.10
  board (141), a long ride that ends in water shows its metres and is not a fall (241), the frog's shrine (252), carved phantom
  blocks (257).
- **5.8:** the serpent's tail is gone. Vertebra 1 dips to the ledge instead, so the way up starts with a grab and a ride.
- **Left out:** 144 (the warning frog replaced it) and 148 (the station replaced the tea shop).
- **Names:** "Beans" joins the first names (Parker).
- **Tests:** `peak_hud_probe` waits for the banner before it (it had been failing on that, not the game). `peak_a5_probe
  --part=wayup` rides the new way up 5.8.
- **Checked:** lint 464/0; `--delmar --peakdetails --peakrules --peak --peakride --peakrope` fails=0; unlocks, hud and Peak hud
  probes 0; pictures of every area looking round, ten big drops, both arenas and the ceremony. Shared as 0.3.179 (not built).

### 12-30, later: the new donkey

- Parker's sheet, modelled and put in both places: the match base (`donkey_base.glb`) and the solo burros (`burro.glb`, with the striped blanket).
- **The ears are real** (Parker): solid, and counted in the base's height, now 2.417 m (was 2.118), so the first line on the donkey is 30 cm higher. The other bases are unchanged.
- The solid is 32 convex pieces in `stages/donkey_base.gd`, generated from the model; the space under the belly stays open. `kit/build_donkey_base.py` is retired.
- Checked: lint, `--donkey --startingbase --peakdonkey --peakdetails --peakrules --peak` fails=0; pictures at both arenas and all five solo spots. Not checked: online, bots on the taller base, frame rate.

### 12-30, later: fifty speedo designs

- `core/speedos.gd` is the table (id, name, colours, empty `unlock`). The shape of the speedo is untouched: a design is a picture on the cloth, all on one sheet (`palette/speedo_sheet.png`, drawn by `Top Dog Kit/speedos/make_sheet.py`) and one shared material. Solid Gold alone has its own shader for its moving shine.
- **For Dan:** nothing unlocks them yet and players can't pick them. `Wardrobe.open_speedo("classic_hearts")` opens one; call it when it is won and again at each game start (it isn't saved).
- Speedos go by NUMBER in saves and online: 0 to 10 plain colours (Yellow is new), 11 to 60 the designs. Never reorder; new designs go at the end of the table.
- Checked: lint, `speedo_probe`, `customization_probe`, wire probe. Not checked: a real online match, an exported build.

### 12-30, later: our area lock-ins come out

- Parker: "dan made some of his own, other than the frog one, take ours out". Twelve of our thirteen are gone; Frog Burst stays, won at the frogs' baths.
- **For Dan:** put an effect's id in its area's first field in `REWARDS` (`core/peak_unlocks.gd`). Places reached are still saved, so players who have been there get it at once. Until then an area gives nothing, and the title's next reward is the belt, then the frogs.
- A climber wearing one that came out wears Confetti. Checked: lint, the unlocks probe, the customization probe.

### 12-30, later: the heads fit

- Parker: "make sure all the heads we make fit well on the body and look right from the front and the side", and "remove the place holder dog heads, the mustache guy head can stay".
- **The neck:** the seven dogs stopped at a cut edge with his bare throat under it. A head's neck must run on into the chest: down past the collar bones at the front (y 1.55, z -0.16), and round about the turning point (0, 1.695) so no edge shows at the 35 degrees it tilts. `Top Dog Kit/head_fit/src/fit_neck.py` does it (after `tools/land_head.py`). Faces and masks are untouched. Golden and Borzoi also got longer neck fur; Borzoi's neck was painted almost his skin colour and is white now. BULLDOG's two surfaces are one.
- **PUG and SPIRAL are out of the list.** Heads go by NUMBER in saves and online, so the dogs moved from 3-9 to 1-7. An older `climbers.cfg` is moved over once, at the first start, and marked (`heads=1`): the dogs keep their wearers, PUG and SPIRAL become MOUSTACHE. New heads go at the end; taking one out needs a new row in `Wardrobe.HEAD_MOVES`.
- **Neck fur is the maker's own:** Golden and Borzoi's lower fur is the head's own ruff worn again in two lower, narrower, turned layers over a darker inner neck. Locks drawn from scratch read as flat tiles beside it.
- Both old models stay in the game: the lightning lock-in reads both, and the spiral dog is the practice partner.
- The spider bake is regenerated. `tests/head_probe` checks the list, every head's mesh and neck, and old saves.

### 12-30, later: the code review

- 21 fixes and two speed gains, merged. The whole list, the open calls for Parker and Dan, and what only a real Steam match can prove: `docs/CODE_REVIEW_1230.md`.
- Never send with "unreliable_ordered": our Steam add-on sends it as reliable. Write a save with `SavePaths.write`.
- After the merge: the climbers' save uses the safe write too, and CUSTOMIZE no longer keeps a locked effect on show after adding or deleting a climber (calls 6 and 7).

### 12-30, later: FOX, HUSKY and DONKEY

- Three heads of our own, from Parker's sheets, at the end of the head list (8, 9, 10), so no saved climber changes. Fox and Husky wear Golden's ruff reshaped to their masks in three layers, the top one flared past the mask, with the bib cut in; Donkey has a close coat with short tufts. `Top Dog Kit/head_fit/src/new_ruff.py` makes the necks; faces, masks and laces are the head maker's. The spider bake is regenerated.

### 12-30, later: our BULLDOG, BOXER's name, a bigger DRAGON PUG

- Parker: "bulldog is good, put him in and rename the other boxer, also make the dragon pug head slightly bigger, just a tad". Our bulldog is head 11, BULLDOG, at the end of the list. The pre-made head 4 is called BOXER now: same place and model, so its wearers keep it and only read the new name. DRAGON PUG is 7% bigger about the neck joint, neck and all (`grow` in `Top Dog Kit/head_fit/src/fit_neck.py`). The bulldog's neck is a little deeper and fuller than in the approved pictures, so less bare throat shows at full tilt and the step at the back is gone. The spider bake is regenerated.

### 12-30, later: together with 0.3.180

- Shared **0.3.181**: Dan's 0.3.180 (34 lock-ins, Steam sessions with kick and mute, the progress vault) with the heads, speedos, donkey and code review.
- The climbers live in Dan's vault now. Their old head numbers are moved over there, once, whichever way a save comes in (`Wardrobe._move_heads`, `heads` in the vault's wardrobe part; `tests/head_probe`).
- Our twelve area lock-ins stay out, as Parker asked: they were still in 0.3.180's list. Dan's 34 are all in. No area but the frogs' gives a lock-in until Dan puts an id in `core/peak_unlocks.gd` REWARDS.
- Join and host failures are told by Dan's notice, not by the review's second sign. Dan's checks refuse a match over 180 s.

### 12-30, evening: bending necks, and the draped coat (after 0.3.181)

- A worn animal head's neck bends with the tilt: two shapes in the model, `neck_a` and `neck_b`, stored 100 times too small so they add nothing to the mesh's box, driven by `Wardrobe.bend_neck` from `Climber._draw_neck`. A new head must carry both.
- Fox rebuilt (fur, eyes, muzzle, flat gold branch) and Husky (fur, muzzle, eyes). Their neck is one draped coat over the collar and shoulders with big clean points. Parker: "looks way more natural than all the others. Use that style for all of them", so the other animal heads get it next. Method: Top Dog Kit, `head_fit/FUR.md`.
- After changing any head: import, then the spider bake (`tests/deep_freeze_review/bake_spider_geometry.gd`, run with `--script`).

### 12-30, night: three more heads, the draped coat on all of them

- CAT, RAT KING and ALLEY RAT at the end of `Wardrobe.HEADS` (no `HEAD_MOVES` row needed: nothing moved). Furry heads (Husky, Fox, Golden, Donkey, Cat, Rat King) wear a draped coat that lies on the traps. The Borzoi keeps his original wispy neck: Parker likes it best. Short-haired heads (Xolo, Boxer, Greyhound, Dachshund, Bulldog, Shar-Pei) and the Alley Rat have smooth skin that thins out onto the shoulders.
- The cat stands 14 mm higher and the rats 25 mm: their masks are narrower than the climber's neck.

**0.3.182 (12-30, shared):** three new heads and all the new necks. The UI pass is not in it; it waits on `ui-pass-1230` for Parker's picks.

### 12-30, night: the UI pass, by Parker's picks

- In: the Dangadorf logo made again (`studio_logo_b`), smoother small words, and new plates or boards for the game notes, lobby chat, kick and delete questions, Steam name, hold to reset, XP notice, Peak tip, achievement, pause board and summit card. The match HUD keeps to the edges in a narrow window; the limb letters stay hidden under cards.
- His changes: the logo's background is plain black and still (the beat moves only the crest), and the summit card's red numbers have their drop shadow. The kit plate's face had hidden it: a value on `peak_row` must stand at z 0.045.
- Put back as they were: the VS card, the level-up fireworks, the climb clock.

**0.3.183 (12-30, shared):** the UI pass and the Alley Rat's smooth neck, his head further forward.

### 12-30 to 12-31: the full code check

- Every script read, faults fixed, all 201 tests run and the 44 stale ones put right: `docs/CODE_REVIEW_1230.md`, from "The full check". Shared as 0.3.184 (12-31), with the bugs in the lock-ins and the grapple fixed, their look unchanged.
- The one that mattered most: in 0.3.183 a guest refused every waiting room, so no guest saw it and nobody was brought back from it. Fixed; only a real Steam
  match on the same version proves it.
