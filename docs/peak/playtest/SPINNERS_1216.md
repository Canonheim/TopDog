# The spinners: does anything turn that should stand still? (12-16)

Note 261's audit, owed since 12-05 (note 298's last part). Every turning thing in the thirteen course files as they stood on 12-16
(drafts included): `turn`, `spin` and `roll` followers, decos with `spin`, spin and rolling movers, discs, levers and winches.
Each was read from its glb's objects and looked at in the Top Dog Viewer (still sheets, not a run of the game); the gears' cogs,
the rolling gear's tooth and `forja_drive_rod` from their objects only. Six were also looked at in place.

**Result: 2 of 38 models visibly turn something that should stand still, and 2 more have the sticks Parker circled.** One more turns
a plate nobody can see. The rest are whole wheels that should turn whole, or already keep their still parts out of the turn.

## To fix

| Area | Model | Where | What is wrong | Fix |
|---|---|---|---|---|
| a8 | `tele_top_wheel` | -198.7, 757.4 | The haul cable laid over its top half (`tele_top_wheel_cable`) turns with the wheel, off the two cables that hang from it, about 250 degrees each way | **No maker.** The engine can now turn one part: add `node="tele_top_wheel"` to its `roll` follower |
| a8 | `tele_bull_wheel_frosted` | -269.0, 788.2 | The snow cap on its top rim and the snow on three spokes are in the one mesh, so the snow goes round and under (about 3.8 turns a trip of `ex4`) | **Maker:** frost all round the rim, or the snow as its own object so the wheel turns under it (then `node=`) |
| a6 | `forja_cam_wheel` (three) | 6.4 | Only the wheel and crank turn. The still bearing's two struts end in bolted plates: note 298's sticks | **Maker, in hand:** a re-make with a cone bearing and no struts is in the kit's build folder |
| a6 | `forja_steam_wheel` | -287.6, 509.0 | Only the wheel turns. Its bearing (`forja_steam_wheel_bearing`) has the same two bolted struts as the cam wheels | **Maker (a choice):** give it the cam wheel's new bearing, so the sticks don't stay on the big wheel beside them |

## All of them

| Area | Model | How it turns | Objects | Verdict |
|---|---|---|---|---|
| a0 | `stn_lever_base` + `stn_lever_arm` | lever | base and counterweight rod apart from the arm | right: only the arm moves |
| a1 | `mina_hoist_sheave` | roll, `cubo_peso` | one: wheel and axle stub | right: its hanger is another model |
| a1 | `water_wheel` | spin, `polea_grande` | one: whole wheel | right |
| a1 | `winding_wheel` | spin mover | wheel with axle; its wound rope | right: the rope is wound on it |
| a1 | `esclusa_drain` | deco `spin` on `esclusa_drain_funnel` | pipe, grate; the funnel apart | right: only the water's funnel turns |
| a2 | `mill_wheel`, `aguas_mill_wheel_grey` | spin mover; spin follower | one each: whole wheel | right |
| a2 | `aguas_winch_cage` | winch | cage; `_winch`; `_pinion` | right: the hand wheel and pinion turn, the cage and its brace don't |
| a3 | `gruta_geode` | spin mover | one: shell, round axle behind | right |
| a3 | `gruta_collar_disc` (three) | disc | one: whole disc | right |
| a5 | `temple_gear_jade_disc`, `_b`, cogs | spin movers | disc; each cog its own | right |
| a5 | `templo_engranaje`, `_diente` | rolling mover | disc with axle stub; each tooth its own | right |
| a5 | `altar_cross_jade` | spin mover | arms, boss, pug | right: the boss is part of the cross |
| a5 | `templo_lever_base` + `templo_lever_arm` | lever | base apart from the arm | right |
| a6 | `forja_steam_wheel` | turn, node `forja_steam_wheel` | wheel; `_bearing` | turns right; sticks (above) |
| a6 | `forja_cam_wheel` | turn, node `forja_cam_wheel` | wheel, cam and crank; `_bearing` | turns right; sticks (above) |
| a6 | `forja_rake_wheel` | turn | wheel; `_iron` (crank spider) | right: the spider is bolted to the wheel |
| a6 | `forja_lift_wheel` (three) | turn | one: whole wheel | right |
| a6 | `forja_rod_eye`, `forja_drive_rod` | link, reach | one each | right: they follow the crank pins |
| a7 | `bull_wheel_76`, `riscos_wheel_drum` | spin mover; spin follower | whole wheels | right |
| a8 | `tele_bull_wheel_grey` (two), `tele_guide_wheel` (sixteen) | roll | one each: whole wheel | right |
| a8 | `tele_wind_engine` (three) | roll, spin | one: cups on a round shaft and drum | right: the drum is round on the axle |
| a8 | `tele_shaft_pulley` | spin | wheel; its round shaft | right |
| a8 | `tele_top_wheel` | roll | wheel; `_cable` | **wrong** (above) |
| a8 | `tele_winding_drum` | roll | drum; its turns of cable | right: the cable is wound on it |
| a8 | `tele_bull_wheel_frosted` | roll | one, snow and all | **wrong** (above) |
| a8 | `cable_sheave` (two) | spin mover | one: whole wheel | right |
| a10 | `tormenta_kite_reel` (three) | roll | one: reel, shaft and the 0.4 m square plate behind it | the plate turns too, but it is wholly hidden behind the reel: leave it |
| a10 | `tormenta_dial_hand` | spin | one: the hand | right: the dial is another model |
| a10 | `tormenta_vane` | spin mover | arms, cups, round axle | right |
| a11 | seven spin movers, with no model yet | spin mover | drawn from their shapes | nothing to judge: keep brackets out of the turning object when they are made |
| a11 | `stn_lever_base` + `stn_lever_arm` | lever | as a0's | right |

## Seen on the way

`tele_top_wheel` and `tele_bull_wheel_frosted` have no bracket or axle block in their frames: each stands in front of its tower or
wall with nothing holding its hub. a8's eye.

The swinging things (censers, chairs, the quartz pendulum) and the mallet arm carry no wall part.

**For any wheel made after this:** the still parts are their own object, and the follower names the part that turns:
`A.follow("my_wheel", (x, y), mover, "roll", r=1.6, node="my_wheel")`. It works for `turn`, `spin` and `roll`.
