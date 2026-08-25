# Infinite Worlds RNG - MVP

Last updated: 2026-08-25
Status: Pre-alpha definition

## MVP Goal

Prove that one complete world can support the game's main promise: fight enemies, receive unpredictable item drops, improve a build, and defeat a final boss.

The MVP is a polished vertical slice, not a content-complete release. A new player should understand the game without outside instructions and finish World I in one play session.

## Player Promise

Every enemy can produce a meaningful surprise. Players become stronger by fighting, collecting random weapons and relics, improving those items at the Forge, and testing the resulting build against harder enemies.

There is no standalone roll button. RNG belongs to enemy rewards and item progression.

## Core Player Flow

1. Load into the custom loading screen and main menu.
2. Enter World I: The Fractured Grove.
3. Follow the tutorial and learn about worlds, Luck, weapons, relics, and the Forge.
4. Receive the temporary tutorial loadout: Void Needle and Storm Charm.
5. Defeat enemies across the Mossbound, Riftfang, and Stonebark camps.
6. Gain one Luck from each NPC defeat and receive random item drops.
7. Inspect, equip, upgrade, fuse, or salvage items in the inventory and Forge.
8. Defeat the Grove Warden.
9. Use the portal to complete the tutorial and prepare for future worlds.
10. Remove temporary tutorial gear while preserving any legitimate copies the player earned.

## In Scope

### Entry And Onboarding

- Custom loading screen with real asset preloading, visible progress, tips, and a smooth exit.
- Main menu with themed visual treatment and camera tweens.
- In-game menu that remains accessible without changing the gameplay camera.
- Guided World I tutorial with clear objectives and recoverable progression.

### Combat

- Server-authoritative player attacks and damage.
- Four enemy tiers: Mossbound, Riftfang, Stonebark, and Grove Warden.
- Enemies retaliate after being attacked.
- Spawn-centered leash ranges and reliable return-to-camp behavior.
- Player and enemy health feedback, hit feedback, animations, and attack VFX.
- Death, respawn, and enemy respawn behavior that cannot block progression.

### RNG And Inventory

- Enemy-specific random loot tables.
- Rarity tiers from Common through Mythic.
- Luck increases from NPC defeats and influences reward outcomes.
- Functional inventory with item details, quantity, rarity, and equipped state.
- One equipped weapon and one equipped relic.
- Distinct weapon models, attack profiles, VFX, and rarity-driven character auras.

### Progression

- Item upgrades up to level 10.
- Item fusion up to rank 5, requiring three matching copies per fusion.
- Salvaging converts unwanted items into progression resources.
- World I camp and boss progression.
- Persistent inventory, equipment, Luck, and world progress.

### Multiplayer Baseline

- Multiple players can occupy and play the same server without breaking enemy, loot, or world progression.
- Dedicated parties, duels, PvP rewards, and raids are later milestones.

## Acceptance Criteria

| Area | MVP is accepted when... |
| --- | --- |
| First session | A fresh account can finish the tutorial without developer intervention. |
| Combat | Attacks are range-checked on the server, enemy HP decreases reliably, and enemies reset correctly. |
| Rewards | Every valid defeat resolves one reward outcome and updates the correct player's inventory. |
| Luck | NPC defeats visibly increase Luck and the server uses the authoritative value. |
| Inventory | Equip, unequip, upgrade, fuse, and salvage actions survive normal UI reopening and respawn. |
| Tutorial gear | Temporary gear is removed on completion or portal travel without deleting legitimate copies. |
| Persistence | Rejoining restores permanent inventory, equipment, Luck, and World I progress. |
| UI | Core flows remain readable and usable on desktop and common phone aspect ratios. |
| Stability | A complete World I run produces no progression-blocking error in the Studio output. |
| Security | Invalid remote payloads, impossible attack distances, and impossible inventory actions are rejected. |

## Out Of Scope For MVP

- A complete World II.
- Formal party matchmaking and party UI.
- Player-versus-player duels or open PvP.
- Raids and large-group bosses.
- Player trading or an auction economy.
- Paid Luck, paid loot boxes, or pay-to-win equipment.
- Large live-ops systems, seasons, clans, and leaderboards.
- Final launch balance and final production art for every asset.

## Definition Of Done

The MVP is done when all acceptance criteria pass in a published private test place, using at least one fresh account and one returning account, with a two-player server test and a desktop/mobile UI pass. Critical and high-severity bugs must be closed or explicitly accepted by the project owner.
