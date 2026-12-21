---
name: rus-design-visuals
description: UI look: theme tokens, color, corners, edges, strokes, shadows, gradients, icons, typography.
---

# Visuals
- Define tokens once (bg, surface, text, muted, accent, stroke, radius, gap, font). No scattered colors.
- Spacing scale 4, 8, 12, 16. Row height 36 desktop, 44 touch.
- Nested corners: inner radius = outer radius - padding.
- Flat edge on one side of a rounded panel: overlay a square strip, or draw it separately.
- Strokes 1 px, low contrast. Shadows: soft sliced image behind, or 2 to 3 faint offset layers.
- Text contrast at least 4.5:1. One icon style.
- States are visible without color alone (position, icon, weight).

Finish with the Definition of Done in `../rus-core/SKILL.md`.
