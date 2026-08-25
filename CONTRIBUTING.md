# Contributing To Infinite Worlds RNG

Thanks for helping build the game. The project is currently a pre-alpha Roblox Studio prototype moving toward a Git/Rojo workflow.

## Read First

1. Read `README.md` for the current status.
2. Read `docs/MVP.md` before adding or expanding a feature.
3. Read `docs/ARCHITECTURE.md` before changing server logic, remotes, or saved data.
4. Confirm the current source of truth with the project owner.

## Current Studio-Only Workflow

Until the Rojo migration is complete:

- Claim ownership of a script or world area before editing it.
- Do not have two developers edit the same Studio script simultaneously.
- Work in the development place and verify in the private test place.
- Record changed scripts, instances, remotes, configs, and assets in the task handoff.
- Do not publish directly to the production place without review and a smoke test.

This workflow is temporary. Milestone 0 in `docs/ROADMAP.md` replaces it with normal source review.

## Git Workflow After Migration

- Create one branch per issue or focused change.
- Suggested names: `feat/inventory-search`, `fix/worldling-leash`, `docs/mvp-update`.
- Keep commits focused and use clear messages such as `feat: add boss reward reveal`.
- Open a pull request before merging to the protected main branch.
- Require at least one review for gameplay, data, networking, economy, or release changes.
- Never mix unrelated refactors into a feature or bug fix.

## Luau Guidelines

- Keep authoritative game rules on the server.
- Validate type, range, ownership, state, distance, and frequency at remote boundaries.
- Put tunable numbers in shared configuration modules.
- Prefer small focused modules over adding more unrelated behavior to `CombatService`.
- Disconnect events and destroy temporary instances when their owner is removed.
- Use descriptive names and comments only where intent is not obvious.
- Follow the team's pinned StyLua and Selene rules after those tools are configured.

## Saved Data Rules

Any saved-data change must include:

- A schema/version change when required.
- A migration path for existing profiles.
- A default for missing fields.
- Failure and retry behavior.
- Tests with fresh, current, and older profiles.
- Protection against saving temporary tutorial grants as permanent items.

Never rename or delete a persisted field only because it appears unused.

## Assets

- Confirm ownership and permission before adding an asset.
- Inspect imported models for unwanted scripts.
- Record asset IDs and source locations in the task or future asset registry.
- Keep visual effects readable and provide a reduced-effects path where practical.
- Do not copy protected characters, logos, UI assets, or exact layouts from another game.

## Testing Requirements

Before review:

- Run the relevant focused tests.
- Run the MVP smoke-test sections affected by the change.
- Use a multi-client server test for combat ownership, rewards, replication, or social features.
- Use a private published place for DataStore and asset-permission changes.
- Check client and server output for new errors or warnings.
- Attach screenshots or video for UI, animation, VFX, and world changes.

The complete checklist is in `docs/TESTING.md`.

## Documentation Rules

Update documentation in the same change when behavior changes:

| Change | Update |
| --- | --- |
| MVP scope or acceptance criteria | `docs/MVP.md` |
| Core loop, world, item, rarity, or social design | `docs/GAME_DESIGN.md` |
| Script ownership, remote, data, or runtime flow | `docs/ARCHITECTURE.md` |
| Build or onboarding workflow | `docs/SETUP.md` |
| Milestone or priority | `docs/ROADMAP.md` |
| Cross-feature decision | `docs/DECISIONS.md` |
| New verification requirement | `docs/TESTING.md` |

## Pull Request Checklist

- [ ] The change has one clear purpose.
- [ ] Acceptance criteria are stated and pass.
- [ ] Client input is validated by the server where required.
- [ ] Saved-data compatibility was considered.
- [ ] Multiplayer ownership and replication were considered.
- [ ] Desktop and mobile UI were checked when affected.
- [ ] New assets have known ownership and no unwanted scripts.
- [ ] Relevant documentation was updated.
- [ ] No unrelated Studio instances or files changed.

## Handoff Notes

A handoff should state what changed, where it changed, how it was tested, known risks, migration concerns, and the next recommended task. Another developer should not need private chat history to understand the feature.
