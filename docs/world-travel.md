# World I to World II

The World I threshold now uses server-side `TeleportService:TeleportAsync` rather than moving the character to a local preview.

| Place | ID |
| --- | --- |
| World I - The Fractured Grove | `96282570062874` |
| World II - The Shattered Reach | `119175518903136` |
| Shared experience | `10463273742` |

`AssetService:GetGamePlacesAsync()` confirmed both places belong to this experience on September 5, 2026. Destination IDs live in `WorldTravelConfig`.

## Departure

- The server requires loaded player data, a living character near the portal, and the player's Grove Warden completion.
- Repeated requests are blocked while a handoff is pending.
- The existing serializer excludes tutorial loans and Studio test grants. The departure snapshot records tutorial completion before saving.
- The gate waits for an in-progress autosave, then requires a successful persistent save. Failure leaves the player and loan inventory unchanged.
- Once saved, the normal tutorial completion handler removes loan copies from the current inventory. Earned copies remain.
- Combat rewards, inventory changes, and other source-session saves are blocked while leaving. This prevents a late PlayerRemoving save from replacing a destination session's progress.
- Immediate and asynchronous teleport failures unlock the player again. The asynchronous handler matches request IDs because Roblox can provide a different TeleportOptions instance.
- TeleportData contains only routing metadata, not inventory or currency. Players use the shared DataStore profile.
- DataStore writes preserve other worlds' top-level progress fields and refuse to write after a failed profile load.

The legacy `World2Preview` model was moved from the World I workspace to `ServerStorage.World1VisualBackups` in Studio. Unmanaged world assets still require saving the Studio place.

## Verification

Nine isolated service regression cases passed: Studio no-op, invalid destination, wrong experience, failed save, thrown save error, save ordering and duplicate requests, immediate failure, asynchronous failure/stale request rejection, and prompt distance/liveness validation. Tests are in `scripts/test-world-travel.luau`; they accept a source loader with mocked game services and never contact production DataStores or teleport players.

Three isolated persistence checks passed: preserve World II progression, reject writes after a failed load, and reject saves without a successful load. Luau compilation and the Rojo build passed.

A fresh World I Play test loaded successfully. Activating the real portal without defeating the Warden displayed `THRESHOLD DORMANT` and did not advance the tutorial. The character was returned to spawn after the check. Studio travel intentionally explains that the published Roblox client is required and does not save or consume loan gear.

## World II Receiving Side

World II was subsequently connected and inspected at place version 33. Both places contain the same 17 item IDs and use the same DataStore name and key format.

The World II CombatService was exported into `src/World2/ServerScriptService` and its existing return portal now calls the shared travel service. It saves before returning to World I and blocks late source writes and gameplay mutations while leaving. Its serializer no longer sends a stale copy of World I progress. Shared PlayerDataStore merging preserves each world's independent progress. Outside Studio, World II requires a successfully loaded profile with the Grove Warden defeated.

`World2Arrival` disables the obsolete spawn at `(0, 3.05, 100)`, which was below terrain, and consistently uses the plaza spawn at `(0, 25.85, 430)`. The return portal's existing ProximityPrompt is named `ReturnPrompt` and targets World I. A notification fallback displays travel messages without requiring World I's HUD.

`world2.project.json` is a narrow, World-II-only Rojo mapping on port 34873 for these scripts. It does not import World I scenery or replace World II's other unmanaged scripts/assets. Do not connect `default.project.json` to World II.

World II live checks passed: player data loaded, 100 health, grounded on ArrivalPlaza, obsolete spawn disabled, correct RespawnLocation, and no game-script errors. Pathfinding found a 53-waypoint walking route from arrival to the return gate without jumping. Holding E at the real return prompt emitted the correct World I destination message. The player was returned to spawn and the test stopped.

Ten service tests now include reverse travel, and five shared-profile tests in `scripts/test-world-profile.luau` cover inventory/equipment/stat round trips, preservation of both worlds' progress, and failed-load protection. These are isolated tests, not production DataStore writes or actual teleports.

## Remaining Release Checks

The user published before these World II receiving-side fixes. Publish World II again after reviewing them, then test an actual World I -> World II -> World I trip in Roblox Player, checking earned gear, Luck, Essence, upgrades, camp progress, tutorial completion, and loan cleanup. Roblox Studio cannot execute cross-place teleports: [Roblox teleport documentation](https://create.roblox.com/docs/projects/teleport).

World II's StarterGui was empty and its World2Controller had no source before this change. Rebuilding its missing gameplay HUD is outside this travel patch; inventory UI parity remains unverified even though item IDs and profile serialization are compatible.
