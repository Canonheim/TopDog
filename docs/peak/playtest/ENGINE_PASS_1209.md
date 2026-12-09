# The engine pass (12-09): what has landed

The engine items E1..E17 are in `NEVER_BUILT_SORTED_1209.md` part 2, with three more from COURSE-a5 (E18..E20 below).
The ENGINE thread owns `stages/peak/*.gd`, `tools/peak/peaklib.py`, `peak_audio.gd` and `tools/peak/make_peak_sfx.py` while
it runs. Each row below is filled in when its item lands. The area threads read this page to see what they can wire.

- E18 (a5, note 256): a rattle shakes and sounds as the vertebra under it rises, so the crush reads.
- E19 (a5, note 290): the falls' funnel zeroes the rider's sideways speed as they leave it.
- E17 (TELL_COLD on): **held, Parker's call.**

| Item | State | Commit | How the area file calls it |
|---|---|---|---|
