# Standalone grappling refinements (2026-11-29)

Branch: codex/grapple-feedback-passive-catches. Does not incorporate the partner soft-body system.

- Reciprocal catches no longer fail the local, receiving-owner, or development NPC cycle guard. End-to-end reciprocal contacts share their original anchor and spring budget. Holder tracking survives partial release and remote teardown.
- Render-only hand/foot contact correction blends through the lower limb with a capped 0.35 m times body-scale correction. It does not move physics bodies or hard-weld live players. Reliable contact offsets are replicated for other viewers. Large overload gaps can still exceed the visual cap.
- Every enemy live grip has a red ring and layered halo, brighter/wider under strain. Local glyph strain arcs remain. No camera shake.
- Left-bumper reset adds increasing render-only body tremble, synchronized to observers, and a preallocated pinata-palette paper burst at the old position on confirmed reset. Release/pause clears local shake immediately; remote charge expires if updates stop. Physics and camera remain untouched by the tremble. Frozen/reset/removed actors clear visual state.
- Thrown chairs capture incoming physical contact speed before the solver stops them, feed the same non-head nudge and head-only KO pipeline as swings, and retain impact deduplication. Collision samples are bounded by chair release limits. Grounded-chair automatic slide-out code and its feel entries are removed.
- Left trigger cycles Players -> Personal -> Pinata (self plus loot) -> Players. Default Players excludes loot. Right trigger no longer changes framing. Existing keyboard camera_players rebinds remain usable; controls label is Cycle Camera. Peak zoom remains unchanged.

## Validation

Combined round reset, ENet ownership/reciprocal notifications, contact presentation, first physical thrown hit, chair safety removal/release/replica/body reaction, spring and motor checks: topdog-grapple-final3.log, RESULT fails=0 and no script/runtime errors. Camera cycle and framing checks: topdog-camera-cycle.log, RESULT fails=0. Rendered red/contact/reset-confetti preview completed cleanly (topdog-grapple-visual-final.log; topdog-refine-*.png). All files are under the local TEMP directory.

Repeated heavily overlapped neutral-grip stress still intermittently exceeds spin thresholds (topdog-grapple-refine6.log). This is an outstanding limitation, not a jitter-free certification. Real two-computer Steam play remains unverified. The focused tests do not substitute for that playtest. Executable and shared ZIP were not rebuilt by this source change.
