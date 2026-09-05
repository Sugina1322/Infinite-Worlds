# World I Enemy Redesign

## Asset Provenance

The anatomical R15 template is adapted from [R15 - Blue Knight by Tranquillion86](https://create.roblox.com/store/asset/14911777136), Creator Store asset `14911777136`.
Only the body meshes and joint layout were retained. Imported scripts, clothing, textures, accessories, animation saves, and morph logic were removed. The sanitized template lives in `assets/world1/EnemyRigs.rbxmx` and maps to `ServerStorage.EnemyRigs`.

`EnemyRigFactory` adds game-specific carved masks, moss, bark armor, and crystal details. Camp colors, scale, health, damage, loot, and tutorial requirements remain driven by the existing enemy database. This change covers World I Worldlings and the Grove Warden, not World II enemy art.

## Animation

- Fifteen R15 joints replace the previous five-joint bodies, allowing natural elbow and knee articulation.
- Server-created Animator tracks use idle `507766666` and walk `507777826`, with 0.22-second crossfades and playback speed matched to movement and body scale.
- Heartbeat movement replaces the old 0.15-second movement steps. Acceleration, turning, and ground-height adjustments are smoothed; client root-joint correction smooths visual replication without moving the authoritative hitbox.
- `EnemyAnimationConfig` defines alternating left/right strikes, faster Riftfang attacks, and every-third-attack Grove Warden slams. Each has a windup, impact, and smooth recovery.
- `EnemyAnimationController` layers attack and hit-reaction poses over Animator output in PreSimulation, restoring its previous layer before the next animation evaluation. Joint C0/C1 values are not progressively altered.
- Damage is resolved on the shared strike timestamp and rechecks the target, range, facing, and line of sight. Leaving range during windup can avoid the hit.
- The obsolete server Transform controller and competing body-squash animation were removed. Imported root pivot offsets are normalized before grounding.

## Verification

Run `scripts/validate-enemy-rigs.luau` in Studio Edit mode to check template structure, absence of embedded code, pivot normalization, and all 15 attack-profile combinations.

Studio Play checks verified all three camp rigs, actual idle/walk track loading, alternating Mossbound attacks, forward elbow bends, damage after windup, smooth Stonebark chase acceleration, and idle-to-walk crossfades. Rojo builds and Luau compilation checks passed. No new game-script errors appeared in Output; Studio's existing Assistant plugin version warning remains unrelated.

This was a focused single-player movement/combat check, not a complete tutorial run, multiplayer latency benchmark, mobile performance test, or full boss fight. Changes are local and have not been published.
