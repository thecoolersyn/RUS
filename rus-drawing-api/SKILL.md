---
name: rus-drawing-api
description: UI made with a Drawing library (Square, Text, Line, Circle, Triangle) in environments that provide one.
---

# Drawing API
Availability and properties differ between hosts. Probe first (`if not Drawing then`), and check each property with pcall.
- You own everything: hit testing, layout, clipping, z order, focus.
- Keep every object in a list; Remove() all on unload.
- Rounded rectangle: two overlapping squares plus four circles (opaque colors only, overlap shows with transparency).
- Some hosts treat Transparency as opacity (1 = visible). Verify, never assume.
- No clipping: hide rows outside the scroll area.
- Update properties only when changed.
- Reuse RUSCore for values and callbacks.

Finish with the Definition of Done in `../rus-core/SKILL.md`.
