# Monster database

**Proposed roster 0.1 · Six original working designs**

Each ID identifies a species forever. Each hatched individual receives a separate server-issued instance ID. Names may change without invalidating saves. Income is in Dream Coins per active second. The listed abilities are expressive reactions with no economic or competitive effect. Egg names and access follow the [game design](GAME_DESIGN_DOCUMENT.md).

## Species register

| ID | Display name | Inspiration or research lead | Rarity | Coins/s | Special ability | Egg availability and unlock |
| --- | --- | --- | --- | ---: | --- | --- |
| NM001 | Tucklet | Original blanket fort | Common | 1 | **Tuck In** folds its corners over its eyes when the shield lights | Starter once, then Drowse after tutorial |
| NM002 | Wickwink | Original night-light and moth | Uncommon | 2 | **Blink Back** closes one glowing wing when inspected | Drowse after tutorial |
| NM003 | Reedwhisp | El Silbón research lead | Rare | 4 | **Pocket Breeze** blows a curl of paper from its reed on selection | Drowse after tutorial |
| NM004 | Dripskip | Tokoloshe research lead | Rare | 4 | **Puddle Peek** ducks into a painted ripple and peeks over the edge on placement | Chime at tier 2 |
| NM005 | Clattercap | Krampus research lead | Epic | 6 | **Bell Bow** tips both bell horns at the end of a visit | Chime at tier 2 |
| NM006 | Moonmunch | Original lunar eclipse and sleep mask | Legendary | 10 | **Midnight Snack** bites a crescent out of its own halo on reveal | Chime at tier 2 |

## Egg tables

Use one outcome per hatch. Each column is a complete distribution. A zero means unavailable. All duplicates are distinct individuals. No pity counter, modifiers, rerolls or hidden substitutions in the proposal.

| Species | Starter | Drowse | Chime |
| --- | ---: | ---: | ---: |
| NM001 | 100% | 60% | 0% |
| NM002 | 0% | 30% | 0% |
| NM003 | 0% | 10% | 0% |
| NM004 | 0% | 0% | 55% |
| NM005 | 0% | 0% | 35% |
| NM006 | 0% | 0% | 10% |
| **Total** | **100%** | **100%** | **100%** |

Show individual outcomes and exact percentages before committing. Validate nonnegative integer weights, complete species references and column totals before enabling sales. The client preview and server draw must use the same catalog revision.

## Asset briefs

All species need a front-facing thumbnail, stable root, grounded display pivot, carry attachment, neutral pose, idle, hatch reveal, carried loop, defensive return and signature reaction. Keep one clear outline at icon size. These are production requirements only. See [art direction](ART_DIRECTION.md) for review criteria.

| ID | Model and rig requirements | Animation requirements | Original sound requirements |
| --- | --- | --- | --- |
| NM001 | Low triangular quilt, two stitched corners, button eyes, separate corner controls | Inflate like a pillow, hop once, hide behind corners, trail a flap while carried | Soft cloth puff, two tiny stitch taps and a relieved exhale |
| NM002 | Round wax body, two wide translucent-looking opaque wings, hinged eyelid | Wing fan reveal, lazy hover, alternate wink, fold wings on return | Paper flutter and muted lamp click, no continuous buzz |
| NM003 | Tall hollow reed coat, offset scarf loop, floating seed face, bendable upper stalk | Uncoil from the shell, sway from the root, scarf follows a turn, curl paper locally | Air through a hollow tube, short breath and paper flick. Avoid piercing peaks |
| NM004 | Wide teardrop body, boot-shaped fins, flat ripple disc and independent eye controls | Pop up, compress, peek, wobble on the carry perch. Keep its status marker visible | Rounded water plop, rubbery heel squeak and a soft splash |
| NM005 | Inverted cup silhouette, paired curled bell horns, oversized mitten feet and clapper pivot | Stomp twice, tilt horns, bow on return, clapper settles behind the motion | Felt-damped bell hit, wooden clop and short fabric scrape |
| NM006 | Floating crescent jaw, detached biscuit halo, star-shaped pupils, jaw and halo controls | Separate halo on reveal, slow orbit, close jaw on cue, reassemble halo at idle | Crunch, airy yawn and a short glass tick with no sharp transient |

## Research boundary

The following links are **preliminary secondary leads**. They support narrow topic identification. They do not establish a definitive origin, a single canonical appearance or permission to reuse any illustrations. All creature names, shapes, behavior and abilities above are fictional choices for this game.

| Lead consulted | Limited observation | Adaptation boundary and next research |
| --- | --- | --- |
| [El Silbón, Spanish overview](https://es.wikipedia.org/wiki/El_Silb%C3%B3n) | The overview connects the figure to the Llanos in Venezuela and Colombia | Use breath and a reed as an invented visual idea. Check regional accounts in Spanish before attributing a specific variant |
| [Krampus overview](https://en.wikipedia.org/wiki/Krampus) | The overview places the figure in Alpine Christmas traditions | A walking bell with a shy bow is original. Consult a regional museum or folklore archive before describing customs |
| [Tokoloshe overview](https://en.wikipedia.org/wiki/Tikoloshe) | The entry associates the name with Nguni traditions and flags incomplete inline sourcing | Treat the puddle creature as fiction. Seek regional scholarship and cultural review before making a public connection. Remove the attribution if it cannot be supported |

Before public use, record author, institution, region, language, publication date if known, URL, access date, supported claim, conflicting variants, rights and reviewer under `references/research`. Treat living traditions with care. Avoid stereotypes, ritual reenactment and copying distinctive modern characters. Keep public Dex copy about the fictional residents until evidence and review support more.
