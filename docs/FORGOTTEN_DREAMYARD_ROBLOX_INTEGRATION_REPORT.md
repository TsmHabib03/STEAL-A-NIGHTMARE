# Forgotten Dreamyard · Assignment 005

**28 December 2026 · Isolated Studio review · Awaiting approval**

[Open the local review place](../Forgotten-Dreamyard-005-Isolated.rbxl) · [Production report](FORGOTTEN_DREAMYARD_PRODUCTION_REPORT.md) · [Graybox specification](PROTOTYPE_001_SPECIFICATION.md)

All 38 modules rendered in Studio. The six plots, suspended Skywell fountain and Elder tree are in place. One avatar reached every plot. **Four diagonal joins still have a narrow strip of lower collision under the paving.** Preserve the current graybox for review and decide on a collision repair before promoting the environment.

![Six plots around the plaza, with plot 01 at the top](../references/screenshots/Dreamyard005/Layout.jpg)

## Opening this review

Use Roblox Studio in Edit mode. The main assembly is in `Workspace.ForgottenDreamyard`. The graybox remains alongside it. Local mesh and texture content can expire. If surfaces or geometry are missing after reopening, run this in the **Edit command bar of the isolated file only**, then allow the maps to load before Play.

```luau
print(require(game.ServerStorage.DreamyardReview)())
```

The expected result is **715**. This optional, edit-only module carries the local face, UV, normal and image data in ServerStorage. It reapplies the shared content to existing parts, preserves sizes and never runs automatically. On a separately reopened test copy it restored 715 parts and both maps. A second fresh-process check of automatic rendering without the helper did not complete. No guarantee of cross-machine cache persistence. The local file SHA-256 is `0E9A79686BBF26C69C10019F5327A8F513EEE0E04CD1118B09818E40999DFD4D`.

## Scope and import evidence

- Studio 0.751.0.7511605, Windows, PlaceId and GameId 0. Started from a byte-identical copy of `STEAL-A-NIGHTMARE-Prototype-001.rbxl` (Milestone 002.1, SHA-256 `1B8F04B8718BE7EC7B9EB7E0F1AC070666023C12AF6AECEBE812446AEF80C87C`). The source was the environment-only snapshot. The project gameplay loop was absent. No production save, asset upload, publication, permission change, Rojo sync, commit or push.
- Read the [reviewed master](../blender/environment/Forgotten_Dreamyard/Forgotten_Dreamyard_Review.blend), [inventory](../blender/environment/Forgotten_Dreamyard/Inventory.json), [audit](../blender/environment/Forgotten_Dreamyard/Audit.json), [final FBX verification](../blender/environment/Forgotten_Dreamyard/previews/FinalAudit/FBX.json) and [scene checks](../blender/environment/Forgotten_Dreamyard/previews/FinalAudit/Scene.json). Project-authored procedural geometry and artwork per Assignment 004. No third-party models or maps added.
- Blender 5.3 background reimport checked each binary FBX against counts, dimensions within 0.005 units, one mesh, one UV layer, triangular faces, material slots and placement count. Used the 640 render-visible transforms from the reviewed file and excluded ten hidden trees. No export or master edits. Hash comparison found no changes to 146 Dreamyard files, ten source files, seven earlier places or the Rojo configuration.
- **Import path.** The Studio picker lost focus during automation. No claim of a direct Studio FBX importer pass. A temporary GLB from the 38 reimports provided the indexed geometry for Studio's native EditableMesh, EditableImage and AssetService APIs. Applied local DataModel content via CreateMeshPartAsync, shared SurfaceAppearance maps and cloned sections. Tested one gate and walk first. Read back all 51 sections in Studio with zero face-count mismatches. Confirmed 715 mesh references against their section templates and 625 pairs of map references by content equality. Removed the transient template library from the saved hierarchy.
- **Exact cloud blocker.** Studio returned `PLACE_NOT_PUBLISHED` and “The open place isn't published, so it has no permissions yet. Publish it first, or pass the experience_id of another experience.” No other experience was substituted. Asset read/write scopes and upload-directory approval could not be established here. There was no upload attempt or moderation result. An authorized permanent import would require a confirmed creator, asset permissions and approved upload folder. Keep publishing separately gated.
- Official guidance consulted on [import settings](https://create.roblox.com/docs/art/modeling/3d-importer), [mesh specifications](https://create.roblox.com/docs/art/modeling/specifications), [AssetService](https://create.roblox.com/docs/reference/engine/classes/AssetService), [SurfaceAppearance](https://create.roblox.com/docs/reference/engine/classes/SurfaceAppearance), [raycasting](https://create.roblox.com/docs/workspace/raycasting) and [pathfinding](https://create.roblox.com/docs/characters/pathfinding). The largest source, Court at 4,444 triangles, falls below the documented 20,000 per mesh. For a later local importer comparison disable Upload to Roblox, use static anchored geometry, preserve UVs and confirm a 14-stud walk before batch placement.

## Assembly and collision

One Blender unit maps to one stud. World XYZ is Blender (X, Z + 1, −Y) with Blender Z rotation around Roblox Y. Each section uses its own bounds-center offset from the construction pivot before yaw and scale. The measured court and terrace surfaces are at Y = 1. The gate crown uses 1.16 vertical scale and Elder uses 1.76 uniformly. Skywell begins at Y = 22, Elder pivots at 22.42. The inlay was raised 0.016 studs from the reviewed offset to separate it from the paving. Its nominal 0.04 thickness measured 0.05 in Studio. The 320-square underlay is a visual mesh over the preserved 2,048-square baseplate.

| Plot | Center X, Z | Structural route length | Hub walk seconds | End error, studs |
|---|---|---:|---:|---:|
| 01 | 0, −78 | 26 | 4.83 | 1.03 |
| 02 | 67.550, −39 | 20.5855 | 4.84 | 0.97 |
| 03 | 67.550, 39 | 20.5855 | 4.84 | 0.97 |
| 04 | 0, 78 | 26 | 4.92 | 0.81 |
| 05 | −67.550, 39 | 20.5855 | 4.83 | 0.97 |
| 06 | −67.550, −39 | 20.5855 | 4.83 | 0.97 |

- All six terrace pivots and six entrance gates matched the original platform centers and radius-58 entry targets with zero measured error. Kept 56 × 40 × 2 platforms, centered 20-stud openings, 14-wide routes, 30 boundary pieces, 18 pedestal markers, six identifiers and original collision. Recolored boundaries and markers, moved label text clear of owls, hid overlapping graybox floor art, planning overlays and central sign graphics. Underlying parts retain transforms and collision. The 40 × 40 market at (0, 1.25, −15) still has a 0.5-stud step above the visible floor. Feet can appear high there.
- The 30 × 30 safe marker is centered at (0, 2.1, 20), SpawnLocation at (0, 2.7, 20). One observed spawn root was (3.96, 6.30, 23.23). No added MeshPart can block, touch or intercept queries. The original spawn pad remains raised. The suspended landmark leaves the middle open. At player height the arch frames the tree and basin. At lateral offsets a pier can hide the trunk. Lantern chains meet the arches in the entrance view. Foreground planting and bright crystals flank the path.
- Studio Play, one local client. Reset the avatar to the hub before each Humanoid MoveTo at speed 16. Six successful arrivals without commanded jumps. Server pathfinding with radius 2, height 5 and jumping disabled returned all 30 directed plot pairs. These paths establish reachability only. No claim of six-player chase times, carrying, reconnect or manual touch traversal.
- The graybox-only ray pass tested each route at lateral offsets −6, −3, 0, 3 and 6, every 0.5 studs from radius 0 through 78. All 30 horizontal rays at Y = 4 were clear. Of 4,710 downward probes, 32 fell below Y = 0.99 at radii 37–39.5 on the outside corners of 02, 03, 05 and 06. These hit the lower baseplate area. No centerline misses. Walk art sits 0.036 above the court. The four short overlays extend 3.65 toward the hub to 24.2355 studs, keeping the plot ends fixed. This covers the visual gap. The original colliders still step down one stud. Recommend a separately approved flush support inside each existing lane and a repeat edge walk. No sustained camera-motion flicker test.

## Studio evidence

These JPEGs came from the Studio viewport. The junction comparison and early art views precede the final paving adjustment. The overhead view includes it. The two phone views are Play captures with simulated controls.

| View | What to check |
|---|---|
| [Courtyard](../references/screenshots/Dreamyard005/Courtyard.jpg) · [Overhead](../references/screenshots/Dreamyard005/Layout.jpg) | Six plots, six corridors and peripheral grove |
| [Plot 04 eye height](../references/screenshots/Dreamyard005/Landmark.jpg) · [Skywell and Elder](../references/screenshots/Dreamyard005/Basin.jpg) | Suspended basin, trunk silhouette, canopy and dangling lights |
| [Plot 01 approach](../references/screenshots/Dreamyard005/Approach.jpg) · [Inlay](../references/screenshots/Dreamyard005/Inlay.jpg) | Entrance label, vegetation, stone, lanterns and center rings |
| [Diagonal before](../references/screenshots/Dreamyard005/Junction.jpg) · [After](../references/screenshots/Dreamyard005/Seam.jpg) | Same camera at (41, 17, −17) looking at (32, 1, −18) |
| [Phone gate](../references/screenshots/Dreamyard005/Phone.jpg) · [Phone landmark](../references/screenshots/Dreamyard005/PhoneHub.jpg) | Route and landmark visible between touch controls |

![Landmark through the gate in landscape Play](../references/screenshots/Dreamyard005/PhoneHub.jpg)

**Studio Output.** During setup a 524,288-character staging value exceeded Studio's 200,000-character limit. Repacked into chunks of at most 180,000. Earlier API probes also caught a tuple conversion mistake, an unsupported map constructor input and a command-quoting error. Corrected before assembly. The first avatar session ended before results could be collected. The completed traversal rerun returned empty Output. Profiling logged Studio's automatic camera reset from Scriptable to Custom. No environment errors appeared in the completed Play checks. The first white stone frame resolved after map loading. Allow texture warm-up before visual review.

## Rendering and mobile cost

The 38 originals contain **29,170 triangles** once each. Thirteen two-material modules result in 51 distinct sections. The scene totals **640 models, 715 MeshParts and 383,502 triangles** before culling. All are anchored, Box collision fidelity, Automatic render fidelity, CanCollide/CanTouch/CanQuery off. 344 cast shadows. No additional physics obstacles or continuous scripts. The original primitive collision cost remains.

| Category | Modules | Placements | MeshParts | Triangles |
|---|---:|---:|---:|---:|
| Architecture | 5 | 162 | 168 | 65,304 |
| Decorations | 7 | 75 | 99 | 18,210 |
| Landmarks | 3 | 3 | 6 | 7,048 |
| Plots | 7 | 12 | 18 | 15,012 |
| Terrain | 8 | 116 | 116 | 36,304 |
| Vegetation | 8 | 272 | 308 | 241,624 |

SceneAnalysisService client samples after 0.8 seconds per camera, excluding shadow passes. Each cell gives triangles / draw calls. Includes other visible scene objects and the avatar where visible. Desktop used Automatic quality at about 1200 × 634. The iPhone 7 landscape preset gave 666 × 374 client pixels and Level12. One sample per view.

| View | Desktop | Simulated phone |
|---|---:|---:|
| Gate 01 | 88,432 / 37 | 81,572 / 37 |
| Plot 04 to hub | 220,950 / 59 | 222,046 / 59 |
| High overview | 392,194 / 61 | 392,194 / 62 |
| Spawn toward plot 01 | 150,566 / 50 | 137,366 / 47 |

After the camera sweep, 240 client RenderStepped intervals at spawn on the host measured 16.62 ms median, 18.34 ms p95 and 19.84 ms maximum. The simulator was restored to default and both quality levels to Automatic. The [roadmap](DEVELOPMENT_ROADMAP.md) target of 30 FPS and p95 ≤ 33.3 ms needs physical low-end hardware, a longer warm run and six clients. No physical GPU memory or battery measurement.

- **Maps.** All exports use [Garden](../blender/environment/Forgotten_Dreamyard/textures/Garden.png) for color and [Roughness](../blender/environment/Forgotten_Dreamyard/textures/Roughness.png) as linear data. Both are 1024². Garden readback at (128,128) matched RGB (210,190,147). The 625 Garden surfaces reuse these maps. The remaining 90 Ember/Wisp sections use warm or cyan Neon in place of the Blender emission graph. Twelve unshadowed point lights warm the route entries. The cyan clusters and lanterns clip toward solid color. Thin chain detail diminishes on the simulated phone.
- **Memory estimate.** Two RGBA8 images take 8 MiB at base resolution or about 10.67 MiB with full mip chains. RGBA8 plus single-channel R8 would take 5 MiB before mips. Actual Roblox compression, residency, local review buffers and instance overhead differ. Reuse both maps across future imports.
- **First optimization test.** Grove contributes 137,800 triangles and Fern 69,552, together 54.1% of the scene. Trial half-detail silhouettes on 25 distant groves for a potential 34,450-triangle reduction. Keep close silhouettes and the landmark. Next test a lighter fern, then distance-based lamp reduction. Compare draw calls and readability at the same cameras. Keep the 126 shared wall copies modular until profiling shows a benefit from combining them.

## Per-export audit

Each link opens the original FBX. Local dimensions are **Roblox X × Y × Z** in studs before master scale or seam correction, rounded to three decimals. All faces are triangles. Material counts are triangles per source section. Copies count reviewed visible placements. The last two columns include repetitions.

| Module | Category | Dimensions | Faces | Material faces | Copies | Parts | Scene triangles |
|---|---|---|---:|---|---:|---:|---:|
| [AbbeyWall](../blender/environment/Forgotten_Dreamyard/exports/architecture/AbbeyWall.fbx) | architecture | 9.71 × 3.34 × 1.66 | 396 | Garden 396 | 126 | 126 | 49896 |
| [BrokenArch](../blender/environment/Forgotten_Dreamyard/exports/architecture/BrokenArch.fbx) | architecture | 15.765 × 13.995 × 3.765 | 632 | Garden 632 | 6 | 6 | 3792 |
| [Pillar](../blender/environment/Forgotten_Dreamyard/exports/architecture/Pillar.fbx) | architecture | 3.765 × 9 × 3.765 | 268 | Garden 268 | 12 | 12 | 3216 |
| [Rubble](../blender/environment/Forgotten_Dreamyard/exports/architecture/Rubble.fbx) | architecture | 4.807 × 1.117 × 3.2 | 264 | Garden 264 | 12 | 12 | 3168 |
| [SanctuaryGate](../blender/environment/Forgotten_Dreamyard/exports/architecture/SanctuaryGate.fbx) | architecture | 28.765 × 20.274 × 3.765 | 872 | Wisp 60 + Garden 812 | 6 | 12 | 5232 |
| [Birdbath](../blender/environment/Forgotten_Dreamyard/exports/decorations/Birdbath.fbx) | decorations | 3.197 × 2.46 × 3.36 | 100 | Garden 100 | 12 | 12 | 1200 |
| [Chain](../blender/environment/Forgotten_Dreamyard/exports/decorations/Chain.fbx) | decorations | 0.563 × 4.522 × 0.562 | 672 | Garden 672 | 12 | 12 | 8064 |
| [Lamplighter](../blender/environment/Forgotten_Dreamyard/exports/decorations/Lamplighter.fbx) | decorations | 3.493 × 8.143 × 1.722 | 240 | Ember 20 + Garden 220 | 12 | 24 | 2880 |
| [Pendant](../blender/environment/Forgotten_Dreamyard/exports/decorations/Pendant.fbx) | decorations | 1.673 × 2.25 × 1.722 | 132 | Ember 20 + Garden 112 | 12 | 24 | 1584 |
| [Shard](../blender/environment/Forgotten_Dreamyard/exports/decorations/Shard.fbx) | decorations | 2.24 × 3.047 × 0.784 | 78 | Wisp 78 | 15 | 15 | 1170 |
| [Sign](../blender/environment/Forgotten_Dreamyard/exports/decorations/Sign.fbx) | decorations | 4 × 4 × 0.684 | 116 | Garden 116 | 6 | 6 | 696 |
| [Watcher](../blender/environment/Forgotten_Dreamyard/exports/decorations/Watcher.fbx) | decorations | 3.249 × 5.311 × 2.725 | 436 | Garden 436 | 6 | 6 | 2616 |
| [Elder](../blender/environment/Forgotten_Dreamyard/exports/landmarks/Elder.fbx) | landmarks | 19.018 × 21.109 × 18.199 | 3188 | Ember 324 + Garden 2864 | 1 | 2 | 3188 |
| [Inlay](../blender/environment/Forgotten_Dreamyard/exports/landmarks/Inlay.fbx) | landmarks | 26.19 × 0.04 × 26.19 | 1728 | Wisp 576 + Garden 1152 | 1 | 2 | 1728 |
| [Skywell](../blender/environment/Forgotten_Dreamyard/exports/landmarks/Skywell.fbx) | landmarks | 17.99 × 1.701 × 17.99 | 2132 | Wisp 500 + Garden 1632 | 1 | 2 | 2132 |
| [Seal01](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal01.fbx) | plots | 3.22 × 7.37 × 2.028 | 256 | Ember 20 + Garden 236 | 1 | 2 | 256 |
| [Seal02](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal02.fbx) | plots | 3.22 × 7.37 × 2.042 | 292 | Ember 20 + Garden 272 | 1 | 2 | 292 |
| [Seal03](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal03.fbx) | plots | 3.22 × 7.37 × 2.038 | 328 | Ember 20 + Garden 308 | 1 | 2 | 328 |
| [Seal04](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal04.fbx) | plots | 3.22 × 7.37 × 2.036 | 364 | Ember 20 + Garden 344 | 1 | 2 | 364 |
| [Seal05](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal05.fbx) | plots | 3.22 × 7.37 × 2.036 | 400 | Ember 20 + Garden 380 | 1 | 2 | 400 |
| [Seal06](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal06.fbx) | plots | 3.22 × 7.37 × 2.044 | 436 | Ember 20 + Garden 416 | 1 | 2 | 436 |
| [Terrace](../blender/environment/Forgotten_Dreamyard/exports/plots/Terrace.fbx) | plots | 56 × 0.46 × 40 | 2156 | Garden 2156 | 6 | 6 | 12936 |
| [Bank](../blender/environment/Forgotten_Dreamyard/exports/terrain/Bank.fbx) | terrain | 6.939 × 2.52 × 3.773 | 180 | Garden 180 | 12 | 12 | 2160 |
| [Court](../blender/environment/Forgotten_Dreamyard/exports/terrain/Court.fbx) | terrain | 70 × 0.46 × 70 | 4444 | Garden 4444 | 1 | 1 | 4444 |
| [Curb](../blender/environment/Forgotten_Dreamyard/exports/terrain/Curb.fbx) | terrain | 5.97 × 0.657 × 1 | 132 | Garden 132 | 12 | 12 | 1584 |
| [Moss](../blender/environment/Forgotten_Dreamyard/exports/terrain/Moss.fbx) | terrain | 7 × 0.46 × 7 | 220 | Garden 220 | 72 | 72 | 15840 |
| [Scree](../blender/environment/Forgotten_Dreamyard/exports/terrain/Scree.fbx) | terrain | 1.897 × 1.33 × 2.66 | 176 | Garden 176 | 12 | 12 | 2112 |
| [Underlay](../blender/environment/Forgotten_Dreamyard/exports/terrain/Underlay.fbx) | terrain | 320 × 2.5 × 320 | 44 | Garden 44 | 1 | 1 | 44 |
| [Walk26](../blender/environment/Forgotten_Dreamyard/exports/terrain/Walk26.fbx) | terrain | 14 × 0.495 × 26 | 1892 | Garden 1892 | 2 | 2 | 3784 |
| [WalkShort](../blender/environment/Forgotten_Dreamyard/exports/terrain/WalkShort.fbx) | terrain | 14 × 0.495 × 20.59 | 1584 | Garden 1584 | 4 | 4 | 6336 |
| [Caps](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Caps.fbx) | vegetation | 2.283 × 1.631 × 1.089 | 240 | Garden 240 | 12 | 12 | 2880 |
| [DreamBloom](../blender/environment/Forgotten_Dreamyard/exports/vegetation/DreamBloom.fbx) | vegetation | 3.672 × 2.073 × 3.516 | 336 | Wisp 216 + Garden 120 | 36 | 72 | 12096 |
| [Fern](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Fern.fbx) | vegetation | 3.117 × 1.781 × 3.615 | 828 | Garden 828 | 84 | 84 | 69552 |
| [Grove](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Grove.fbx) | vegetation | 19.741 × 21.109 × 19.926 | 2756 | Garden 2756 | 50 | 50 | 137800 |
| [Hedge](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Hedge.fbx) | vegetation | 5.221 × 2.235 × 3.225 | 396 | Garden 396 | 24 | 24 | 9504 |
| [Root](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Root.fbx) | vegetation | 6.171 × 1.83 × 1.345 | 52 | Garden 52 | 12 | 12 | 624 |
| [Sedge](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Sedge.fbx) | vegetation | 2.273 × 1.03 × 2.065 | 260 | Garden 260 | 12 | 12 | 3120 |
| [Snag](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Snag.fbx) | vegetation | 4.542 × 5.835 × 1.753 | 144 | Garden 144 | 42 | 42 | 6048 |

**Gate.** Isolated integration stops here. Production integration, collision changes, permanent assets and publishing need separate direction.
