# Working on STEAL A NIGHTMARE

These instructions apply to the whole project and every future Codex session.

## Start here

1. Read [README](README.md), the [decision log](docs/DECISION_LOG.md) and the [roadmap](docs/DEVELOPMENT_ROADMAP.md). Read the relevant linked design documents before planning or implementing a feature. Check the scope of the current user request.
2. Inspect existing files, local changes and the intended target before editing. Preserve unrelated work. Never overwrite uninspected content. Never perform destructive changes without permission, including deleting assets, resetting history, replacing places or wiping stored data.
3. C08 authorized design review, Git initialization and local Rojo configuration. C11 separately authorized the live graybox construction and local save. The user later authorized Milestone 003 core collection gameplay, which remains local prototype work. Read the [Prototype 001 specification](docs/PROTOTYPE_001_SPECIFICATION.md) for current as-built state and remaining acceptance checks. Publishing, GitHub pushes, models, Blender scenes and purchases still require their applicable explicit approval. Record approved phase changes in the decision log.
4. **Never publish the experience without explicit approval** for the target and action, including a private test publish. Keep release access changes separately authorized.

## Design discipline

- Treat confirmed decisions as binding. Never change them silently. Explain conflicts, obtain direction for a change and record the result. Separate assumptions, recommendations and verified platform facts. Keep affected documents, tables, examples and tests in sync in the same change.
- Preserve mobile readability and approachable horror. Use original designs. Track sources and rights. Verify folklore claims before using them as history or marketing copy. Never assume a reference grants asset rights.
- Check current official Roblox guidance before relying on an API, policy or platform limit. Identify the intended Studio instance and inspect existing objects and Rojo ownership before any approved sync. Keep test data isolated from live data.

## Engineering after approval

- Work incrementally. Give each change a specific acceptance check. Keep Luau scripts modular, with a single owning service for each state change and small client controllers for presentation. Keep shared types and configuration free of secrets.
- Use descriptive PascalCase module and type names, Service and Controller suffixes for those roles, camelCase functions and locals, and stable IDs from the database. Use strict type checking where practical. Comment the reason behind complex gameplay logic, invariants, timing and failure recovery.
- Validate **all** multiplayer interactions on the server. Clients send intent. Server code controls currency, inventory, ownership, purchases, random draws, proximity, timers and steals. Validate RemoteEvents, RemoteFunctions and world interactions alike. Rate-limit, reject invalid requests and handle duplicates safely.
- Keep authored code in the agreed Rojo paths. Avoid editing the same source in two places. Review asset size, licensing, rig compatibility and low-end device impact before integration.

## Before finishing

Test changes before declaring them complete. Check documentation paths, figures and consistent decisions for prose. For implementation, run the applicable unit, multi-client, reconnect, touch and performance checks in the roadmap. Report what ran, the results, any untested behavior and remaining blockers. Keep implementation, testing and publishing permissions separate.
