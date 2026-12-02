# Grapple feedback trial — 2026-11-29

Branch: codex/grapple-feedback-passive-catches.

Local limb glyphs get a yellow-to-red progress arc. Other players' attached extremities get a soft layered glow. Both use the maximum of accumulated strain / release threshold and stretch / stretch limit. No shake, body displacement, camera movement, pulsing, catch delay, or altered spring threshold. Visual smoothing is presentation-only; release clears immediately. Paused/hidden glyph state also hides the feedback. Owner-authorized four-byte snapshots expire after 350 ms and reject malformed/out-of-order samples.

Passive contact correction: skip targets that would create a circular grip before choosing the best contact, so a blocked nearest player does not hide another valid touching player. End pieces report up to 16 contacts rather than 6; other pieces remain at 6. Circular reciprocal grips and post-break contact protection remain deliberate restrictions. This fixes a demonstrated missed-catch case, not every possible online contact miss.

Tests completed:
- gripfeedback headless and rendered: passive collision against a kinematic puppet catches without DI, blocked-candidate fallback, circular-grip rejection, strain mapping, stale/malformed packet rejection, release/timeout cleanup, no physics mutation.
- neutralgrapple and springgrapple: neutral/steered interactions and existing force/release behavior passed.
- devnetworknpc: scripted control of both actors at 0/100/200 ms RTT; explicitly swap holder roles; pose and bidirectional force delivery, replacement and cleanup pass.
- net: actual in-process ENet host/client/spectator worlds; owner strain reaches observers, spoofed strain rejected; existing gameplay/network suite passes. This is not a two-computer Steam test.
- Render inspected at four strain levels. Evidence: C:/Users/growi/AppData/Local/Temp/topdog-grip-feedback.png; topdog-grip-render.log; topdog-grip-branch.log; topdog-grip-net.log. The first branch log includes a failed accidental reverse-catch test: final network battery replaces that reliance with explicitly controlled reverse attachment and passes.

Assessment: suitable for an isolated playtest of the indicators and targeted catch fix. Existing severe-overlap stress fixtures can still produce rapid wrist motion and spring separation; this is not a complete jitter fix. No main-build replacement or push performed.

Includes the previously requested host F4 / numpad * synthetic network NPC harness so this branch can reproduce interaction behavior without a second computer. That harness is not a Steam peer or competitive climbing bot.
