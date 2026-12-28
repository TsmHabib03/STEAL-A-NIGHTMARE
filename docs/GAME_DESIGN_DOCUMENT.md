# Game design document

**STEAL A NIGHTMARE · 0.2 · Design review**

See [decision status](DECISION_LOG.md) and [Prototype 001](PROTOTYPE_001_SPECIFICATION.md). Permanent ownership transfer is the preferred direction. Mechanics, timing and prices remain proposals. The review below separates the small test from the larger game.

## Review of eight design choices

| Decision | Assessment and risk | Recommendation |
| --- | --- | --- |
| Six-player courtyard | Six bases suit a readable chase. Adjacent bases may make theft trivial, and a quiet server may have no opponents | Keep six fixed rooms. Time all 30 directed routes on touch. Permit solo earning and replacement |
| Six original creatures | Distinct silhouettes support collecting. Six rigs, ability reactions and rarity effects obscure whether the loop works | Retain the [catalog](MONSTER_DATABASE.md) for later. Test only NM001, with distinct individual IDs |
| Guaranteed starter | Protecting a swappable pedestal can expose the actual starter. One protected individual leaves no theft target | Bind the first hatch permanently. Make a second ordinary individual available through earned play |
| Two repeatable eggs | The catalog math is sound, but multiple pools require gates, odds UI and duplication rules | Defer both pools. Use one home stand with a starter and a deterministic replacement offer |
| Dream Coins | An initial grant must survive a failed hatch. Without sinks, the balance eventually stops mattering | Keep earned-only coins, a single purchase price and atomic receipts. Measure stockpiles before adding sinks |
| Passive income | A player losing the last earner could be trapped. Per-frame awards or saving each tick cause drift and load | Guarantee a 1/s floor after starter placement. Settle online time on the server. Limit total rate to 3/s in 001 |
| Base upgrades | Extra positions compound wealthy players' gains and create more raid targets | Use identical fixed pedestals in 001. Test tier prices and new areas after fair routes and loss recovery |
| Multiplayer stealing | Permanent rewards create meaningful chases but increase collusion, disconnect avoidance and repeated loss | Require informed exposure, an online defender, fair interception and durable transfer. No rare or paid stakes in this test |

## Prototype 001 player journey

A new player spends the one-time 100 Dream Coin grant at home, hatches Tucklet and places it on a lamp pedestal. That individual stays bound forever. After 100 earning seconds the player can buy an ordinary Tucklet for 100. The stand offers this option only when the starter is the sole owned creature. This repeatable recovery path is a prototype exception to the later egg catalog.

Choose “Keep safe” to store it without income or “Risk this Tucklet” to display it for another 1/s. The preview explains permanent loss. A player must risk an ordinary creature to steal one. A successful thief keeps the same individual in storage after the server confirms ownership. The defender keeps all accrued coins and the starter. The former 30 second guest rule is reserved for a possible separate event.

**Balance recommendation.** At zero coins a player with only a placed starter can replace a loss in 100 earning seconds, within the proposed 120 second post-loss protection. Under continuous readiness, buying at second 100 and placing immediately leaves 40 coins by the end of the initial 120 second grace period. At that point a loss leaves 60 more seconds to fund a replacement. The winner can earn at most 3/s after displaying the prize. A full collection blocks outgoing theft, and only a player with no ordinary creature can buy one. This limits farming but may leave full players waiting for a challenger. Measure that wait and stop expansion if victims quit, routes favor one room or players cannot explain the risk.

## Larger game direction after 001

## The promise

Something is moving under the bed. Give it a night-light and it starts earning Dream Coins. Across the courtyard, someone has turned a whole bedroom into a monster collection. Can you get their loudest nightmare back to your room before they catch you?

Design for a younger player on a phone who might play for three minutes with sound off. A collector should be able to progress alone. A social player should recognize what a neighbor has, what is at risk and how to play back. A returning player should see one thing they can afford or work toward immediately.

- **Collection comes first.** Show the creature doing something recognizable before asking the player to learn rarity math.
- **The chase is readable.** One visible carrier, one destination and one defensive action. No weapons or elimination.
- **Home feels safe enough to leave.** The bound starter always pays when placed. A warning explains what can be permanently lost. The future Dex keeps discoveries.
- **Spooky turns funny.** An ominous shadow folds itself into a tiny blanket. Never use a sudden scream to signal a loss.

## Future world and prototype route targets

Propose one continuous map, **Midnight Court**, with six open-front bedrooms around a glowing clock. The beds face inward, so players can see collections from the central ring. Each door carries a stable shape and a color, repeated over the owner's HUD marker. The moon above the player's own door is visible from the shop. Reclaim unused rooms between sessions.

| Place | Activity | Layout constraint |
| --- | --- | --- |
| Bedside Nook | Spawn, safe display, shield button and upgrade board | Start facing the starter egg stand at home. Keep the return mat visible from the door |
| Clock Market | Buy Drowse Eggs, preview outcomes and inspect the next unlock | Side alcove off the central ring. Keep menus out of chase lanes |
| Courtyard | Scout bases, pursue carriers, choose a direct crossing or outer path | No dead ends. Keep the clock low enough for sight lines and both routes easy on touch |
| Bell Loft | Second shop and a new view of the courtyard | Unlock at tier 2 via a broad stair. No exclusive raid shortcut or required precision jump |

Time direct and long routes on a phone. Aim for a 6–10 second unopposed carry from any room to another inside a 15 second limit. Move doors or mats if adjacency makes defense impossible. Avoid physically private enclosed rooms.

## Expanded first session after Prototype 001

| Moment | Player action | Feedback and recovery |
| --- | --- | --- |
| Arrival | Receive one room and 100 Dream Coins once. Follow a moving moon badge to the stand | Show the player's door shape. Resume the current step on rejoin |
| First purchase | Spend 100 on the clearly marked guaranteed starter | A blanket blinks open into Tucklet. Show its name and one coin per second |
| First placement | Tap the outlined bedside lamp to settle Tucklet in slot 1 | A coin ticks upward. Show “Safe here” and point to the next egg |
| First choice | Explore the court, watch a chase or inspect egg odds while income accrues | A second egg becomes affordable after 100 earning seconds. No other player is required |
| Second display | Confirm permanent exposure in slot 2 or keep the second creature stored | Show total rate, grace time and the shield control. The starter still pays |
| Social loop | Steal an exposed individual and reach home, or defend by tagging | Explain interruptions. After a committed theft show the new owner and a replacement route |
| Longer goal | Upgrade, unlock Bell Loft, improve the lineup and fill the Nightmare Dex | Show the next exact price and missing species sources. Rejoin at the saved tier with the same collection |

A solo server never prompts an impossible raid objective. Replace it with a tour of the shield and an egg goal. The tutorial ends on the first successful safe placement. Social tips can be dismissed independently.

## Future economy and progression

The following Drowse and Chime offers replace the prototype repeat hatch in a later scope. They do not add more options to 001.

Dream Coins are earned through active displays while connected. The baseline has no offline accrual, player trading, paid currency, paid rolls, luck boosts or premium defenses. The shop spends coins and hatches in one confirmed action. The [roster](MONSTER_DATABASE.md) owns exact outcomes.

| Offer | Cost in Dream Coins | Requirement | Result |
| --- | ---: | --- | --- |
| Starter Egg | 100 | New profile, once | Guaranteed Tucklet, then guided placement |
| Drowse Egg | 100 | First safe placement | One of three species |
| Tier 1 · Reading Light | 450 | Tier 0 and first safe placement | Third slot and a crooked bookshelf |
| Tier 2 · Bell Tower | 2,400 | Tier 1 | Fourth slot, roof bell and Bell Loft access |
| Chime Egg | 900 | Tier 2 at Bell Loft | One of three advanced species |

Future tier 0 starts with two slots. The starter stays bound to slot 1. Upgrades add exposed positions. Validate inventory limits separately before expanding the roster.

**Paper pacing check.** Start with 100, spend 100, place Tucklet and earn 1/s. Buying the next egg at 100 seconds leaves zero. Even a second Tucklet brings the rate to 2/s when displayed. Tier 1 then takes 225 more seconds, or 5 minutes 25 seconds of earning time in total. Keeping only the safe starter displayed still buys tier 1 in 450 seconds from zero. No luck or raid is required.

A Drowse draw averages 1.6/s and a Chime draw 5.3/s for an empty slot. A replacement adds only the difference. The starter plus three maximum earners produce 31/s. With 31/s a 900 coin egg takes about 29 seconds from zero, so test late-game saturation. A permanent loss of a 10/s rare outcome is much harder to recover than a Tucklet. Review protection and replacement costs before expanding theft eligibility.

## What counts as a good expansion test

Track time to first safe placement, second purchase and first upgrade separately from loading. Ask players to point to their safe slot, predict a theft outcome and find the protection timer with audio muted. Observe how often players stop after losing a chase, how often a defender can respond, and whether players keep duplicates. Use those observations to revisit P08–P10.

Prototype 001 ends at the [acceptance gates](PROTOTYPE_001_SPECIFICATION.md). The two repeatable eggs, additional species, upgrades, Dex and all later systems require a separate review. See [systems](GAMEPLAY_SYSTEMS.md) for mechanics and [roadmap](DEVELOPMENT_ROADMAP.md) for sequencing.
