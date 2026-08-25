# Testing Guide

Last updated: 2026-08-25

## Test Environments

| Environment | Use |
| --- | --- |
| Studio Play | Fast local behavior and UI checks. |
| Studio multi-client test | Replication, reward ownership, and multiplayer behavior. |
| Private published test place | DataStore, asset permissions, loading, and production-like checks. |
| Production place | Release verification only, never destructive experimentation. |

Use disposable accounts and separate DataStore keys for destructive persistence tests.

## MVP Smoke Test

Run this before merging or publishing gameplay changes:

- [ ] Custom loading screen appears, progresses, and exits without exposing the default screen.
- [ ] Main menu buttons open the correct views and hover camera tweens cancel cleanly.
- [ ] Play restores normal camera control and shows the in-game menu button.
- [ ] The tutorial starts for a fresh profile and can resume after character respawn.
- [ ] The Chronicle explains RNG drops, weapons, relics, worlds, and Luck.
- [ ] Temporary Void Needle and Storm Charm grants appear and can be equipped.
- [ ] A player attack only damages a valid, alive enemy inside attack range.
- [ ] A Worldling retaliates only after being attacked.
- [ ] A Worldling leashes based on its own distance from spawn and returns correctly.
- [ ] Enemy HP, player overhead HP, hit flash, animations, and VFX update correctly.
- [ ] Defeating an NPC grants one Luck and one valid reward outcome.
- [ ] The reward appears in inventory without reopening or rejoining.
- [ ] Equip and unequip update the held model, posture, aura, HUD, and damage.
- [ ] Upgrade, fusion, and salvage reject insufficient resources or copies.
- [ ] The three camp objectives unlock the Grove Warden sequence correctly.
- [ ] The Grove Warden can be defeated and grants its intended reward.
- [ ] Portal completion removes only temporary tutorial copies.
- [ ] Rejoining restores permanent data and does not replay completed progression incorrectly.
- [ ] No critical error appears in server or client output during the run.

## Combat And Enemy Cases

Test each enemy type at minimum and maximum practical distances:

- Attack while inside player range.
- Attack just outside player range.
- Move outside the enemy's attack reach while remaining inside its camp leash.
- Pull the enemy itself beyond its leash.
- Attack while the enemy is returning home.
- Die while the enemy is attacking.
- Reset the character during combat.
- Have two players attack the same enemy.
- Disconnect the last attacker before the enemy dies.
- Trigger rapid input faster than the attack cooldown.

Expected invariant: the server controls all accepted damage and the enemy always reaches a valid idle, combat, return, death, or respawn state.

## Inventory And Persistence Cases

- Rejoin with an equipped weapon and relic.
- Rejoin after upgrade, fusion, and salvage actions.
- Attempt to equip an item with zero owned copies.
- Attempt to salvage an equipped item.
- Attempt to fuse with fewer than three copies.
- Submit an unknown item ID or action name.
- Submit negative, fractional, extremely large, and wrong-type values.
- Force a save failure and confirm the player is warned without silently overwriting good data.
- Test an older profile after every saved-data schema change.
- Earn a real Void Needle or Storm Charm, then complete the tutorial and confirm it remains.

## Remote Security Cases

Every client-to-server request should be tested against:

- Missing fields.
- Wrong value types.
- Unknown instance references.
- Instances outside the allowed container.
- Excessive request frequency.
- Impossible distance or player state.
- Duplicate reward or inventory requests.
- Requests made while dead, loading, or leaving.

A rejected request must not partially mutate state.

## UI And Device Matrix

Test at least:

- Desktop at 1920x1080.
- Desktop at 1366x768.
- A narrow phone viewport.
- A wide phone or tablet viewport.
- Mouse and keyboard input.
- Touch input.
- Controller input before controller support is declared complete.

Check text clipping, safe-area overlap, modal stacking, button reachability, camera restoration, inventory scrolling, health visibility, reduced visual effects, and menu access during combat.

## Performance Pass

- Record client and server frame time with all four enemy types active.
- Check particle counts and aura cleanup after equip, unequip, death, and respawn.
- Check for orphaned connections after reopening menus repeatedly.
- Check memory growth across repeated enemy respawns.
- Verify loading does not preload unnecessary runtime-only assets.
- Test on a low-end mobile profile before alpha.

## Bug Report Template

```text
Title:
Build/place:
Account/profile state:
Device and input:
Steps to reproduce:
Expected result:
Actual result:
Frequency:
Client output:
Server output:
Screenshot/video:
```

## Release Gate

A release candidate requires a clean MVP smoke test, a two-player server pass, a persistence pass in the private published place, desktop and mobile UI approval, and no unresolved critical or high-severity issue.
