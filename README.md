# STEAL A NIGHTMARE

**Design review · Local development environment prepared · Awaiting approval to implement**

Hatch a strange little nightmare, put it to work in your bedroom base, then follow the sound of an alarm across the midnight courtyard. A mobile-first multiplayer Roblox collection simulator with playful scares, passive income and stealing.

Start with the [decision log](docs/DECISION_LOG.md) and [Prototype 001 specification](docs/PROTOTYPE_001_SPECIFICATION.md). Permanent theft is the preferred direction. Earlier temporary-guest examples are reserved for a possible event. The prototype rules remain proposals. No playable build, live sync or release has been prepared.

## Reading guide

| Document | What to find there |
| --- | --- |
| [Game design](docs/GAME_DESIGN_DOCUMENT.md) | First session, world, progression and economy assumptions |
| [Gameplay systems](docs/GAMEPLAY_SYSTEMS.md) | Requirements A–P, state transitions, failure cases and acceptance checks |
| [Monster database](docs/MONSTER_DATABASE.md) | Species IDs, egg odds, production briefs and research notes |
| [UI and UX](docs/UI_UX_DESIGN.md) | Touch layouts, focus, actions, accessible cues and recovery screens |
| [Art direction](docs/ART_DIRECTION.md) | Silhouettes, palettes, sound, environment and Blender handoff |
| [Technical architecture](docs/TECHNICAL_ARCHITECTURE.md) | Luau boundaries, requests, server decisions, saving and official sources |
| [Development roadmap](docs/DEVELOPMENT_ROADMAP.md) | Approval gates, dependencies, test matrix and release checks |
| [Decision log](docs/DECISION_LOG.md) | Confirmed scope, proposals, unknowns and change history |
| [Agent instructions](AGENTS.md) | Standing rules for future Codex work |

## Workspace and future workflow

- **Codex Desktop and Git** — inspect local changes, read the relevant design documents, plan a small change, review the diff and preserve history. The local project has its own Git root on main. Git does not retain empty directories on its own.
- **Luau and Rojo** — reserve `src/client`, `src/server` and `src/shared` for future code. The [local project file](default.project.json) maps three dedicated folders. Verify the target and obtain build approval before live sync. Keep authored Studio objects outside code-owned paths.
- **Roblox Studio and Studio MCP** — after approval, verify the active place, inspect the DataModel, test with multiple clients and check mobile layouts. Publishing requires separate explicit approval.
- **Blender and Blender Python** — reserve `blender/models` for source scenes, `blender/scripts` for future tooling and `blender/exports` for interchange files. Store reviewed assets by discipline in `assets/monsters`, `assets/eggs`, `assets/environments`, `assets/animations`, `assets/audio` and `assets/ui`.
- **Evidence** — use `references/screenshots`, `references/videos` and `references/research` for permitted supporting materials. Reserve `tests` for future checks. The written test plan lives in the roadmap.

Review the proposed exposure, replacement, capacity and disconnect rules before implementation. Design review does not authorize gameplay work.
