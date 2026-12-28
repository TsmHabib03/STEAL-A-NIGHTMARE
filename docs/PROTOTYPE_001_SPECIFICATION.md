# Prototype 001 · The first permanent steal

**Design proposal for approval · 2026-12-28 · No playable build**

Can two phone players understand the risk, complete a fair chase and recover from losing an ordinary Tucklet without ever losing the starter? Test that question in a six-base graybox. The [decision log](DECISION_LOG.md) records authority and open questions. [Systems A–J](GAMEPLAY_SYSTEMS.md) own behavior and timing. [Architecture](TECHNICAL_ARCHITECTURE.md) owns persistence. [Game design](GAME_DESIGN_DOCUMENT.md) owns prices and the design review.

## Scope boundary

One small courtyard, six numbered rooms, three pedestals per room, one home stand, one return mat per base and the minimum HUD. A labeled temporary visual will suffice in a later approved build. No production models or full map. No second species, random pools, Drowse, Chime, Dex, trading, upgrades, rebirth, events, premium items, offline earnings or temporary guest mode.

The one-time starter is bound. The same stand can hatch an ordinary Tucklet for 100 earned Dream Coins only when the placed starter is the player's sole creature. This proposed exception makes theft possible with a single species. Storage is safe. Exposure requires confirmation. Ownership changes permanently only after a verified delivery and a durable commit.

## Feature acceptance matrix

All checks are **planned**. Record the build, session count, device, expected and actual behavior, evidence and retest result for every row. A pending or simulated check cannot count as a live persistence pass.

| ID | Feature | Acceptance criteria |
| --- | --- | --- |
| 01 | Multiplayer courtyard | Run with 1, 2, 3 and 6 clients. Each sees the same occupied bases and chase state. All 30 directed base pairs are reachable on touch. Target 6–10 seconds unopposed per route within the 15 second carry window. Solo play requires no opponent |
| 02 | Six personal bases | Exactly six distinct home markers, six stands, six mats and 18 pedestal positions. Another player cannot place at my stand or finish at my mat. No personal objects remain after reassignment |
| 03 | Base assignment | Simultaneous joins yield one room each. A simulated seventh allocation waits without overwriting anyone. Respawn keeps the room. Departure frees it after teardown. An old generation cannot interact with a reused room |
| 04 | Tucklet only | Every individual is NM001 with a distinct persistent ID. Each profile can own at most three. Only the starter has permanent binding. A copied display never creates an extra owned individual |
| 05 | Starter Egg | A fresh profile receives 100 coins once. The home stand shows Tucklet at 100%. Spending 100 once leaves zero coins and one bound Tucklet. Retry, reset, rejoin and lost responses never repeat grant or charge |
| 06 | Hatching and replacement | Skip reveal without changing the result. With one placed starter, 99 coins fails and 100 buys one ordinary Tucklet. Any additional owned individual disables the offer. Losing the last ordinary one reopens it |
| 07 | Pedestal placement | Slot 1 accepts only its owner's bound starter. Once placed it cannot be moved or stolen. Slots 2 and 3 require distinct owned ordinary IDs and explicit permanent-loss consent. Declining keeps storage safe. Rejoin requires renewed exposure consent |
| 08 | Dream Coins | Over 100 ready seconds with only the placed starter earn exactly 100. Three placed earn 300 in the same time. Storage and offline intervals earn zero. A transfer stops source earnings at accepted delivery and the winner earns only after placement |
| 09 | Basic UI | On a small muted touch viewport and PC, show home, coins, rate, bound and exposed labels, storage count, hatch price, shield status and one context action. Show incoming alarm above menus, carrier direction, progress, remaining time and saving state. Both players see a final outcome or pending recovery |
| 10 | Theft eligibility | Require both players online, ready, mutually exposed and eligible. Reject the starter, stored items, wrong room, invalid reach, self-target, busy or protected players and full recipient. Two simultaneous thieves get at most one reservation |
| 11 | Escape and interception | Hold clear reach within 6 studs for the automatic 2 second wind-up. Walk away to interrupt. Tag within 6 studs in clear reach during carry to recover. Tag wins a same-step tie. Expiry, reset or disconnect before accepted delivery cancels. No forced camera or sustained touch |
| 12 | Permanent delivery | Reach only the thief's mat before 15 seconds. After commit the original ID is absent from the source and present once in the winner's storage. Rejoin both in reverse order and verify the same result. No automatic return or coin bounty. Replaying delivery changes nothing |
| 13 | Protection and cooldowns | First placement starts one 120 second grace period. A 20 second shield cancels wind-up but cannot undo pickup. It is reusable 90 seconds from activation. Test failed and successful thief cooldowns of 15 and 60 seconds, defender respite of 30 and 120 seconds respectively, across a normal rejoin |
| 14 | Basic persistence | Save and reload coins, grant and hatch receipts, IDs, binding, starter placement, suggested ordinary positions and deadlines. Restore to a different physical room. Failed reads never overwrite data. Two sessions cannot write the same profile concurrently |
| 15 | Transfer recovery | Interrupt each durable write before and after acknowledgment. Disconnect either player during resolution. After recovery find one final decision and one owner, or block use until the decision is known. An abort never destroys an item. A stale replay cannot resurrect a former owner |

## Playtest sequence

1. **Solo.** Start empty, hatch, place, earn and buy the ordinary Tucklet. Decline exposure. Verify one coin per second and no available raid. Rejoin, confirm exposure and check the two-coin rate.
2. **Two players.** Prepare one ordinary display each. Wait out grace. Run a shield interruption, a tag and a successful delivery, respecting cooldowns. The winner now holds three, including the stored prize. The loser has one bound earner. Verify replacement within 100 ready seconds from zero and no attack during post-loss protection.
3. **Contention.** Try two thieves against one target using three eligible players. Run three disjoint chases with six clients. Reassign rooms during cancellation and check all participants see the same terminal results.
4. **Recovery.** Use isolated test identities and synthetic faults, then an approved isolated DataStore. Test cold restart, stale session, partial writes and missing responses. A local memory test alone cannot close checks 14–15.

## Decision gate

Ask each tester to explain the difference between the lamp and open pedestals before risking a creature. Record time to first exposure, defense opportunities by route, disconnects during raids, losses followed by exits, time to replace and time spent full without a target. Tune risk and recovery before adding higher-value creatures.

**Capacity limit.** In a two-player test a full winner can defend while the other player rebuilds and attacks. If every connected player is full, the test round ends for evaluation. Display the capacity reason. Do not erase inventory or reset profiles automatically. Decide how to handle full servers before a persistent release.

Require passing evidence for all rows, no duplicated or lost owned items, no starter loss and a usable solo recovery path. Keep persistent stealing disabled if the transfer checks fail. Approval for implementation, approval for an isolated publish and permission for a public release are separate decisions.
