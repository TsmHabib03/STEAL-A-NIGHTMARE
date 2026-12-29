# Forgotten Dreamyard | Assignment 004 — Blender review build
[Use this reviewed master](../blender/environment/Forgotten_Dreamyard/Forgotten_Dreamyard_Review.blend) · [Before and after checks](../blender/environment/Forgotten_Dreamyard/Audit.json) · [Module data](../blender/environment/Forgotten_Dreamyard/Inventory.json)
Original Blender 5.3.1 scene, procedural artwork and geometry. The first unqualified master is an archived pass. Build.py generates that pass, not the later interactive corrections. Treat the reviewed file as authoritative. No Roblox integration or performance approval.

## Art and organization
A suspended stone basin cradles a twisted tree above its near-flush reflection. The center remains traversable. Six amber-lit entries use one to six carved marks, with owl guardians, crumbling walls and blue-green growth. This is an art proposal, not a new gameplay feature. No pedestal or creature models included.

01 Terrain: court; 02 Architecture: gates, ruins and garden furniture; 03 Player Plots: platforms and seals; 04 Pathways: stone walks; 05 Vegetation: local planting; 06 Lighting: cameras, lamps, cool key and warm fill; 07 Magical Details: tree, basin, inlay and shards; 08 Background: grove, perimeter and visual underlay; 09 Reference: non-rendering envelopes. Preserve the live baseplate and all gameplay anchors. Do not import the underlay as terrain.

## Layout and clearance
Reference: [prototype measurements](PROTOTYPE_001_SPECIFICATION.md), not a live Studio survey. One Blender unit targets one stud. Blender XYZ maps to Roblox X, height, negative Blender Y respectively (Roblox XYZ = Blender X,Z,-Y). Floor is local zero. Origin at hub, plot 01 along Blender +Y. Original baseplate 2048 square at Y=-8; hub 70 square, market 40 square, safe area 30 square. Exact current spawn transform, market offset, floor elevation, identifiers, slot positions and marker clearances need Studio confirmation. Reference envelopes are centered for planning, not authoritative transforms.

|Plot|Roblox X,Z|Walk length|Center error vs radial formula|Sightlines to basin / trunk / canopy / tip|
|---|---|---:|---:|---|
|1|[0.0, -78.0]|26|0.0|Skywell / Elder / Elder / Elder|
|2|[67.55, -39.0]|20.59|0.0|Skywell / Elder / Elder / Elder|
|3|[67.55, 39.0]|20.59|0.0|Skywell / Elder / Elder / Elder|
|4|[0.0, 78.0]|26|0.0|Skywell / Elder / Elder / Elder|
|5|[-67.55, 39.0]|20.59|0.0|Skywell / Elder / Elder / -|
|6|[-67.55, -39.0]|20.59|0.0|Skywell / Elder / Elder / Elder|

Terrace footprint 56 × 40, radius 78 at 60° intervals; overlay only, not a replacement for the original 2-stud structural thickness. Gate piers flank the 20-wide entry. Walk art overlaps floor ends in plan, so keep original collision and resolve coplanar seams before deployment. No raised obstacles found in six center-to-plot corridors: projected object bounds then triangle bounds over ±7 lateral and 0.055–9 high. Safe square clear to height 12 above 0.055. Inlay top 0.001, basin bottom 21. Pendant pairs moved outward and higher; crowns scaled 1.16 vertically. Check chain attachment and visual seams at final scale.

All 18 eye rays (height 5) and 18 camera rays (height 10, setback 12) reached the three plot targets at offsets -5, 0, +5 per territory. Reverse rays from height 5 to hub heights 22, 32, 45, 51 show the basin and tree from each plot. At 51 plot 05 sees sky through foliage; no gate occlusion there. Static samples, not camera sweeps or pathfinding. No players, UI or runtime props in renders.

## Production views

- [Overview](../blender/environment/Forgotten_Dreamyard/previews/Overview.png)
- [Twilight](../blender/environment/Forgotten_Dreamyard/previews/Twilight.png)
- [Skywell](../blender/environment/Forgotten_Dreamyard/previews/Skywell.png)
- [Gate](../blender/environment/Forgotten_Dreamyard/previews/Gate.png)
- [Territory](../blender/environment/Forgotten_Dreamyard/previews/Territory.png)
- [Details](../blender/environment/Forgotten_Dreamyard/previews/Details.png)
- [DetailSheet](../blender/environment/Forgotten_Dreamyard/previews/DetailSheet.png)
- [Player](../blender/environment/Forgotten_Dreamyard/previews/Player.png)
- [ThirdPerson](../blender/environment/Forgotten_Dreamyard/previews/ThirdPerson.png)
- [Route](../blender/environment/Forgotten_Dreamyard/previews/Route.png)

Route preview grayscale mean (0–255), lower center / left / right sample: 162.6 / 67.2 / 75.5. The pale center strip contrasts with darker planting; hot lamps and the dark upper canopy need full-color and dim-phone review. Reduced luminance previews checked, not full-resolution artistic sign-off. Use restrained local lights, static warm lamp surfaces and teal accents. Do not port every Blender light.

## Budget and delivery
640 rendered mesh placements use 38 shared mesh data blocks. Inlay 6336 → 1728 triangles. Removed 15 coincident shard placements and hid ten distant grove copies. Scene render geometry 416840 → 383502 triangles before camera culling. Grove alone 137800 triangles: prioritize far-tree LOD, then fern density and floor simplification. Linked geometry saves source duplication, not a guaranteed Roblox draw-call saving. Shared 1024² maps: [Garden](../blender/environment/Forgotten_Dreamyard/textures/Garden.png) and [Roughness](../blender/environment/Forgotten_Dreamyard/textures/Roughness.png). Garden atlas includes limestone, slate, moss, wood, iron, earth and foliage. Ember and Wisp add Blender emission. UVs reuse swatches by face; not unique bake UVs. Rebind base color and linear roughness as needed and author glow separately.

## Module inventory
Local construction pivots, generally base center or tile surface, not bounds centers. Irregular roots, rocks and soil can extend below zero. Local dimensions before master scale (gate Z ×1.16, Elder ×1.76). Triangulated mesh-only FBX, -Z forward, Y up. Sources saved separately; frame selected mesh for editing. Preview cameras rendered in separate catalog staging. Individual Blender imports verified below; Studio imports remain untested. All source meshes reported zero zero-area triangles. No guarantee of watertight unions between overlapping components.

|Module|Group|Triangles|Local XYZ|Visible copies|Materials|Files|
|---|---|---:|---|---:|---:|---|
|AbbeyWall|architecture|396|[9.71, 1.66, 3.34]|126|1|[source](../blender/environment/Forgotten_Dreamyard/assets/architecture/AbbeyWall.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/architecture/AbbeyWall.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/AbbeyWall_asset.png)|
|Bank|terrain|180|[6.939, 3.773, 2.52]|12|1|[source](../blender/environment/Forgotten_Dreamyard/assets/terrain/Bank.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/terrain/Bank.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Bank_asset.png)|
|Birdbath|decorations|100|[3.197, 3.36, 2.46]|12|1|[source](../blender/environment/Forgotten_Dreamyard/assets/decorations/Birdbath.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/decorations/Birdbath.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Birdbath_asset.png)|
|BrokenArch|architecture|632|[15.765, 3.765, 13.995]|6|1|[source](../blender/environment/Forgotten_Dreamyard/assets/architecture/BrokenArch.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/architecture/BrokenArch.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/BrokenArch_asset.png)|
|Caps|vegetation|240|[2.283, 1.089, 1.631]|12|1|[source](../blender/environment/Forgotten_Dreamyard/assets/vegetation/Caps.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Caps.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Caps_asset.png)|
|Chain|decorations|672|[0.563, 0.562, 4.522]|12|1|[source](../blender/environment/Forgotten_Dreamyard/assets/decorations/Chain.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/decorations/Chain.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Chain_asset.png)|
|Court|terrain|4444|[70.0, 70.0, 0.46]|1|1|[source](../blender/environment/Forgotten_Dreamyard/assets/terrain/Court.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/terrain/Court.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Court_asset.png)|
|Curb|terrain|132|[5.97, 1.0, 0.657]|12|1|[source](../blender/environment/Forgotten_Dreamyard/assets/terrain/Curb.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/terrain/Curb.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Curb_asset.png)|
|DreamBloom|vegetation|336|[3.672, 3.516, 2.073]|36|2|[source](../blender/environment/Forgotten_Dreamyard/assets/vegetation/DreamBloom.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/vegetation/DreamBloom.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/DreamBloom_asset.png)|
|Elder|landmarks|3188|[19.018, 18.199, 21.109]|1|2|[source](../blender/environment/Forgotten_Dreamyard/assets/landmarks/Elder.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/landmarks/Elder.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Elder_asset.png)|
|Fern|vegetation|828|[3.117, 3.615, 1.781]|84|1|[source](../blender/environment/Forgotten_Dreamyard/assets/vegetation/Fern.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Fern.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Fern_asset.png)|
|Grove|vegetation|2756|[19.741, 19.926, 21.109]|50|1|[source](../blender/environment/Forgotten_Dreamyard/assets/vegetation/Grove.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Grove.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Grove_asset.png)|
|Hedge|vegetation|396|[5.221, 3.225, 2.235]|24|1|[source](../blender/environment/Forgotten_Dreamyard/assets/vegetation/Hedge.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Hedge.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Hedge_asset.png)|
|Inlay|landmarks|1728|[26.19, 26.19, 0.04]|1|2|[source](../blender/environment/Forgotten_Dreamyard/assets/landmarks/Inlay.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/landmarks/Inlay.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Inlay_asset.png)|
|Lamplighter|decorations|240|[3.493, 1.722, 8.143]|12|2|[source](../blender/environment/Forgotten_Dreamyard/assets/decorations/Lamplighter.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/decorations/Lamplighter.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Lamplighter_asset.png)|
|Moss|terrain|220|[7.0, 7.0, 0.46]|72|1|[source](../blender/environment/Forgotten_Dreamyard/assets/terrain/Moss.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/terrain/Moss.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Moss_asset.png)|
|Pendant|decorations|132|[1.673, 1.722, 2.25]|12|2|[source](../blender/environment/Forgotten_Dreamyard/assets/decorations/Pendant.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/decorations/Pendant.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Pendant_asset.png)|
|Pillar|architecture|268|[3.765, 3.765, 9.0]|12|1|[source](../blender/environment/Forgotten_Dreamyard/assets/architecture/Pillar.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/architecture/Pillar.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Pillar_asset.png)|
|Root|vegetation|52|[6.171, 1.345, 1.83]|12|1|[source](../blender/environment/Forgotten_Dreamyard/assets/vegetation/Root.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Root.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Root_asset.png)|
|Rubble|architecture|264|[4.807, 3.2, 1.117]|12|1|[source](../blender/environment/Forgotten_Dreamyard/assets/architecture/Rubble.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/architecture/Rubble.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Rubble_asset.png)|
|SanctuaryGate|architecture|872|[28.765, 3.765, 20.274]|6|2|[source](../blender/environment/Forgotten_Dreamyard/assets/architecture/SanctuaryGate.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/architecture/SanctuaryGate.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/SanctuaryGate_asset.png)|
|Scree|terrain|176|[1.897, 2.66, 1.33]|12|1|[source](../blender/environment/Forgotten_Dreamyard/assets/terrain/Scree.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/terrain/Scree.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Scree_asset.png)|
|Seal01|plots|256|[3.22, 2.028, 7.37]|1|2|[source](../blender/environment/Forgotten_Dreamyard/assets/plots/Seal01.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal01.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Seal01_asset.png)|
|Seal02|plots|292|[3.22, 2.042, 7.37]|1|2|[source](../blender/environment/Forgotten_Dreamyard/assets/plots/Seal02.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal02.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Seal02_asset.png)|
|Seal03|plots|328|[3.22, 2.038, 7.37]|1|2|[source](../blender/environment/Forgotten_Dreamyard/assets/plots/Seal03.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal03.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Seal03_asset.png)|
|Seal04|plots|364|[3.22, 2.036, 7.37]|1|2|[source](../blender/environment/Forgotten_Dreamyard/assets/plots/Seal04.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal04.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Seal04_asset.png)|
|Seal05|plots|400|[3.22, 2.036, 7.37]|1|2|[source](../blender/environment/Forgotten_Dreamyard/assets/plots/Seal05.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal05.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Seal05_asset.png)|
|Seal06|plots|436|[3.22, 2.044, 7.37]|1|2|[source](../blender/environment/Forgotten_Dreamyard/assets/plots/Seal06.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal06.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Seal06_asset.png)|
|Sedge|vegetation|260|[2.273, 2.065, 1.03]|12|1|[source](../blender/environment/Forgotten_Dreamyard/assets/vegetation/Sedge.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Sedge.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Sedge_asset.png)|
|Shard|decorations|78|[2.24, 0.784, 3.047]|15|1|[source](../blender/environment/Forgotten_Dreamyard/assets/decorations/Shard.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/decorations/Shard.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Shard_asset.png)|
|Sign|decorations|116|[4.0, 0.684, 4.0]|6|1|[source](../blender/environment/Forgotten_Dreamyard/assets/decorations/Sign.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/decorations/Sign.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Sign_asset.png)|
|Skywell|landmarks|2132|[17.99, 17.99, 1.701]|1|2|[source](../blender/environment/Forgotten_Dreamyard/assets/landmarks/Skywell.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/landmarks/Skywell.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Skywell_asset.png)|
|Snag|vegetation|144|[4.542, 1.753, 5.835]|42|1|[source](../blender/environment/Forgotten_Dreamyard/assets/vegetation/Snag.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Snag.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Snag_asset.png)|
|Terrace|plots|2156|[56.0, 40.0, 0.46]|6|1|[source](../blender/environment/Forgotten_Dreamyard/assets/plots/Terrace.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/plots/Terrace.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Terrace_asset.png)|
|Underlay|terrain|44|[320.0, 320.0, 2.5]|1|1|[source](../blender/environment/Forgotten_Dreamyard/assets/terrain/Underlay.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/terrain/Underlay.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Underlay_asset.png)|
|Walk26|terrain|1892|[14.0, 26.0, 0.495]|2|1|[source](../blender/environment/Forgotten_Dreamyard/assets/terrain/Walk26.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/terrain/Walk26.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Walk26_asset.png)|
|WalkShort|terrain|1584|[14.0, 20.59, 0.495]|4|1|[source](../blender/environment/Forgotten_Dreamyard/assets/terrain/WalkShort.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/terrain/WalkShort.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/WalkShort_asset.png)|
|Watcher|decorations|436|[3.249, 2.725, 5.311]|6|1|[source](../blender/environment/Forgotten_Dreamyard/assets/decorations/Watcher.blend) · [FBX](../blender/environment/Forgotten_Dreamyard/exports/decorations/Watcher.fbx) · [render](../blender/environment/Forgotten_Dreamyard/previews/Watcher_asset.png)|

## Approval gate
Review composition and suspended landmark first. After specific authorization, test a single gate and walk against the existing Studio layout in isolation. Verify orientation, UVs, material splits, floor flicker, nonblocking decoration, camera and spawn, then all six routes with carry and mobile lighting. Profile the full grove before expanding. Do not sync this pack automatically.

## Final delivery verification — 2026-12-28
Reviewed master reloaded as a separate scene via Blender library loading, not the first pass. The following supersedes earlier preliminary checks. All nine collections present, 650 mesh placements including ten hidden copies. All meshes have faces, UV layers and assigned materials. No missing scene dependencies detected: both packed 1024-square maps also decode externally, no linked scene objects or object data. No external file relocation test.
Six centers confirmed in plot order (Roblox X,Z): (0,-78), (67.55,-39), (67.55,39), (0,78), (-67.55,39), (-67.55,-39). Repeat clearance test found no raised triangle bounds crossing any route and no safe-zone intrusions within the tested ranges below. Central inlay, suspended Skywell and Elder confirmed at local Z -0.039, 21 and 21.42. [Scene.json](../blender/environment/Forgotten_Dreamyard/previews/FinalAudit/Scene.json)
### New renders
[Overview.png](../blender/environment/Forgotten_Dreamyard/previews/FinalAudit/Overview.png) · [Twilight.png](../blender/environment/Forgotten_Dreamyard/previews/FinalAudit/Twilight.png) · [Plaza.png](../blender/environment/Forgotten_Dreamyard/previews/FinalAudit/Plaza.png) · [Elder.png](../blender/environment/Forgotten_Dreamyard/previews/FinalAudit/Elder.png) · [Plot.png](../blender/environment/Forgotten_Dreamyard/previews/FinalAudit/Plot.png) · [Details.png](../blender/environment/Forgotten_Dreamyard/previews/FinalAudit/Details.png)
Nine Eevee scene renders at 1280 by 1024, including a perspective plaza camera at height 5. Four detail views assembled into the 1600 by 1380 sheet. All ten PNGs decoded, nonblank and distinct. Luminance inspection only; not a full-color art or Studio acceptance test.
### Verified individual FBXs
38 expected, 38 found and reimported, zero missing or failed. One mesh each. Dimensions within 0.005 Blender units of inventory, triangle and slot counts matched, UVs present. Polygon totals below are triangles. G+R = [Garden.png](../blender/environment/Forgotten_Dreamyard/textures/Garden.png) and [Roughness.png](../blender/environment/Forgotten_Dreamyard/textures/Roughness.png) resolved locally. Keep the texture directory with exports. Check shader translation separately. [FBX.json](../blender/environment/Forgotten_Dreamyard/previews/FinalAudit/FBX.json)

|Filename|Category|XYZ|Polygons|Materials|Maps|Blender import|
|---|---|---|---:|---|---|---|
|[AbbeyWall.fbx](../blender/environment/Forgotten_Dreamyard/exports/architecture/AbbeyWall.fbx)|architecture|[9.71, 1.66, 3.34]|396|DY Garden|G+R|Pass|
|[Bank.fbx](../blender/environment/Forgotten_Dreamyard/exports/terrain/Bank.fbx)|terrain|[6.939, 3.773, 2.52]|180|DY Garden|G+R|Pass|
|[Birdbath.fbx](../blender/environment/Forgotten_Dreamyard/exports/decorations/Birdbath.fbx)|decorations|[3.197, 3.36, 2.46]|100|DY Garden|G+R|Pass|
|[BrokenArch.fbx](../blender/environment/Forgotten_Dreamyard/exports/architecture/BrokenArch.fbx)|architecture|[15.765, 3.765, 13.995]|632|DY Garden|G+R|Pass|
|[Caps.fbx](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Caps.fbx)|vegetation|[2.283, 1.089, 1.631]|240|DY Garden|G+R|Pass|
|[Chain.fbx](../blender/environment/Forgotten_Dreamyard/exports/decorations/Chain.fbx)|decorations|[0.563, 0.562, 4.522]|672|DY Garden|G+R|Pass|
|[Court.fbx](../blender/environment/Forgotten_Dreamyard/exports/terrain/Court.fbx)|terrain|[70.0, 70.0, 0.46]|4444|DY Garden|G+R|Pass|
|[Curb.fbx](../blender/environment/Forgotten_Dreamyard/exports/terrain/Curb.fbx)|terrain|[5.97, 1.0, 0.657]|132|DY Garden|G+R|Pass|
|[DreamBloom.fbx](../blender/environment/Forgotten_Dreamyard/exports/vegetation/DreamBloom.fbx)|vegetation|[3.672, 3.516, 2.073]|336|DY Garden, DY Wisp|G+R|Pass|
|[Elder.fbx](../blender/environment/Forgotten_Dreamyard/exports/landmarks/Elder.fbx)|landmarks|[19.018, 18.199, 21.109]|3188|DY Garden, DY Ember|G+R|Pass|
|[Fern.fbx](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Fern.fbx)|vegetation|[3.117, 3.615, 1.781]|828|DY Garden|G+R|Pass|
|[Grove.fbx](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Grove.fbx)|vegetation|[19.741, 19.926, 21.109]|2756|DY Garden|G+R|Pass|
|[Hedge.fbx](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Hedge.fbx)|vegetation|[5.221, 3.225, 2.235]|396|DY Garden|G+R|Pass|
|[Inlay.fbx](../blender/environment/Forgotten_Dreamyard/exports/landmarks/Inlay.fbx)|landmarks|[26.19, 26.19, 0.04]|1728|DY Garden, DY Wisp|G+R|Pass|
|[Lamplighter.fbx](../blender/environment/Forgotten_Dreamyard/exports/decorations/Lamplighter.fbx)|decorations|[3.493, 1.722, 8.143]|240|DY Garden, DY Ember|G+R|Pass|
|[Moss.fbx](../blender/environment/Forgotten_Dreamyard/exports/terrain/Moss.fbx)|terrain|[7.0, 7.0, 0.46]|220|DY Garden|G+R|Pass|
|[Pendant.fbx](../blender/environment/Forgotten_Dreamyard/exports/decorations/Pendant.fbx)|decorations|[1.673, 1.722, 2.25]|132|DY Garden, DY Ember|G+R|Pass|
|[Pillar.fbx](../blender/environment/Forgotten_Dreamyard/exports/architecture/Pillar.fbx)|architecture|[3.765, 3.765, 9.0]|268|DY Garden|G+R|Pass|
|[Root.fbx](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Root.fbx)|vegetation|[6.171, 1.345, 1.83]|52|DY Garden|G+R|Pass|
|[Rubble.fbx](../blender/environment/Forgotten_Dreamyard/exports/architecture/Rubble.fbx)|architecture|[4.807, 3.2, 1.117]|264|DY Garden|G+R|Pass|
|[SanctuaryGate.fbx](../blender/environment/Forgotten_Dreamyard/exports/architecture/SanctuaryGate.fbx)|architecture|[28.765, 3.765, 20.274]|872|DY Garden, DY Wisp|G+R|Pass|
|[Scree.fbx](../blender/environment/Forgotten_Dreamyard/exports/terrain/Scree.fbx)|terrain|[1.897, 2.66, 1.33]|176|DY Garden|G+R|Pass|
|[Seal01.fbx](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal01.fbx)|plots|[3.22, 2.028, 7.37]|256|DY Garden, DY Ember|G+R|Pass|
|[Seal02.fbx](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal02.fbx)|plots|[3.22, 2.042, 7.37]|292|DY Garden, DY Ember|G+R|Pass|
|[Seal03.fbx](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal03.fbx)|plots|[3.22, 2.038, 7.37]|328|DY Garden, DY Ember|G+R|Pass|
|[Seal04.fbx](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal04.fbx)|plots|[3.22, 2.036, 7.37]|364|DY Garden, DY Ember|G+R|Pass|
|[Seal05.fbx](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal05.fbx)|plots|[3.22, 2.036, 7.37]|400|DY Garden, DY Ember|G+R|Pass|
|[Seal06.fbx](../blender/environment/Forgotten_Dreamyard/exports/plots/Seal06.fbx)|plots|[3.22, 2.044, 7.37]|436|DY Garden, DY Ember|G+R|Pass|
|[Sedge.fbx](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Sedge.fbx)|vegetation|[2.273, 2.065, 1.03]|260|DY Garden|G+R|Pass|
|[Shard.fbx](../blender/environment/Forgotten_Dreamyard/exports/decorations/Shard.fbx)|decorations|[2.24, 0.784, 3.047]|78|DY Wisp|G+R|Pass|
|[Sign.fbx](../blender/environment/Forgotten_Dreamyard/exports/decorations/Sign.fbx)|decorations|[4.0, 0.684, 4.0]|116|DY Garden|G+R|Pass|
|[Skywell.fbx](../blender/environment/Forgotten_Dreamyard/exports/landmarks/Skywell.fbx)|landmarks|[17.99, 17.99, 1.701]|2132|DY Garden, DY Wisp|G+R|Pass|
|[Snag.fbx](../blender/environment/Forgotten_Dreamyard/exports/vegetation/Snag.fbx)|vegetation|[4.542, 1.753, 5.835]|144|DY Garden|G+R|Pass|
|[Terrace.fbx](../blender/environment/Forgotten_Dreamyard/exports/plots/Terrace.fbx)|plots|[56.0, 40.0, 0.46]|2156|DY Garden|G+R|Pass|
|[Underlay.fbx](../blender/environment/Forgotten_Dreamyard/exports/terrain/Underlay.fbx)|terrain|[320.0, 320.0, 2.5]|44|DY Garden|G+R|Pass|
|[Walk26.fbx](../blender/environment/Forgotten_Dreamyard/exports/terrain/Walk26.fbx)|terrain|[14.0, 26.0, 0.495]|1892|DY Garden|G+R|Pass|
|[WalkShort.fbx](../blender/environment/Forgotten_Dreamyard/exports/terrain/WalkShort.fbx)|terrain|[14.0, 20.59, 0.495]|1584|DY Garden|G+R|Pass|
|[Watcher.fbx](../blender/environment/Forgotten_Dreamyard/exports/decorations/Watcher.fbx)|decorations|[3.249, 2.725, 5.311]|436|DY Garden|G+R|Pass|
