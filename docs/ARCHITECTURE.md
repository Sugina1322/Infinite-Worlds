# Architecture

Last updated: 2026-08-25

## Source Of Truth

The live prototype currently exists inside Roblox Studio. This folder contains project documentation, but the Luau scripts and place hierarchy have not yet been exported into a Git/Rojo source tree.

Until that migration is complete:

- Roblox Studio is the runtime source of truth.
- Team members must coordinate ownership before editing the same script.
- The published production place must not be used as the development workspace.
- Architecture details below should be verified against Studio after structural changes.

## Runtime Boundaries

| Boundary | Responsibility |
| --- | --- |
| Server | Damage, attack validation, enemy state, reward generation, inventory mutations, equipment state, progression, and persistence. |
| Client | Input, menus, HUD, camera, local animation playback, presentation VFX, item previews, and tutorial presentation. |
| Shared | Static item, enemy, rarity, and progression definitions plus reusable rendering helpers. |
| ReplicatedFirst | Loading-screen replacement and early asset-loading presentation. |

The client may request an action, but it must never decide damage, item ownership, rarity results, currency changes, or permanent progression.

## Current Studio Layout

### Server

- `ServerScriptService.CombatService` - combat orchestration, enemy behavior, rewards, progression, and remote handling.
- `ServerScriptService.WorldlingAnimationController` - server-side Worldling animation coordination.
- `ServerScriptService.WorldlingMotionController` - Worldling movement presentation and motion behavior.
- `ServerScriptService.EquipmentVisualService` - replicated weapon/relic models and equipped visual state.
- `ServerScriptService.PlayerDataStore` - player save/load module.

### Shared

- `ReplicatedStorage.Modules.RarityConfig`
- `ReplicatedStorage.Modules.ItemDatabase`
- `ReplicatedStorage.Modules.EnemyDatabase`
- `ReplicatedStorage.Modules.ProgressionConfig`
- `ReplicatedStorage.Modules.ItemViewportRenderer`

### Client

- `StarterPlayer.StarterPlayerScripts.PlayerOverheadHealthController`
- `StarterPlayer.StarterPlayerScripts.CombatAnimationController`
- `StarterPlayer.StarterPlayerScripts.WeaponVFXController`
- `StarterPlayer.StarterPlayerScripts.EquipmentAuraController`
- `StarterPlayer.StarterPlayerScripts.World1Controller`
- `StarterPlayer.StarterPlayerScripts.World1TutorialController`
- `StarterPlayer.StarterPlayerScripts.WorldChronicleController`
- `StarterPlayer.StarterPlayerScripts.RngRevealController`
- `StarterGui.MainMenuGui.MainMenuCameraController`
- `StarterGui.MainMenuGui.MenuVisualMotionController`
- `StarterGui.InGameMenuGui.InGameMenuController`
- `StarterGui.CombatHudGui.CombatHudController`
- `StarterGui.CombatHudGui.LoadoutHudController`
- `StarterGui.InventoryGui.InventoryController`
- `ReplicatedFirst.LoadingScreenController`

### World I

`Workspace.World1_FracturedGrove` contains scenery, interactives, camps, wayfinding, and ground. Important interactives include the World Chronicle, World Forge, Boss Altar, World II preview, and World II portal.

Enemy spawn identifiers:

- `MossboundSpawn`
- `RiftfangSpawn`
- `StonebarkSpawn`
- `GroveWardenSpawn`

## Network Contract

### RemoteEvents

| Name | Typical direction | Purpose |
| --- | --- | --- |
| `AttackEnemy` | Client to server | Request a player attack against an enemy. |
| `LootDropped` | Server to client | Present the resolved reward. |
| `CombatStateUpdated` | Server to client | Synchronize combat-facing state and HUD data. |
| `InventoryUpdated` | Server to client | Notify the client that authoritative inventory state changed. |
| `WeaponAttackBroadcast` | Server to clients | Replicate accepted weapon attack presentation. |
| `WorldProgressUpdated` | Bidirectional sync | Request or publish world progression state. |
| `WorldInteraction` | Server to client | Trigger world interaction or tutorial presentation. |

### RemoteFunctions

| Name | Direction | Purpose |
| --- | --- | --- |
| `RequestInventory` | Client to server | Return an inventory snapshot for UI rendering. |
| `InventoryAction` | Client to server | Request equip, unequip, upgrade, fuse, or salvage. |

### Local Bindables

- `OpenInventory` - lets local UI systems open the inventory without a server round trip.
- `CombatAttackAnimation` - coordinates accepted local attack animation playback.

Remote payload schemas are not yet versioned. Document them beside the handlers during the Rojo migration.

## Main Data Domains

Player persistence currently covers these concepts:

- Inventory quantities.
- Upgrade levels and fusion ranks.
- Equipped weapon and relic.
- Energy and Luck.
- World fragments and related progression resources.
- World I camp, boss, and tutorial progress.

Temporary tutorial grants must be tracked separately from permanent ownership. Saving temporary copies as permanent inventory is a progression exploit; removing legitimate copies is a data-loss bug.

## Important Gameplay Flows

### Attack

1. The client sends an attack request.
2. The server validates player state, target, distance, cooldown, and target health.
3. The server computes damage from authoritative equipment and progression data.
4. The server updates enemy health and aggression.
5. Accepted attacks and state changes are replicated for animation, VFX, and UI.

### Enemy Defeat And Loot

1. The server identifies the valid defeat owner or reward recipients.
2. The server adds the NPC defeat Luck reward.
3. The server resolves the enemy's loot table using authoritative Luck.
4. The item is added to persistent inventory state.
5. Inventory and reward presentation events are sent to the client.

### Inventory Mutation

1. The client requests an action using an item identifier and action parameters.
2. The server validates ownership, counts, costs, rank limits, and action eligibility.
3. The server mutates the profile, updates equipment visuals if necessary, and returns a fresh snapshot.

## Technical Risks

1. `CombatService` owns too many domains and will become difficult to review safely.
2. Studio-only scripts have no reliable diff, branch, or rollback workflow.
3. Remote payloads and persistent data migrations are not formally versioned.
4. Automated Luau linting, formatting, build validation, and tests are not configured.
5. Models and VFX need a source-control strategy, not only copies embedded in one place.

## Recommended Decomposition

After the source is exported, split behavior gradually without changing gameplay:

- `CombatService` - attack validation and damage only.
- `EnemyService` - enemy lifecycle, aggression, leash, death, and respawn.
- `LootService` - Luck-aware reward resolution.
- `InventoryService` - item ownership and mutations.
- `ProgressionService` - camps, bosses, worlds, and tutorial completion.
- `PlayerDataService` - profile loading, saving, migration, and session locking.
- `EquipmentService` - equipped state, stats, and replicated models.

Keep each extraction behavior-compatible and reviewable. Do not combine the migration with a broad gameplay rewrite.
