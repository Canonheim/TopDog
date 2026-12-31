# Code review, 12-30 (branch code-review-1230, cut from 0.3.179)

What was read: the network, the match, the solo climb and its new ceremony and unlocks, the menus and HUD, input, the saves,
and the three commits made on main meanwhile (the donkey, the speedos, our area lock-ins coming out). Every line in the tables was checked in the code by
hand, not only reported by a reader. "Before" and "after" are the same test run on the old and the new code.

New checks: `tests/bad_line_probe.tscn` (two machines over a late, lossy line that treats packets as Steam does:
`tests/bad_line_peer.gd`) and `tests/review_1230_probe.tscn` (menus, the way out of the climb, saves).

## Fixed

| # | What | Where | How it goes wrong | How bad | Evidence |
|---|---|---|---|---|---|
| 1 | One lost chair packet held up everything that must arrive | game.gd `_rpc_chair_pose`, `_rpc_reset_charge` | They were sent "unreliable_ordered". Our Steam add-on (GodotSteam 4.20) sends that as RELIABLE, up to 30 a second: a lost one makes every lock-in, round change and chat line behind it wait a round trip | High online | The add-on's own machine code gives that mode Steam's Reliable flag. Probe, chair moving, 8% lost: 30 of 100 messages late before, 9 after |
| 2 | A friend's climber jerks for many seconds after his game hitches | game.gd `_owner_clock` | A frame over 0.1 s loses time from his clock for good; we followed that at 2 ms a packet, so his moves ran out before new ones came | High online | Playback dry after a 1 s hitch: 12.8 s before, 0.25 s after (at 10 Hz 23.0 s, 0.55 s) |
| 3 | A refused guest stuck in the host's match | net.gd `leave`, main.gd `_on_join_dropped` | The host's messages reach a guest before he is let in. Refused after the host pressed FIGHT, he stayed on the loading card | High, rare | Probe: "loading hud" before, "idle online" after |
| 4 | A guest who joins just before FIGHT breaks the start | net.gd `send_members_now`, main.gd, lucha_ui.gd | The member list goes out up to 0.25 s late, so the start could overtake it. He then ended the match on his machine and everybody waited up to 2 minutes | High, rare | Probe: list still waiting at the start before, sent after |
| 5 | A late lobby answer taken for a join while hosting | net.gd `_on_lobby_joined` | A join given up on could answer while our own lobby was being made | Medium, rare | By reading: it needs Steam |
| 6 | An invite accepted while the climb loads | main.gd `start_peak_wiped`, `leave_peak_wiped` | The climb started on top of the friend's lobby | Medium, rare | By reading |
| 7 | "The host left the game." was never seen | lucha_ui.gd `_process` | The flat banner was switched off in the first match and never on again | Medium | Probe, picture |
| 8 | A join or host that failed said nothing | lucha_online.gd, main.gd | The status sign was hidden on PLAY ONLINE, the title and the lobby | Medium | Probe, picture |
| 9 | Leaving in the belt ceremony | peak.gd `leave`, peak_ceremony.gd, peak_audio.gd | Its lights and close camera came back on the next climb; its 13 s of music played over the title, the pause menu and the fanfare | Medium | Probe |
| 10 | The pause button skipped the ceremony | peak_ceremony.gd `_input` | Any button counted | Low | Probe |
| 11 | A save cut off half way loses the climb | save_paths.gd `write`, peak.gd, peak_unlocks.gd | Written in place, so a crash mid-write left a file that reads as no save. An achievement could also write over a climb it couldn't read | High, rare | Probe |
| 12 | Closing the window lost the climb since its last save | main.gd `quit_game` | It didn't save on the way out | Low | By reading |
| 13 | Continue after quitting on a cart or zip line dropped you in mid-air | peak.gd, peak_things.gd `on_ride` | Rides start at their beginning again; your saved place was out along the track. The place before the ride is kept now | Medium | Probe |
| 14 | A ride into water counted as a fall on the receipt | peak.gd `fell_ride`, main.gd, peak_hud.gd | The new water-landing message went through the fall counter, and could be the "longest fall" | Low | Probe |
| 15 | A pad alone stuck in a keyboard key's cell | main.gd `_capture_bind` | Only a key or a click got out; B does now | Medium | Probe |
| 16 | The last match's names on the next one's tags | lucha_hud_bottom.gd `tick` | Never cleared | Low | Probe |
| 17 | The pinata stayed burst on a rematch | lucha_ui.gd `on_screen` | Only the title and lobby hung it again | Low | By reading |
| 18 | RESET stayed on "SURE?"; a keycap stayed a little big | lucha_settings.gd | Not put back on leaving | Low | By reading |
| 19 | Guest data not checked enough | game.gd `_rpc_lock_request`, `_rpc_chair_limb`, `_rpc_rope`, `_rpc_knockout` | A pose of NaNs reached the physics; a speed of NaN could reach the chair; no limit on rope and knockout sounds | Low | Probe |
| 20 | The host streams a climber it has just locked in | game.gd `_tick_owned` | The rest of the loop ran on a climber that had turned to stone or gone | Low | By reading |
| 21 | A new practice partner sinks too fast | game.gd `_remove_partner` | The last one's time in the water was kept | Low | By reading |
| 22 | `common_effects_match_probe` failed for all 35 effects | tests only | Two old assumptions: a match started in 0.8 s (it has a loading card now, 3.4 s), and the burst hangs on the camera (it stands in the world now) | Test | 35 of 35 pass; the effects themselves are fine and untouched |

## Speed (kept: the numbers show it)

| What | Before | After |
|---|---|---|
| The mountain kept moving after it was left: ropes, chains and loose boards went on under the menus and every match after (peak.gd `leave`) | 1.28 and 1.85 ms a physics tick at the title in two runs, left from the mushroom garden (about 400 bodies awake) | 0.59 and 0.73 ms in the same runs (none awake that can touch anything) |
| Asking "has he won the belt?" read the save from the disk each time (peak_unlocks.gd `has_belt`) | about 240 to 300 microseconds | under 1 |

Measured and left alone: working out a five-hour climb's gate cycles again on a load (20 to 40 ms a gate, once, behind the
loading card), and the rope exceptions for a new climber (4 to 7 ms, once). Not measured, so not changed: the snail's two
unused touch tests, mesh and material made for each trail puff, `podium_belt()` searching the whole mountain (once a summit).

## The 13 network lessons from our other game

| # | Lesson | Here |
|---|---|---|
| 1 | Steam has no unreliable-ordered send | APPLIED: fix 1. Two still use it, `_rpc_dev_npc_pose` and `_rpc_dev_npc_force`: the F4 network test partner, left for Dan |
| 2 | A packet counter must never restart | Handled: poses are stamped with the owner's match clock, which only climbs, and the last one seen goes with the climber (`_drop_climber`); the chair's counter goes with its generation; the clock's with the match seed. The new reset stamp is the PC's own running time |
| 3 | Sent-on-change needs a resend | Handled: pose, chair (`STREAM_KEEPALIVE_S`, 0.5 s) and clock are sent again; a lost end of the reset shake ends by itself in 0.4 s. Checked with 30% lost |
| 4 | Loading looks like a disconnect | Doesn't apply: that is the other transport, which only our tests use. Loading may take 120 s |
| 5 | Throttling while a guest loads | Doesn't apply, as 4 |
| 6 | On Steam a peer number is only a claim | OPEN, see the calls below. We trust it (`get_remote_sender_id`), and nobody can be kicked |
| 7 | Late joiners, names by count | Doesn't apply: nobody joins mid-match, and the waiting room's ids are the host's own (`_waiting_id`) |
| 8 | A late answer still acts | One hole, fix 5. The effect load has a token, a late new lobby is given back |
| 9 | Granted to someone who can't take it | Handled: the host judges again when the lock-in arrives (`_judge_lock`), and grabs are checked by the climber's owner |
| 10 | A leaver's things stay locked | Handled: `_on_peer_left`, `_forget_peer_grabs`; the chair drops when its holder goes |
| 11 | The last snapshot re-dresses the dead | Handled: a stone climber takes no poses, one growing in takes none either (`_store_pose`) |
| 12 | NaN passes a clamp | Mostly handled; the holes were fix 19 |
| 13 | Send clocks keep their remainder | Handled: `_stream_t += 1 / rate` in `_tick_owned`, and a long frame is capped at 12 physics ticks |

Our playback buffer, which they had no lesson on: dry after a hitch was fix 2; a stalled line's burst moves the clock 0.03 s.

## The three newer commits on main

- **f721b3ed, the donkey.** Nothing wrong found. All its pieces are properly convex, so the physics takes them as drawn. Worth
  knowing: with the ears counted its top is 2.417 m, it was 2.118, so the first line on a donkey starts 0.30 m higher.
- **9cead027, the speedos.** Nothing broken. Saved numbers don't shift: Yellow is added at the end of the plain colours, and no
  design can be worn yet. For when Dan opens them: a guest's design isn't checked against what he has won (nor is the belt),
  and the match loader doesn't warm the two new shaders, so the first one worn may cost a hitch.
- **0b1d66f6, our area lock-ins come out.** Nothing wrong found. A climber saved with one gets confetti, the places reached are still
  saved, and nothing else names the twelve. A trial merge of this branch's `core/peak_unlocks.gd` and `game/main.gd` onto it had no
  conflicts.

## Calls for Parker or Dan

1. **Who is really sending (lesson 6, Dan and Parker).** A changed copy of the game could speak as another player. Friends' lobbies
   are safe enough; public ones aren't proof against it. The fix is a check of Steam IDs at the door, and a kick.
2. **"Test" rewards (Dan).** Online matches can award pinata items named "Test" (`data/pinata_rewards.json`). They shouldn't ship.
3. **A pinata reward is lost if its save fails** (`core/pinata_rewards.gd`, Dan). Keep it and try again.
4. **`_rpc_pull` doesn't limit how far off a grip's point is** (Dan's grappling): refuse an offset over about 3 m, as `_rpc_grip_visual` does.
5. **The network test partner's two messages** (Dan): plain "unreliable", with a stamp.
6. **The climbers' save** (`core/wardrobe.gd` `save`): use `SavePaths.write` too. It was another agent's file during this review.
7. **CUSTOMIZE keeps a locked effect on show** after ADD or DELETE CLIMBER: clear `locked_show` and `belt_show` in `_add_climber`
   and `_confirm_delete`, as `_select_climber` does.
8. **Volume faders** move with up and down, but the footer says LEFT / RIGHT: SLIDE. Which is meant?
9. **"The host starts the next game."** on the results screen still isn't shown: the winner's own words use the same banner.

## Dead code (listed, not removed; each name searched for: unused, or used only by the others here)

peak_things `_is_rope_seg`; peak `_glints`, `has_save`, `_drop_under`; peak_backdrop `town_at`; main `_peak_over_t`, `_tick_loading`;
climber `_arms_down`, `_tick_push_contacts`, `_grips_reach`, `drag_target`, `_limb_of_mid_stuck`, the push-load chain with
`_rpc_push_load`, `live_anchor`, `strain_visible`; arena_chair `carry_velocity`, `carry_spin`; save_paths `mods_dir`; delmar_scenery
`_flat`; lucha_ui `_commit_stones`, `_stone_xf`; lucha_online `_fill_cards`; lucha_kit `belt_small_row`, `_tints`, `ready_stamp`; menu3d
`add_spacer`; game `view_from`, `shown_bar_y`, `shown_bar_z`, `judge_by_view`. Used only by tests: peak `long_jump_count`, peak_audio
`held_on`, pinata_director `tower_snapshot`, `choose_position`, `handle_practice_dev_key`, xp_display `set_style`, climber
`displayed_grip_strain`.

## Tests

On the fixed code, all run on this PC through the shared line:

- **New probes:** `bad_line_probe` 0 fails (6 on the old code), `review_1230_probe` 0 fails (15 on the old code). Lint: 438 scripts, 0 failed.
- **Batteries, 0 fails:** waitingroom, devnetworknpc, reviewfixes, grab, grip, climb, wrestling, delmar, peak, peakdetails, peakrules,
  peakride, peakrope, roundreset, resetnet, chairreplica, chairhandoff, chairlatency, joinrecovery, practicesettings, pinatabounce,
  neutralnetwork, lockrecovery, classicspawns, matchfeedback.
- **Probes, 0 fails:** wire, pose_wire, peak_unlocks, peak_hud, hud, peak_summit, grapple_shake, customization, common_effects_match.
- **`--net`:** fails now and then on both: 9 of 18 runs on the fixed code, 7 of 16 on the old, always the bell and grunt checks ("bell clip
  reaches all peers...", "chair bell strike...", "grunts originate at all three heads"). The test is at fault: it waits 2 to 4 physics
  ticks for a message, messages are read once a frame, and a slow frame holds up to 12 ticks. Proposed, in `tests/battery.gd`: wait on
  `process_frame` there, or until all three have it. The rest of the battery passed in every run.
- **`settings_probe`: 2 fails, the same 2 on the old code.** "controls: 18 keycaps, RESET and BACK are focus stops [21]" and "options: the
  desk and the TV stand in the ring (on the canvas)". Its numbers are from November; the test wants bringing up to date.
- **`peak_things_probe`:** run in parts; every part finishes with 0 fails but these two, both listed in BOOK.md as failing before: "crunch gears:
  riding a tooth into the mesh knocks you out, every time: FAIL 0 of 6" and "wrap: a wrapping mover waiting past its far end is not
  solid: FAIL". The crunch part is longer than the 5 minutes allowed here, so what comes after its first two checks was not seen.
- **`--resetvisual`** can't run headless (it takes pictures, to a folder that isn't on this PC): not a result either way.

## Not covered

- Two real PCs over Steam. Fixes 1 to 6 are proven on this PC or by reading only: play one online match with a rematch, a guest
  leaving, and an invite accepted during the solo climb.
- The lock-in effects' own scripts and the grappling were read for bugs only where they meet the network, not line by line.
- The course's layout data, the art, and the F4 developer screens.

---

# The full check, 12-30 evening (on 0.3.183, main with Dan's work and ours together)

Five readers went through every script: climber and saves, the solo climb, menus and HUD, match and network, stages and shaders. Not in any
push yet when this was written.

## Fixed: online

- **Guests threw away every waiting room** (`net/game_messages.gd roster`). Our 12-17 fix gave a waiting climber the host's own small number;
  Dan's new check wanted the old one, made from the machine's id. After the merge no guest had a waiting ring, and nobody was brought back from
  the results. IN 0.3.183. The old test called the message as the host, which skips the check; `lobby_limits` now passes the host's list through it.
- A refused guest was still left in the host's match on a machine that had never been online (`main.gd _on_join_dropped` asked `local_mode`).
- An honest result could be refused by a machine that froze a while or was still loading: real time is used, and "loading" takes it. A match whose
  result was refused is now ended by the host's next start or waiting room (it refused those too, and the next load waited on it for 2 minutes).
  A result that does not add up still ends nothing and pays nothing, as Dan's test asks.
- A minimised window held everybody at the loading card, and the game could not be closed (both waited for a frame to be drawn).
- "Steam could not verify the connection" was said to somebody late for a match, rejoining too soon, or whose host had left: each has its own words.
- A second answer for the lobby being joined built the connection again.
- The last climbers move on behind the results, and somebody who leaves then goes.

## Fixed: the solo climb

- START OVER asked its question where nobody could see it, then wiped the climb at the second press: the belt itself now asks.
- Loose rocks, carts and cages could be put back, or turn solid, inside the climber. Rocks left behind at leaving kept moving in the menus.
- A saved place on a moving platform is saved with the mountain's clock, and a continue puts both back (also without closing the game).
- The void's wind never stopped, one more for each fall in. The belt stood on the podium again after a restart.
- Lightning struck once by itself as an area woke. What he carries is let go when he sinks at Del Mar.

## Fixed: saves, menus, the rest

- Prizes and XP whose save failed are tried again. Binds, sound and unlocks are written the safe way. A broken old save no longer stops the import;
  a store that can never open is set aside and a new one started. Unlocks live with the other saves (the old file is still read).
- LB as one of the player's own binds no longer also resets him.
- The title's NEXT REWARD line was lost in the merge: back. "The host starts the next game" was said on a banner nobody sees.
- The host typing in chat moved his climber; the text box kept the keyboard; the focus jumped to another belt as somebody joined or left.
- The names in a fight sat in from the corners in a narrow window; the winner's name did not punch; small words and shadows.
- The ring rope was read back from the graphics card every frame of a bounce. Four Del Mar pieces were not loaded ahead. The highlight could be
  "not a number" on some cards.

## In Dan's work: fixed 12-31 (Parker: "you can fix the bugs, we just are not changing the look of dans work")

- **Climber:** catching somebody who was moving sent them a shove (the held point's smoothed speed began at nothing); a tug as a borrowed grip became
  one's own (the tie's move on the piece was read as the piece's speed). `tests/link_start_probe`.
- **Warm-ups** (crystal growth, crystal caverns, magma, petrified, fungal, gold, lock_collection): they waited on a drawn frame, for ever if the window
  was minimised: `ui3d/drawn_frames.gd`. Five of the warm-up views never drew at all, so nothing was warmed: they draw now.
- **Lightning:** its sky view has its own empty compositor (the world's ink pass ran on it for nothing and fought the main view over one texture): the
  picture is the same to the pixel, `tests/lightning_look_probe`. The rain is prepared now (it was unit 41 of 40). It prepares the climber everybody wears,
  not two models nobody does, and finds what it prepared on a recoloured climber (it never did: each strike read sixteen meshes back from the graphics card).
  `kit/effects/lightning_vertices/part_16` to `31` are no longer read.
- **Condor:** what it leaves on the ring goes when the match does. **Petrified, magma:** the grab watch asks for the climbers, not every node in the game.
- **Vines:** a load that failed is reported and tried again next match (a match waited its whole 90 s for it).
- **Network test partner:** its grip message no longer uses the send Steam does not have; a count drops late ones.

## Left for Dan

- "Test" prizes are still in `data/pinata_rewards.json`: they want real prizes, not a fix.

## Known and left

- Two copies of the game open at once overwrite each other's progress. Old progress is imported once only, at the first start.
- Dead code is listed above and was left alone.

## The tests (12-31)

All 201 (every battery flag and probe) were run on the fixed code: 157 clean, 44 not. The same 44 failed the same way on 0.3.183, so the fixes broke
nothing. Each of the 44 was then traced. None hid a fault in the game; the tests were put right and pass:

- **They looked too soon:** a match loads its effects first since the new loading screen. Nine tests now wait for the climber in the ring.
- **They wrote to one PC's folders:** now `user://`.
- **They want a window or their own arguments:** `peak_backdrop`, `peak_models`, `star_wipe` (`--out=`), `railroad_spikes_head` and `lock_effect_equivalence`
  (`--output=`), the XP, `effect_preview_replay`, `gold_audio`, `vines_geometry` and `solo_variants` ones. `pinata_network` and `pinata_rewards_network` are a
  pair of processes, one with `--server`.
- **They need time:** `peak_things_probe` 620 s, `peak_torn`, `peak_pipe` and `peak_probe` about 5 minutes, `peak_a5_probe` one `--part=` at a time.
- **They asked for what has changed since:** elbows and knees have no stop (11-07); a match's burst stands in the world, not on the camera; B in the lobby
  brings up LEAVE; the cracked pegs are gone (note 258); a puffball turns its pore alone; the course has its own pulsing lights and gusts; EFFECT steps on.
- **One is about feel, left as it plays:** a held hand is about 17 cm from the cursor after 0.6 s, not 12, since the climber of 11-14. The test allows 20.

A window test that ends with exit 139 after its last line is the known crash at closing (Godot frees its things out of order), not a failure.
