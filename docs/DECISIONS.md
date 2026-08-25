# Project Decisions

Last updated: 2026-08-25

This file records decisions that affect more than one feature. Add a dated entry when the team changes a core rule, architecture boundary, saved-data contract, or production workflow.

## D-001 - Combat-Driven RNG

Status: Accepted
Decision: Remove the standalone roll loop. Randomness is applied to enemy drops, while Luck is earned through combat.

Reason: The player should grind through active gameplay instead of waiting on a roll button.

## D-002 - Server Authority

Status: Accepted
Decision: The server owns damage, enemy state, reward generation, inventory mutations, equipment state, and persistent progression.

Reason: These systems affect fairness and must not trust client-provided results.

## D-003 - World I Is The Tutorial Vertical Slice

Status: Accepted
Decision: The Fractured Grove introduces worlds, RNG drops, Luck, weapons, relics, the Forge, camps, and a boss in one guided flow.

Reason: The first world should teach by playing and also prove the complete product loop.

## D-004 - Temporary Tutorial Power

Status: Accepted
Decision: New players temporarily receive Void Needle and Storm Charm during the tutorial. Temporary copies are removed on tutorial completion or portal travel; legitimately earned copies remain.

Reason: Players can experience a strong build during onboarding without permanently bypassing the progression economy.

## D-005 - Enemy Aggression And Leash

Status: Accepted
Decision: Standard Worldlings retaliate after being attacked. Their camp leash is measured from the spawn point, and return is triggered by the enemy crossing that boundary, not by the player leaving it.

Reason: This matches the intended camp behavior and avoids enemies following players across the whole world.

## D-006 - Menu Camera Behavior

Status: Accepted
Decision: The initial main menu uses scripted camera tweens. The menu reopened during gameplay does not move or replace the gameplay camera.

Reason: The opening menu can be cinematic without disrupting active play.

## D-007 - Git And Rojo As Target Workflow

Status: Proposed, migration pending
Decision: Move scripts from Studio-only storage into a private Git repository synchronized through Rojo.

Reason: Multiple developers need diffs, review, branches, rollback, and reproducible builds.

## Decision Entry Template

```text
## D-XXX - Short Title

Status: Proposed | Accepted | Superseded
Date:
Decision:
Reason:
Consequences:
Supersedes:
```
