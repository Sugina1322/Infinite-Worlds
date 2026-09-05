# World I Shrine Hub Routes

The original forge at `(10.6, -20.2)` and the first five legacy path stones overlapped the imported Chronicle shrine. The shrine itself remains centered and unchanged.

`World1HubLayout.Apply` moves the existing forge to `(-47, 10)`, preserving its internal alignment and working ProximityPrompt. It establishes a front approach at `(-47, 18)`, west/east walking loops around the shrine, and a shop approach. Original path stones 0-4 are archived in `ServerStorage.World1VisualBackups.PreShrineHubPaths`, not deleted. Existing waystones and the first two route lanterns are repositioned to the new paths.

The environment builder applies the hub layout before planting foliage. `World1Forest` consumes the same route and clearing definitions, so trees and undergrowth do not regrow across the approaches. Rebuilding the environment does not accumulate displacement or duplicate paths.

The tutorial keeps its marker and compass arrow on the actual objective. A clear line of sight uses a direct objective line; an obstructed hub route draws the complete chain of walkable waypoints, including the final connection from the approach to the objective itself. Approach points no longer replace the visible destination. Route visuals are pooled, hidden for inventory lessons, menus, and cutscenes, and invalidated when the objective or character changes. It will not show a straight walking beam through the shrine when pathfinding fails. Path requests are bounded to one in flight for the current target and refreshed at most every 1.5 seconds; stale results are discarded after objective changes.

## Verification

Run `scripts/validate-world1-hub-paths.luau` in Studio after building the environment. It checks forge centering, removal of obsolete path stones, and five routes with a 2.5-stud agent radius, 6-stud height, and jumping disabled.

Live Play testing reached the Chronicle, activated its prompt, walked to the forge, and activated the forge prompt to receive tutorial gear and advance to the tempering lesson. Both authored side loops were walked to the camp entrance and shop approach. All navigation calls succeeded, and Output contained no new game-script errors. This is a focused hub test, not a complete tutorial run.
