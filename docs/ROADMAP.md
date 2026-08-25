# Roadmap

Last updated: 2026-08-25

This roadmap is ordered by dependency, not by promised release date.

## Current Prototype

Implemented in Roblox Studio:

- Custom loading screen.
- Themed main menu with hover camera tweens.
- In-game menu without camera movement.
- World I: The Fractured Grove.
- Three enemy camps and the Grove Warden boss.
- Server-authoritative combat and enemy leash behavior.
- Player and enemy combat feedback, animations, and VFX.
- RNG enemy drops and Luck from NPC defeats.
- Inventory, equipment, upgrades, fusion, and salvage.
- Weapon/relic models, attack profiles, VFX, and rarity auras.
- Player persistence module.
- Tutorial, temporary strongest loadout, Forge, Chronicle, and portal flow.

## Milestone 0 - Collaboration Foundation

Status: In progress

- [x] Create project, MVP, architecture, testing, and contribution documentation.
- [x] Initialize the local Git repository.
- [x] Export Studio scripts into a guarded Rojo-compatible source tree.
- [x] Create the private GitHub repository and configure it as `origin`.
- [ ] Push the local `main` baseline to GitHub.
- [ ] Install Rojo/Rokit and the Studio plugin on developer machines.
- [ ] Verify script-only sync in a copied development place.
- [ ] Migrate UI/world assets and verify that a source build matches the current Studio prototype.
- [ ] Establish a separate development place, test place, and release place.
- [ ] Pin formatter, linter, package, and Rojo versions.
- [ ] Add automated build and static-analysis checks.
- [ ] Define code and feature ownership.
- [ ] Create an asset registry and inspect all Toolbox-derived assets.

Exit condition: another developer can clone, build, sync, test, and submit a reviewed change without editing the production place directly.

## Milestone 1 - MVP Hardening

Status: Next

- [ ] Run the complete new-player flow and close progression blockers.
- [ ] Split oversized server responsibilities into focused services.
- [ ] Add strict schemas and rate limits to every remote boundary.
- [ ] Add saved-data versioning, migrations, session safety, and failure handling.
- [ ] Verify reward ownership in two-player combat.
- [ ] Balance enemy health, damage, Luck growth, and loot rates.
- [ ] Complete desktop and mobile interaction passes.
- [ ] Add accessibility options for screen flash, motion, audio, and text readability.
- [ ] Add automated tests for loot, inventory, item progression, and temporary grants.
- [ ] Pass every item in `docs/TESTING.md` in a private published test place.

Exit condition: the World I vertical slice satisfies `docs/MVP.md`.

## Milestone 2 - Closed Alpha

- [ ] Invite a small external playtest group.
- [ ] Add funnel, combat, reward, retention, and error analytics.
- [ ] Improve tutorial pacing from observed player behavior.
- [ ] Add more World I enemy variants and loot choices without inflating grind.
- [ ] Add build comparison and clearer item-stat explanations.
- [ ] Tune performance for low-end mobile hardware.
- [ ] Establish a weekly bug-triage and release-note process.

Exit condition: players understand the loop, complete World I reliably, and voluntarily replay for build improvement.

## Milestone 3 - Social And World Expansion

- [ ] Design and prototype World II.
- [ ] Add formal parties and shared objectives.
- [ ] Add opt-in duels with anti-griefing rules.
- [ ] Prototype a cooperative raid encounter.
- [ ] Decide loot ownership and contribution rules for group combat.
- [ ] Add social progression that does not punish solo players.

Exit condition: social play improves the core loop without invalidating solo progression or creating exploitable reward duplication.

## Milestone 4 - Beta And Launch Readiness

- [ ] Finalize onboarding, economy, content cadence, and retention systems.
- [ ] Complete security and data-loss reviews.
- [ ] Add localization-ready text handling.
- [ ] Define ethical monetization and regional compliance checks.
- [ ] Prepare moderation, support, rollback, and incident procedures.
- [ ] Run load, device, and release-candidate tests.
- [ ] Publish launch assets and a post-launch update schedule.

Exit condition: the team can operate, monitor, update, and recover the game safely after public release.
