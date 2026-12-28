# Decision log

**Revision 0.2 · Design review and development readiness · 2026-12-28**

Confirmed instructions (C) set the scope. Proposals (P) require design approval. Questions (Q) track unresolved choices. The [Prototype 001 specification](PROTOTYPE_001_SPECIFICATION.md) is the current candidate. Its scope and permanent-loss messaging take precedence over older temporary-guest examples in the UI, art and roster briefs. Preserve those examples only for a possible event. No approval to implement has been given.

## Confirmed direction

| ID | Decision | Consequence |
| --- | --- | --- |
| C01 | Initialization originally permitted only documentation and directories | C08 extends preparation to local Git and Rojo. Gameplay remains gated |
| C02 | Mobile-first multiplayer Roblox simulator for younger and casual players | Touch is the baseline, PC is supported and console is evaluated where practical |
| C03 | Personal bases, Dream Coins, eggs, variable rarity, display income, stealing, protection and progression | Preserve the complete loop. Document rebirth and the Nightmare Dex |
| C04 | Original, approachable creepy cartoons with researched folklore influences | No gore, excessive realism or copied creator designs. Separate fiction from historical claims |
| C05 | Roblox Studio, Studio MCP, Codex Desktop, Luau, Rojo, Git, Blender and Blender Python | Plan a modular, maintainable workflow with shared types and configuration |
| C06 | Server authority, validated networking and persistent data | No client-controlled economic or ownership outcome |
| C07 | Protect existing work and require permission for destructive actions and explicit approval to publish | Applies to future sessions as well as initialization |
| C08 | Owner moved work to design review and environment preparation | Inspect tools, initialize local Git, configure Rojo and update planning files. No scripts, model creation, map building, purchases, irreversible changes or publishing |
| C09 | Owner prefers permanent theft with starter protection, online owners, alarms, shields, cooldowns and interception | Design for transfer on successful delivery. Approval of mechanics and implementation remains pending |
| C10 | Prototype 001 scope is a multiplayer courtyard with six bases, Tucklet, starter hatch, placement, coins, basic UI, protection, stealing and persistence | Defer the larger catalog and progression loop |

## Earlier proposals and their current status

| ID | Working assumption | Reason and evidence to collect |
| --- | --- | --- |
| P01 | Six bases retained. Four slots is a later target | Prototype uses three pedestals per base, including one bound starter |
| P02 | 100 starting coins, guaranteed starter, earned-only currency, automatic online income | Remove the initial luck barrier. Time first hatch and first upgrade |
| P03 | Superseded for 001 by P08. The original proposal protected a swappable slot and required reciprocal exposure | A swappable slot alone cannot guarantee protection of the starter individual |
| P04 | Superseded for 001 by C09 and P09. A 30 second income visit remains an optional future event | Its automatic return, guest perch and display copy must never appear in the permanent mode |
| P05 | Six species, starter plus two repeatable eggs, two upgrades, Dex and cosmetic abilities retained as a later design | 001 tests one species and a deterministic hatch only |
| P06 | Rebirth, trading, survival nights, events, bosses, seasons and daily quests deferred | Keep the first test focused. Each requires a scope review |
| P07 | English working copy, landscape baseline, 30 FPS low-end target | Validate with a selected phone, accessibility checks and localization expansion |
| P08 | Bind the starter by instance ID. Offer one replaceable extra Tucklet for 100 earned coins when only the starter remains | Solves the no-target problem without another species. Explicitly confirm exposure |
| P09 | Permanent transfer to storage after verified delivery and durable commit. Require reciprocal exposure, reserve one free inventory space, cap ownership at three | Test recoverability, frustration, exits, capacity stalls and repeated targeting before expanding |
| P10 | Provisional timing and eligibility belong to [systems I–J](GAMEPLAY_SYSTEMS.md) and the recovery protocol to [architecture](TECHNICAL_ARCHITECTURE.md) | Tune after observed play. No silent changes to balances or deadlines |

## Questions to resolve

| ID | Decision needed | Owner and deadline | Effect if unresolved |
| --- | --- | --- | --- |
| Q01 | Approve implementation, intended Baseplate, scoped sync and isolated persistence testing | Owner before any build | Local setup only. Cloud access and publication require separate approval |
| Q02 | Accept permanent loss on explicit exposure, replacement offer, capacity and disconnect rules? | Owner and design before implementation | Favor permanent theft under C09. Keep it disabled until durability tests pass |
| Q03 | Which physical phone defines the minimum supported experience? Is portrait required? | Engineering and owner before performance sign-off | Test six players and landscape provisionally |
| Q04 | Which local sources and cultural reviewers support each public folklore attribution? | Art and research before locking names or public copy | Keep working names fictional and omit historical claims |
| Q05 | Are pacing, inventory cap and duplicate handling fun and understandable? | Design after first loop tests | Rebalance the economy and roster together before expansion |
| Q06 | What carries across rebirth, and does the audience want it? Is any monetization planned? | Owner before either feature is scoped | No reset, paid odds, paid currency or paid advantage |
| Q07 | Which audience and content maturity label does the finished experience qualify for? | Owner at release review | Verify current rules and actual content before any release |

## Change history

| Revision | Source | Change | Affected work |
| --- | --- | --- | --- |
| 0.1 | Owner initialization brief | Recorded C01–07 and separated the proposed prototype from confirmed direction | All planning documents and [agent rules](../AGENTS.md) |
| 0.2 · 2026-12-28 | Owner readiness request | Extended C01 under C08. Replaced temporary visits as the preferred direction and separated 001 from the future catalog. Added P08–10 for review | README and agent stage notices, five revised plans, new [001 criteria](PROTOTYPE_001_SPECIFICATION.md) and local [Rojo config](../default.project.json) with empty directory markers. Check scope, links, timing, money and source map. Runtime tests pending |

Append a dated entry for each change with prior and new values, reason, approver or evidence, affected files and checks. Preserve superseded decisions and link their replacements. Resolve discrepancies against confirmed direction first. For proposals, use the [game design](GAME_DESIGN_DOCUMENT.md) for pricing and progression, [database](MONSTER_DATABASE.md) for species and odds, and [systems](GAMEPLAY_SYSTEMS.md) for behavior and timing.
