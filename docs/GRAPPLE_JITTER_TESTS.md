# Neutral player-contact jitter investigation

Branch: codex/grapple-feedback-passive-catches. Date: 2026-11-29.

## Reproductions

- --incomingjitter: an owner-controlled hand held by a remote kinematic hand, with 2 mm snapshot correction steps and no controls. Originally the receiving side lacked the gripping-pair collision exception. Its measured late relative wrist rate was 0.178 rad/s; after mirroring collision state it was approximately 0.000000024 rad/s. The test also drops force samples while retaining the reliable grip and checks release cleanup.
- --contactjitter: sixteen edge-contact runs against hands, forearms, heads, and feet, local and remote, including 1 mm remote snapshot corrections. Pelvis/chest support removes falls from the measurement. Reports relative hand/forearm angular speed, sign reversals, contact gap, and unexpected releases. Local noise variants are repeated control runs; noise is applied to puppets only.
- --neutralgrapple, repeated four times: both free and activated-but-unsteered receiving hands, followed by slight steering. Contact telemetry identified folded forearms pressed against the other player's torso. Automatic fold-restoring motors continued injecting motion without user input. In one repeat the late hand rate was 6.75 rad/s before the fold correction and 0.99 afterward with the same fixture sequence; the grip remained attached.
- --neutralnetwork: isolated owners with delayed quantized poses/forces at 0/100/200 ms RTT, jitter and loss. Placement is allowed to propagate before attachment, preventing a test setup teleport from being counted as spontaneous jitter. Neutral fixtures keep roots supported and suppress unrelated automatic catches. Both holder roles are exercised separately for transport checks.
- --gripmotors: inspects neutral and steered folded-joint motor requests separately.

## Changes

1. Replicate the exact gripped body part with reliable grip events and suppress the matching remote-hand/body collision on the receiving machine. Restore collisions on release/disconnect; preserve overlapping local grip ownership.
2. Retain reliable incoming-grip state independently of expiring force samples. Packet gaps no longer re-enable a neutral limb's pose servo. Expired forces still stop applying.
3. Solve the live spring's full planar effective-mass matrix, including off-centre rotational coupling, rather than approximating it along only the current force direction.
4. Ramp a newly caught live spring to full strength over 50 ms. Latching remains immediate; no stable-contact dwell was added.
5. Increase unsteered live-grip wrist/ankle friction from 0.25 to 1.0. Active steering follows its existing drive path.
6. An unsteered grabbed elbow/knee uses fold resistance as braking, not an automatic straightening motor that pushes into the holder. Steered folds retain their resistance and drive.

## Validation and limits

The final fold-fix run passed four repeated neutral-grapple batteries, all three neutral-network profiles, incoming-grip/noise/packet-gap cleanup, spring force/momentum/breakaway checks, swing launch and horizontal recovery (topdog-jitter-foldfix.log). Upward swing launch: 2.96 m/s and 1.30 m rise; horizontal recovery launched at 2.53/2.44 m/s for hand/foot anchors.

The contact matrix, direct motor assertions, feedback indicators, real local ENet host/client/spectator replication, chair/network regressions and forced-overlap transport stress are checked separately in topdog-jitter-verified.log. Logs reside in C:/Users/growi/AppData/Local/Temp.

The original --devnetworknpc overlap stress deliberately places actors into each other and includes commanded pulling. It remains a diagnostic for collision recovery and transport, not evidence that every measured angular velocity is spontaneous neutral-input jitter. No claim that all possible multiplayer jitter is eliminated; two-computer Steam play is not covered by these local/synthetic tests. No executable rebuild or main push.

Final result: topdog-jitter-foldfix.log, topdog-jitter-verified.log and topdog-jitter-npc-release.log each completed with RESULT fails=0. The last run also tests a real client grabbing/releasing the host development NPC. Corrected a host-only release shortcut that had swallowed client NPC releases, and forwarded reliable release/disconnect events into the isolated simulation. Earlier trial logs deliberately retain failures rather than overwriting the investigation history.
