# Game Design Reference

Last updated: 2026-08-25

## High Concept

`Infinite Worlds RNG` is a Roblox action RPG about entering fractured worlds, defeating their creatures, and building a powerful collection from unpredictable weapon and relic drops.

RNG creates surprise, but combat creates the opportunity. Players do not stand still and press a roll button.

## Core Fantasy

The player is a traveler who enters unstable worlds, defeats creatures formed from each world's energy, gathers fragments and equipment, and prepares for increasingly dangerous dimensions.

## Core Loop

1. Enter a world.
2. Find and fight its NPC camps.
3. Gain Luck and receive random weapons, relics, and materials.
4. Compare the drop with the current build.
5. Equip it, upgrade it, fuse duplicates, or salvage it.
6. Challenge stronger enemies and the world boss.
7. Unlock the path to another world and repeat with new loot and mechanics.

## What Players Grind

- Rare weapons with distinct attack profiles.
- Relics that alter damage and visual identity.
- Duplicate copies for fusion ranks.
- Materials and fragments for upgrades.
- Luck from NPC defeats for better future reward odds.
- Boss-exclusive equipment.
- World completion and future dimension access.

The grind should create decisions, not only larger numbers. A useful lower-rarity build can remain interesting while a rare drop feels exciting.

## RNG Rules

- Item drops are random and come from enemy-specific loot pools.
- Luck modifies drop outcomes but does not guarantee a specific item unless a reward is explicitly marked guaranteed.
- Every NPC defeat currently grants one Luck.
- The UI must explain that drops are random before the player forms false expectations.
- Published drop rates should match the server implementation.
- Reward generation must happen on the server.

## Item Rarities

Current progression:

1. Common
2. Uncommon
3. Rare
4. Epic
5. Legendary
6. Mythic

Rarity influences stats, presentation, item aura intensity, and how memorable the reveal should feel. Rarity alone should not replace a distinct weapon identity.

## Current Item Set

| Item | Rarity | Type | Base damage | Role |
| --- | --- | --- | ---: | --- |
| Cracked World Blade | Common | Weapon | 2 | Entry greatblade. |
| Pebble Core | Common | Material | 0 | Early progression material. |
| Worldling Charm | Uncommon | Relic | 1 | Entry relic. |
| Crystal Fang | Rare | Weapon | 5 | Faster fangblade identity. |
| Ember Ring | Epic | Relic | 8 | High-impact offensive relic. |
| Storm Charm | Legendary | Relic | 14 | Strongest current relic. |
| Warden Bough | Legendary | Weapon | 18 | Grove Warden boss reward. |
| Void Needle | Mythic | Weapon | 30 | Strongest current weapon. |

All equippable items should have a recognizable model, handling profile, attack VFX, and character aura. The tutorial temporarily grants Void Needle and Storm Charm so new players can experience the full build fantasy before normal progression begins.

## Item Progression

- Maximum upgrade level: 10.
- Upgrade damage bonus: 10 percent per level.
- Maximum fusion rank: 5.
- Fusion cost: three matching copies.
- Fusion damage bonus: 25 percent per rank.
- Salvage value derives from the item's material value.
- Aura presentation scales with rarity and progression.

Exact numbers are balance inputs, not permanent promises. Any change must be made in shared configuration and reflected in testing notes.

## World I - The Fractured Grove

Purpose: tutorial and complete MVP vertical slice.

Progression order:

1. World Chronicle and introductory tutorial.
2. Mossbound Camp.
3. Riftfang Camp.
4. Stonebark Camp.
5. Grove Warden boss.
6. World II portal.

Enemy roles:

| Enemy | Health | Damage | Purpose |
| --- | ---: | ---: | --- |
| Worldling | 35 | 6 | Generic combat baseline. |
| Mossbound Worldling | 45 | 6 | Tutorial camp. |
| Riftfang Worldling | 72 | 9 | Mid-world pressure. |
| Stonebark Worldling | 118 | 13 | Durable final camp. |
| Grove Warden | 420 | 18 | World boss with guaranteed Warden Bough. |

## Combat Principles

- Enemies retaliate after the player attacks first unless a future enemy is deliberately designed otherwise.
- An enemy's leash is measured from its spawn, like a jungle camp boundary.
- The enemy returns only when the enemy itself leaves that boundary.
- Return behavior should feel natural and remain targetable, not become an invulnerable reset.
- Attacks must look and feel different across weapon profiles.
- Readability matters more than excessive particles.

## Social Direction

Planned social play includes:

- Parties for cooperative world progression.
- Shared bosses and raids.
- Opt-in player challenges or duels.
- Fair contribution and reward rules for group combat.

Social systems must not enable forced PvP, reward theft, duplicate drops, or permanent disadvantages for solo players.

## Visual Direction

The interface uses a dark mythic action-RPG mood: ink-wash textures, aged bronze and gold accents, deep red and jade highlights, carved borders, atmospheric vignettes, and slow, weighty motion. This is an original visual direction inspired by mythic Chinese art and premium action-RPG presentation; it should not copy protected logos, characters, UI assets, or exact compositions from another game.

Gameplay effects should remain legible against every world environment. Rarity auras can be dramatic, but cannot obscure the character, enemy tells, or target range.

## Economy And Monetization Guardrails

- Combat and play should remain the primary source of equipment.
- Avoid selling direct power that invalidates earned progress.
- Avoid paid random rewards aimed at minors.
- Prefer cosmetics, extra loadout presentation, emotes, non-power convenience, and optional supporter content.
- Never hide real probabilities or make Luck behavior misleading.

## Content Template For Future Worlds

Every new world should define:

- A visual and narrative identity.
- One new combat or traversal idea.
- Three escalating camps or equivalent objectives.
- Distinct enemy families and readable attack patterns.
- A world boss.
- New weapons, relics, materials, and boss-exclusive rewards.
- A reason to revisit the world after completion.
- A portal or transition into the next world.
