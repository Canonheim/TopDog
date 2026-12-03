# a6 solo test notes, 12-02 night (Parker, live in the game)

Parker's notes as he played, in order; each is his direct ask. Status after each.

1. **6.3 steam out of the pipe:** vent B's steam puffed in front of the quench pipe below the funnel.
   DONE: geyser `mouth` (-263.0, 499.3, -2.0): the blast and the seep puffs rise from the pipe's bell mouth inside the
   hopper (peak_zones `_geyser_fx`, the seep in `_frame`). The column you ride is unchanged.
2. **6.3 the draught's pipe:** "have that little pipe to the left have a part coming off it that is an open pipe that is
   shooting the air". DONE: the kit's vent_pipe at 0.229 laid east off forja_air_pipe at 501.3, its bell mouth at the
   draught's west edge (-269.4), a forged stay (rod) down to the furnace crown.
3. **6.4 bellows and wheels move.** DONE: follower hows `turn` (a wheel, or one named node of it), `link` (a rod between
   two moving pins), `pump` (the great bellows' board swings about its hinge (-284.7, 514.4) to keep its lug one crank
   rod from the steam wheel's pin; blend shapes built at its first frame). One drive: the steam wheel once a gust
   (4.0 s), its closing stroke centred on the gust; the cam wheels with it, cranks parallel (+105.95 deg), so the
   coupling rod stays rigid. (The stepping bellows still cycle 4.2 s on their own.)
4. **6.5 the rake wheel spins.** DONE: 6 s a turn; the rake handles' pins go round with it (reach pin_*), each handle
   still reaching to its raft.
5. **6.5 the slag pan.** DONE: bounce `touch` 0.05: it fires when a piece's own shape is within 5 cm of the slag line
   (Climber.reach_of), not at a centre 0.42 m out. A pulsing red additive glow on the melt's two colours (#6B4735,
   #483224) under the crust (peak.gd `_glow_cracks`; Parker asked for it, the matte rule bends here).
6. **6.6 hammers reach the anvil; the lifting wheels spin.** DONE: the hammers' home is the anvil face (to 5.0, the top
   of the stroke unchanged, so the drop is 5.0 m in 0.35 s); the chains' anchors 0.8 lower with them. The lifting
   wheels turn once a hammer cycle, the peg at the bottom 0.8 s into the rise (clear of the tail while the die is down).
7. **The hut:** the sitting stone man is gone; the sconce (the last torch) is on the hall wall outside the hut's west
   post (-242.2), HUT_LAMP with it.
8. **6.7: remove the wind, dynamite instead.** DONE: the updraft and its haze are gone. Three launch sticks on L6
   (-239.9, -238.7, -237.5): fuse 1.5 s, respawn 6 s, `lift` throws you up to 8 m/s (falling off over 2.4 m), `ko`
   false. The cross-gust in the window is KEPT (ask Parker). The last head ring moved to (-239.3, 548.9) (no float).
9. **Statues:** the 6.9 reacher is gone too (a6 has none now); every other statue on the climb (a1, a3, a4, a9's
   frozen ones, a10, a11, the lab) is Skelly Tim: models/skeleton_knight.glb is the artist's Skelly Tim (all 16 pieces
   identical to SwordGame's skelly_tim), already on the house atlas. (Windy wasn't running; not needed.)
10. **6.9 the crack:** the three flint knobs are gone; steps 1 and 2 are rotten (1.2 s, back in 8 s), each wearing its
   own cut of forja_crack_steps (new deco keys `cut_east`, `skin_at`). Without the knobs the checker failed (2.05 m
   reach, a 4.1 m/s fling), so a rotten step 3 juts from the east wall at 578.4 (-238.8 .. -237.2), the step model's
   east step cut out for it. CHECK: it has nothing under it but the wall it is set in.

Checked headless on top of Top Dog's grip commits (75723801): lint 409/0, the calls probe 7/7 (12 Skelly Tims, 0 in a6;
8 wheels turn, the pump pumps, the coupling rod rigid), batteries --peak --peakrules fails=0. Frames not taken.

## Parker's calls, 12-03

- **The 6.7 cross-gust: KEEP**, "make sure there is a vent or something that the wind is coming from". DONE: the kit's
  vent_pipe (0.42 across) laid out of the east wall in the window band at 544.5, its bell mouth 0.5 m into the shaft
  pointing west at the window, the rest buried in the wall (z -1.0). FLOAT 0. Not yet seen in a frame.
- **6.9 step 3 on bare wall: fine as is.**
- **The crack steps' break piece: make dark stone chunks** (their own basalt piece, by BREAK_CHUNKS_MAKERS.md; with the
  a7 pass). Until then they throw forja_chalk_shard.
