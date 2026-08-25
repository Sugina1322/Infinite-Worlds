# Infinite Worlds RNG

A Roblox action RPG where players fight through fractured worlds, earn unpredictable weapons and relics, build power through Luck and item progression, and challenge world bosses.

Status: Pre-alpha prototype
Current vertical slice: World I - The Fractured Grove
Roblox place ID: `96282570062874`

## Important Source Status

Git is initialized and the current Luau scripts have been exported from Roblox Studio into `src/`. The project includes a guarded `default.project.json` and pins Rojo 7.7.0 in `rokit.toml`.

This is a script-first migration. Studio remains the source of truth for the 3D world, UI instances, models, animations, and other assets that have not yet been serialized into the repository. The Rojo mapping uses `$ignoreUnknownInstances` and does not manage `Workspace`, so connecting it to the current place will not delete those unmanaged instances.

See [Developer Setup](docs/SETUP.md) before onboarding another developer.

## Game At A Glance

The game uses combat-driven RNG. There is no standalone roll button.

1. Enter a world.
2. Fight NPC camps.
3. Gain Luck and random item drops.
4. Equip, upgrade, fuse, or salvage weapons and relics.
5. Defeat the world boss.
6. Travel toward the next world and repeat with a stronger build.

World I teaches this loop through the World Chronicle, Forge, three escalating camps, the Grove Warden, and a portal. New players temporarily receive the strongest current weapon and relic so they can experience a complete build before normal progression takes over.

## Current Prototype

- Custom animated loading screen.
- Themed main menu with hover-based camera tweens.
- In-game menu that does not interrupt the gameplay camera.
- World I tutorial and guided progression.
- Server-authoritative player and enemy combat.
- Worldling retaliation, spawn-centered leash logic, health feedback, animations, and VFX.
- Mossbound, Riftfang, and Stonebark camps plus the Grove Warden boss.
- Luck gained from NPC defeats and random enemy loot.
- Functional inventory, equipment, upgrades, fusion, and salvage.
- Distinct weapon/relic models, attack profiles, VFX, and rarity-scaled auras.
- Persistent inventory, equipment, Luck, and world progression module.
- Temporary tutorial Void Needle and Storm Charm grants with cleanup safeguards.

Parties, PvP challenges, raids, and World II are design direction, not completed features.

## Documentation

| File | Use it for |
| --- | --- |
| [Documentation Index](docs/README.md) | Entry point for all developer and design documentation. |
| [MVP](docs/MVP.md) | Exact vertical-slice scope, acceptance criteria, exclusions, and definition of done. |
| [Game Design](docs/GAME_DESIGN.md) | Core loop, grind, RNG rules, items, World I, social direction, and economy guardrails. |
| [Architecture](docs/ARCHITECTURE.md) | Current Studio scripts, server/client boundaries, remotes, data domains, and technical risks. |
| [Developer Setup](docs/SETUP.md) | Studio access, current limitations, Rojo migration, tools, and onboarding. |
| [Roadmap](docs/ROADMAP.md) | Ordered milestones from collaboration foundation through launch readiness. |
| [Testing](docs/TESTING.md) | Smoke tests, combat cases, persistence, security, devices, and release gates. |
| [Project Decisions](docs/DECISIONS.md) | Accepted cross-feature rules and the decision-record template. |
| [Contributing](CONTRIBUTING.md) | Team workflow, code rules, data safety, review, and documentation expectations. |

## Current Strongest Items

- Weapon: Void Needle, Mythic, 30 base damage.
- Relic: Storm Charm, Legendary, 14 base damage.
- Boss weapon: Warden Bough, Legendary, 18 base damage.

Tutorial copies of Void Needle and Storm Charm are temporary. Legitimately earned copies must remain permanent.

## Technical Principles

- The server owns damage, rewards, inventory mutations, equipment, and saved progression.
- Clients request actions and render presentation; they do not decide outcomes.
- Tunable balance values belong in shared configuration modules.
- Imported assets require known ownership and inspection for unwanted scripts.
- Saved-data changes require versioning, migration, and failure-path testing.
- Gameplay changes update the matching documentation in the same reviewed change.

## Immediate Team Priority

Complete Milestone 0 in [the roadmap](docs/ROADMAP.md):

1. Install Rokit and the pinned Rojo CLI on each developer machine.
2. Install the matching Rojo Studio plugin.
3. Connect and verify script-only synchronization in a copied development place.
4. Push `main` to the configured private GitHub repository.
5. Migrate UI/world assets until a source-built place matches the prototype.
6. Add pinned formatting, linting, build checks, and an asset registry.

After that baseline is verified, the team can safely divide MVP hardening work across combat, inventory, persistence, UI, and world content.
