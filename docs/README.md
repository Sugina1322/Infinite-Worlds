# Infinite Worlds RNG Documentation

Start with the project [README](../README.md), then use the documents below according to the work you are doing.

| Document | Purpose |
| --- | --- |
| [MVP](MVP.md) | Vertical-slice scope, acceptance criteria, exclusions, and definition of done. |
| [Game Design](GAME_DESIGN.md) | Core loop, RNG rules, items, worlds, social direction, and economy guardrails. |
| [Architecture](ARCHITECTURE.md) | Studio scripts, Rojo mapping, runtime boundaries, remotes, data domains, and technical risks. |
| [Developer Setup](SETUP.md) | Git, Rojo, Studio access, first sync, and developer onboarding. |
| [Roadmap](ROADMAP.md) | Ordered milestones from collaboration foundation through launch. |
| [Testing](TESTING.md) | Smoke tests, combat, persistence, security, devices, and release gates. |
| [Project Decisions](DECISIONS.md) | Accepted cross-feature rules and the decision record template. |
| [Contributing](../CONTRIBUTING.md) | Branching, code rules, reviews, data safety, and handoff expectations. |

## Source Status

The repository currently controls 25 Luau scripts through a guarded Rojo project. Roblox Studio remains the source of truth for the 3D world, GUI instances, models, animations, and other assets that have not yet been migrated.

Do the first Rojo connection in a copied development place and review the proposed patch before accepting it.
