# World I: Chronicle Mosswood

World I's forest now carries the green moss, leafy undergrowth, and warm light of the imported Chronicle sanctuary. The shrine itself, Chronicle prompt, centered spawn, combat arenas, and progression systems are unchanged.

## Creator Store sources

All four models were found in the free Creator Store, imported in Edit mode, and reduced to visual MeshParts and SurfaceAppearances. No third-party scripts, remotes, packages, cameras, or collision helpers ship with the templates.

| Template | Source | Creator |
| --- | --- | --- |
| OakTree | https://create.roblox.com/store/asset/11672970103 | Dankattsu |
| Fern | https://create.roblox.com/store/asset/7979002756 | TheLegoGuy137 |
| Grass | https://create.roblox.com/store/asset/2431889183 | vince3312 |
| MossRock | https://create.roblox.com/store/asset/9370816761 | aden_vxl |

`assets/world1/GroveForestAssets.rbxmx` is the sanitized template library. `default.project.json` syncs it to `ServerStorage.GroveForestAssets`; production servers clone local templates instead of downloading free models at startup. Roblox still serves the referenced mesh/texture content.

## Layout and safety

- `World1Forest.luau` builds 56 oaks, 574 grass patches, 158 ferns, and 56 low moss beds with deterministic placement.
- Broad crowns frame the shrine; staggered groves continue beside the camps. Root beds and creek-edge ferns form smaller clusters.
- Reserved clearings protect the shrine, forge, merchant, three camps, boss arena, and portal. Route corridors remain free of new vegetation centers.
- Ground placement raycasts only against existing ground, the underlay, and terrain, never against foliage. Mesh bounds are recentered before scaling and placement.
- All imported scenery is anchored, non-colliding, non-touching, and excluded from targeting raycasts. Only trees cast shadows.
- The 20 legacy InkPine/DeadJadeTree models are retained in `ServerStorage.World1VisualBackups.ForestLegacyTrees` rather than deleted.
- The underlay meets the existing floor just below its surface, avoiding both the former visible height step and coplanar flicker.
- Warm afternoon lighting, reduced bloom, leaf-litter ground, and less saturated creek water apply only after World I is found.

## Verification on 2026-09-05

- Rojo build and Luau compilation succeeded; `git diff --check` passed.
- Inspected the shrine, undergrowth, and camp views in Studio and Play mode.
- Audited all 844 imported placements: no positive gap between bounding-box bottoms and sampled ground, no active code, and no movement/targeting collision enabled.
- Spawned centered at approximately `(0, 4.09, 14)`, grounded on LeafyGrass.
- Character navigation reached the Chronicle approach, merchant approach, forge-side route, all three camps, boss approach, and portal approach without teleporting the character.
- No new gameplay console errors appeared. Existing Studio Assistant plugin-version and remote-service warnings remain unrelated.
- This was a traversal/visual smoke test, not a complete tutorial run or a mobile performance benchmark.

World II was not modified. Save/publish the place through the normal Studio workflow when ready; this change does not publish the experience.
