---
name: rus-performance
description: Keep Lua UI fast: render cost, connections, pooling, cleanup.
---

# Performance
- Event driven; no per-frame loop when nothing moves.
- No object creation in render loops. Pool list rows.
- One shared input connection per window.
- Cache text measurements. Limit transparency layers, blur and CanvasGroups.
- Open and close 20 times: counts return to baseline.

Finish with the Definition of Done in `../rus-core/SKILL.md`.
