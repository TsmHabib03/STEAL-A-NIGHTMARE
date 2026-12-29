# Nightmare Egg asset specification

**Prototype visual brief · Planning only · 2026-12-28**

## Purpose and scope

Create an original, readable Starter Egg display asset that shares Tucklet's soft quilted material language and approachable-creepy personality. The asset is presentation only. This specification does not change the hatch interaction, price, outcome, ownership rules, remotes or server validation.

The current `assets/eggs` folder is empty. No egg model is referenced by gameplay. The box-shaped asset in `src/server/CreatureModel.lua` is a Tucklet creature placeholder. The current hatch interface is the `HatchStarter` UI button in `src/client/NightmareClient.client.lua`.

## Silhouette and proportions

- Overall shape is a squat upright fabric bundle, wider through the lower half with a softly tapered top and rounded corners. It should read as an egg at a glance while retaining a stitched blanket-fort quality.
- Target Roblox bounding dimensions are **2.4 studs wide × 3.0 studs high × 2.4 studs deep**. Uniform silhouette proportions should stay within approximately 0.8 width-to-height and 0.8 depth-to-height.
- One prominent stitched seam runs vertically over the front and crown. Use a restrained raised piping or low-profile seam geometry, with no thin floating loops.
- Include one small button or sleepy-eye motif as the readable face cue. Keep it visible from a three-quarter camera angle and avoid duplicating Tucklet's exact face placement.
- Optional tiny fabric corner folds may break symmetry. Keep the main silhouette simple enough to remain legible at a small mobile viewport size.

## Material and texture direction

- Main shell uses matte quilted cotton/felt in Tucklet's muted lilac-periwinkle family, with soft fog-lavender highlights and deep ink-plum seam recesses.
- A restrained warm cream or lamp-gold thread accent may mark the Starter identity. Avoid rarity colors as a false result cue before hatching.
- Prefer one 512 × 512 or smaller base-color atlas only if painted stitching adds visible value. A single modest material with authored color is preferred when geometry can carry the seams cleanly.
- No transparency, animated surface shader, particle effect, high-frequency noise or texture detail that disappears on mobile.
- Preserve clear contrast between shell, seam and face in grayscale and muted color conditions.

## Pivot, orientation and collision

- Place the model pivot at the center of its bottom face, with local +Y up and the face toward local -Z.
- Ground the lowest vertex at local Y=0 in Blender before export. Roblox placement should use the world-space bounds, with bottom-to-support offset within ±0.02 studs.
- The display model is anchored and non-collidable. If future interaction needs a hit target, use a separate simple invisible interaction volume owned by gameplay. Do not make detailed shell geometry responsible for collision.
- Keep scale at 2.4 × 3.0 × 2.4 studs without stretching. Verify imported dimensions, not just Blender object scale.

## Geometry and mobile budget

- Target a single mesh with no more than 1,500 triangles, one material, and at most one 512 × 512 color texture. Use smooth shading for the fabric body and controlled bevels for the seam.
- Avoid interior faces, tiny disconnected details, dense subdivision, rigging, or animation requirements for the first static asset.
- Silhouette must remain readable at 48 px high. Check the actual game camera, phone viewport and a low graphics setting.
- Any later hatch reveal animation is a separate approved task. The mesh should permit a simple reveal by scale/rotation or separate shell pieces, but this milestone does not authorize adding a reveal sequence.

## Existing hatch flow and connection strategy

The current client creates `NightmareCollectionUI.HatchStarter`, a 48-pixel-high `TextButton` labeled `Hatch Starter Egg · 100`. Activation generates an operation ID and invokes the existing `NightmareRemotes.Request` RemoteFunction with `Action = "HatchStarter"`. `CollectionService.handleRequest` validates the profile, available entitlement, 100-coin balance and collection capacity. `ProfileService.Mutate` subtracts `GameConfig.StarterEggCost`, marks the one-time starter as used, adds one bound NM001 Tucklet and records the receipt when an operation ID is supplied. The server owns price and outcome.

Recommended future asset hierarchy in a Rojo-mapped asset path:

```text
ReplicatedStorage
└── NightmareAssets
    └── Eggs
        └── StarterEgg (Model)
            ├── EggMesh (MeshPart)
            └── FaceFront (Attachment, optional)
```

Keep the reusable display Model asset under shared replicated assets. Server code may clone it for a world display or reveal. Clients may request the existing hatch action through the current UI; clients must not choose price, creature, ownership, entitlement state, or coin result. No remote or schema changes are needed to add a purely cosmetic static preview. If a world egg stand or display anchor is not already present, that world interaction point needs separate design approval before adding map geometry or gameplay wiring.

The current project has no egg world-display mount point and does not display a physical egg during the hatch. The first integration should therefore be staged as a cosmetic preview alongside the existing button only after the owner selects its location and approves a UI/world presentation change. Keep the existing button and request handler operational as the control. Do not replace `CreatureModel.Create` with the egg asset because that function creates owned Tucklet displays.

## Import and validation requirements

1. Preserve source and use a new versioned `.blend`, export and texture filename. Do not overwrite existing deliverables.
2. Export mesh only, with transforms applied consistently, `-Z Forward`, `Y Up`, and a documented unit strategy. Embed or sidecar the texture using a verified relative path. Re-import into a clean Blender scene and check dimensions, UVs and material.
3. In an isolated Roblox Studio test place, inspect MeshPart count, texture ID/SurfaceAppearance, material/color, orientation, dimensions, pivot and ground contact. Confirm the texture actually renders and Output has no asset-content error.
4. Set anchored and non-collidable display properties, then inspect pedestal-sized placement and avatar clearance without changing the six-plot courtyard.
5. Check silhouette at 48 px high and in a mobile viewport, plus actual triangle count and texture memory estimate. Capture actual Studio evidence.
6. Play-test only the approved existing hatch flow. Verify displayed price is 100, one valid request spends exactly 100 and awards the server-selected guaranteed Tucklet, duplicate requests do not award again, and invalid requests do not change profile or ownership. The cosmetic model must never become authority for price or hatch outcome.

## Rights and status

Use original project-created geometry and textures. Record the source version, generator, dimensions, triangle count, texture size and import settings in `docs/ASSET_PRODUCTION_LOG.md`. This is a specification only. No egg model, texture, Blender file, Roblox instance or gameplay change has been created by this task.
