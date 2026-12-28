# Art direction

**Proposed visual identity · No asset production in this phase**

## A midnight bedroom with a sense of humor

Make the courtyard feel like six children built forts after bedtime. Bedposts lean inward, roof shingles look like folded paper, a huge clock has sleepy eyelids and each doorway frames a little stage. Shapes that read as threatening at a distance resolve into harmless objects up close. A pointed silhouette might be two quilt corners hiding a shy face.

Use rounded bevels, broad value groups, hand-painted edge wear and simple matte surfaces. Leave quiet dark shapes around eyes, buttons and interaction text. Keep pathways bright enough to follow on a dim phone. Avoid photorealism, gore, intense fear, strobing, graphic injury and loud jump scares.

## Palette and recognition

| Role | Color proposal | Second signal |
| --- | --- | --- |
| Courtyard shadow | Ink plum #211C36 | Broad cool masses behind warm doors |
| Readable text | Pillow cream #FFF4D6 | Solid dark backing and clear type |
| Home and safety | Lamp gold #FFD477 | Bedside lamp, closed latch and home moon |
| Temporary threat | Coral #FF806B | Open latch, directional banner and countdown |
| Common | Fog #CFD3DE | Circle and word |
| Uncommon | Mint #76E3AB | Leaf and word |
| Rare | Sky #72C8FF | Diamond and word |
| Epic | Lilac #CE9AFF | Four-point star and word |
| Legendary | Honey #FFCF59 | Crown and word |

Reserve rarity colors for badges, hatch accents and Dex frames. Keep gold home markers distinct from a Legendary crown through outline and location. Check muted colors, grayscale and high contrast. Never ask players to infer raid permission from rarity.

## Creature and egg language

Build each species around one household object, one impossible detail and one readable emotion. Use the [species briefs](MONSTER_DATABASE.md) as the reference for every asset. Keep faces front-readable in a three-quarter view, with clear negative space around the feature that distinguishes the silhouette. Test the six black silhouettes at 48 pixels, then test them on a moving carrier and behind a timer.

| Egg | Silhouette and materials | Reveal idea |
| --- | --- | --- |
| Starter | Squat fabric bundle, oversized stitched seam and button | A corner lifts, eyes blink and Tucklet peeks out |
| Drowse | Pear-shaped navy shell with a crescent zipper | Zipper opens in an arc, a soft paper puff frames the result |
| Chime | Hanging bell shell with a porcelain rim and loop handle | Rim rocks, the shell separates into two cups and the creature bows |

The egg identifies its pool. Show rarity only when the result is known. Avoid false near-misses. Keep the reveal skippable and legible without audio.

## Map and rooms

Give each door a large original glyph, repeated at the return mat and on directional signs. Use a key, kite, teapot, spool, acorn and umbrella. Add the personal moon marker locally for the owner. Tier 0 has a quilt rug and a bedside lamp. Tier 1 adds a bookshelf. Tier 2 adds a rooftop bell. Keep the same navigation footprint and open sight lines at every tier.

Use bright floor stitching to lead from home to market. A wide stair and tall chime identify Bell Loft. Keep wall dressing outside the chase path. The safe slot always has a lamp. Open stands show the latch. A guest sits on a striped cushion with a clock. A missing resident leaves a flat silhouette and the return status.

## Motion and sound

- **Idle** — a quiet 3–5 second breathing cycle with staggered starts. Give each resident one silhouette change. Limit reactions to nearby visible creatures.
- **Reveal and placement** — one anticipation, one readable pose and a soft settle. Aim for a 1.5 second reveal before the result card. The authoritative state is independent of clip length.
- **Wind-up and carry** — tilt toward the visitor, then fold limbs clear of the camera. Use one short alert for the defender and a persistent visual marker. Avoid full-screen effects.
- **Return** — a single landing squash, relieved expression and a soft fabric cue. Show the income restoration even if motion is disabled.
- **Mix** — separate UI, world and creature controls. Use directional world emitters and a direct UI route. Limit simultaneous idle voices, prioritize defense and duck ambience briefly. Test phone speakers and complete silence. Use original or licensed audio with recorded provenance.

## Proposed production handoff after approval

1. **Research and concept.** Record inspiration, author, rights and permitted use. Sketch three original silhouette options for each ID. Confirm cultural review before public attribution. A reference image is never an authorization to extract art.
2. **Blockout.** Work in `blender/models` with one scale reference, a neutral pose, centerline, floor pivot and a consistent forward axis. Compare against an avatar, slot footprint and carrier camera before detail work.
3. **Rig and texture.** Use the smallest skeleton that preserves the signature gesture. Provide a root, carry attachment and action-specific controls. Share palettes and opaque materials. Start testing around 2,500 triangles, one 512-pixel atlas and 12 deform bones per resident. These are adjustable project targets, never platform limits.
4. **Motion and export.** Check looping seams, applied transforms, normals, weights and neutral pose. Keep reusable approved Blender automation under `blender/scripts`. Export versioned interchange files under `blender/exports`. Record unit conversion and importer settings after a scale trial.
5. **Review.** Use names such as `NM003_Reedwhisp_Idle_v001`. Keep source, export and reviewed asset distinct. Record ID, version, creator, rights, dimensions, materials, rig version, clip lengths and review outcome. Use the appropriate `assets` subfolder listed in the [README](../README.md).
6. **Studio validation.** In an approved test place check pivot, scale, face direction, collision, slot alignment, carry clearance, shadows, animation and fallbacks. Measure a full courtyard on hardware. Reduce distant rigs, transparent layers, particle counts and dynamic lights before sacrificing silhouette or status cues.

No public uploads, scene creation, rigging or model work are part of initialization.
