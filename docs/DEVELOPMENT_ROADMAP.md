# Development roadmap

**Revision 0.2 · Design review and local preparation authorized. Implementation and publishing await separate approval.** This sequence replaces the earlier progression-first plan. [Prototype 001](PROTOTYPE_001_SPECIFICATION.md) defines the first playable gate.

## Phases and exit criteria

| Phase | Depends on | Deliverable | Exit evidence |
| --- | --- | --- | --- |
| 0 · Foundation | Owner brief | Planning files, directories, source notes | Initial evidence recorded in revision 0.1 |
| 0.2 · Readiness | Owner review request | Eight-decision review, theft proposal, tool audit, isolated local Git root and narrow Rojo mapping | Verify source map, links, tool versions, remote and approval boundaries. Record any missing Baseplate |
| 1 · Test setup | Explicit build approval and Q01 | Verify target place, inspect mount points and review a scoped test sync. Choose isolated storage tests | No unrelated objects replaced. Test profiles separated from live data |
| 2 · Solo slice | Approved scope, P08 and phase 1 | Six graybox homes, allocation, starter, ordinary hatch, pedestals, coins, HUD and profile saves | First grant and hatch exactly once. Recovery works from zero with no opponent |
| 3 · Theft safety | Q02, movement feasibility and phase 2 | Exercise transfer protocol with injected failures before enabling real persistent stakes | Every interrupted operation resolves once or remains safely blocked. Validate against an approved isolated store |
| 4 · Prototype 001 | Phase 3 | Online alarm, protection, interception, delivery and permanent transfer with basic touch controls | All 001 checks pass with evidence. Observe recovery and repeated targeting |
| 5 · Expansion review | 001 results, Q03–Q05 and separate scope approval | Evaluate Drowse, Chime, upgrades, Dex, art and five more species | Prove pacing, audience fit, cultural review and device budget before expansion |
| 6 · Closed evaluation | Stable approved feature set and authorized test access | Multi-device playtests, economic observations, failure drills | Address blockers, record remaining risks and revisit proposals |
| 7 · Release review | Phase 6 and Q07 | Ratings, rights, release candidate, rollback and monitoring plan | Owner approves exact target, build and access change before publishing |

## Local readiness record · 2026-12-28

Windows checks found Git 2.54.0.windows.1, Rojo 7.8.1, a local RojoManagedPlugin file, Blender 5.3.1 and running Roblox Studio 0.751.0.7511605. The project originally inherited a different Git repository above it. The new local root uses main and the supplied GitHub origin. The initial remote query succeeded with no advertised branches. No remote write is part of this review.

The [local configuration](../default.project.json) resolves the three expected folders with Rojo sourcemap. At initial inspection Studio MCP responded with no place open. Open a new Baseplate in Edit mode for a read-only target check. The plugin file and CLI alone cannot verify live synchronization. No sync, cloud access or gameplay testing is authorized here.

Keep early gameplay tests small. A private publish is still a publish. If a test requires cloud access, use an approved isolated experience. Record any blocked check and continue local checks. Never connect Studio testing to production data.

## Test matrix for future work

| Area | Exercise | Pass condition |
| --- | --- | --- |
| Data and logic | Test deterministic hatches, cap, binding and exposure. Defer random odds and tier tests to expansion | Both offers guarantee NM001, each ID unique, at least one safe earner after onboarding |
| Economy | Compare many short settlements to one long interval. Cross a delivery decision. Submit concurrent spends with a limited balance | Exact subunit conservation during normal play, no double debit, no offline income |
| Networking | Test valid, stale, malformed and repeated requests at service boundaries. Repeat after reconnect | Invalid requests change nothing. Each accepted transaction produces one recorded outcome |
| Persistence | Simulate unavailable reads, throttling, ambiguous commits, stale leases, failed migrations and shutdown | No blank overwrite or lost acknowledged purchase. Quantify passive earnings and timer rollback |
| Multiplayer | Run 1, 2, 3 and 6 player sessions. Contend for one target, race tag against delivery, shield at both sides of pickup and leave during every phase | One winner per reservation, deterministic deadlines, one owner per individual and no stale reservations |
| Latency | Repeat chases with simulated delay and packet loss. Compare client prompts with server order | Timers converge, stale successes never appear, pending actions recover |
| Navigation | Time the shortest and longest routes between every pair of rooms with touch controls | Compare with 6–10 second target and 15 second limit. No unavoidable capture or impossible route |
| UI and inclusion | Small and cutout phones, tablet, PC, controller, muted audio, reduced motion, large text and language expansion | All essential actions reachable, no clipped price or odds, role and safety status readable without color |
| Performance | Use separate fixtures for 18 occupied pedestals and three simultaneous raids with free recipient capacity. Repeat eligible hatches between raids. Cycle rooms and menus for 15 minutes | Record memory, frame-time distribution, network traffic and server work. No accumulating instances or listeners |
| Content | Review every asset, cue, thumbnail, text and player-facing store flow | Rights documented, no misleading incentives, frightening content accurately described |

Select a physical baseline phone before sign-off. Proposed performance target is at least 30 FPS during ordinary play, with 95th-percentile frame time at or below 33.3 ms under the agreed test load. Record device, graphics settings, build, server size, route, warm-up, sample length and worst spikes. Set memory and bandwidth thresholds from observed device headroom. Emulator screenshots cannot sign off real-device performance.

## Playtest questions

- Can a first-time player reach the safe placement unaided in 60 seconds of ready time? Record which step causes hesitation.
- Can the player predict the cost, possible hatch and post-purchase balance? Compare measured progress with the [paper example](GAME_DESIGN_DOCUMENT.md).
- Before using an exposed slot, does the player know that a successful theft is permanent, how to defend and how to replace a loss? Repeat with audio muted.
- Do both participants understand a failed steal? Track starts, interrupted pickups, tags, deliveries and exits after a loss. Review aggregate observations without collecting unnecessary personal information.

For each test retain the build revision, setup, expected result, actual result, evidence, severity, owner and retest outcome. Treat data loss, unauthorized state changes, a blocked first session, severe device instability and unresolved safety issues as release blockers.

## Release preparation and official references

These are review requirements for a future release. No eligibility, audience access or maturity rating has been obtained.

1. Review [publishing and access](https://create.roblox.com/docs/production/publishing/publish-games-and-places). Publishing stores the place in Roblox's cloud. Verify creator or group ownership, permissions, target IDs, start place, supported devices and intended access separately.
2. Read the current [content ratings guidance](https://create.roblox.com/docs/production/promotion/content-ratings), [maturity labels](https://en.help.roblox.com/hc/en-us/articles/8862768451604-Content-Maturity-Labels) and [Kids and Select requirements](https://create.roblox.com/docs/production/publishing/kids-and-select). Younger audience access has additional requirements. Recheck the active questionnaire and review process. Assess the most intense and frequent scares, chase pressure, sound, imagery and all player interactions honestly. A cute style alone does not determine a rating.
3. Confirm earned-only coins and no paid random items in the baseline. If Robux, purchasable currency or paid luck is proposed, pause that feature for [paid random item policy](https://create.roblox.com/docs/production/monetization/paid-random-items) review. Check per-player restrictions server-side, individual numerical odds, compliant alternatives and any trading implications before offering it.
4. Review source rights, name clearance, localization, accurate metadata and thumbnails. Verify data retention and deletion procedures, test backups and rehearse a rollback compatible with saved schema versions. A place rollback alone cannot undo profile changes.
5. Prepare an owner-facing release summary with build revision, known risks, test evidence, rollback trigger and responsible operator. Require explicit approval before publishing. After any separately approved release, monitor save failures, join errors, frame time, crashes, progression and player reports. Pause expansion on material regressions.

## Later candidates

Review rebirth only after collection pacing stabilizes. Trading needs its own ownership and recovery review. Temporary visits may return as a separate event. Survival nights, bosses, world events, seasons and daily quests each need a separate content, device and safety review. None is committed to the first release.
