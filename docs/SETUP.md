# Developer Setup

Last updated: 2026-08-25

## Current Reality

This directory is now an initialized Git repository with a script-first Rojo project. The current Studio scripts are exported under `src/`, and `default.project.json` maps them back to their existing services and GUI containers.

The 3D world, UI instances, models, animations, and other non-script assets are still stored in Studio. A source build is therefore useful for validating the mapped scripts, but it does not yet reproduce the complete playable place.

## Studio Access

Project: `Infinite Worlds RNG`
Place ID: `96282570062874`

For the current Studio workflow:

1. The owner grants the developer experience edit permission.
2. The developer opens the shared development place in Roblox Studio.
3. Collaboration is enabled for the development place.
4. The developer confirms which scripts or world areas they own before editing.
5. Work is tested with Studio Play and, when relevant, a multi-client test server.
6. Changes are published to a private test place before any production release.

Do not enable Studio API access casually against production data. Persistence work should use a private test place and disposable test accounts.

## Install Rojo

The project pins Rojo 7.7.0 through Rokit:

```powershell
rokit install
rojo --version
rojo plugin install
```

Rokit installation instructions are maintained by the official Rojo project. After installing Rokit, reopen the terminal so its shims are available on `PATH`.

Convenience commands:

```powershell
.\scripts\serve.ps1
.\scripts\build.ps1
.\scripts\install-plugin.ps1
```

## Current Repository Layout

```text
InfiniteWorldsRNG/
|-- src/
|   |-- ReplicatedFirst/
|   |-- ReplicatedStorage/
|   |-- ServerScriptService/
|   |-- StarterGui/
|   +-- StarterPlayer/
|-- docs/
|-- default.project.json
|-- rokit.toml
|-- README.md
+-- CONTRIBUTING.md
```

Suggested service mapping:

| Filesystem | Roblox service |
| --- | --- |
| `src/ServerScriptService` | `ServerScriptService` |
| `src/StarterPlayer/StarterPlayerScripts` | `StarterPlayer/StarterPlayerScripts` |
| `src/StarterGui/*` | Controller scripts inside existing ScreenGuis |
| `src/ReplicatedStorage/Modules` | `ReplicatedStorage/Modules` |
| `src/ReplicatedFirst` | `ReplicatedFirst` |

## First Safe Sync

1. Make a copy of the Studio place for development.
2. Install Rojo and the matching Studio plugin.
3. Run `.\scripts\serve.ps1` from this repository.
4. In Studio, open the Rojo plugin and connect to `localhost:34872`.
5. Review the proposed patch before accepting it.
6. Confirm that only the 25 mapped scripts are controlled and the world/UI instances remain present.
7. Run the MVP smoke test before publishing the development copy.

Do not perform the first connection in the production place. Rojo 7.7.0 also introduced `syncback` for later asset migration; never run syncback while `rojo serve` is active.

## Tooling To Decide And Pin

- Rojo for filesystem-to-Studio synchronization.
- StyLua for formatting.
- Selene for Luau linting.
- Wally only if external packages are introduced.
- A test framework such as TestEZ for shared and server modules.
- GitHub Actions or the team's chosen CI provider for checks.

Record exact versions after the baseline migration. Every developer should use the same pinned versions.

## Asset Workflow

For every model, animation, texture, sound, or VFX asset, record:

- Asset name and purpose.
- Roblox asset ID, if uploaded.
- Creator or owner group.
- License or permission to use it.
- Source file location.
- Whether it is embedded, packaged, or generated at runtime.

Toolbox assets must be inspected for unwanted scripts before use. Do not ship an asset when its ownership or usage rights are unclear.

## New Developer Handoff Checklist

- Read `README.md`, `docs/MVP.md`, and `docs/GAME_DESIGN.md`.
- Read `docs/ARCHITECTURE.md` before changing a remote or saved-data field.
- Confirm access to the private development and test places.
- Confirm the current source-of-truth workflow with the project owner.
- Select one roadmap task with an owner and acceptance criteria.
- Test the existing World I flow before making changes.
- Never test destructive persistence changes with valuable production data.
