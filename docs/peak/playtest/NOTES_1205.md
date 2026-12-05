# Playtest notes, 12-05 (Parker, notes mode)

Notes only: each is Parker's words, his picture, what's going on (read from the code), and a plan. No fixes until he says.
The numbers carry on from PLAYTEST_NOTES.html (last: 221).

## 222. The mine's sitting skeleton: into the background, fix his pose

![222](shots/222.webp)

> "put the skeleton into the background here instead of the play space and fix his pose."

**What's going on:**
- **Placement:** this is a1's statue `A.statue(-167.0, -12.28, "sit", flip=True)`, the one who kept count by his cold lantern (`tools/peak/areas/a1.py` line 234), sitting by the tally marks in the gallery.
- **Depth:** statues have no depth setting (`peaklib.statue`: x, y, pose, rot, flip), so the game builds him in the play plane, right where the climber walks.
- **Model:** on 12-02 every statue was switched to Skelly Tim (`models/skeleton_knight.glb`, `peak_things.gd` `_build_statue`).
- **Pose:** the "sit" pose was written for the old stone climber's rig, so on Skelly Tim it comes out bent wrong: knees splayed, arms out at his sides.

**Plan:**
1. Give `peaklib.statue` a `z`, and `_build_statue` a depth. Set this one back against the gallery's back wall (about z -1.4, in front of `mine_lining_gallery` at -1.65), sitting on the floor or on a crate.
2. Re-pose "sit" for Skelly Tim's rig: back against the wall, knees up, head down, one arm across his knees, the other hand on the floor by the lantern. Check his feet and seat touch the floor (nothing floats), and that he never sits in a climber's path.
3. Check the other "sit" statues on the climb with the new pose.

**State:** noted (not started).
