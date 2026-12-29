# Forgotten Dreamyard · Assignment 005.2 performance and asset compatibility audit

**28 December 2026 · Isolated Studio review · Collision passed · Integration readiness remains conditional**

The repaired courtyard passed every navigation check. Both approved assets rendered with their original atlases in static Studio previews. Tucklet fits all 18 pedestals with its base aligned to the surface. The existing display offset needs adjustment for that pivot. Native texture binding, Tucklet animation and performance on a physical phone remain open.

[005 integration](FORGOTTEN_DREAMYARD_ROBLOX_INTEGRATION_REPORT.md) · [005.1 collision baseline](FORGOTTEN_DREAMYARD_005_1_COLLISION_REPORT.md) · [Protected place](../Forgotten-Dreamyard-005.1-Collision.rbxl) · [Performance targets](DEVELOPMENT_ROADMAP.md)

## Decision and severity

Severity reflects the consequence for a future integration. No design or performance changes were made.

| Severity | Finding | Recommended acceptance check |
|---|---|---|
| High | A Play session displayed only graybox geometry despite 715 MeshParts with content references. The local review helper restored the art for a subsequent visible run. | Confirm all 51 sections and both maps render on a clean reopen and independent client before relying on the place for distribution. |
| High | Tucklet's previous native Studio import failed to resolve its texture and omitted Carry. The idle depends on bone scale and 240 vertices have Root weight. | Verify native atlas binding, rig hierarchy, deformation, carry reference and a full idle loop before enabling an animated display. |
| High for mobile sign-off | Physical device, sustained load and multiplayer replication remain unmeasured. | Select a baseline phone and measure the agreed six-player workload. |
| Medium | Grove and Fern contribute 54.1% of placed art triangles. Some camera angles incur substantial shadow work. | Compare distance detail and selective shadows at identical cameras on the baseline phone. |
| Medium | The collection display assumes a specific pivot. Native unit conversion also remains asset dependent. | Measure raw bounds and bottom offset independently for each import. Require flush, inward-facing placements. |
| Medium | The Egg passes static checks. Native Import 3D scale, pivot and automatic map resolution remain unverified. | Import the approved bundle unchanged in a future isolated native test. Check the sleeping-eye badge from front and quarter views. |
| Low | Six plot identifiers and 18 pedestal markers have collision enabled. | Confirm the intended interaction and boundary roles before considering any change. All measured routes were clear. |

## Test boundary and method

The local input was a byte-identical copy of 005.1 at `%TEMP%/Dreamyard-0052-Audit/Audit-Inspection-0052.rbxl`. Studio 0.751.0.7511605 reported PlaceId and GameId 0. Only this copy was used for Studio work. The existing `ServerStorage.DreamyardReview` source was checked before running the Edit helper in memory. It returned 715. Inventory precedes the two temporary asset previews. One local Play client used the existing collision world and a standard avatar. No production gameplay or live data was connected.

A minimized viewport produced a blank 3D view and a constant 960 triangles. A separate graybox-only capture also understated the cost. Those runs and repeated stale camera samples were excluded. After restoring the visible window and reapplying the review helper in Edit, Studio captures showed the full garden in Edit and Play. The phone preset showed the paved hub, illuminated arches and plot signage. Only the visible scene with changing per-view counts is reported below. The cause of inconsistent content availability across sessions remains unresolved.

## Environment inventory

Counts use descendants, excluding the named root. BaseParts include Terrain in the first figure. The second figure excludes it. Studio services and editor UI make the DataModel count session-specific.

| Edit scope | Instances | BaseParts incl. / excl. Terrain | MeshParts | UnionOperations | SurfaceAppearances | Texture / Decal by exact class |
|---|---:|---:|---:|---:|---:|---:|
| DataModel, including Studio internals | 4,087 | 812 / 811 | 724 | 0 | 625 | 1 / 7 |
| Workspace | 2,152 | 800 / 799 | 715 | 0 | 625 | 1 / 1 |
| ForgottenDreamyard | 2,030 | 715 / 715 | 715 | 0 | 625 | 0 / 0 |
| Graybox courtyard | 114 | 82 / 82 | 0 | 0 | 0 | 0 / 0 |

- The nine extra MeshParts belong to Studio's CoreGui view selector. Workspace has 83 ordinary Parts, one SpawnLocation and Terrain alongside the art. The standalone Texture belongs to Baseplate and the Decal to SpawnLocation.
- The art contains 38 folders, 640 placed Models, 715 MeshParts, 625 SurfaceAppearances and 12 enabled PointLights with shadows disabled. There are 90 Neon sections and 344 shadow-casting meshes. All 715 use Automatic render fidelity and Box collision fidelity. All are anchored with collision, touch and query disabled. No decorative art collider or complex union hull was found.
- Comparing content references by equality found 51 distinct mesh contents and two shared 1024² maps, Garden color and roughness. All 625 appearances had both maps. No additional direct MeshPart texture was assigned. The [005 source inventory](FORGOTTEN_DREAMYARD_ROBLOX_INTEGRATION_REPORT.md) records 29,170 triangles across 38 originals. Summing the placed section attributes gave **383,502 triangles** before visibility and render passes.
- Workspace has 74 collidable non-Terrain parts, 80 touch-enabled and 84 query-enabled. The 74 comprise the baseplate and spawn, courtyard and market, six paths, four junction supports, six platform bases, 30 boundaries, six signs and 18 markers. No movable environment parts were found. Retain the simple floor supports. Audit touch listeners before turning off any remaining touch flags.

### Geometry and rendering

| Repeated module | Placements | Triangles each | Placed triangles | Share |
|---|---:|---:|---:|---:|
| Grove | 50 | 2,756 | 137,800 | 35.9% |
| Fern | 84 | 828 | 69,552 | 18.1% |
| AbbeyWall | 126 | 396 | 49,896 | 13.0% |
| Moss | 72 | 220 | 15,840 | 4.1% |
| All other modules | 308 | varies | 110,414 | 28.8% |

The largest opportunity is repeated distant foliage. Keep nearby silhouettes, the Elder tree, fountain and navigation cues intact. As a controlled experiment, halving detail on 25 distant Groves would remove 34,450 placed triangles, about 9.0% of the total. Actual savings depend on visibility. Preserve shared geometry and maps. Combining the perimeter into one mesh could reduce culling opportunities.

### Studio Play measurements

Windows host with Core i5-12450HX and RTX 3050 6 GB Laptop GPU. Desktop used Automatic quality at approximately 1200 × 594. Studio's iPhone 7 landscape preset reported a 666 × 374 camera viewport and Level12. Both runs used this laptop. The simulator and both quality settings returned to default and Automatic.

Each view settled for 0.6 seconds. One SceneAnalysisService composition sample per view excludes the Shadows pass. Timings are the median, p95 and maximum of the next 60 client PreRender intervals in milliseconds, using sorted ranks 30, 57 and 60. These short samples include the avatar and other visible objects. They cannot establish sustained frame rate, GPU time or phone performance.

| Camera position → target in studs | Desktop triangles / draws | Desktop ms | Phone preset triangles / draws | Preset ms |
|---|---:|---:|---:|---:|
| Gate (0,6,−29) → (0,8,−58) | 94,192 / 38 | 16.65 / 18.63 / 22.25 | 81,572 / 37 | 16.49 / 18.76 / 20.52 |
| Plot (0,6,76) → (0,27,0) | 226,570 / 59 | 16.65 / 22.66 / 26.48 | 224,866 / 59 | 16.81 / 21.06 / 29.25 |
| Overview (80,131,139) → (0,4,0) | 392,194 / 61 | 16.69 / 18.61 / 24.08 | 392,194 / 62 | 16.52 / 21.27 / 21.89 |
| Spawn (0,7,20) → (0,8,−63) | 148,682 / 47 | 16.63 / 18.89 / 26.14 | 137,366 / 47 | 16.42 / 20.20 / 22.37 |

The desktop plot view rose to 532,438 triangles and 157 draws including shadows. The overview rose to 618,714 and 127. Profile distant foliage shadows and overlapping light ranges before reducing landmark detail. The lower-resolution preset still submitted the same overview geometry. A smaller viewport alone offers little relief for that view.

### Memory, streaming and replication

- The desktop Studio client reported GraphicsMeshParts 12.79 MB, GraphicsTexture 56.79 MB, BaseParts 8.09 MB and Navigation 1.52 MB after the sweep. These Stats tags cover the session. Total usage reported 244.62 MB while some individual internal tags exceeded that reading. Treat them as diagnostic counters with different accounting scopes. No reliable incremental environment footprint or device memory ceiling was measured.
- Two shared 1024² RGBA8 maps would occupy 8 MiB before mipmaps or about 10.67 MiB with full mip chains. An R8 roughness channel would reduce the combined base estimate to 5 MiB. Both 512² creature and egg atlases together would add 2 MiB at RGBA8 base resolution. Compression, residency and transient decoding buffers vary.
- The review helper contains 45 StringValues totaling 6,911,572 encoded bytes in ServerStorage. These strings stay server-side. Keep the helper out of a future production runtime and use persistent, authorized shared content. A local restoration pass proves neither durable asset ownership nor cold-client loading.
- Streaming was enabled with minimum and target radii 64 and 1,024 studs. The Play client had all 2,030 art descendants. The compact map can still incur instance creation, initial replication and texture decoding together. Anchoring limits continuous physics work. Measure cold join bytes, time until the paths and textures are visible, memory growth and stream-in during a full circuit before changing radii. Preserve walkable collision throughout.
- With 18 static Tucklets, the upper bound on additional source geometry is 46,296 triangles before culling. One Egg adds 1,440. These are projections. Reuse one mesh and atlas per asset and measure active rig cost separately.

## Tucklet v003 and Nightmare Egg v001

Temporary copies of both approved source scenes and binary FBX 7.4 exports were examined in Blender 5.3.1 with automatic script execution off. Both exports were imported into clean scenes. Each has one closed mesh, one UV set within 0–1, one material, zero non-manifold edges and no degenerate triangles. Both contain their complete original 512² RGB PNG bytes. Blender resolved a connected image node for each.

For an independent local render check, temporary anchored, noncolliding Studio MeshParts were built from the reimported triangles, UVs and normals with original PNG pixels explicitly bound. The preview used one authored unit per stud and explicit orientation conversion. Both returned successful content creation. The Studio front view showed Tucklet's crossed buttons, quilt and corners and the Egg's stitched band and sleeping-eye badge. These static previews bypassed the native FBX importer. They verify geometry, atlas mapping and intended pose only. No permanent assets, animation clips or gameplay connections were created.

| Check | [Tucklet v003](TUCKLET_V003_ROBLOX_INTEGRATION_REPORT.md) | [Approved Egg v001](NIGHTMARE_EGG_V001_ROBLOX_INTEGRATION_REPORT.md) |
|---|---|---|
| Vertices / FBX triangles | 1,296 / 2,572 | 722 / 1,440 |
| Blender extent X, Y, Z | 4.980, 3.40679, 3.010 | 2.400, 2.400, 3.000 |
| Studio preview width × height × depth | 4.980 × 3.010 × 3.40679 | 2.400 × 3.000 × 2.400, within ±0.02 |
| Orientation | Source front −Y, Z up. Mapped (−X, Z, Y) for local −Z front. | Approved front camera on +Y, Z up. Mapped (X, Z, −Y) for local −Z front. |
| Grounding | Source bottom and origin at zero. Preview centered vertically 1.505 above support. | Source bottom and origin at zero. Centered preview placed 1.5 above reference plane. |
| Atlas | Original export lacks adjacent .fbm. Existing [test bundle](../tests/tucklet-v003-import/) matches FBX and atlas hashes. | Approved top-level [sidecar](../blender/exports/Nightmare_Egg_v001.fbm/Nightmare_Egg_v001_Cotton.png) matches the source and embedded PNG. No FirstPass assets used. |
| Readiness | Static geometry fits. Native rig and animation unresolved. | Static mesh with no rig or action, appropriate for the approved display. Native import pending. |

### Tucklet rig and display contract

The [previous native test](TUCKLET_V003_ROBLOX_INTEGRATION_REPORT.md) recorded raw bounds of 498 × 301 × 340.679 studs and used 0.01 to reach target size. It also reported failed TextureID resolution. The embedded PNG and successful manual preview do not resolve that importer failure. Measure each new import before applying a uniform correction.

- Root parents Puff, Corner_L, Corner_R and Carry. The source marks Carry non-deforming. Blender recovered five bones from FBX, with Carry unweighted but marked deforming on reimport. The previous native test found four bones and no Carry. Check a supported carry attachment separately before carry use.
- Both source and FBX had at most two influences per vertex and weight sums within 0.00000003 of one. Root affects 240 vertices, Puff 896 and each corner 180. Root influence conflicts with [Roblox modeling guidance](https://create.roblox.com/docs/art/modeling/specifications). Validate this custom rig before considering any separately approved export correction.
- The source idle spans frames 1–97 at 24 fps. The FBX take reimported at 2–98, the same four-second span. Source Puff scale reached (1.017, 1.042, 1.019) at frame 49. Height increased from 3.010 to 3.11962 and returned to rest. The FBX also deformed, reaching 3.11843 at sampled frame 49. [Bone.Transform](https://create.roblox.com/docs/reference/engine/classes/Bone#Transform) uses a CFrame without a scale component. Direct scale playback cannot be assumed. No Roblox Animation or working playback was verified.
- [CreatureModel.Create](../src/server/CreatureModel.lua) builds a three-Part placeholder with a body PrimaryPart and CreatureId and SpeciesId attributes for NM001. [CollectionService](../src/server/CollectionService.lua) places it at the marker frame plus half marker height and 1.45 studs. A centered 3.01-high replacement would sink 0.055 studs. A bottom pivot using the same offset would float 1.45 studs. Preserve IDs, server ownership, slot rules and marker orientation. Derive the vertical offset from the actual pivot-to-bottom distance.
- All 18 markers measure 9 × 1 × 9, top Y = 2, facing inward. The static preview left 2.01 studs per side and about 2.80 front and back. Moving the preview to each marker at the corrected height found zero colliders in its bounding box with a 0.01-stud vertical inset at each end. Plot 01 slot 01 read (15, 3.505, −82), base Y = 2, facing +Z. Studio showed a grounded, forward-facing display. Live placement, removal, persistence and animated clearance remain untested.

The Egg is suitable for a static display trial. Keep the approved top-level bundle together. Verify bottom pivot, local +Y up and −Z front in native Studio independently of Tucklet's scale factor. The existing HatchStarter action has no physical Egg mount. No hatch logic, visual variant or model redesign was introduced.

## Collision regression

The [005.1 measurements](../references/screenshots/Dreamyard005_1/Measurements.json) were the comparison baseline. The courtyard remains 70 × 2 × 70 at the origin. All platforms remain 56 × 2 × 40 at Y = 0, radius 78. Paths remain 14 wide. All six terrace and gate pivot checks returned zero alignment error.

| Plot | Center X, Z | Support X, Z at Y = 0.5 | Hub walk seconds / final distance | Edge out / back | Directed paths |
|---|---|---|---|---|---|
| 01 | 0, −78 | — | 4.83 / 1.03 | — | 5/5 |
| 02 | 67.550, −39 | 33.0822, −19.1 | 4.85 / 0.85 | pass / pass | 5/5 |
| 03 | 67.550, 39 | 33.0822, 19.1 | 4.83 / 0.97 | pass / pass | 5/5 |
| 04 | 0, 78 | — | 4.88 / 0.86 | — | 5/5 |
| 05 | −67.550, 39 | −33.0822, 19.1 | 4.84 / 0.98 | pass / pass | 5/5 |
| 06 | −67.550, −39 | −33.0822, −19.1 | 4.85 / 0.83 | pass / pass | 5/5 |

All four invisible supports remain anchored at 14 × 1 × 3.8, top Y = 1, collision and query enabled, touch and shadows disabled. Edit and Play server probes excluded the avatar and respected collision.

- **Floor** — 0 of 4,710 route samples below 0.99. All 18,468 dense samples across radii 34–44 and offsets through ±6.99 read Y = 1. Each former drop at (±35.909, ±13.804) hit its corresponding support.
- **Clearance** — 0 of 30 horizontal rays blocked at Y = 4, 0 of 24 bidirectional 3.9 × 5 × 1 sweeps obstructed and 0 of four 13.98 × 5 × 10 junction boxes occupied above Y = 1.05.
- **Movement** — 6/6 hub walks at speed 16 and 30/30 directed server paths with radius 2, height 5 and jumping disabled. All 8 edge traversals succeeded between radii 31 and 45, six studs off center on the previously low side. Across 239 Heartbeat samples between radii 34 and 42, root Y stayed 4.0963 to four decimals with no airborne or jumping frames.
- **Output** — The final Play checks logged Studio Assistant camera resets only. No gameplay or collision errors appeared. These tests cover the default avatar and sampled lanes. The existing market step and raised spawn remain separate from the four junctions.

## Recommended next checks, subject to approval

1. Resolve durable environment and native asset binding in a separate isolated import test. Verify a clean reopen, correct atlas orientation and actual pivot measurements. Keep the 005.1 supports unchanged.
2. Resolve Tucklet rig and idle compatibility, then retest the display contract and all occupied slots with server-authoritative placement. Keep the approved Egg static and unchanged.
3. Profile a physical baseline phone through cold join, warm traversal, a busy hub and a six-player full-pedestal run. Record device, quality, duration, thermal behavior, p95, spikes, memory and traffic. The proposed target is at least 30 FPS and p95 ≤ 33.3 ms under agreed load. **Live-client and physical-device performance are unverified.** Compare foliage and shadow changes individually only if the measurements warrant them.

## Preservation evidence

SHA-256 comparison covered all 240 pre-existing project files in the baseline, excluding Git internals and transient lock files. All 240 matched, including nine places, Blender files and exports, atlases, gameplay, Rojo configuration and existing documentation. The audit copy also retained the 005.1 disk hash. Selected digests follow.

| Protected file | SHA-256 |
|---|---|
| `Forgotten-Dreamyard-005-Isolated.rbxl` | `0e9a79686bbf26c69c10019f5327a8f513eee0e04cd1118b09818e40999dfd4d` |
| `Forgotten-Dreamyard-005.1-Collision.rbxl` | `7b9782af4edc4a8420faa95ef001741a158847aa8ccd9055ecdcc71bcd11159e` |
| `STEAL-A-NIGHTMARE-Prototype-003.1A.rbxl` | `cdd448ac4b860e83957df1eb4e281bcb7eb55e5b83229d00d1da8c5e4e3157fc` |
| `blender/models/NM001_Tucklet_v003.blend` | `e1403db8aa9d81be546354ad9811719024dab59879335fc1c57e6a2847e6320f` |
| `blender/exports/NM001_Tucklet_v003.fbx` | `4f9b5195281e3becd6da49b367d87e4ee41b2d050be9d11c3bb8b652cae057c9` |
| `assets/monsters/NM001_Tucklet_v003/NM001_Tucklet_v003.png` | `00532c37d387929eb47255db7b34f48bef5718c2bdd983e51b5096f99b4498e0` |
| `blender/models/Nightmare_Egg_v001.blend` | `fd3a05785cb4e5d549b06cc99cc3efa4ecc77a5a6f24018efe0328733750040e` |
| `blender/exports/Nightmare_Egg_v001.fbx` | `4d7f53e863f7c3d8686893e8150b0c7270a17a4be9edc7080e04b862e80201c7` |
| `assets/eggs/Nightmare_Egg_v001/Nightmare_Egg_v001_Cotton.png` | `b7df288f6ab3dc2c88cea673d36046a3aef7cdbd4075a63af38d73e7311ba847` |

Only this report was authored in the repository for 005.2. A separate Assignment 006 report appeared after baseline capture and was left untouched. No place save, publication, upload, gameplay edit, commit or push. Work stops at this audit pending approval.
