---
name: rus-callbacks-state
description: Callbacks, events, state binding, config save/load, avoiding loops and double firing in UI code.
---

# Callbacks and state
- One source of truth per control (`Core.state`). Visuals render from it.
- Fire only on real change. `Set(v, true)` changes without firing: use it when loading or syncing, to stop loops.
- Protect callbacks: errors and yields must not freeze the UI (pcall; task.spawn in Roblox).
- Slider: cheap work in live callback; saving or network in released.
- Debounce buttons that start async work and show a busy state.
- Toggles that run loops: store a token, stop the old loop before starting a new one.
- Config: table of id to value, versioned, validate on load, never load code from a config file.
- In games, the server validates anything the UI requests.

Finish with the Definition of Done in `../rus-core/SKILL.md`.
