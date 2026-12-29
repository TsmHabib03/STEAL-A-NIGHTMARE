# Gameplay systems

**Revision 0.5 · Milestone 003.2 test-hook cleanup; multiplayer and persistence failure matrix remain incomplete**

These requirements describe the approved test candidate. [Decision status](DECISION_LOG.md) takes precedence. Use [game design](GAME_DESIGN_DOCUMENT.md) for costs, the [monster database](MONSTER_DATABASE.md) for odds, and [architecture](TECHNICAL_ARCHITECTURE.md) for enforcement. The current local slice implements only starter hatch, bound starter placement, online income and a basic HUD. Multiplayer acceptance and durable persistence are not complete. All actions require server verification. Durations below are provisional server times.

## A. Player management

Progress through joining → profile loading → room reserved → ready → leaving. Allow a retry state before ready. Start gameplay only when the player can participate, the profile is leased and validated, the avatar exists and the room is assigned. Keep loading players neutral. Resume the stored tutorial milestone. On respawn, preserve the room and income, cancel a chase if the character is lost and restore the home marker.

**Check** — a delayed join gets no running grace clock. A returning player gets neither a second grant nor a second room. A failed read never becomes a fresh profile.

**Milestone 003.1A validation** — Studio-only, server-module fixture and profile hooks now support controlled local tests. Two-client isolation and departure behavior remain unexecuted because the available Studio controls did not expose local-server client count. See the [validation report](MILESTONE_003_1A_VALIDATION_REPORT.md).

## B. Base assignment

Reserve one free room per ready player in a serialized allocation step. Associate the room with a session generation and owner ID. Restore slots by index, decorations by tier and the door marker by room. When full, keep the next arrival in a neutral waiting state with a clear message and a leave option. Release abandoned reservations. On leave, stop raids and clear all visuals and associations before making the room available. Save the layout independently of the physical room number.

**Check** — simultaneous arrivals at the last vacancy yield one owner. An old prompt cannot affect a reassigned room.

## C. Inventory and exposure

Prototype 001 caps ownership at three Tucklets including the unique bound starter. Store a stable individual ID, species NM001, binding, owner and ownership revision. A creature can occupy at most one slot. Keep the starter permanently on pedestal 1 after first placement. It can never be stored again, swapped, released or transferred. Ordinary individuals may be stored safely without income, or placed on pedestals 2 and 3.

At the owner's stand within 8 studs and clear reach, show “Other players can steal this Tucklet forever. Stored Tucklets earn nothing.” Default to Keep safe. Require a separate Risk this Tucklet action for each placement. Reconfirm exposure on rejoin before allowing income or raids on ordinary displays. Restore previous positions as suggestions. Lock both participants' layouts, purchases and other raids from reservation through resolution. No release, transfer between friends or auto-placement in 001.

**Check** — two identical names never confuse individual IDs. Stale confirmations and attempts to move the bound individual fail. A full bag cannot receive another creature.

**Milestone 003.2 status** — no ordinary-creature grant path is implemented. Temporary Studio fixture creation and persistence inspection hooks were removed from the server modules. Ordinary placement/removal and cross-player rejection remain untested.

## D. Creature spawning

Derive each visual from authoritative room generation, pedestal, item ID and raid revision. One labeled marker suffices for a future graybox. During carry, leave an alarm outline at the source and move the visible marker to the thief. A failed attempt restores the source. A successful delivery clears it and adds the individual to the winner's storage. Show a pending symbol while resolving. No visual or attachment confers ownership.

**Check** — rebuilding after streaming or reconnect never produces duplicate displays or an interactable pending creature.

## E. Passive income

Each placed Tucklet pays 1 Dream Coin per ready second. Storage, loading and offline time pay zero. Total rate is 1–3/s after onboarding. Settle elapsed server time in integer subunits at each rate transition, carrying fractions forward. The source earns through wind-up and carry. At accepted delivery settle to that timestamp and pause only the disputed individual. If transfer aborts, restore the source and credit any paused eligible online display time once. On commit the winner earns only after placing it. Never transfer previously earned coins.

**Check** — two placed creatures for 10 seconds earn 20. After delivery the starter alone earns 10 over the next 10 seconds. The winner receives no income from storage. A failed save cannot pay both parties.

**Milestone 003.1 inspection** — one shared one-second scheduler walks loaded profiles. Coin/revision increments are reverted when mock Save returns failure. A single placed starter produced a 1/s rate in the client snapshot. Multi-profile independence and exact interval accounting remain unverified.

## F. Egg stand

One home interaction within 8 studs, clear reach and no conflicting operation. Show price, outcome, capacity and a reason for denial. Spend the one-time 100 coin grant for the Starter Egg. After first placement, if only the bound starter is owned and no transfer is pending, offer “Hatch another Tucklet” for 100 earned coins. Reuse the stand and reveal. This prototype-only repeat offer yields an ordinary individual even if used many times after losses. No additional grant. Revalidate price, revision, eligibility and balance at commit.

**Check** — 99 coins cannot buy the replacement. A stored ordinary creature also blocks it. After losing the only ordinary individual the offer returns.

## G. Egg hatching

Treat price, grant consumption, creation of one server-issued ID, binding and receipt as one profile operation. Display a result only after committed success. An interrupted reveal resumes at the correct placement step. Replaying a request returns the same outcome. Use a pending state for unknown saves. Dismissing the panel cannot trigger a new roll.

**Check** — rapid taps and reconnecting during a hatch produce one debit and one individual. A confirmed failure consumes neither.

**Milestone 003.1 inspection** — the synchronous RemoteFunction handler applies a per-player 0.35-second request cooldown and snapshot-based rollback on Save failure. Duplicate hatch, invalid ID, invalid slot, unknown action and starter removal requests were rejected in one-client testing. Same-server rejoin was not exercised. The adapter has no failure injection or cross-server durability.

## H. Rarity and drop tables

001 shows Tucklet at 100% for both actions. Defer random sampling. In a later catalog test use the [egg table](MONSTER_DATABASE.md), validate every species and integer weight, and select from cumulative weights on the server. The prototype repeat offer is separate from the future Drowse and Chime tables.

**Check** — both prototype offers produce NM001 with different binding rules. For future pools, enumerate 1–100 and require exact declared frequencies.

## I. Permanent stealing proposal

**Intent.** Carry a specific exposed creature back to your own mat before the owner tags you. A successful theft permanently changes that individual's owner. Never generate a copy, grant a cash bounty or automatically return a committed prize.

**Eligibility.** Two distinct ready online players must share a server with valid profile leases, assigned bases, living characters and completed starter placement. Each must have an ordinary creature exposed and be outside grace, shields and incoming protection. The initiator needs a free ownership space and expired attack cooldown. Neither participant may already be involved in a raid, profile mutation or unresolved transfer. Verify target owner, item ID, ownership revision, slot, exposure, room generation and both sessions. Only the server decides eligibility.

| Transition | Server decision | Visible response |
| --- | --- | --- |
| Ready → Wind-up | Within 6 studs and clear reach, accept Steal and exclusively reserve both players, item, slot and recipient capacity | Alarm on source stand, defender banner with direction and Shield action, 2 second progress ring for both |
| Wind-up → Carry | Maintain reach for 2 seconds. Recheck target, participants, shield and locks | Show carrier outline, defender Tag, thief Cancel, own mat arrow and 15 second countdown |
| Wind-up → Cancelled | Break range, lose line of sight, cancel or defend with a ready shield | Stop alarm and show reason. No ownership change |
| Carry → Intercepted | Owner taps Tag within 6 studs and clear reach before delivery, thief cancels or deadline expires | Restore the creature immediately. No fee or reward |
| Carry → Resolving | Server verifies travel, entry into thief's own mat before expiry, both still online, same IDs and leases, legal exposure and reserved space | Freeze outcome, show “Saving theft…” to both. No more tags or cancels |
| Resolving → Committed | Durable transfer decision succeeds and both inventory views reconcile | Show “Tucklet stolen permanently” and recovery offer if eligible. Winner sees “Tucklet secured · In storage” |
| Resolving → Aborted | Recovery proves transfer never committed and records an abort | Restore original assignment if still eligible, otherwise safe storage. Explain the cancellation |

Use server event order with deadline expiry first. For simultaneous valid tag and mat entry in the same simulation step, favor the tag. Only the owner may intercept. Disable fast travel and unrelated actions. Test a slightly slower carrier if defenders cannot close distance. Keep movement unchanged until route measurements justify tuning.

**Disconnect policy.** Before accepted delivery, either departure, death, reset, lost lease or invalid room cancels the attempt. The defender stays the owner. Repeated defensive exits can evade a loss, so monitor them and preserve active cooldowns. Never award a creature because someone disconnected. After accepted delivery, a departure cannot veto the pending decision. Recovery follows the [transfer protocol](TECHNICAL_ARCHITECTURE.md). An unknown write remains pending. A server restart cancels unrecorded chases and reconciles recorded transfers before either profile can use the item.

**Check** — race two thieves for one slot, tag at the mat, use a stale room prompt, fill inventory, reset either avatar and disconnect at every phase. One terminal result per attempt, one owner per ID and no repeated credit.

## J. Base protection and pacing

| Guard | Proposed duration | Enforcement |
| --- | --- | --- |
| Starter binding and storage | Permanent binding, stored items safe while stored | Protection follows ID even if a slot or display is wrong |
| New player | 120 seconds from first successful starter placement, once | No incoming or outgoing raid. Show remaining time and keep the deadline across rejoins |
| Manual shield | 20 seconds active, 90 seconds from activation to next use | Owner may activate from HUD when idle or defending wind-up. Blocks both directions, cancels wind-up, cannot interrupt carry |
| Attempt cooldown | 15 seconds after failed attempt, 60 seconds after success | Thief cannot initiate. Incoming attacks are still possible if otherwise eligible |
| Defender respite | 30 seconds after an unsuccessful reserved attempt, 120 seconds after permanent loss | Block both directions. Invalid requests never grant respite. A loss does not create coins or a free replacement |

Use server deadlines. Persist them on profile changes and clean exit. Store a minimum retry deadline at accepted start to deter exit loops. Apply the longest applicable restriction. Show the reason, countdown and next valid action. Rejoining cannot refresh grace or bypass a saved restriction. Test whether coordinated cancellations give too much protection. Track quits after loss, failed defenses, time to replace and repeated pairings before increasing stakes.

**Check** — shield works during wind-up, then Tag is the only defensive action during carry. At 119 seconds grace still applies. At 120 seconds check all other gates. A player with only a starter can earn without participating.

## K. Player progression after 001

Buy only the next tier at the owner's upgrade board within 8 studs, outside raids, after first placement. Settle earnings, validate tier and price, debit and persist tier together. Derive unlocked slots, landmarks and Bell Loft access from tier. Prevent entry rewards or advanced purchases from bypassing the gate. Hide purchase at max tier.

**Check** — concurrent upgrade and hatch requests cannot spend the same coins. A tier 2 player who rejoins another room retains four slots and access.

## L. Rebirth

Deferred. A candidate eligibility rule is max tier plus all six discoveries. A preview would list reset coins, base tier and slot assignments, retained creatures and Dex history, and an earned cosmetic room trim. Preserve a populated safe slot, return extra occupants to storage and retain tutorial completion. Never reset during a raid or pending save. Require an explicit review and confirmation followed by a recoverable single-profile update. Resolve starting balance and repeat rewards before approval.

**Check** — no reset action or purchase in the first test. A future cancellation must change nothing and an interrupted confirmation must resolve exactly once.

## M. Nightmare Dex after 001

Mark a species discovered on its first committed hatch. Store a set keyed by species ID. Show found versus total, silhouette, egg, unlock clue and odds for missing entries. Add name, flavor, idle preview and income for discovered entries. A duplicate updates owned count only. Keep discoveries after permanent loss. Decide whether stolen species count before adding the Dex.

**Check** — a second Tucklet leaves progress at 1/6. Losing a discovered species never erases its entry.

## N. UI and mobile controls

Use the [screen and input specification](UI_UX_DESIGN.md) for layout and controls only. Sections C, I and J supersede its guest timers, temporary-income copy and return flow. Give every action a touch path, keyboard equivalent and practical gamepad focus path. Use one context action with explicit target and consequence. Preserve pending requests across screen closures. Incoming alerts must remain actionable above menus. Never require audio, color, hover or sustained touch to understand a chase.

**Check** — a muted touch player can hatch, place, activate a shield, identify a carrier and recover from a rejected action without opening chat.

## O. Data persistence

Use the [profile lifecycle](TECHNICAL_ARCHITECTURE.md). Keep coins, purchases, collection, layout and relevant deadlines in each profile. Persist pending transfer IDs and reconcile them against the durable decision before enabling use. Never restore a former owner over a committed theft. Physical rooms and carry visuals are session-only. Expect a possible unsaved interval of passive earnings after a crash. Treat unreadable profiles as blocked and preserve existing data.

**Check** — run migration, throttling, competing session, interrupted purchase, expired lease and shutdown tests. Compare IDs, balances, layout and Dex before and after recovery.

## P. Audio and animations

Map each confirmed transition to one cue keyed by event ID. Pair movement and sound with text, icons and timers. Prioritize defense alerts over nearby idle sounds. Suppress duplicate effects after resync. Skip and reduced motion affect presentation only. Stop loops when an object streams out, returns or is removed.

**Check** — skipping a hatch cannot accelerate another purchase or change the result. Muting all audio and disabling motion still preserves every decision cue.
